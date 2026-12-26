import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/core/toast/toast_controller.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_v2_outcomes.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/pending_username_listener.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

class _Auth implements AuthRepository {
  final events = StreamController<AuthUser?>.broadcast();
  AuthUser? user;
  UsernameClaimOutcome next = UsernameClaimOutcome.applied;
  int claims = 0;

  @override
  AuthUser? get currentUser => user;
  @override
  Stream<AuthUser?> get authStateChanges => events.stream;
  @override
  Future<Result<UsernameClaimOutcome>> claimRequestedUsername() async {
    claims++;
    return Result.success(next);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

const _pending = AuthUser(
    id: 'u1', emailConfirmed: true, requestedUsername: 'pedro.lima');

void main() {
  late _Auth auth;
  late ToastController toasts;

  Future<void> pump(WidgetTester t) async {
    await t.pumpWidget(MaterialApp(
      locale: const Locale('pt'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('pt'), Locale('en'), Locale('it')],
      home: PendingUsernameListener(
        repository: auth,
        claim: ClaimRequestedUsername(auth),
        controller: toasts,
        child: const SizedBox(),
      ),
    ));
    await t.pump();
  }

  setUp(() {
    auth = _Auth();
    toasts = ToastController();
  });

  testWidgets('sessão confirmada já aberta (cold start/reinício) aplica',
      (t) async {
    auth.user = _pending;
    await pump(t);
    expect(auth.claims, 1);
    expect(toasts.current, isNull);
  });

  testWidgets('login por link/outro aparelho: aplica ao abrir a sessão',
      (t) async {
    await pump(t);
    expect(auth.claims, 0);
    auth.user = _pending;
    auth.events.add(_pending);
    await t.pump();
    expect(auth.claims, 1);
  });

  testWidgets('e-mail não confirmado ou sem pedido: não chama o servidor',
      (t) async {
    await pump(t);
    auth.events.add(const AuthUser(id: 'u1', requestedUsername: 'x.y'));
    auth.events.add(const AuthUser(id: 'u1', emailConfirmed: true));
    await t.pump();
    expect(auth.claims, 0);
  });

  testWidgets('username ocupado → aviso (nunca silencioso)', (t) async {
    auth
      ..user = _pending
      ..next = UsernameClaimOutcome.taken;
    await pump(t);
    expect(toasts.current?.variant, ToastVariant.warning);
    expect(toasts.current?.message,
        'Esse username já está em uso. Você pode escolher outro no seu perfil.');
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('formato inválido → aviso próprio', (t) async {
    auth
      ..user = _pending
      ..next = UsernameClaimOutcome.invalid;
    await pump(t);
    expect(toasts.current?.message,
        'Não foi possível usar o username escolhido. Você pode definir um no seu perfil.');
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('perfil ainda não existe → pendente, sem aviso; '
      'recheck pós-onboarding reaplica', (t) async {
    auth
      ..user = _pending
      ..next = UsernameClaimOutcome.pending;
    await pump(t);
    expect(auth.claims, 1);
    expect(toasts.current, isNull);
    auth.next = UsernameClaimOutcome.applied;
    PendingUsernameListener.recheck();
    await t.pump();
    expect(auth.claims, 2);
  });
}
