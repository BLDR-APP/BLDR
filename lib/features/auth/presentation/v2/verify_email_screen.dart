import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_auth_v2_components.dart';
import 'package:bldr_fitness/features/auth/domain/auth_validators.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/auth_navigation.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/profile_hub_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Redirect do link de confirmação (mantido no e-mail para builds antigos).
const kEmailConfirmationRedirect = 'bldr://email-confirmation';

/// Verificação de e-mail por OTP de 6 dígitos (Figma 18:18).
///
/// Usa o OTP nativo do Supabase (`verifyOTP`, tipo `signup`) — nenhum
/// código é gerado, guardado ou registrado pelo app. Reenvio pelo mesmo
/// `resend(type: signup)` de antes, com o redirect do link legado.
class VerifyEmailScreen extends StatefulWidget {
  final String email;

  /// Nome e username informados no cadastro, salvos no perfil depois que a
  /// sessão abre (o username precisa de sessão para checar unicidade).
  final String? fullName;
  final String? username;

  /// Reenvia o código ao abrir (login de conta com cadastro pendente).
  final bool sendOnOpen;

  const VerifyEmailScreen({
    super.key,
    required this.email,
    this.fullName,
    this.username,
    this.sendOnOpen = false,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    if (widget.sendOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _resend());
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<bool> _resend() async {
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    final result = await getIt<ResendConfirmationEmail>()(
      email: widget.email,
      emailRedirectTo: kEmailConfirmationRedirect,
    );
    if (!mounted) return false;
    final failure = result.failureOrNull;
    if (failure != null) {
      toast.error(failure.message, dedupeKey: 'auth-resend');
      return false;
    }
    toast.success(l.auth2_code_resent, dedupeKey: 'auth-resend');
    return true;
  }

  Future<void> _verify() async {
    if (_loading) return;
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    final code = _code.text;
    if (!AuthValidators.isOtp(code)) {
      setState(() => _error = true);
      toast.error(l.auth2_code_incomplete, dedupeKey: 'auth-otp');
      return;
    }
    setState(() {
      _loading = true;
      _error = false;
    });
    final result =
        await getIt<VerifySignupOtp>()(email: widget.email, token: code);
    if (!mounted) return;
    if (result.isFailure) {
      HapticFeedback.lightImpact();
      setState(() {
        _loading = false;
        _error = true;
      });
      toast.error(l.auth2_code_invalid, dedupeKey: 'auth-otp');
      return;
    }
    TextInput.finishAutofillContext();
    await _saveUsername(l, toast);
    if (!mounted) return;
    toast.success(l.auth2_email_verified, dedupeKey: 'auth-otp');
    await AuthNavigator.afterAuth(context);
  }

  /// Best-effort: a unicidade é garantida pela constraint do banco; se o
  /// username estiver em uso, a conta segue e o usuário escolhe outro no
  /// perfil.
  Future<void> _saveUsername(AppLocalizations l, BldrToaster toast) async {
    final username = widget.username;
    final name = widget.fullName;
    if (username == null || username.isEmpty || name == null) return;
    try {
      final available = await getIt<CheckUsernameAvailability>()(username);
      if (available.valueOrNull != true) {
        toast.warning(l.auth2_username_taken, dedupeKey: 'auth-username');
        return;
      }
      final saved = await getIt<UpdateProfileIdentity>()(
          fullName: name, username: username);
      if (saved.isFailure) {
        toast.warning(l.auth2_username_taken, dedupeKey: 'auth-username');
      }
    } catch (_) {
      toast.warning(l.auth2_username_taken, dedupeKey: 'auth-username');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BldrAuthScaffold(
      onBack: _loading ? null : () => Navigator.of(context).maybePop(),
      backLabel: l.auth2_back,
      children: [
        const SizedBox(height: 8),
        BldrAuthHeader(
          eyebrow: l.auth2_verify_eyebrow,
          title: l.auth2_verify_title,
          subtitle: l.auth2_verify_subtitle,
        ),
        const SizedBox(height: 50),
        BldrAuthOtpField(
          key: const ValueKey('verify-email-otp'),
          controller: _code,
          hasError: _error,
          enabled: !_loading,
          onChanged: (_) {
            if (_error) setState(() => _error = false);
          },
          onCompleted: (_) => _verify(),
        ),
        const SizedBox(height: 16),
        Text(AuthValidators.maskEmail(widget.email),
            textAlign: TextAlign.center, style: BldrAuthTextV2.linkMuted),
        const SizedBox(height: 40),
        BldrAuthCta(
          key: const ValueKey('verify-email-cta'),
          label: l.auth2_verify_cta,
          loading: _loading,
          onPressed: _verify,
        ),
        const SizedBox(height: 16),
        BldrAuthResend(
          prompt: l.auth2_resend_prompt,
          action: l.auth2_resend_action,
          countdownLabel: l.auth2_resend_in,
          onResend: _resend,
        ),
        const SizedBox(height: 8),
        BldrAuthLinkRow(
          prefix: l.auth2_wrong_email_prompt,
          action: l.auth2_wrong_email_action,
          gold: true,
          onTap: _loading ? null : () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
