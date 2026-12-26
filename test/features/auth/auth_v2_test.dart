import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/core/toast/toast_controller.dart';
import 'package:bldr_fitness/design_system/bldr_auth_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/features/auth/domain/auth_failures.dart';
import 'package:bldr_fitness/features/auth/domain/auth_validators.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/auth/presentation/create_new_password_screen.dart';
import 'package:bldr_fitness/features/auth/presentation/login_screen/login_screen.dart';
import 'package:bldr_fitness/features/auth/presentation/login_screen/widgets/verify_otp_screen.dart';
import 'package:bldr_fitness/features/auth/presentation/sign_up_screen/sign_up_screen.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/auth_navigation.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/forgot_password_screen.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/verify_email_screen.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/profile_hub_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/routes/app_routes.dart';
import 'package:bldr_fitness/theme/app_theme.dart';

import '../profile/profile_fakes.dart';
import '../profile/profile_harness.dart'
    show loadProfileFonts, profileShot, profileShotKey, profileConfigs;

/// Repository fake controlável — sem Supabase, sem rede.
class FakeAuth implements AuthRepository {
  final calls = <String>[];
  final args = <String, Map<String, Object?>>{};
  final failures = <String, Failure>{};
  final _events = StreamController<AuthUser?>.broadcast();
  AuthUser? user;
  Completer<void>? gate;

  static const _u = AuthUser(id: 'u1', email: 'pedro@email.com');

  Future<Result<T>> _r<T>(String name, Map<String, Object?> a, T ok) async {
    calls.add(name);
    args[name] = a;
    if (gate != null) await gate!.future;
    final f = failures[name];
    return f != null ? Result.failure(f) : Result.success(ok);
  }

  @override
  AuthUser? get currentUser => user;
  @override
  bool get isAuthenticated => user != null;
  @override
  Stream<AuthUser?> get authStateChanges => _events.stream;

  @override
  Future<Result<AuthUser>> signIn(
          {required String email, required String password}) =>
      _r('signIn', {'email': email, 'password': password}, _u);

  @override
  Future<Result<AuthUser>> signUp({
    required String email,
    required String password,
    required String fullName,
    String? emailRedirectTo,
    Map<String, dynamic>? additionalData,
  }) =>
      _r('signUp', {
        'email': email,
        'fullName': fullName,
        'redirect': emailRedirectTo,
        'extra': additionalData,
      }, _u);

  @override
  Future<Result<void>> resendConfirmationEmail(
          {required String email, required String emailRedirectTo}) =>
      _r('resend', {'email': email, 'redirect': emailRedirectTo}, null);

  @override
  Future<Result<AuthUser>> verifySignupOtp(
      {required String email, required String token}) async {
    final r = await _r('verifySignupOtp', {'email': email, 'token': token}, _u);
    if (r.isSuccess) user = _u;
    return r;
  }

  @override
  Future<Result<void>> sendPasswordResetOtp(String email) =>
      _r('sendReset', {'email': email}, null);

  @override
  Future<Result<AuthUser>> verifyPasswordResetOtp(
      {required String email, required String token}) async {
    final r = await _r('verifyReset', {'email': email, 'token': token}, _u);
    if (r.isSuccess) user = _u;
    return r;
  }

  @override
  Future<Result<void>> updatePassword(String newPassword) =>
      _r('updatePassword', {'password': newPassword}, null);

  @override
  Future<Result<void>> signInWithApple() async {
    final r = await _r('apple', {}, null);
    if (r.isSuccess) {
      user = _u;
      _events.add(_u);
    }
    return r;
  }

  @override
  Future<Result<void>> signInWithGoogle() => _r('google', {}, null);

  void emitSession() {
    user = _u;
    _events.add(_u);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _CurrentUser implements GetCurrentUser {
  final FakeAuth auth;
  _CurrentUser(this.auth);
  @override
  AuthUser? call() => auth.user;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

late FakeAuth auth;
late FakeProfileHubRepository profile;
late ToastController toasts;
String? resolved;

void register() {
  getIt.reset(dispose: false);
  auth = FakeAuth();
  profile = FakeProfileHubRepository();
  toasts = ToastController(gap: Duration.zero);
  getIt
    ..registerSingleton<ToastController>(toasts)
    ..registerSingleton<AuthRepository>(auth)
    ..registerSingleton<GetCurrentUser>(_CurrentUser(auth))
    ..registerSingleton(SignIn(auth))
    ..registerSingleton(SignUp(auth))
    ..registerSingleton(SignInWithApple(auth))
    ..registerSingleton(SignInWithGoogle(auth))
    ..registerSingleton(ResendConfirmationEmail(auth))
    ..registerSingleton(VerifySignupOtp(auth))
    ..registerSingleton(SendPasswordResetOtp(auth))
    ..registerSingleton(VerifyPasswordResetOtp(auth))
    ..registerSingleton(UpdatePassword(auth))
    ..registerSingleton(CheckUsernameAvailability(profile))
    ..registerSingleton(UpdateProfileIdentity(profile));
  resolved = null;
  AuthNavigator.resolveRoute = ({required bool checkVersion}) async {
    resolved = checkVersion ? 'version' : 'noversion';
    return AppRoutes.dashboard;
  };
}

Widget _app(Widget home,
        {double scale = 1, Locale locale = const Locale('pt'), Object? args}) =>
    RepaintBoundary(
      key: profileShotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData.dark()
            .copyWith(inputDecorationTheme: AppTheme.darkInputDecorationTheme()),
        builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            textScaler: TextScaler.linear(scale),
            padding: const EdgeInsets.only(top: 59, bottom: 34),
          ),
          child: w!,
        ),
        onGenerateRoute: (s) {
          Widget page;
          switch (s.name) {
            case '/':
              page = home;
            case AppRoutes.signUpScreen:
              page = const SignUpScreen();
            case AppRoutes.forgotPasswordScreen:
              page = ForgotPasswordScreen(initialEmail: s.arguments as String?);
            case AppRoutes.verifyOtpScreen:
              page = VerifyOtpScreen(email: s.arguments as String);
            case AppRoutes.createNewPasswordScreen:
            case AppRoutes.loginScreen:
              page = s.name == AppRoutes.loginScreen
                  ? const LoginScreen()
                  : const CreateNewPasswordScreen();
            default:
              page = Scaffold(body: Text('route:${s.name}'));
          }
          return MaterialPageRoute(
              builder: (_) => page,
              settings: s.name == '/' && args != null
                  ? RouteSettings(name: s.name, arguments: args)
                  : s);
        },
      ),
    );

Future<void> pump(WidgetTester t, Widget home,
    {double width = 440,
    double height = 956,
    double scale = 1,
    Locale locale = const Locale('pt'),
    Object? args}) async {
  t.view.physicalSize = Size(width, height) * 2;
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(_app(home, scale: scale, locale: locale, args: args));
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> tapKey(WidgetTester t, String key) async {
  final f = find.byKey(ValueKey(key));
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> typeKey(WidgetTester t, String key, String text) async {
  final f = find.descendant(
      of: find.byKey(ValueKey(key)), matching: find.byType(TextField));
  await t.ensureVisible(f);
  await t.enterText(f, text);
  await t.pump();
}

Future<void> enterCode(WidgetTester t, String key, String code) async {
  final f = find.descendant(
      of: find.byKey(ValueKey(key)), matching: find.byType(EditableText));
  await t.enterText(f, code);
  await t.pump();
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// testWidgets + drena os timers dos toasts/contagem ao final.
void tw(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (t) async {
      await body(t);
      await t.pump(const Duration(seconds: 90));
    });

void main() {
  setUpAll(loadProfileFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    register();
  });
  tearDown(() => toasts.dispose());

  group('AuthValidators', () {
    test('e-mail, nome, username e OTP', () {
      expect(AuthValidators.isEmail(' a.b+c@site.com.br '), isTrue);
      expect(AuthValidators.isEmail('sem-arroba'), isFalse);
      expect(AuthValidators.isName(' A '), isFalse);
      expect(AuthValidators.isName('Ana'), isTrue);
      expect(AuthValidators.isUsernameOrEmpty(''), isTrue);
      expect(AuthValidators.isUsernameOrEmpty('@Pedro.Lima'), isTrue);
      expect(AuthValidators.isUsernameOrEmpty('ab'), isFalse);
      expect(AuthValidators.isUsernameOrEmpty('com espaço'), isFalse);
      expect(AuthValidators.normalizeUsername(' @Pedro '), 'pedro');
      expect(AuthValidators.isOtp('123456'), isTrue);
      expect(AuthValidators.isOtp('12345'), isFalse);
      expect(AuthValidators.isOtp('12a456'), isFalse);
    });

    test('senha nova mantém a regra anterior (8+, maiúscula, número)', () {
      expect(AuthValidators.isStrongPassword('Abcdefg1'), isTrue);
      expect(AuthValidators.isStrongPassword('abcdefg1'), isFalse);
      expect(AuthValidators.isStrongPassword('Abcdefgh'), isFalse);
      expect(AuthValidators.isStrongPassword('Abc1'), isFalse);
      // Caractere especial NÃO é exigido (não endurece a regra vigente).
      expect(AuthValidators.isStrongPassword('Senhaforte1'), isTrue);
    });

    test('máscara de e-mail', () {
      expect(AuthValidators.maskEmail('pedro@email.com'), 'ped•••@email.com');
      expect(AuthValidators.maskEmail('ab@x.com'), 'a•••@x.com');
    });
  });

  group('Login (18:13)', () {
    tw('valida campos sem chamar o backend', (t) async {
      await pump(t, const LoginScreen());
      await tapKey(t, 'login-cta');
      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
      expect(find.text('Informe sua senha.'), findsOneWidget);
      expect(auth.calls, isEmpty);
    });

    tw('login de conta existente segue a regra de destino', (t) async {
      await pump(t, const LoginScreen());
      await typeKey(t, 'login-email', ' pedro@email.com ');
      await typeKey(t, 'login-password', 'senhaAntiga');
      await tapKey(t, 'login-cta');
      await settle(t);
      expect(auth.args['signIn'],
          {'email': 'pedro@email.com', 'password': 'senhaAntiga'});
      expect(resolved, 'version');
      expect(find.text('route:${AppRoutes.dashboard}'), findsOneWidget);
    });

    tw('sem envio duplicado durante o carregamento', (t) async {
      await pump(t, const LoginScreen());
      await typeKey(t, 'login-email', 'pedro@email.com');
      await typeKey(t, 'login-password', 'x');
      auth.gate = Completer();
      await tapKey(t, 'login-cta');
      expect(find.byKey(const ValueKey('auth-cta-loading')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('login-cta')));
      await t.pump();
      expect(auth.calls.where((c) => c == 'signIn').length, 1);
      auth.gate!.complete();
      await settle(t);
    });

    tw('erro do servidor vira toast e mantém os campos', (t) async {
      auth.failures['signIn'] = const AuthFailure('E-mail ou senha incorretos.');
      await pump(t, const LoginScreen());
      await typeKey(t, 'login-email', 'pedro@email.com');
      await typeKey(t, 'login-password', 'errada');
      await tapKey(t, 'login-cta');
      expect(toasts.current?.message, 'E-mail ou senha incorretos.');
      expect(find.text('pedro@email.com'), findsOneWidget);
      expect(resolved, isNull);
    });

    tw('e-mail não confirmado abre a verificação e reenvia o código',
        (t) async {
      auth.failures['signIn'] = const EmailNotConfirmedFailure();
      await pump(t, const LoginScreen());
      await typeKey(t, 'login-email', 'pedro@email.com');
      await typeKey(t, 'login-password', 'x');
      await tapKey(t, 'login-cta');
      await settle(t);
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(auth.args['resend'],
          {'email': 'pedro@email.com', 'redirect': 'bldr://email-confirmation'});
    });

    tw('Apple: sessão aberta segue sem checar versão', (t) async {
      await pump(t, const LoginScreen());
      await t.tap(find.byType(BldrAppleSignInButton));
      await settle(t);
      expect(auth.calls, contains('apple'));
      expect(resolved, 'noversion');
    });

    tw('Apple cancelado mostra aviso e não navega', (t) async {
      auth.failures['apple'] = const SignInCanceledFailure();
      await pump(t, const LoginScreen());
      await t.tap(find.byType(BldrAppleSignInButton));
      await settle(t);
      expect(toasts.current?.message, 'Login com a Apple cancelado.');
      expect(resolved, isNull);
    });

    tw('Google conclui pelo listener de sessão (deep link)', (t) async {
      await pump(t, const LoginScreen());
      await t.tap(find.byType(BldrGoogleSignInButton));
      await settle(t);
      expect(resolved, isNull);
      auth.emitSession();
      await settle(t);
      expect(resolved, 'noversion');
    });

    tw('e-mail lembrado pelo login anterior é preenchido', (t) async {
      SharedPreferences.setMockInitialValues(
          {kRememberMeEmailKey: 'lembrado@email.com'});
      await pump(t, const LoginScreen());
      await settle(t);
      expect(find.text('lembrado@email.com'), findsOneWidget);
    });

    tw('divider "ou" usa o divider oficial; links navegam',
        (t) async {
      await pump(t, const LoginScreen());
      expect(find.byType(BldrOfficialDivider), findsNWidgets(2));
      await tapKey(t, 'login-forgot');
      await settle(t);
      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    });

    tw('senha começa oculta e alterna visibilidade', (t) async {
      await pump(t, const LoginScreen());
      TextField field() => t.widget<TextField>(find.descendant(
          of: find.byKey(const ValueKey('login-password')),
          matching: find.byType(TextField)));
      expect(field().obscureText, isTrue);
      await t.tap(find.byTooltip('Mostrar senha'));
      await t.pump();
      expect(field().obscureText, isFalse);
      expect(field().autofillHints, [AutofillHints.password]);
    });
  });

  group('Cadastro (18:14)', () {
    Future<void> fill(WidgetTester t, {String username = ''}) async {
      await typeKey(t, 'signup-name', 'Pedro Lima');
      await typeKey(t, 'signup-username', username);
      await typeKey(t, 'signup-email', 'pedro@email.com');
      await typeKey(t, 'signup-password', 'Senhaforte1');
      await typeKey(t, 'signup-confirm', 'Senhaforte1');
    }

    tw('valida campos e confirmação de senha', (t) async {
      await pump(t, const SignUpScreen());
      await typeKey(t, 'signup-password', 'abc');
      await typeKey(t, 'signup-confirm', 'abd');
      await tapKey(t, 'signup-cta');
      expect(find.text('Informe um nome com pelo menos 2 letras.'), findsOneWidget);
      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
      expect(find.text('A senha não atende aos requisitos.'), findsOneWidget);
      expect(find.text('As senhas não coincidem.'), findsOneWidget);
      expect(auth.calls, isEmpty);
    });

    tw('exige aceite explícito dos termos', (t) async {
      await pump(t, const SignUpScreen());
      await fill(t);
      await tapKey(t, 'signup-cta');
      expect(toasts.current?.message,
          'Aceite os Termos de Uso e a Política de Privacidade para continuar.');
      expect(auth.calls, isEmpty);
    });

    tw('cria a conta com o contrato anterior e abre a verificação',
        (t) async {
      await pump(t, const SignUpScreen());
      await fill(t, username: '@Pedro.Lima');
      await tapKey(t, 'signup-terms');
      await tapKey(t, 'signup-cta');
      await settle(t);
      expect(auth.args['signUp'], {
        'email': 'pedro@email.com',
        'fullName': 'Pedro Lima',
        'redirect': 'bldr://email-confirmation',
        'extra': null,
      });
      final verify = t.widget<VerifyEmailScreen>(find.byType(VerifyEmailScreen));
      expect(verify.username, 'pedro.lima');
      expect(verify.sendOnOpen, isFalse);
    });

    tw('username inválido bloqueia; vazio é aceito', (t) async {
      await pump(t, const SignUpScreen());
      await fill(t, username: 'ab');
      await tapKey(t, 'signup-terms');
      await tapKey(t, 'signup-cta');
      expect(find.textContaining('3 a 30 caracteres'), findsOneWidget);
      expect(auth.calls, isEmpty);
      await typeKey(t, 'signup-username', '');
      await tapKey(t, 'signup-cta');
      await settle(t);
      expect(auth.calls, ['signUp']);
    });

    tw('e-mail já cadastrado mostra erro do servidor', (t) async {
      auth.failures['signUp'] =
          const AuthFailure('Este e-mail já está cadastrado.');
      await pump(t, const SignUpScreen());
      await fill(t);
      await tapKey(t, 'signup-terms');
      await tapKey(t, 'signup-cta');
      expect(toasts.current?.message, 'Este e-mail já está cadastrado.');
      expect(find.byType(VerifyEmailScreen), findsNothing);
    });
  });

  group('Verificação de e-mail por OTP (18:18)', () {
    tw('código incompleto não chama o backend', (t) async {
      await pump(t, const VerifyEmailScreen(email: 'pedro@email.com'));
      expect(find.text('ped•••@email.com'), findsOneWidget);
      await tapKey(t, 'verify-email-cta');
      expect(toasts.current?.message, 'Digite os 6 dígitos do código.');
      expect(auth.calls, isEmpty);
    });

    tw('código incorreto/expirado mostra erro', (t) async {
      auth.failures['verifySignupOtp'] =
          const AuthFailure('Código inválido ou expirado.');
      await pump(t, const VerifyEmailScreen(email: 'pedro@email.com'));
      await enterCode(t, 'verify-email-otp', '123456');
      await settle(t);
      expect(auth.args['verifySignupOtp'],
          {'email': 'pedro@email.com', 'token': '123456'});
      expect(toasts.current?.message, 'Código inválido ou expirado.');
      expect(resolved, isNull);
    });

    tw('colar o código completo confirma, salva username e segue',
        (t) async {
      await pump(
          t,
          const VerifyEmailScreen(
              email: 'pedro@email.com', fullName: 'Pedro', username: 'pedro'));
      await enterCode(t, 'verify-email-otp', '654321');
      await settle(t);
      expect(auth.calls, ['verifySignupOtp']);
      expect(profile.updates.single,
          {'fullName': 'Pedro', 'username': 'pedro', 'bio': null});
      expect(resolved, 'version');
    });

    tw('username em uso não bloqueia a conta', (t) async {
      await pump(
          t,
          const VerifyEmailScreen(
              email: 'pedro@email.com', fullName: 'Pedro', username: 'ocupado'));
      await enterCode(t, 'verify-email-otp', '654321');
      await settle(t);
      expect(profile.updates, isEmpty);
      expect(resolved, 'version');
    });

    tw('reenvio só após a contagem; mantém o link legado', (t) async {
      await pump(t, const VerifyEmailScreen(email: 'pedro@email.com'));
      expect(find.text('Reenviar em 01:00'), findsOneWidget);
      await t.tap(find.text('Reenviar código'));
      await t.pump();
      expect(auth.calls, isEmpty);
      await t.pump(const Duration(seconds: 61));
      expect(find.byKey(const ValueKey('auth-resend-countdown')), findsNothing);
      await t.tap(find.text('Reenviar código'));
      await t.pump();
      await t.pump();
      expect(auth.args['resend'],
          {'email': 'pedro@email.com', 'redirect': 'bldr://email-confirmation'});
      expect(find.text('Reenviar em 01:00'), findsOneWidget);
    });
  });

  group('Recuperação de senha (18:15–18:17)', () {
    tw('fluxo completo: e-mail → código → nova senha → login',
        (t) async {
      await pump(t, const ForgotPasswordScreen(initialEmail: 'pedro@email.com'));
      await tapKey(t, 'forgot-cta');
      await settle(t);
      expect(auth.args['sendReset'], {'email': 'pedro@email.com'});
      expect(find.byType(VerifyOtpScreen), findsOneWidget);

      await enterCode(t, 'recovery-otp', '111222');
      await settle(t);
      expect(auth.args['verifyReset'],
          {'email': 'pedro@email.com', 'token': '111222'});
      expect(find.byType(CreateNewPasswordScreen), findsOneWidget);

      await typeKey(t, 'newpass-password', 'NovaSenha1');
      await typeKey(t, 'newpass-confirm', 'NovaSenha1');
      await tapKey(t, 'newpass-cta');
      await settle(t);
      expect(auth.args['updatePassword'], {'password': 'NovaSenha1'});
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    tw('e-mail inválido não envia', (t) async {
      await pump(t, const ForgotPasswordScreen());
      await typeKey(t, 'forgot-email', 'x');
      await tapKey(t, 'forgot-cta');
      expect(find.text('Informe um e-mail válido.'), findsOneWidget);
      expect(auth.calls, isEmpty);
    });

    tw('nova senha sem sessão de recuperação fica bloqueada',
        (t) async {
      await pump(t, const CreateNewPasswordScreen());
      expect(find.byKey(const ValueKey('newpass-cta')), findsNothing);
      expect(find.byKey(const ValueKey('newpass-restart')), findsOneWidget);
      expect(auth.calls, isEmpty);
    });

    tw('nova senha com concessão mas sem sessão fica bloqueada',
        (t) async {
      await pump(t, const CreateNewPasswordScreen(),
          args: const RecoveryGrant());
      expect(find.byKey(const ValueKey('newpass-restart')), findsOneWidget);
    });

    tw('código de recuperação incorreto não abre a nova senha',
        (t) async {
      auth.failures['verifyReset'] = const AuthFailure('x');
      await pump(t, const VerifyOtpScreen(email: 'pedro@email.com'));
      await enterCode(t, 'recovery-otp', '000000');
      await settle(t);
      expect(find.byType(CreateNewPasswordScreen), findsNothing);
      expect(toasts.current?.message, 'Código inválido ou expirado.');
    });
  });

  group('Responsividade, localização e screenshots', () {
    final screens = <String, Widget Function()>{
      '18-13_login': () => const LoginScreen(),
      '18-14_signup': () => const SignUpScreen(),
      '18-15_forgot': () => const ForgotPasswordScreen(),
      '18-16_code': () => const VerifyOtpScreen(email: 'pedro@email.com'),
      '18-18_verify': () => const VerifyEmailScreen(email: 'pedro@email.com'),
    };
    for (final cfg in profileConfigs) {
      for (final e in screens.entries) {
        tw('${e.key} em ${cfg.$3} sem overflow', (t) async {
          await pump(t, e.value(), width: cfg.$1, scale: cfg.$2);
          await t.pump(const Duration(milliseconds: 500));
          expect(t.takeException(), isNull);
          await profileShot(t, 'auth', '${e.key}_${cfg.$3}');
        });
      }
      tw('18-17_newpass em ${cfg.$3} sem overflow', (t) async {
        auth.user = const AuthUser(id: 'u1', email: 'pedro@email.com');
        await pump(t, const CreateNewPasswordScreen(),
            width: cfg.$1, scale: cfg.$2, args: const RecoveryGrant());
        expect(find.byKey(const ValueKey('newpass-cta')), findsOneWidget);
        expect(t.takeException(), isNull);
        await profileShot(t, 'auth', '18-17_newpass_${cfg.$3}');
      });
    }

    tw('estados de erro e preenchido (screenshot)', (t) async {
      await pump(t, const SignUpScreen());
      await typeKey(t, 'signup-password', 'Senha');
      await tapKey(t, 'signup-cta');
      await t.drag(find.byType(Scrollable).first, const Offset(0, 2000));
      await t.pump();
      expect(t.takeException(), isNull);
      await profileShot(t, 'auth', '18-14_signup_errors');
    });

    for (final locale in const [Locale('en'), Locale('it')]) {
      tw('login em ${locale.languageCode}', (t) async {
        await pump(t, const LoginScreen(), locale: locale);
        expect(find.text(locale.languageCode == 'en'
            ? 'Welcome back'
            : 'Bentornato'), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    }

    tw('campos de camada única (sem moldura externa)', (t) async {
      await pump(t, const LoginScreen());
      final field = find.byKey(const ValueKey('login-email'));
      final decorated = find.descendant(
          of: field,
          matching: find.byWidgetPredicate((w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).border != null));
      expect(decorated, findsNothing);
      final tf = t.widget<TextField>(
          find.descendant(of: field, matching: find.byType(TextField)));
      expect(tf.decoration!.filled, isTrue);
      expect(tf.decoration!.enabledBorder, isA<OutlineInputBorder>());
    });
  });
}
