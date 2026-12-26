import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_auth_v2_components.dart';
import 'package:bldr_fitness/features/auth/domain/auth_validators.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/auth/presentation/create_new_password_screen.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';
import 'package:bldr_fitness/routes/app_routes.dart';

/// Recuperação de senha — código (Figma 18:16). Mesmo fluxo operacional de
/// antes: `VerifyPasswordResetOtp` (OTP `email` do Supabase) abre a sessão
/// de recuperação e só então a tela de nova senha é aberta.
class VerifyOtpScreen extends StatefulWidget {
  final String email;
  const VerifyOtpScreen({super.key, required this.email});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  bool _error = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<bool> _resend() async {
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    final result = await getIt<SendPasswordResetOtp>()(widget.email);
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
    if (!AuthValidators.isOtp(_code.text)) {
      setState(() => _error = true);
      toast.error(l.auth2_code_incomplete, dedupeKey: 'auth-otp');
      return;
    }
    setState(() {
      _loading = true;
      _error = false;
    });
    final result = await getIt<VerifyPasswordResetOtp>()(
        email: widget.email, token: _code.text);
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
    Navigator.pushReplacementNamed(context, AppRoutes.createNewPasswordScreen,
        arguments: const RecoveryGrant());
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
          eyebrow: l.auth2_code_eyebrow,
          title: l.auth2_code_title,
          subtitle: l.auth2_code_subtitle,
        ),
        const SizedBox(height: 50),
        BldrAuthOtpField(
          key: const ValueKey('recovery-otp'),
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
          key: const ValueKey('recovery-cta'),
          label: l.auth2_code_cta,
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
      ],
    );
  }
}
