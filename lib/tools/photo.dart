/// What the photo check reads from a photo, and the copy it makes without
/// those details. Read and made on the phone by PhotoTools.kt.
library;

/// Why a photo could not be copied.
enum PhotoCopyError { tooLarge, noPicker, unreadable }

/// A copy of a picked or shared photo, in the app's own cache folder.
class PhotoCopy {
  const PhotoCopy.made({required String this.path, this.name, this.size = 0})
    : error = null;
  const PhotoCopy.failed(PhotoCopyError this.error)
    : path = null,
      name = null,
      size = 0;

  factory PhotoCopy.fromMap(Map<Object?, Object?> map) {
    final path = map['path'];
    if (map['ok'] == true && path is String) {
      return PhotoCopy.made(
        path: path,
        name: map['name'] as String?,
        size: (map['size'] as num?)?.toInt() ?? 0,
      );
    }
    return PhotoCopy.failed(switch (map['error']) {
      'tooLarge' => PhotoCopyError.tooLarge,
      'noPicker' => PhotoCopyError.noPicker,
      _ => PhotoCopyError.unreadable,
    });
  }

  final String? path;

  /// The file's name where it came from, when known.
  final String? name;
  final int size;
  final PhotoCopyError? error;
}

/// The kinds of details a photo can carry, in the order they are shown.
enum PhotoDetailKind {
  /// Where it was taken.
  location,

  /// When it was taken or changed.
  time,

  /// The phone or camera, the lens and the app that made it.
  device,

  /// Details that can point to a person: names, serial numbers, ids.
  identity,

  /// Words written into the photo: a caption or a comment.
  text,

  /// Parts that can hold more than they show: maker data, XMP, a video
  /// stored after the picture.
  hidden,
}

/// One detail, by the name PhotoTools.kt gives it.
enum PhotoField {
  location(PhotoDetailKind.location),
  altitude(PhotoDetailKind.location),
  gpsDate(PhotoDetailKind.location),
  taken(PhotoDetailKind.time),
  changed(PhotoDetailKind.time),
  offset(PhotoDetailKind.time),
  make(PhotoDetailKind.device),
  model(PhotoDetailKind.device),
  lensMake(PhotoDetailKind.device),
  lensModel(PhotoDetailKind.device),
  software(PhotoDetailKind.device),
  owner(PhotoDetailKind.identity),
  artist(PhotoDetailKind.identity),
  copyright(PhotoDetailKind.identity),
  bodySerial(PhotoDetailKind.identity),
  lensSerial(PhotoDetailKind.identity),
  uniqueId(PhotoDetailKind.identity),
  description(PhotoDetailKind.text),
  comment(PhotoDetailKind.text),
  makerNote(PhotoDetailKind.hidden),
  xmp(PhotoDetailKind.hidden),
  fileComment(PhotoDetailKind.hidden),
  appended(PhotoDetailKind.hidden),
  pngText(PhotoDetailKind.hidden);

  const PhotoField(this.kind);
  final PhotoDetailKind kind;
}

/// One detail and what it says ('' for a part whose content is not shown).
class PhotoDetail {
  const PhotoDetail(this.field, this.value);
  final PhotoField field;
  final String value;

  PhotoDetailKind get kind => field.kind;

  @override
  bool operator ==(Object other) =>
      other is PhotoDetail && other.field == field && other.value == value;

  @override
  int get hashCode => Object.hash(field, value);

  @override
  String toString() => '${field.name}: $value';
}

/// What Android read from a photo.
class PhotoReading {
  const PhotoReading({
    required this.ok,
    this.kind = 'other',
    this.size = 0,
    this.details = const [],
    this.latitude,
    this.longitude,
  });

  factory PhotoReading.fromMap(Map<Object?, Object?> map) {
    if (map['ok'] != true) return const PhotoReading(ok: false);
    final raw = (map['details'] as Map?) ?? const {};
    final details = <PhotoDetail>[];
    final latitude = (raw['latitude'] as num?)?.toDouble();
    final longitude = (raw['longitude'] as num?)?.toDouble();
    final hasPlace =
        latitude != null &&
        longitude != null &&
        // 0,0 is what some cameras write when they had no fix.
        !(latitude == 0 && longitude == 0);
    if (hasPlace) {
      details.add(
        PhotoDetail(
          PhotoField.location,
          '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}',
        ),
      );
    }
    final altitude = (raw['altitude'] as num?)?.toDouble();
    if (altitude != null && hasPlace) {
      details.add(PhotoDetail(PhotoField.altitude, '${altitude.round()} m'));
    }
    for (final field in PhotoField.values) {
      if (field.kind == PhotoDetailKind.hidden ||
          field == PhotoField.location ||
          field == PhotoField.altitude) {
        continue;
      }
      final value = raw[field.name];
      if (value is String && value.trim().isNotEmpty) {
        details.add(PhotoDetail(field, value.trim()));
      }
    }
    if (raw['makerNote'] == true) {
      details.add(const PhotoDetail(PhotoField.makerNote, ''));
    }
    final extras = ((map['extras'] as List?) ?? const []).cast<Object?>();
    for (final (name, field) in const [
      ('xmp', PhotoField.xmp),
      ('comment', PhotoField.fileComment),
      ('appended', PhotoField.appended),
      ('text', PhotoField.pngText),
    ]) {
      if (extras.contains(name)) details.add(PhotoDetail(field, ''));
    }
    details.sort((a, b) => a.kind.index.compareTo(b.kind.index));
    return PhotoReading(
      ok: true,
      kind: map['kind'] as String? ?? 'other',
      size: (map['size'] as num?)?.toInt() ?? 0,
      details: details,
      latitude: hasPlace ? latitude : null,
      longitude: hasPlace ? longitude : null,
    );
  }

  /// False when Android could not read the file as a picture.
  final bool ok;

  /// jpeg, png, webp, heic, avif or other.
  final String kind;
  final int size;

  /// Every detail found, location first.
  final List<PhotoDetail> details;
  final double? latitude;
  final double? longitude;

  bool get hasLocation => latitude != null;

  /// Details by kind, kinds in the order they are shown, empty kinds left
  /// out.
  Map<PhotoDetailKind, List<PhotoDetail>> get byKind => {
    for (final kind in PhotoDetailKind.values)
      if (details.any((d) => d.kind == kind))
        kind: [
          for (final d in details)
            if (d.kind == kind) d,
        ],
  };
}

/// The copy without details.
class CleanPhoto {
  const CleanPhoto({
    required this.path,
    required this.name,
    required this.mime,
    this.size = 0,
    this.redrawn = false,
    this.turned = false,
  });

  /// Null when the copy could not be made.
  static CleanPhoto? fromMap(Map<Object?, Object?> map) {
    final path = map['path'];
    if (map['ok'] != true || path is! String) return null;
    return CleanPhoto(
      path: path,
      name: map['name'] as String? ?? 'photo-clean.jpg',
      mime: map['mime'] as String? ?? 'image/jpeg',
      size: (map['size'] as num?)?.toInt() ?? 0,
      redrawn: map['redrawn'] == true,
      turned: map['turned'] == true,
    );
  }

  final String path;

  /// The name it is shared and saved under: the photo's own name with
  /// `-clean` added.
  final String name;
  final String mime;
  final int size;

  /// True when the picture was drawn again as a JPEG (HEIC and other kinds
  /// that cannot be cleaned part by part).
  final bool redrawn;

  /// True when a PNG or WebP was stored turned, so its picture was drawn
  /// again the right way up as a PNG: the turn was one of the details.
  final bool turned;
}
