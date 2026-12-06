package dev.sagron.zerotrustprivacy

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.provider.OpenableColumns
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.InputStream
import java.util.UUID

/**
 * Photo check: what a photo tells about where and with what it was taken,
 * and a copy of it without those details.
 *
 * The photo is copied into the app's own cache folder (Android's reader
 * needs a real file), read there, and the clean copy is written next to
 * it. Both are deleted when the page closes and again the next time the
 * app starts. Nothing is sent anywhere.
 *
 * JPEG, PNG and WebP are cleaned without touching the picture itself: the
 * parts that hold details are left out byte for byte. Other kinds (HEIC,
 * AVIF) are drawn again as a JPEG, which keeps nothing but the picture.
 */
class PhotoTools(private val context: Context) {
    private val folder: File get() = File(context.cacheDir, "photo-check")

    // ---- The copy ------------------------------------------------------

    fun copy(uri: Uri): Map<String, Any?> {
        val name = displayName(uri)
        folder.mkdirs()
        val target = File(folder, UUID.randomUUID().toString())
        var size = 0L
        try {
            val input = context.contentResolver.openInputStream(uri)
                ?: return mapOf("ok" to false, "error" to "unreadable")
            input.use { source ->
                target.outputStream().use { sink ->
                    val buffer = ByteArray(1 shl 16)
                    while (true) {
                        val read = source.read(buffer)
                        if (read < 0) break
                        size += read
                        if (size > LARGEST) throw TooLarge()
                        sink.write(buffer, 0, read)
                    }
                }
            }
        } catch (e: TooLarge) {
            target.delete()
            return mapOf("ok" to false, "error" to "tooLarge")
        } catch (e: Exception) {
            target.delete()
            return mapOf("ok" to false, "error" to "unreadable")
        }
        return mapOf("ok" to true, "path" to target.path, "name" to name, "size" to size)
    }

    /**
     * Deletes the copies at [paths], or every copy when [paths] is null.
     * Only files inside the folder are ever deleted.
     */
    fun clear(paths: List<String>? = null): Boolean {
        if (paths == null) {
            folder.listFiles()?.forEach { it.delete() }
        } else {
            paths.forEach { own(it)?.delete() }
        }
        return true
    }

    /** The file at [path], when it is one of this tool's own copies. */
    fun own(path: String): File? {
        val file = File(path)
        val inside = file.canonicalPath.startsWith(folder.canonicalPath + File.separator)
        return if (inside && file.isFile) file else null
    }

    private fun displayName(uri: Uri): String? {
        val shown = try {
            context.contentResolver
                .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                ?.use { cursor -> if (cursor.moveToFirst()) cursor.getString(0) else null }
        } catch (e: Exception) {
            null
        }
        return shown ?: uri.lastPathSegment
    }

    // ---- What the photo tells ------------------------------------------

    fun read(path: String): Map<String, Any?> {
        val file = own(path) ?: return mapOf("ok" to false)
        val kind = kindOf(file)
        val exif = try {
            ExifInterface(file.path)
        } catch (e: Exception) {
            null
        }
        val details = mutableMapOf<String, Any?>()
        if (exif != null) {
            val latLong = FloatArray(2)
            if (exif.getLatLong(latLong)) {
                details["latitude"] = latLong[0].toDouble()
                details["longitude"] = latLong[1].toDouble()
            }
            if (exif.getAttribute(ExifInterface.TAG_GPS_ALTITUDE) != null) {
                details["altitude"] = exif.getAltitude(0.0)
            }
            for ((key, tag) in TEXT_TAGS) {
                val value = exif.getAttribute(tag)?.trim()?.trimEnd('\u0000')
                if (!value.isNullOrBlank()) details[key] = value
            }
            if (exif.getAttribute(ExifInterface.TAG_MAKER_NOTE) != null) details["makerNote"] = true
            details["orientation"] = exif.getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_UNDEFINED,
            )
        }
        val extras = try {
            extrasOf(file, kind)
        } catch (e: Exception) {
            emptyList()
        }
        return mapOf(
            "ok" to true,
            "kind" to kind,
            "size" to file.length(),
            "details" to details,
            "extras" to extras,
        )
    }

    /** Parts beyond EXIF that can hold details, by kind of file. */
    private fun extrasOf(file: File, kind: String): List<String> {
        val bytes = file.readBytes()
        val found = mutableListOf<String>()
        when (kind) {
            "jpeg" -> {
                val end = jpegEnd(bytes, found)
                if (end in 1 until bytes.size) found += "appended"
            }
            "png" -> pngChunks(bytes) { type, _, _ ->
                if (type in PNG_TEXT) found += "text"
                true
            }
            "webp" -> webpChunks(bytes) { type, _, _ ->
                if (type == "XMP ") found += "xmp"
                true
            }
        }
        return found.distinct()
    }

    // ---- The clean copy ------------------------------------------------

    fun clean(path: String, name: String?): Map<String, Any?> {
        val file = own(path) ?: return mapOf("ok" to false, "error" to "unreadable")
        val kind = kindOf(file)
        val orientation = try {
            ExifInterface(file.path).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )
        } catch (e: Exception) {
            ExifInterface.ORIENTATION_NORMAL
        }
        // A PNG or WebP keeps its turn only in the details that are taken
        // out, so a turned one is drawn again the right way up.
        val turned = (kind == "png" || kind == "webp") &&
            orientation != ExifInterface.ORIENTATION_NORMAL &&
            orientation != ExifInterface.ORIENTATION_UNDEFINED
        val bytes = file.readBytes()
        val (clean, cleanKind, redrawn) = when {
            turned -> Triple(redrawTurned(file, orientation), "png", false)
            kind == "jpeg" -> Triple(stripJpeg(bytes), "jpeg", false)
            kind == "png" -> Triple(stripPng(bytes), "png", false)
            kind == "webp" -> Triple(stripWebp(bytes), "webp", false)
            else -> Triple(redraw(file), "jpeg", true)
        }
        if (clean == null) return mapOf("ok" to false, "error" to "unreadable")
        val target = File(folder, "${UUID.randomUUID()}.${EXTENSION[cleanKind]}")
        target.writeBytes(clean)
        // The one detail worth keeping: which way is up. Without it a photo
        // taken with the phone turned shows on its side.
        if (cleanKind == "jpeg" && !redrawn &&
            orientation != ExifInterface.ORIENTATION_NORMAL &&
            orientation != ExifInterface.ORIENTATION_UNDEFINED
        ) {
            try {
                val exif = ExifInterface(target.path)
                exif.setAttribute(ExifInterface.TAG_ORIENTATION, orientation.toString())
                exif.saveAttributes()
            } catch (e: Exception) {
                // Kept clean even if the turn could not be written back.
            }
        }
        return mapOf(
            "ok" to true,
            "path" to target.path,
            "name" to cleanName(name, cleanKind),
            "size" to target.length(),
            "kind" to cleanKind,
            "mime" to MIME[cleanKind],
            "redrawn" to redrawn,
            "turned" to turned,
        )
    }

    private fun cleanName(name: String?, kind: String): String {
        val base = name?.substringBeforeLast('.')?.takeIf { it.isNotBlank() } ?: "photo"
        return "$base-clean.${EXTENSION[kind]}"
    }

    /**
     * Keeps a JPEG's picture and colours, leaves out EXIF, XMP, comments,
     * maker parts and anything stored after the picture (the video of a
     * motion photo, a second HDR picture).
     */
    private fun stripJpeg(bytes: ByteArray): ByteArray? {
        if (bytes.size < 4 || bytes[0] != 0xFF.toByte() || bytes[1] != 0xD8.toByte()) return null
        val out = ByteArrayOutputStream(bytes.size)
        out.write(0xFF)
        out.write(0xD8)
        var i = 2
        while (i + 1 < bytes.size) {
            if (bytes[i] != 0xFF.toByte()) return null
            val marker = bytes[i + 1].toInt() and 0xFF
            if (marker == 0xFF) {
                i++
                continue
            }
            if (marker == 0xD9) {
                out.write(0xFF)
                out.write(0xD9)
                return out.toByteArray()
            }
            if (marker == 0x01 || marker in 0xD0..0xD7) {
                out.write(bytes, i, 2)
                i += 2
                continue
            }
            if (i + 3 >= bytes.size) return null
            val length = ((bytes[i + 2].toInt() and 0xFF) shl 8) or (bytes[i + 3].toInt() and 0xFF)
            val end = i + 2 + length
            if (length < 2 || end > bytes.size) return null
            if (keepJpegSegment(marker, bytes, i + 4, length - 2)) out.write(bytes, i, end - i)
            i = end
            if (marker == 0xDA) {
                // The picture data runs to the next marker that is not a
                // stuffed byte or a restart marker.
                val start = i
                while (i + 1 < bytes.size) {
                    if (bytes[i] == 0xFF.toByte()) {
                        val next = bytes[i + 1].toInt() and 0xFF
                        if (next != 0x00 && next !in 0xD0..0xD7 && next != 0xFF) break
                    }
                    i++
                }
                out.write(bytes, start, i - start)
            }
        }
        // No end marker: end it ourselves.
        out.write(0xFF)
        out.write(0xD9)
        return out.toByteArray()
    }

    private fun keepJpegSegment(marker: Int, bytes: ByteArray, from: Int, size: Int): Boolean =
        when (marker) {
            0xE0 -> true // JFIF
            0xE2 -> startsWith(bytes, from, size, "ICC_PROFILE") // colours
            0xEE -> startsWith(bytes, from, size, "Adobe") // colour transform
            in 0xE1..0xEF -> false // EXIF, XMP, maker parts
            0xFE -> false // comments
            else -> true
        }

    /** Where a JPEG's picture ends; also notes the detail parts it holds. */
    private fun jpegEnd(bytes: ByteArray, found: MutableList<String>): Int {
        var i = 2
        while (i + 1 < bytes.size) {
            if (bytes[i] != 0xFF.toByte()) return -1
            val marker = bytes[i + 1].toInt() and 0xFF
            if (marker == 0xFF) {
                i++
                continue
            }
            if (marker == 0xD9) return i + 2
            if (marker == 0x01 || marker in 0xD0..0xD7) {
                i += 2
                continue
            }
            if (i + 3 >= bytes.size) return -1
            val length = ((bytes[i + 2].toInt() and 0xFF) shl 8) or (bytes[i + 3].toInt() and 0xFF)
            if (marker == 0xE1 && startsWith(bytes, i + 4, length - 2, "http://ns.adobe.com/xap")) {
                found += "xmp"
            }
            if (marker == 0xFE) found += "comment"
            i += 2 + length
            if (marker == 0xDA) {
                while (i + 1 < bytes.size) {
                    if (bytes[i] == 0xFF.toByte()) {
                        val next = bytes[i + 1].toInt() and 0xFF
                        if (next != 0x00 && next !in 0xD0..0xD7 && next != 0xFF) break
                    }
                    i++
                }
            }
        }
        return -1
    }

    private fun stripPng(bytes: ByteArray): ByteArray? {
        if (bytes.size < 8 || !startsWith(bytes, 0, 8, PNG_SIGNATURE)) return null
        val out = ByteArrayOutputStream(bytes.size)
        out.write(bytes, 0, 8)
        var whole = false
        pngChunks(bytes) { type, start, end ->
            if (type !in PNG_DROP) out.write(bytes, start, end - start)
            if (type == "IEND") whole = true
            type != "IEND"
        }
        return if (whole) out.toByteArray() else null
    }

    /** Calls [each] with every chunk's type and its bytes' range. */
    private fun pngChunks(bytes: ByteArray, each: (String, Int, Int) -> Boolean) {
        var i = 8
        while (i + 8 <= bytes.size) {
            val length = readInt(bytes, i)
            val end = i + 12 + length
            if (length < 0 || end > bytes.size) return
            val type = String(bytes, i + 4, 4, Charsets.US_ASCII)
            if (!each(type, i, end)) return
            i = end
        }
    }

    private fun stripWebp(bytes: ByteArray): ByteArray? {
        if (bytes.size < 12 || !startsWith(bytes, 0, 4, "RIFF") ||
            !startsWith(bytes, 8, 4, "WEBP")
        ) return null
        val body = ByteArrayOutputStream(bytes.size)
        webpChunks(bytes) { type, start, end ->
            if (type != "EXIF" && type != "XMP ") {
                val chunk = bytes.copyOfRange(start, end)
                if (type == "VP8X" && chunk.size > 8) {
                    // The header says which parts follow: no EXIF, no XMP.
                    chunk[8] = (chunk[8].toInt() and 0x08.inv() and 0x04.inv()).toByte()
                }
                body.write(chunk)
            }
            true
        }
        val inner = body.toByteArray()
        val out = ByteArrayOutputStream(inner.size + 12)
        out.write("RIFF".toByteArray(Charsets.US_ASCII))
        val size = inner.size + 4
        out.write(byteArrayOf(size.toByte(), (size shr 8).toByte(), (size shr 16).toByte(), (size shr 24).toByte()))
        out.write("WEBP".toByteArray(Charsets.US_ASCII))
        out.write(inner)
        return out.toByteArray()
    }

    private fun webpChunks(bytes: ByteArray, each: (String, Int, Int) -> Boolean) {
        var i = 12
        while (i + 8 <= bytes.size) {
            val length = (bytes[i + 4].toInt() and 0xFF) or
                ((bytes[i + 5].toInt() and 0xFF) shl 8) or
                ((bytes[i + 6].toInt() and 0xFF) shl 16) or
                ((bytes[i + 7].toInt() and 0xFF) shl 24)
            val end = i + 8 + length + (length and 1)
            if (length < 0 || end > bytes.size) return
            val type = String(bytes, i, 4, Charsets.US_ASCII)
            if (!each(type, i, end)) return
            i = end
        }
    }

    /** Draws the picture again as a JPEG: nothing else comes along. */
    private fun redraw(file: File): ByteArray? = try {
        val source = ImageDecoder.createSource(file)
        val bitmap = ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
            decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            val pixels = info.size.width.toLong() * info.size.height
            // Very large pictures are drawn smaller, so the phone's memory
            // is enough for them.
            var sample = 1
            while (pixels / (sample.toLong() * sample) > LARGEST_PIXELS) sample *= 2
            if (sample > 1) decoder.setTargetSampleSize(sample)
        }
        val out = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.JPEG, 95, out)
        bitmap.recycle()
        out.toByteArray()
    } catch (e: Exception) {
        null
    }

    /**
     * Draws a PNG or WebP again as a PNG with its stored turn applied to the
     * picture itself. PNG keeps every pixel and any see-through parts.
     */
    private fun redrawTurned(file: File, orientation: Int): ByteArray? = try {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(file.path, bounds)
        val pixels = bounds.outWidth.toLong() * bounds.outHeight
        var sample = 1
        while (pixels / (sample.toLong() * sample) > LARGEST_PIXELS) sample *= 2
        val picture = BitmapFactory.decodeFile(
            file.path,
            BitmapFactory.Options().apply { inSampleSize = sample },
        ) ?: throw IllegalStateException("unreadable")
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.setScale(-1f, 1f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.setRotate(180f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.setScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.setRotate(90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.setRotate(90f)
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.setRotate(-90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.setRotate(-90f)
        }
        val upright = Bitmap.createBitmap(
            picture, 0, 0, picture.width, picture.height, matrix, true,
        )
        val out = ByteArrayOutputStream()
        upright.compress(Bitmap.CompressFormat.PNG, 100, out)
        if (upright !== picture) upright.recycle()
        picture.recycle()
        out.toByteArray()
    } catch (e: Exception) {
        null
    }

    private fun kindOf(file: File): String {
        val head = ByteArray(16)
        val read = file.inputStream().use { it.readUpTo(head) }
        return when {
            read >= 3 && head[0] == 0xFF.toByte() && head[1] == 0xD8.toByte() -> "jpeg"
            read >= 8 && startsWith(head, 0, 8, PNG_SIGNATURE) -> "png"
            read >= 12 && startsWith(head, 0, 4, "RIFF") && startsWith(head, 8, 4, "WEBP") -> "webp"
            read >= 12 && startsWith(head, 4, 4, "ftyp") -> {
                val brand = String(head, 8, 4, Charsets.US_ASCII)
                if (brand.startsWith("avi")) "avif" else "heic"
            }
            else -> "other"
        }
    }

    private class TooLarge : Exception()

    companion object {
        /** Larger than any photo a phone takes. */
        private const val LARGEST = 200L * 1024 * 1024

        /** About 24 megapixels: what is drawn again at full size. */
        private const val LARGEST_PIXELS = 24_000_000L

        private val PNG_SIGNATURE =
            byteArrayOf(0x89.toByte(), 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)
        private val PNG_TEXT = setOf("tEXt", "zTXt", "iTXt")
        private val PNG_DROP = PNG_TEXT + setOf("eXIf", "tIME")

        private val EXTENSION = mapOf("jpeg" to "jpg", "png" to "png", "webp" to "webp")
        private val MIME = mapOf("jpeg" to "image/jpeg", "png" to "image/png", "webp" to "image/webp")

        /** EXIF details read as text, by the name lib/tools/photo.dart uses. */
        private val TEXT_TAGS = listOf(
            "taken" to ExifInterface.TAG_DATETIME_ORIGINAL,
            "changed" to ExifInterface.TAG_DATETIME,
            "offset" to "OffsetTimeOriginal", // TAG_OFFSET_TIME_ORIGINAL, named in Android 10
            "gpsDate" to ExifInterface.TAG_GPS_DATESTAMP,
            "make" to ExifInterface.TAG_MAKE,
            "model" to ExifInterface.TAG_MODEL,
            "software" to ExifInterface.TAG_SOFTWARE,
            "lensMake" to ExifInterface.TAG_LENS_MAKE,
            "lensModel" to ExifInterface.TAG_LENS_MODEL,
            "bodySerial" to ExifInterface.TAG_BODY_SERIAL_NUMBER,
            "lensSerial" to ExifInterface.TAG_LENS_SERIAL_NUMBER,
            "owner" to ExifInterface.TAG_CAMERA_OWNER_NAME,
            "artist" to ExifInterface.TAG_ARTIST,
            "copyright" to ExifInterface.TAG_COPYRIGHT,
            "description" to ExifInterface.TAG_IMAGE_DESCRIPTION,
            "comment" to ExifInterface.TAG_USER_COMMENT,
            "uniqueId" to ExifInterface.TAG_IMAGE_UNIQUE_ID,
            "width" to ExifInterface.TAG_IMAGE_WIDTH,
            "height" to ExifInterface.TAG_IMAGE_LENGTH,
        )

        private fun startsWith(bytes: ByteArray, from: Int, size: Int, text: String): Boolean =
            startsWith(bytes, from, size, text.toByteArray(Charsets.US_ASCII))

        private fun startsWith(bytes: ByteArray, from: Int, size: Int, want: ByteArray): Boolean {
            if (size < want.size || from < 0 || from + want.size > bytes.size) return false
            for (k in want.indices) if (bytes[from + k] != want[k]) return false
            return true
        }

        private fun readInt(bytes: ByteArray, at: Int): Int =
            ((bytes[at].toInt() and 0xFF) shl 24) or
                ((bytes[at + 1].toInt() and 0xFF) shl 16) or
                ((bytes[at + 2].toInt() and 0xFF) shl 8) or
                (bytes[at + 3].toInt() and 0xFF)

        private fun InputStream.readUpTo(buffer: ByteArray): Int {
            var total = 0
            while (total < buffer.size) {
                val read = read(buffer, total, buffer.size - total)
                if (read < 0) break
                total += read
            }
            return total
        }
    }
}
