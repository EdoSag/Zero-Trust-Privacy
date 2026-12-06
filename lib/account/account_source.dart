import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import 'account_overview.dart';

/// What the account page reads from the server and asks it to do. All of
/// it is the signed-in account's own.
abstract class AccountSource {
  /// The account's email address, from the sign-in on this phone.
  String? get email;

  /// Where the account is signed in (`zt_my_sessions`).
  Future<List<SignIn>> signIns();

  /// What the server keeps and shares (`zt_my_account_overview`).
  Future<AccountOverview> overview();

  /// When the account is set to be deleted, or null.
  Future<DateTime?> deletion();

  /// Ends one sign-in that is not this one. True when it was ended.
  Future<bool> endSignIn(String id);

  /// Ends every sign-in but this one.
  Future<void> endOtherSignIns();
}

class SupabaseAccountSource implements AccountSource {
  SupabaseAccountSource(this._ref);

  final Ref _ref;

  SupabaseClient get _client => Supabase.instance.client;

  @override
  String? get email => _client.auth.currentUser?.email;

  @override
  Future<List<SignIn>> signIns() async {
    final rows = await _client.rpc<List<dynamic>>('zt_my_sessions');
    return [
      for (final row in rows)
        if (row is Map) SignIn.fromJson(row.cast<String, Object?>()),
    ];
  }

  @override
  Future<AccountOverview> overview() async {
    final json = await _client.rpc<Map<String, dynamic>?>(
      'zt_my_account_overview',
    );
    return json == null
        ? const AccountOverview()
        : AccountOverview.fromJson(json);
  }

  @override
  Future<DateTime?> deletion() =>
      _ref.read(accountServiceProvider).pendingDeletion();

  @override
  Future<bool> endSignIn(String id) async =>
      await _client.rpc<bool?>('zt_end_session', params: {'p_id': id}) ?? false;

  @override
  Future<void> endOtherSignIns() =>
      _client.auth.signOut(scope: SignOutScope.others);
}

final accountSourceProvider = Provider<AccountSource>(
  SupabaseAccountSource.new,
);
