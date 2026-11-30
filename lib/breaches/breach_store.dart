import 'dart:convert';
import 'dart:io';

/// The list of breaches as it was last fetched.
class KeptBreaches {
  const KeptBreaches({
    required this.body,
    required this.fetchedAt,
    required this.checkedAt,
  });

  /// The list, exactly as Have I Been Pwned sent it.
  final String body;

  /// When the whole list was fetched.
  final int fetchedAt;

  /// When the app last asked whether there is a newer one.
  final int checkedAt;

  KeptBreaches checked(int at) =>
      KeptBreaches(body: body, fetchedAt: fetchedAt, checkedAt: at);
}

/// Where the list is kept between two runs of the app. It is public data,
/// the same for everyone, so it needs no key: what the user watches is
/// kept elsewhere, sealed.
abstract class BreachStore {
  /// Null when nothing is kept, or it cannot be read.
  Future<KeptBreaches?> load();
  Future<void> save(KeptBreaches kept);
}

/// Keeps the list for as long as the app runs. Stands in when the phone
/// gives the app no folder.
class MemoryBreachStore implements BreachStore {
  KeptBreaches? kept;
  int saves = 0;

  @override
  Future<KeptBreaches?> load() async => kept;

  @override
  Future<void> save(KeptBreaches next) async {
    kept = next;
    saves++;
  }
}

/// One file in the app's own folder: a line with the two dates, then the
/// list.
class FileBreachStore implements BreachStore {
  FileBreachStore(this.file);

  static File fileIn(Directory folder) =>
      File('${folder.path}/zt_privacy_breach_list.json');

  final File file;

  @override
  Future<KeptBreaches?> load() async {
    try {
      if (!file.existsSync()) return null;
      final text = await file.readAsString();
      final end = text.indexOf('\n');
      if (end < 0) return null;
      final head = jsonDecode(text.substring(0, end));
      if (head is! Map) return null;
      final fetched = head['fetchedAt'];
      final checked = head['checkedAt'];
      if (fetched is! int || checked is! int) return null;
      return KeptBreaches(
        body: text.substring(end + 1),
        fetchedAt: fetched,
        checkedAt: checked,
      );
    } on Object {
      // A damaged file is only a copy of a public list: fetched again.
      return null;
    }
  }

  @override
  Future<void> save(KeptBreaches kept) async {
    final head = jsonEncode({
      'fetchedAt': kept.fetchedAt,
      'checkedAt': kept.checkedAt,
    });
    // Written beside the file and moved over it, so a save cut short by
    // the app closing leaves the old file whole.
    final next = File('${file.path}.new');
    await next.writeAsString('$head\n${kept.body}', flush: true);
    await next.rename(file.path);
  }
}
