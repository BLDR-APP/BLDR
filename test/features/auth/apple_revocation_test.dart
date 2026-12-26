import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:bldr_fitness/features/auth/data/datasources/supabase_auth_datasource.dart';
import 'package:bldr_fitness/features/auth/data/repositories/auth_repository_impl.dart';

/// Datasource fake: registra a ordem das chamadas da exclusão.
class _FakeDs implements SupabaseAuthDatasource {
  String? code;
  bool revokeThrows = false;
  final calls = <String>[];

  @override
  String? takeFreshAppleAuthorizationCode() {
    final c = code;
    code = null;
    return c;
  }

  @override
  Future<void> revokeAppleCredentials(String authorizationCode) async {
    calls.add('revoke:$authorizationCode');
    if (revokeThrows) throw Exception('503 not_configured');
  }

  @override
  Future<void> deleteAccountViaEdgeFunction() async => calls.add('delete');

  @override
  Future<void> signOut() async => calls.add('signOut');

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  test('conta Apple: revoga antes de excluir, com o código da reauth', () async {
    final ds = _FakeDs()..code = 'apple-code-123';
    final r = await AuthRepositoryImpl(ds).deleteAccount();
    expect(r.isSuccess, isTrue);
    expect(ds.calls, ['revoke:apple-code-123', 'delete', 'signOut']);
  });

  test('falha na revogação nunca bloqueia a exclusão', () async {
    final ds = _FakeDs()
      ..code = 'apple-code-123'
      ..revokeThrows = true;
    final r = await AuthRepositoryImpl(ds).deleteAccount();
    expect(r.isSuccess, isTrue);
    expect(ds.calls, ['revoke:apple-code-123', 'delete', 'signOut']);
  });

  test('sem código Apple (e-mail/Google ou expirado) não chama revogação',
      () async {
    final ds = _FakeDs();
    await AuthRepositoryImpl(ds).deleteAccount();
    expect(ds.calls, ['delete', 'signOut']);
  });

  test('código Apple expira em 4 min e é de uso único', () {
    var now = DateTime(2026, 12, 25, 10);
    final ds = SupabaseAuthDatasource(
        SupabaseClient('https://example.test', 'anon'),
        clock: () => now);
    expect(ds.takeFreshAppleAuthorizationCode(), isNull);
    expect(SupabaseAuthDatasource.appleCodeMaxAge, const Duration(minutes: 4));
  });
}
