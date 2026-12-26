import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_auth_v2_components.dart';
import 'package:bldr_fitness/features/auth/domain/auth_failures.dart';
import 'package:bldr_fitness/features/auth/domain/auth_validators.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/auth_navigation.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/verify_email_screen.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';
import 'package:bldr_fitness/routes/app_routes.dart';

/// Chave já usada pelo login anterior para lembrar o e-mail.
const String kRememberMeEmailKey = 'rememberMeEmail';

/// Login v2 (Figma 18:13). Preserva: e-mail/senha (`SignIn`), Apple e
/// Google (`SignInWithApple`/`SignInWithGoogle` + listener de sessão), o
/// e-mail lembrado, o destino pós-login (onboarding/dashboard) e o desvio
/// para confirmação quando o e-mail ainda não foi confirmado.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  StreamSubscription<AuthUser?>? _authSub;

  bool _loading = false;
  bool _socialPending = false;
  bool _navigated = false;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
    // Apple/Google: a sessão chega pelo listener (Google volta pelo deep
    // link bldr://login-callback), como no login anterior.
    _authSub = getIt<AuthRepository>().authStateChanges.listen((user) {
      if (user != null && _socialPending && mounted) {
        _socialPending = false;
        _goNext(checkVersion: false);
      }
    });
  }

  Future<void> _loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(kRememberMeEmailKey);
    if (saved != null && saved.isNotEmpty && mounted && _email.text.isEmpty) {
      _email.text = saved;
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _goNext({required bool checkVersion}) async {
    if (_navigated) return;
    _navigated = true;
    await AuthNavigator.afterAuth(context, checkVersion: checkVersion);
    if (mounted) setState(() => _loading = false);
  }

  bool _validate(AppLocalizations l) {
    setState(() {
      _emailError =
          AuthValidators.isEmail(_email.text) ? null : l.auth2_email_invalid;
      _passwordError =
          _password.text.isEmpty ? l.auth2_password_required : null;
    });
    return _emailError == null && _passwordError == null;
  }

  Future<void> _signIn() async {
    if (_loading) return;
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    if (!_validate(l)) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    _socialPending = false;
    final email = _email.text.trim();
    final result = await getIt<SignIn>()(email: email, password: _password.text);
    if (!mounted) return;
    final failure = result.failureOrNull;
    if (failure == null) {
      TextInput.finishAutofillContext();
      await _goNext(checkVersion: true);
      return;
    }
    setState(() => _loading = false);
    if (failure is EmailNotConfirmedFailure) {
      // Cadastro pendente: reenvia o código e abre a verificação por OTP.
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => VerifyEmailScreen(email: email, sendOnOpen: true),
      ));
      return;
    }
    HapticFeedback.lightImpact();
    toast.error(failure.message, dedupeKey: 'auth-login');
  }

  Future<void> _social(Future<dynamic> Function() run, bool apple) async {
    if (_loading) return;
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    setState(() => _loading = true);
    _socialPending = true;
    final result = await run();
    if (!mounted) return;
    final failure = result.failureOrNull;
    if (failure != null) {
      _socialPending = false;
      setState(() => _loading = false);
      if (failure is SignInCanceledFailure) {
        toast.info(l.auth2_apple_canceled, dedupeKey: 'auth-social');
      } else {
        toast.error(failure.message, dedupeKey: 'auth-social');
      }
      return;
    }
    // Apple já abre a sessão aqui; se o evento de sessão chegou antes do
    // retorno, segue direto. Google conclui pelo listener.
    if (apple && getIt<AuthRepository>().isAuthenticated && _socialPending) {
      _socialPending = false;
      await _goNext(checkVersion: false);
    } else if (!apple) {
      setState(() => _loading = false);
    }
  }

  Future<void> _open(String url) async {
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    if (!await AuthNavigator.openUrl(url)) toast.error(l.auth2_link_error);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BldrAuthScaffold(
      showLogo: true,
      children: [
        const SizedBox(height: 32),
        BldrAuthHeader(
            title: l.auth2_login_title, subtitle: l.auth2_login_subtitle),
        const SizedBox(height: 30),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 302),
            child: BldrAppleSignInButton(
              label: l.auth2_apple,
              onPressed: _loading
                  ? null
                  : () => _social(() => getIt<SignInWithApple>()(), true),
            ),
          ),
        ),
        const SizedBox(height: 26),
        Center(
          child: BldrGoogleSignInButton(
            label: l.auth2_google,
            onPressed: _loading
                ? null
                : () => _social(() => getIt<SignInWithGoogle>()(), false),
          ),
        ),
        const SizedBox(height: 26),
        BldrAuthOrDivider(label: l.auth2_or),
        const SizedBox(height: 26),
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BldrAuthField(
                key: const ValueKey('login-email'),
                label: l.auth2_email_label,
                hint: l.auth2_email_hint,
                controller: _email,
                errorText: _emailError,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email, AutofillHints.username],
                enabled: !_loading,
                onSubmitted: (_) => _passwordFocus.requestFocus(),
              ),
              const SizedBox(height: 16),
              BldrAuthField(
                key: const ValueKey('login-password'),
                label: l.auth2_password_label,
                hint: l.auth2_password_hint,
                controller: _password,
                focusNode: _passwordFocus,
                password: true,
                errorText: _passwordError,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                enabled: !_loading,
                showPasswordLabel: l.auth2_show_password,
                hidePasswordLabel: l.auth2_hide_password,
                onSubmitted: (_) => _signIn(),
              ),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            key: const ValueKey('login-forgot'),
            onPressed: _loading
                ? null
                : () => Navigator.pushNamed(
                    context, AppRoutes.forgotPasswordScreen,
                    arguments: _email.text.trim()),
            style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 4)),
            child: Text(l.auth2_forgot, style: BldrAuthTextV2.forgot),
          ),
        ),
        const SizedBox(height: 20),
        BldrAuthCta(
          key: const ValueKey('login-cta'),
          label: l.auth2_login_cta,
          loading: _loading,
          onPressed: _signIn,
        ),
        const SizedBox(height: 26),
        BldrAuthLinkRow(
          prefix: l.auth2_no_account,
          action: l.auth2_create_account,
          onTap: _loading
              ? null
              : () => Navigator.pushNamed(context, AppRoutes.signUpScreen),
        ),
        const SizedBox(height: 60),
        BldrAuthLegalText(
          prefix: l.auth2_login_legal_prefix,
          terms: l.auth2_terms,
          middle: l.auth2_and,
          privacy: l.auth2_privacy,
          suffix: l.auth2_legal_suffix,
          onTerms: () => _open(kBldrTermsUrl),
          onPrivacy: () => _open(kBldrPrivacyUrl),
        ),
      ],
    );
  }
}
