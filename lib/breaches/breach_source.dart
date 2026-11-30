import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../app_info.dart';

/// Have I Been Pwned could not be asked, or did not answer as expected.
class BreachSourceFailure implements Exception {
  const BreachSourceFailure(this.reason);
  final String reason;

  @override
  String toString() => reason;
}

/// The three questions the app asks Have I Been Pwned. None of them needs
/// a key, and none of them says who is asking or which services they use.
abstract class BreachSource {
  /// The public list of every known breach, the same for everyone.
  Future<String> allBreaches();

  /// The breach added to the list last. A small, cheap question that says
  /// whether the whole list is worth fetching again.
  Future<String> latestBreach();

  /// The endings of every known password hash that starts with [prefix]:
  /// lines of `ENDING:COUNT`. Only these five characters leave the phone.
  Future<String> passwordRange(String prefix);
}

class HibpSource implements BreachSource {
  HibpSource({http.Client? client, this.patience = const Duration(seconds: 20)})
    : _client = client ?? http.Client();

  final http.Client _client;

  /// How long a small question may take. The whole list gets twice that.
  final Duration patience;

  static const _breaches = 'https://haveibeenpwned.com/api/v3/breaches';
  static const _latest = 'https://haveibeenpwned.com/api/v3/latestBreach';
  static const _range = 'https://api.pwnedpasswords.com/range/';

  /// Says honestly which app is asking, as Have I Been Pwned requires.
  /// Nothing about the phone or the account.
  static const userAgent =
      'ZeroTrustPrivacy/$appVersion (+https://zerotrust.bz)';

  @override
  Future<String> allBreaches() =>
      _get(Uri.parse(_breaches), limit: patience * 2);

  @override
  Future<String> latestBreach() => _get(Uri.parse(_latest));

  @override
  Future<String> passwordRange(String prefix) {
    if (!RegExp(r'^[0-9A-F]{5}$').hasMatch(prefix)) {
      throw ArgumentError.value(prefix, 'prefix', 'five hex characters');
    }
    // Padding: the answer is filled up with made-up lines, so that its
    // size says nothing about which five characters were asked for.
    return _get(Uri.parse('$_range$prefix'), headers: {'Add-Padding': 'true'});
  }

  Future<String> _get(
    Uri url, {
    Duration? limit,
    Map<String, String> headers = const {},
  }) async {
    final http.Response response;
    try {
      response = await _client
          .get(url, headers: {'User-Agent': userAgent, ...headers})
          .timeout(limit ?? patience);
    } on TimeoutException {
      throw const BreachSourceFailure('no answer in time');
    } on Exception catch (e) {
      throw BreachSourceFailure('$e');
    }
    if (response.statusCode != 200) {
      throw BreachSourceFailure('answer ${response.statusCode}');
    }
    // Both services answer in UTF-8, whatever the header says.
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }
}

/// How often [password] shows up in known breaches: 0 when it is in none.
///
/// The password is hashed on the phone. The first five characters of the
/// hash go to the service; it answers with every ending it knows for them
/// (about a thousand), and the comparison happens here. The service learns
/// neither the password nor its hash.
Future<int> timesBreached(String password, BreachSource source) async {
  final hash = sha1.convert(utf8.encode(password)).toString().toUpperCase();
  final ending = hash.substring(5);
  final answer = await source.passwordRange(hash.substring(0, 5));
  for (final line in const LineSplitter().convert(answer)) {
    final colon = line.indexOf(':');
    if (colon < 0) continue;
    if (line.substring(0, colon).trim().toUpperCase() == ending) {
      return int.tryParse(line.substring(colon + 1).trim()) ?? 0;
    }
  }
  return 0;
}
