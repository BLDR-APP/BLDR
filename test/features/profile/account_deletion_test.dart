import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/reauthenticate_user.dart';
import 'package:bldr_fitness/features/profile/domain/rules/account_deletion_rules.dart';

import '../auth/auth_usecases_test.dart' show FakeAuthRepository;

// P7 — exclusão de conta: reautenticação e aviso de assinatura.
// Nenhuma exclusão real: só fakes.
void main() {
  group('reauthMethodFor', () {
    test('provedor do login define o método', () {
      expect(reauthMethodFor('apple'), ReauthMethod.apple);
      expect(reauthMethodFor('google'), ReauthMethod.google);
      expect(reauthMethodFor('email'), ReauthMethod.password);
      expect(reauthMethodFor(null), ReauthMethod.password);
    });
  });

  group('ReauthenticateUser', () {
    late FakeAuthRepository repo;
    setUp(() {
      repo = FakeAuthRepository()
        ..user = const AuthUser(id: 'u1', email: 'a@b.com');
    });

    test('senha: chama signIn com o e-mail da conta', () async {
      final r = await ReauthenticateUser(repo)(
          expectedUserId: 'u1',
          method: ReauthMethod.password,
          email: 'a@b.com',
          password: 'x');
      expect(r.failureOrNull, isNull);
      expect(repo.lastCall, 'signIn');
      expect(repo.lastArgs['email'], 'a@b.com');
    });

    test('senha vazia não chama o backend', () async {
      final r = await ReauthenticateUser(repo)(
          expectedUserId: 'u1',
          method: ReauthMethod.password,
          email: 'a@b.com',
          password: '');
      expect(r.failureOrNull, isA<ValidationFailure>());
      expect(repo.lastCall, isNull);
    });

    test('senha errada → mensagem pt-BR própria', () async {
      repo.nextFailure = const AuthFailure('Invalid login credentials');
      final r = await ReauthenticateUser(repo)(
          expectedUserId: 'u1',
          method: ReauthMethod.password,
          email: 'a@b.com',
          password: 'x');
      expect(r.failureOrNull?.message, 'Senha incorreta. Tente novamente.');
    });

    test('login com OUTRA conta → encerra a sessão e falha', () async {
      repo.user = const AuthUser(id: 'outra');
      final r = await ReauthenticateUser(repo)(
          expectedUserId: 'u1', method: ReauthMethod.apple);
      expect(r.failureOrNull, isA<AuthFailure>());
      expect(repo.lastCall, 'signOut');
    });

    test('Google com a mesma conta → ok', () async {
      final r = await ReauthenticateUser(repo)(
          expectedUserId: 'u1', method: ReauthMethod.google);
      expect(r.failureOrNull, isNull);
    });
  });

  group('deletionSubscriptionNotice', () {
    test('Stripe legado ativo → cancelado pelo BLDR', () {
      expect(
          deletionSubscriptionNotice(
              clubAccess: true,
              subscriptionStatus: 'active',
              stripeSubscriptionId: 'sub_1'),
          DeletionSubscriptionNotice.stripeCanceledByBldr);
    });

    test('acesso Club sem Stripe (loja) → usuário cancela na loja', () {
      expect(
          deletionSubscriptionNotice(
              clubAccess: true,
              subscriptionStatus: null,
              stripeSubscriptionId: null),
          DeletionSubscriptionNotice.storeManagedByUser);
    });

    test('sem assinatura → sem aviso; cancelada não conta', () {
      expect(
          deletionSubscriptionNotice(
              clubAccess: false,
              subscriptionStatus: 'canceled',
              stripeSubscriptionId: 'sub_1'),
          DeletionSubscriptionNotice.none);
    });
  });
}
