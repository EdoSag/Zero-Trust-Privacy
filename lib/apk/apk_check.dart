import '../rules/rules.dart';
import 'apk_source.dart';

/// How the file's signing key compares with the installed app's.
enum KeyMatch {
  notInstalled,

  /// The same maker: Android would take the file as an update.
  same,

  /// Another key: Android would refuse the file as an update.
  different,

  /// Android did not give the keys of one of the two.
  unknown,
}

/// How the file's version compares with the installed one.
enum VersionMatch { notInstalled, newer, same, older }

/// Apps built for Android 6 or older. Android 15 and newer refuse to
/// install them; Android 14 already refuses those built for 5.1 or older.
const refusedBelowTarget = 24;

/// What there is to say about an APK file before it is installed.
class ApkCheck {
  const ApkCheck(this.info);

  final ApkInfo info;

  KeyMatch get keyMatch {
    final installed = info.installed;
    if (installed == null) return KeyMatch.notInstalled;
    final file = info.signers;
    final phone = installed.signers;
    if (file == null || phone == null) return KeyMatch.unknown;
    if (file.multiple || phone.multiple) {
      // Signed by several keys: Android wants exactly the same ones.
      final a = file.current.toSet();
      final b = phone.current.toSet();
      return a.length == b.length && a.containsAll(b)
          ? KeyMatch.same
          : KeyMatch.different;
    }
    // A maker can move to a new key and keep a record of the old one in
    // the app. Either side's key in the other's record is the same maker.
    final same =
        phone.current.every(file.history.contains) ||
        file.current.every(phone.history.contains);
    return same ? KeyMatch.same : KeyMatch.different;
  }

  VersionMatch get version {
    final installed = info.installed;
    if (installed == null) return VersionMatch.notInstalled;
    final code = info.versionCode.compareTo(installed.versionCode);
    return code > 0
        ? VersionMatch.newer
        : code < 0
        ? VersionMatch.older
        : VersionMatch.same;
  }

  /// Built for an Android so old that new phones refuse to install it.
  bool get refusedTarget =>
      info.targetSdk > 0 && info.targetSdk < refusedBelowTarget;

  /// Built for Android 10 or older: it would skip protections added since.
  bool get oldTarget =>
      info.targetSdk >= refusedBelowTarget &&
      info.targetSdk < oldestCurrentTarget;

  /// Permissions the file asks for that the installed version does not.
  /// Empty when the app is not installed.
  List<String> get newPermissions {
    final installed = info.installed;
    if (installed == null) return const [];
    final had = installed.requested.toSet();
    return [
      for (final permission in info.requested)
        if (!had.contains(permission)) permission,
    ];
  }
}
