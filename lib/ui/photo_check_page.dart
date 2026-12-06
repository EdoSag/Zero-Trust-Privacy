import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../l10n/l10n.dart';
import '../phone/system_screens.dart';
import '../tools/photo.dart';
import '../tools/tools_source.dart';
import 'texts.dart';
import 'widgets.dart';

/// Opens Android's picker and, once a photo is picked, the photo check.
/// The app stays unlocked while the picker shows.
Future<void> pickAndCheckPhoto(BuildContext context, WidgetRef ref) async {
  final source = ref.read(toolsSourceProvider);
  final screens = ref.read(systemScreensProvider);
  final PhotoCopy? copy;
  try {
    copy = await screens.whileAway(source.pickPhoto);
  } on PlatformException {
    return;
  }
  if (copy == null) return;
  if (!context.mounted) {
    unawaited(source.clearPhotos([?copy.path]));
    return;
  }
  showPhotoCopy(context, copy);
}

/// Shows the photo check for a copied photo, or says why there is none.
void showPhotoCopy(BuildContext context, PhotoCopy copy) {
  final path = copy.path;
  if (path == null) {
    final l = context.l10n;
    showNote(context, switch (copy.error) {
      PhotoCopyError.tooLarge => l.photoTooLarge,
      PhotoCopyError.noPicker => l.apkNoPicker,
      _ => l.photoUnreadable,
    });
    return;
  }
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => PhotoCheckPage(copy: copy)));
}

/// What a photo tells about where and with what it was taken, and a copy
/// without it. Both stay on the phone and are deleted when the page closes.
class PhotoCheckPage extends ConsumerStatefulWidget {
  const PhotoCheckPage({super.key, required this.copy});

  final PhotoCopy copy;

  @override
  ConsumerState<PhotoCheckPage> createState() => _PhotoCheckPageState();
}

class _PhotoCheckPageState extends ConsumerState<PhotoCheckPage> {
  late final ToolsSource _source;
  PhotoReading? _reading;
  bool _cleaning = false;
  CleanPhoto? _clean;

  /// What the clean copy still holds, read back from the copy itself.
  PhotoReading? _check;
  bool _cleanFailed = false;

  @override
  void initState() {
    super.initState();
    _source = ref.read(toolsSourceProvider);
    unawaited(_read());
  }

  @override
  void dispose() {
    // Only this page's own files: another photo check may still be open.
    unawaited(
      _source
          .clearPhotos([widget.copy.path!, ?_clean?.path])
          .catchError((_) {}),
    );
    super.dispose();
  }

  Future<void> _read() async {
    PhotoReading reading;
    try {
      reading = await _source.readPhoto(widget.copy.path!);
    } on Object {
      reading = const PhotoReading(ok: false);
    }
    if (mounted) setState(() => _reading = reading);
  }

  Future<void> _makeClean() async {
    setState(() {
      _cleaning = true;
      _cleanFailed = false;
    });
    CleanPhoto? clean;
    PhotoReading? check;
    String? made;
    try {
      clean = await _source.cleanPhoto(widget.copy.path!, widget.copy.name);
      made = clean?.path;
      if (clean != null) check = await _source.readPhoto(clean.path);
    } on Object {
      clean = null;
    }
    if (!mounted || clean == null) {
      // Closed meanwhile (its own files are already gone), or the copy
      // could not be read back: the copy made is deleted too.
      if (made != null) {
        unawaited(_source.clearPhotos([made]).catchError((_) {}));
      }
      if (!mounted) return;
    }
    setState(() {
      _cleaning = false;
      _clean = clean;
      _check = check;
      _cleanFailed = clean == null;
    });
  }

  Future<void> _share() async {
    final clean = _clean;
    if (clean == null) return;
    final screens = ref.read(systemScreensProvider);
    var ok = false;
    try {
      // Kept unlocked until the app is back in front: closing this page
      // would delete the copy while the other app is still reading it.
      ok = await screens.handOff(() => _source.sharePhoto(clean));
    } on Object {
      ok = false;
    }
    if (!ok && mounted) showNote(context, context.l10n.photoShareFailed);
  }

  Future<void> _save() async {
    final clean = _clean;
    if (clean == null) return;
    final l = context.l10n;
    final screens = ref.read(systemScreensProvider);
    bool? saved;
    try {
      saved = await screens.whileAway(() => _source.savePhoto(clean));
    } on Object {
      saved = false;
    }
    if (!mounted || saved == null) return;
    showNote(context, saved ? l.photoSaved : l.photoSaveFailed);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final reading = _reading;
    return Scaffold(
      appBar: AppBar(title: Text(l.photoTitle)),
      body: switch (reading) {
        null => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: ZtSpacing.md),
              Text(l.photoReading),
            ],
          ),
        ),
        PhotoReading(ok: false) => Center(
          child: Padding(
            padding: const EdgeInsets.all(ZtSpacing.lg),
            child: Text(
              l.photoUnreadable,
              key: const Key('photo-unreadable'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        _ => _body(context, l, reading),
      },
    );
  }

  Widget _body(BuildContext context, AppL10n l, PhotoReading reading) {
    final theme = Theme.of(context);
    final groups = reading.byKind;
    final clean = _clean;
    final check = _check;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: Image.file(
                File(widget.copy.path!),
                key: const Key('photo-preview'),
                fit: BoxFit.contain,
                cacheWidth: 800,
                errorBuilder: (_, _, _) => SizedBox(
                  height: 120,
                  child: Center(
                    child: Icon(
                      Icons.image_outlined,
                      size: 48,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: ZtSpacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
          child: Text(
            reading.details.isEmpty
                ? l.photoNothing
                : reading.hasLocation
                ? l.photoTellsPlace(reading.details.length)
                : l.photoTells(reading.details.length),
            key: const Key('photo-summary'),
            style: theme.textTheme.titleMedium,
          ),
        ),
        for (final entry in groups.entries) ...[
          SectionTitle(photoKindTitle(l, entry.key)),
          for (final detail in entry.value)
            ListTile(
              key: Key('photo-detail-${detail.field.name}'),
              dense: true,
              title: Text(photoFieldTitle(l, detail.field)),
              subtitle: Text(
                detail.value.isEmpty
                    ? photoFieldExplain(l, detail.field)
                    : detail.value,
              ),
            ),
        ],
        const SizedBox(height: ZtSpacing.md),
        if (clean == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
            child: FilledButton.icon(
              key: const Key('photo-clean'),
              onPressed: _cleaning ? null : _makeClean,
              icon: _cleaning
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cleaning_services_outlined),
              label: Text(
                reading.details.isEmpty ? l.photoCleanAnyway : l.photoClean,
              ),
            ),
          ),
        if (_cleanFailed)
          Paragraph(l.photoCleanFailed, key: const Key('photo-clean-failed')),
        if (clean != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
            child: Card(
              key: const Key('photo-clean-result'),
              child: Padding(
                padding: const EdgeInsets.all(ZtSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      check == null || !check.ok
                          ? l.photoCleanMade(clean.name)
                          : check.details.isEmpty
                          ? l.photoCleanVerified(clean.name)
                          : l.photoCleanLeftover(
                              check.details
                                  .map((d) => photoFieldTitle(l, d.field))
                                  .toSet()
                                  .join(', '),
                            ),
                      key: const Key('photo-clean-text'),
                    ),
                    if (clean.redrawn || clean.turned) ...[
                      const SizedBox(height: ZtSpacing.sm),
                      Text(
                        clean.turned ? l.photoTurned : l.photoRedrawn,
                        key: const Key('photo-redrawn'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: ZtSpacing.md),
                    FilledButton.icon(
                      key: const Key('photo-share'),
                      onPressed: _share,
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l.photoShare),
                    ),
                    const SizedBox(height: ZtSpacing.sm),
                    OutlinedButton.icon(
                      key: const Key('photo-save'),
                      onPressed: _save,
                      icon: const Icon(Icons.save_alt),
                      label: Text(l.photoSave),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: ZtSpacing.md),
        Paragraph(
          l.photoPhoneOnly(dataText(widget.copy.size)),
          key: const Key('photo-phone-only'),
          small: true,
        ),
        const SizedBox(height: ZtSpacing.lg),
      ],
    );
  }
}
