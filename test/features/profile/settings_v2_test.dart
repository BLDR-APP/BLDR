import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_v2_outcomes.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/reauthenticate_user.dart';
import '../auth/auth_usecases_test.dart' show FakeAuthRepository;
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/core/providers/locale_provider.dart';
import 'package:bldr_fitness/design_system/bldr_profile_v2_components.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/profile/data/datasources/notification_preferences_datasources.dart';
import 'package:bldr_fitness/features/profile/domain/entities/notification_preferences.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/notification_preferences_repository.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/notification_preferences_usecases.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/language_sheet.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/notifications_sheet.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/settings_v2_screen.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/subscription_usecases.dart'
    as sub_uc;
import 'package:bldr_fitness/models/subscription_plan.dart';

import 'profile_fakes.dart';
import 'profile_harness.dart';

class FakeNotifRepo implements NotificationPreferencesRepository {
  NotificationPreferences prefs;
  bool permissionDenied;
  bool failCategory;
  int resets = 0;

  @override
  void reset() => resets++;
  final calls = <String>[];
  int openedSettings = 0;

  FakeNotifRepo({
    this.prefs = const NotificationPreferences(master: true),
    this.permissionDenied = false,
    this.failCategory = false,
  });

  @override
  Future<Result<NotificationPreferences>> load() async => Result.success(prefs);

  @override
  Future<Result<bool>> setMaster(bool enabled) async {
    calls.add('master:$enabled');
    if (enabled && permissionDenied) {
      return const Result.failure(
          NotificationPermissionFailure('bloqueado'));
    }
    prefs = prefs.copyWith(master: enabled);
    return Result.success(enabled);
  }

  @override
  Future<Result<void>> setCategory(NotificationCategory c, bool enabled) async {
    calls.add('${c.name}:$enabled');
    if (failCategory) {
      return const Result.failure(ServerFailure('Falhou ao salvar.'));
    }
    prefs = prefs.withCategory(c, enabled);
    return const Result.success(null);
  }

  @override
  Future<void> openSystemSettings() async => openedSettings++;
}

class FakeSignOut implements SignOut {
  int calls = 0;
  @override
  Future<Result<void>> call() async {
    calls++;
    return const Result.failure(AuthFailure('x'));
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeDeleteAccount implements DeleteAccount {
  int calls = 0;
  Result<AppleRevocationStatus> result =
      const Result.failure(ServerFailure('x'));
  @override
  Future<Result<AppleRevocationStatus>> call() async {
    calls++;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class FakeGetSubscription implements sub_uc.GetCurrentSubscription {
  @override
  Future<Result<UserSubscription?>> call() async => const Result.success(null);
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

late FakeNotifRepo notifRepo;
late FakeSignOut signOut;
late FakeDeleteAccount deleteAccount;
late FakeAuthRepository authRepo;

void registerSettings({FakeNotifRepo? repo}) {
  notifRepo = repo ?? FakeNotifRepo();
  signOut = FakeSignOut();
  deleteAccount = FakeDeleteAccount();
  registerProfile(FakeProfileHubRepository(), extra: () {
    getIt.registerSingleton(GetNotificationPreferences(notifRepo));
    getIt.registerSingleton(SetNotificationsMaster(notifRepo));
    getIt.registerSingleton(SetNotificationCategory(notifRepo));
    getIt.registerSingleton(OpenNotificationSystemSettings(notifRepo));
    getIt.registerSingleton<SignOut>(signOut);
    getIt.registerSingleton<DeleteAccount>(deleteAccount);
    authRepo = FakeAuthRepository()
      ..user = const AuthUser(id: 'u1', email: 'a@b.com', provider: 'email');
    getIt.registerSingleton<AuthRepository>(authRepo);
    getIt.registerSingleton(ReauthenticateUser(authRepo));
    getIt.registerSingleton(PrepareAppleRevocation(authRepo));
    getIt.registerSingleton<sub_uc.GetCurrentSubscription>(
        FakeGetSubscription());
  });
}

Widget withLocale(Widget child) => ChangeNotifierProvider(
    create: (_) => LocaleProvider(), child: child);

SettingsV2Screen settingsScreen() => SettingsV2Screen(
      appVersion: () async => '2.0.0',
      launcher: (_) async => true,
    );

Finder switchFor(String label) => find.byWidgetPredicate(
    (w) => w is BldrSwitchV2 && w.semanticLabel == label);

void main() {
  setUpAll(loadProfileFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(disposeProfileToasts);

  group('NotificationPreferences', () {
    test('geral desligado preserva categorias e bloqueia efetivo', () {
      const p = NotificationPreferences(
          master: false, categories: {NotificationCategory.rest: true});
      expect(p.saved(NotificationCategory.rest), isTrue);
      expect(p.effective(NotificationCategory.rest), isFalse);
      final on = p.copyWith(master: true);
      expect(on.effective(NotificationCategory.rest), isTrue);
    });

    test('sem linha salva = categoria ligada', () {
      const p = NotificationPreferences(master: true);
      for (final c in NotificationCategory.values) {
        expect(p.effective(c), isTrue);
      }
    });

    test('espelho local do Descanso (padrão liberado)', () async {
      final gate = LocalNotificationGate(
          userId: () => 'u1', cancelScheduledRest: () async {});
      expect(await gate.isRestAllowed(), isTrue);
      await gate.setRestAllowed(false);
      expect(await gate.isRestAllowed(), isFalse);
    });
  });

  group('Configurações v2', () {
    testWidgets('grupos e itens do mockup + mantidos', (tester) async {
      registerSettings();
      await pumpProfile(tester, withLocale(settingsScreen()));
      await settleProfile(tester);
      for (final t in [
        'Configurações', 'Conta', 'Plano e assinatura', 'Preferências',
        'Notificações', 'Idioma', 'Privacidade', 'Treino', 'Onboarding',
        'Metas', 'Conexões', 'Integrações', 'Suporte',
      ]) {
        expect(find.text(t), findsWidgets, reason: t);
      }
      expect(find.text('BLDR CLUB'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Excluir conta'), 200);
      for (final t in [
        'Relatar problema', 'Sugerir funcionalidade', 'Enviar feedback',
        'Central de ajuda', 'Política de Privacidade', 'Termos de Uso',
        'Zona Crítica', 'Sair', 'Excluir conta',
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      disposeProfileToasts();
    });

    testWidgets('Sair pede confirmação; cancelar não chama o use case',
        (tester) async {
      registerSettings();
      await pumpProfile(tester, withLocale(settingsScreen()));
      await settleProfile(tester);
      await tester.ensureVisible(find.text('Sair'));
      await tester.pump();
      await tester.tap(find.text('Sair'));
      await settleProfile(tester, frames: 6);
      expect(find.text('Sair da conta?'), findsOneWidget);
      await profileShot(tester, 'P3', 'sign_out_dialog');
      await tester.tap(find.text('Cancelar'));
      await settleProfile(tester, frames: 6);
      expect(signOut.calls, 0);
      disposeProfileToasts();
    });

    testWidgets('Excluir: confirmação destrutiva e erro vira toast',
        (tester) async {
      registerSettings();
      await pumpProfile(tester, withLocale(settingsScreen()));
      await settleProfile(tester);
      await tester.ensureVisible(find.text('Excluir conta'));
      await tester.pump();
      await tester.tap(find.text('Excluir conta'));
      await settleProfile(tester, frames: 6);
      expect(find.text('Excluir sua conta?'), findsOneWidget);
      await profileShot(tester, 'P3', 'delete_dialog');
      await tester.tap(find.text('Continuar'));
      await settleProfile(tester, frames: 6);
      // P7: reautenticação por senha antes do backend.
      expect(find.text('Confirme sua identidade'), findsOneWidget);
      expect(deleteAccount.calls, 0);
      await profileShot(tester, 'P7', 'delete_reauth');
      await tester.enterText(find.byType(TextField).last, 'segredo');
      await tester.tap(find.text('Confirmar exclusão'));
      await settleProfile(tester, frames: 6);
      expect(authRepo.lastCall, 'signIn');
      expect(authRepo.lastArgs['email'], 'a@b.com');
      expect(deleteAccount.calls, 1);
      expect(profileToasts!.current?.message,
          'Não foi possível excluir a conta. Tente de novo.');
      disposeProfileToasts();
    });

    Future<void> deleteWithPassword(WidgetTester tester) async {
      await pumpProfile(tester, withLocale(settingsScreen()));
      await settleProfile(tester);
      await tester.ensureVisible(find.text('Excluir conta'));
      await tester.pump();
      await tester.tap(find.text('Excluir conta'));
      await settleProfile(tester, frames: 6);
      await tester.tap(find.text('Continuar'));
      await settleProfile(tester, frames: 6);
      await tester.enterText(find.byType(TextField).last, 'segredo');
      await tester.tap(find.text('Confirmar exclusão'));
      await settleProfile(tester, frames: 6);
    }

    testWidgets('C3.3: e-mail com Apple vinculado pede autorização Apple; '
        'revogação impossível → orientação manual', (tester) async {
      registerSettings();
      authRepo.user = const AuthUser(
          id: 'u1', email: 'a@b.com', provider: 'email', hasAppleIdentity: true);
      deleteAccount.result =
          const Result.success(AppleRevocationStatus.manualRequired);
      await deleteWithPassword(tester);
      // Reautenticação por senha continua obrigatória (não enfraquecida).
      expect(authRepo.lastArgs['email'], 'a@b.com');
      expect(find.text('Desconectar o Apple ID'), findsOneWidget);
      expect(deleteAccount.calls, 0);
      await tester.tap(find.text('CONTINUAR COM A APPLE'));
      await settleProfile(tester, frames: 6);
      expect(authRepo.lastCall, 'prepareAppleRevocation');
      expect(deleteAccount.calls, 1);
      expect(find.byKey(const ValueKey('apple-manual-revocation')),
          findsOneWidget);
      disposeProfileToasts();
    });

    testWidgets('C3.3: pular a autorização Apple não impede a exclusão',
        (tester) async {
      registerSettings();
      authRepo.user = const AuthUser(
          id: 'u1', email: 'a@b.com', provider: 'email', hasAppleIdentity: true);
      deleteAccount.result =
          const Result.success(AppleRevocationStatus.manualRequired);
      await deleteWithPassword(tester);
      await tester.tap(find.text('Pular'));
      await settleProfile(tester, frames: 6);
      expect(authRepo.lastCall, 'signIn');
      expect(deleteAccount.calls, 1);
      disposeProfileToasts();
    });

    testWidgets('conta sem Apple: nenhum passo Apple extra', (tester) async {
      registerSettings();
      await deleteWithPassword(tester);
      expect(find.text('Desconectar o Apple ID'), findsNothing);
      expect(find.byKey(const ValueKey('apple-manual-revocation')),
          findsNothing);
      expect(deleteAccount.calls, 1);
      disposeProfileToasts();
    });

    for (final (w, s, name) in profileConfigs) {
      testWidgets('layout $name sem overflow', (tester) async {
        registerSettings();
        await pumpProfile(tester, withLocale(settingsScreen()),
            width: w, scale: s);
        await settleProfile(tester);
        expect(tester.takeException(), isNull);
        await profileShot(tester, 'P3', 'settings_$name');
        disposeProfileToasts();
      });
    }
  });

  group('Sheet de Notificações', () {
    Future<void> openSheet(WidgetTester tester,
        {double width = 440, double scale = 1}) async {
      await pumpProfile(tester, withLocale(settingsScreen()),
          width: width, scale: scale);
      await settleProfile(tester);
      await tester.tap(find.text('Notificações'));
      await settleProfile(tester, frames: 8);
    }

    testWidgets('mostra geral + 6 categorias e salva categoria',
        (tester) async {
      registerSettings();
      await openSheet(tester);
      expect(find.byType(NotificationsSheet), findsOneWidget);
      for (final t in [
        'Todas as notificações', 'Lembretes de treino', 'Descanso e timers',
        'Progresso e conquistas', 'Comunidade', 'Lembretes de Hidratação',
        'Havok', 'Ajustes do sistema',
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      await profileShot(tester, 'P4', 'notifications_sheet');
      await tester.tap(switchFor('Lembretes de Hidratação'));
      await settleProfile(tester, frames: 4);
      expect(notifRepo.calls, contains('hydration:false'));
      disposeProfileToasts();
    });

    testWidgets('geral desligado mantém categorias salvas e bloqueia toque',
        (tester) async {
      registerSettings();
      await openSheet(tester);
      await tester.tap(switchFor('Todas as notificações'));
      await settleProfile(tester, frames: 4);
      expect(notifRepo.calls, ['master:false']);
      expect(notifRepo.prefs.saved(NotificationCategory.workout), isTrue);
      await tester.tap(switchFor('Lembretes de treino'));
      await settleProfile(tester, frames: 4);
      expect(notifRepo.calls, ['master:false']);
      await profileShot(tester, 'P4', 'notifications_master_off');
      disposeProfileToasts();
    });

    testWidgets('permissão negada oferece abrir ajustes', (tester) async {
      registerSettings(
          repo: FakeNotifRepo(
              prefs: const NotificationPreferences(master: false),
              permissionDenied: true));
      await openSheet(tester);
      await tester.tap(switchFor('Todas as notificações'));
      await settleProfile(tester, frames: 6);
      expect(find.text('Abrir ajustes'), findsOneWidget);
      await tester.tap(find.text('Abrir ajustes'));
      await settleProfile(tester, frames: 4);
      expect(notifRepo.openedSettings, 1);
      disposeProfileToasts();
    });

    testWidgets('categorias indisponíveis sem a tabela', (tester) async {
      registerSettings(
          repo: FakeNotifRepo(
              prefs: const NotificationPreferences(
                  master: true, categoriesAvailable: false)));
      await openSheet(tester);
      expect(
          find.textContaining('disponíveis após a próxima atualização'),
          findsOneWidget);
      await tester.tap(switchFor('Comunidade'));
      await settleProfile(tester, frames: 4);
      expect(notifRepo.calls, isEmpty);
      disposeProfileToasts();
    });

    testWidgets('falha ao salvar reverte e mostra toast', (tester) async {
      registerSettings(repo: FakeNotifRepo(failCategory: true));
      await openSheet(tester);
      await tester.tap(switchFor('Havok'));
      await settleProfile(tester, frames: 6);
      expect(profileToasts!.current?.message, 'Falhou ao salvar.');
      expect(notifRepo.prefs.saved(NotificationCategory.havok), isTrue);
      disposeProfileToasts();
    });

    for (final (w, s, name) in profileConfigs) {
      testWidgets('sheet $name sem overflow', (tester) async {
        registerSettings();
        await openSheet(tester, width: w, scale: s);
        expect(tester.takeException(), isNull);
        disposeProfileToasts();
      });
    }
  });

  group('Sheet de Idioma', () {
    testWidgets('3 idiomas; italiano em breve', (tester) async {
      registerSettings();
      tester.view.physicalSize = const Size(880, 1912);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ChangeNotifierProvider(
          create: (_) => LocaleProvider(),
          child: profileApp(settingsScreen())));
      await settleProfile(tester);
      await tester.tap(find.text('Idioma'));
      await settleProfile(tester, frames: 8);
      expect(find.byType(LanguageSheet), findsOneWidget);
      expect(find.text('Português'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Italiano'), findsOneWidget);
      await profileShot(tester, 'P4', 'language_sheet');
      disposeProfileToasts();
    });
  });
}
