import 'package:flutter/material.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_auth_v2_components.dart';
import 'package:bldr_fitness/features/auth/domain/auth_validators.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/routes/app_routes.dart';

/// Recuperação de senha — e-mail (Figma 18:15). Mesmo método de antes
/// (`SendPasswordResetOtp` → OTP do Supabase com `shouldCreateUser: false`,
/// que não cria contas). Avança para o código mesmo se o e-mail não
/// existir, sem revelar se há conta (o Supabase também não revela).
class ForgotPasswordScreen extends StatefulWidget {
  final String? initialEmail;
  const ForgotPasswordScreen({super.key, this.initialEmail});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  late final _email = TextEditingController(text: widget.initialEmail ?? '');
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_loading) return;
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    final email = _email.text.trim();
    if (!AuthValidators.isEmail(email)) {
      setState(() => _error = l.auth2_email_invalid);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _loading = true;
    });
    final result = await getIt<SendPasswordResetOtp>()(email);
    if (!mounted) return;
    setState(() => _loading = false);
    final failure = result.failureOrNull;
    if (failure != null) {
      toast.error(failure.message, dedupeKey: 'auth-forgot');
      return;
    }
    Navigator.pushNamed(context, AppRoutes.verifyOtpScreen, arguments: email);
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
          eyebrow: l.auth2_forgot_eyebrow,
          title: l.auth2_forgot_title,
          subtitle: l.auth2_forgot_subtitle,
        ),
        const SizedBox(height: 48),
        AutofillGroup(
          child: BldrAuthField(
            key: const ValueKey('forgot-email'),
            label: l.auth2_email_label,
            hint: l.auth2_email_hint,
            controller: _email,
            errorText: _error,
            enabled: !_loading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.send,
            autofillHints: const [AutofillHints.email],
            onSubmitted: (_) => _send(),
          ),
        ),
        const SizedBox(height: 28),
        BldrAuthCta(
          key: const ValueKey('forgot-cta'),
          label: l.auth2_forgot_cta,
          loading: _loading,
          onPressed: _send,
        ),
        const SizedBox(height: 16),
        BldrAuthLinkRow(
          prefix: l.auth2_remember_prompt,
          action: l.auth2_back_to_login,
          onTap: _loading ? null : () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
