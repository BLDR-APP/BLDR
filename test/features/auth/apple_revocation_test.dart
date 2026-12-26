import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/auth/data/datasources/remembered_email_store.dart';
import 'package:bldr_fitness/features/auth/data/datasources/supabase_auth_datasource.dart';
import 'package:bldr_fitness/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_v2_outcomes.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';

/// Datasource fake: registra a ordem das chamadas.
class _FakeDs implements SupabaseAuthDatasource {
  String? code;
  bool revokeThrows = false;
  bool revokeResult = true;
  String claim = 'none';
  final calls = <String>[];
  bool signInFails = false;

  @override
  Future<AuthResponse> signIn(
      {required String email, required String password}) async {
    calls.add('signIn');
    if (signInFails) throw const AuthException('Invalid login credentials');
    return AuthResponse(
        user: User(
            id: 'u1',
            appMetadata: const {},
            userMetadata: const {},
            aud: 'authenticated',
            createdAt: '2026-12-25T00:00:00Z'));
  }

  @override
  String? takeFreshAppleAuthorizationCode() {
    final c = code;
    code = null;
    return c;
  }

  @override
  Future<bool> revokeAppleCredentials(String authorizationCode) async {
    calls.add('revoke:$authorizationCode');
    if (revokeThrows) throw Exception('503 not_configured');
    return revokeResult;
  }

  @override
  Future<void> requestAppleAuthorizationForRevocation() async =>
      calls.add('authorizeApple');

  @override
  Future<void> deleteAccountViaEdgeFunction() async => calls.add('delete');

  @override
  Future<void> signOut() async => calls.add('signOut');

  @override
  Future<String> claimRequestedUsername() async {
    calls.add('claim');
    return claim;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

/// Store fake do e-mail lembrado (sem SharedPreferences).
class _MemStore implements RememberedEmailStore {
  String? value;
  final ops = <String>[];
  @override
  Future<String?> read() async => value;
  @override
  Future<void> save(String email) async {
    ops.add('save:$email');
    value = email;
  }

  @override
  Future<void> clear() async {
    ops.add('clear');
    value = null;
  }
}

/// Repository fake mínimo para o use case [DeleteAccount].
class _Repo implements AuthRepository {
  _Repo({this.apple = false, this.status = AppleRevocationStatus.revoked});
  final bool apple;
  final AppleRevocationStatus status;
  Failure? deleteFailure;
  final calls = <String>[];

  @override
  AuthUser? get currentUser => AuthUser(id: 'u1', hasAppleIdentity: apple);

  @override
  Future<AppleRevocationStatus> revokeAppleAuthorization() async {
    calls.add('revoke');
    return status;
  }

  @override
  Future<Result<void>> deleteAccount() async {
    calls.add('delete');
    final f = deleteFailure;
    return f == null ? const Result.success(null) : Result.failure(f);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  group('Repositório — exclusão e revogação (BL-19/BL-35)', () {
    test('exclusão: edge function, esquece e-mail e encerra a sessão',
        () async {
      final ds = _FakeDs();
      final store = _MemStore()..value = 'a@b.com';
      final r = await AuthRepositoryImpl(ds, emailStore: store).deleteAccount();
      expect(r.isSuccess, isTrue);
      expect(ds.calls, ['delete', 'signOut']);
      expect(store.value, isNull);
    });

    test('revogação com código da mesma conta → revoked', () async {
      final ds = _FakeDs()..code = 'apple-code-123';
      final s = await AuthRepositoryImpl(ds, emailStore: _MemStore())
          .revokeAppleAuthorization();
      expect(s, AppleRevocationStatus.revoked);
      expect(ds.calls, ['revoke:apple-code-123']);
    });

    test('sem código (expirado, outra conta, logout) → revogação manual',
        () async {
      final ds = _FakeDs();
      final s = await AuthRepositoryImpl(ds, emailStore: _MemStore())
          .revokeAppleAuthorization();
      expect(s, AppleRevocationStatus.manualRequired);
      expect(ds.calls, isEmpty);
    });

    test('falha ou recusa do servidor (não configurado, identidade '
        'divergente) → manual, sem lançar', () async {
      final throws = _FakeDs()
        ..code = 'c'
        ..revokeThrows = true;
      expect(
          await AuthRepositoryImpl(throws, emailStore: _MemStore())
              .revokeAppleAuthorization(),
          AppleRevocationStatus.manualRequired);
      final refused = _FakeDs()
        ..code = 'c'
        ..revokeResult = false;
      expect(
          await AuthRepositoryImpl(refused, emailStore: _MemStore())
              .revokeAppleAuthorization(),
          AppleRevocationStatus.manualRequired);
    });

    test('autorização Apple só para revogação não troca a sessão', () async {
      final ds = _FakeDs();
      final r = await AuthRepositoryImpl(ds, emailStore: _MemStore())
          .prepareAppleRevocation();
      expect(r.isSuccess, isTrue);
      expect(ds.calls, ['authorizeApple']);
    });
  });

  group('DeleteAccount (use case)', () {
    test('conta sem Apple: não tenta revogar', () async {
      final repo = _Repo();
      final r = await DeleteAccount(repo)();
      expect(r.valueOrNull, AppleRevocationStatus.notApplicable);
      expect(repo.calls, ['delete']);
    });

    test('conta Apple: revoga ANTES e depois exclui', () async {
      final repo = _Repo(apple: true);
      final r = await DeleteAccount(repo)();
      expect(r.valueOrNull, AppleRevocationStatus.revoked);
      expect(repo.calls, ['revoke', 'delete']);
    });

    test('revogação impossível nunca bloqueia a exclusão', () async {
      final repo =
          _Repo(apple: true, status: AppleRevocationStatus.manualRequired);
      final r = await DeleteAccount(repo)();
      expect(r.valueOrNull, AppleRevocationStatus.manualRequired);
      expect(repo.calls, ['revoke', 'delete']);
    });

    test('falha na exclusão vira falha do use case', () async {
      final repo = _Repo()..deleteFailure = const ServerFailure('x');
      final r = await DeleteAccount(repo)();
      expect(r.isFailure, isTrue);
    });
  });

  group('Lembrar-me (C2)', () {
    test('login bem-sucedido salva só o e-mail (troca de conta atualiza)',
        () async {
      final ds = _FakeDs();
      final store = _MemStore()..value = 'antigo@b.com';
      final repo = AuthRepositoryImpl(ds, emailStore: store);
      expect((await repo.signIn(email: 'novo@b.com', password: 'x')).isSuccess,
          isTrue);
      expect(store.value, 'novo@b.com');
      expect(store.ops, ['save:novo@b.com']);
    });

    test('login com falha não altera o e-mail lembrado', () async {
      final ds = _FakeDs()..signInFails = true;
      final store = _MemStore()..value = 'a@b.com';
      final r = await AuthRepositoryImpl(ds, emailStore: store)
          .signIn(email: 'x@b.com', password: 'errada');
      expect(r.isFailure, isTrue);
      expect(store.value, 'a@b.com');
    });

    test('logout explícito esquece o e-mail e encerra a sessão', () async {
      final ds = _FakeDs();
      final store = _MemStore()..value = 'a@b.com';
      await AuthRepositoryImpl(ds, emailStore: store).signOut();
      expect(store.ops, ['clear']);
      expect(ds.calls, ['signOut']);
      expect(
          await AuthRepositoryImpl(ds, emailStore: store).rememberedEmail(),
          isNull);
    });
  });

  group('Username do cadastro (C1)', () {
    test('mapeia os resultados do servidor', () async {
      for (final (raw, outcome) in [
        ('applied', UsernameClaimOutcome.applied),
        ('already_set', UsernameClaimOutcome.alreadySet),
        ('taken', UsernameClaimOutcome.taken),
        ('invalid', UsernameClaimOutcome.invalid),
        ('pending', UsernameClaimOutcome.pending),
        ('none', UsernameClaimOutcome.none),
      ]) {
        final ds = _FakeDs()..claim = raw;
        final r = await AuthRepositoryImpl(ds, emailStore: _MemStore())
            .claimRequestedUsername();
        expect(r.valueOrNull, outcome, reason: raw);
      }
    });
  });

  test('código Apple: 4 min, uso único e nunca entregue sem sessão', () {
    final ds = SupabaseAuthDatasource(
        SupabaseClient('https://example.test', 'anon'),
        clock: () => DateTime(2026, 12, 25, 10));
    expect(ds.takeFreshAppleAuthorizationCode(), isNull);
    ds.clearAppleAuthorizationCode();
    expect(ds.takeFreshAppleAuthorizationCode(), isNull);
    expect(SupabaseAuthDatasource.appleCodeMaxAge, const Duration(minutes: 4));
  });
}
