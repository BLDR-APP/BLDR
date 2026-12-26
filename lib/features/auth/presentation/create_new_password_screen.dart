import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_auth_v2_components.dart';
import 'package:bldr_fitness/features/auth/domain/auth_validators.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/routes/app_routes.dart';

/// Marca que a tela foi aberta pela verificação do código de recuperação.
class RecoveryGrant {
  const RecoveryGrant();
}

/// Redefinição de senha (Figma 18:17). Só funciona com a sessão aberta pelo
/// código de recuperação (`RecoveryGrant` + usuário autenticado); aberta de
/// outra forma mostra o aviso de sessão expirada. Ao concluir, volta ao
/// login como antes.
class CreateNewPasswordScreen extends StatefulWidget {
  const CreateNewPasswordScreen({super.key});

  @override
  State<CreateNewPasswordScreen> createState() =>
      _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _password.addListener(_refresh);
    _confirm.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _authorized =>
      ModalRoute.of(context)?.settings.arguments is RecoveryGrant &&
      getIt<GetCurrentUser>()() != null;

  Future<void> _submit() async {
    if (_loading) return;
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    setState(() => _submitted = true);
    if (!AuthValidators.isStrongPassword(_password.text) ||
        _confirm.text != _password.text) {
      HapticFeedback.lightImpact();
      return;
    }
    if (!_authorized) {
      toast.error(l.auth2_recovery_expired, dedupeKey: 'auth-newpass');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final result = await getIt<UpdatePassword>()(_password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    final failure = result.failureOrNull;
    if (failure != null) {
      toast.error(failure.message, dedupeKey: 'auth-newpass');
      return;
    }
    TextInput.finishAutofillContext();
    toast.success(l.auth2_newpass_success, dedupeKey: 'auth-newpass');
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.loginScreen, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = _password.text;
    if (!_authorized) {
      return BldrAuthScaffold(
        onBack: () => Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.loginScreen, (_) => false),
        backLabel: l.auth2_back,
        children: [
          const SizedBox(height: 8),
          BldrAuthHeader(
              eyebrow: l.auth2_newpass_eyebrow,
              title: l.auth2_newpass_title,
              subtitle: l.auth2_recovery_expired),
          const SizedBox(height: 40),
          BldrAuthCta(
            key: const ValueKey('newpass-restart'),
            label: l.auth2_forgot_cta,
            onPressed: () => Navigator.of(context)
                .pushReplacementNamed(AppRoutes.forgotPasswordScreen),
          ),
        ],
      );
    }
    return BldrAuthScaffold(
      onBack: _loading ? null : () => Navigator.of(context).maybePop(),
      backLabel: l.auth2_back,
      children: [
        const SizedBox(height: 8),
        BldrAuthHeader(
          eyebrow: l.auth2_newpass_eyebrow,
          title: l.auth2_newpass_title,
          subtitle: l.auth2_newpass_subtitle,
        ),
        const SizedBox(height: 48),
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BldrAuthField(
                key: const ValueKey('newpass-password'),
                label: l.auth2_newpass_label,
                hint: l.auth2_password_hint,
                controller: _password,
                password: true,
                enabled: !_loading,
                errorText: _submitted && !AuthValidators.isStrongPassword(p)
                    ? l.auth2_password_weak
                    : null,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                showPasswordLabel: l.auth2_show_password,
                hidePasswordLabel: l.auth2_hide_password,
              ),
              const SizedBox(height: 16),
              BldrAuthField(
                key: const ValueKey('newpass-confirm'),
                label: l.auth2_confirm_password_label,
                hint: l.auth2_password_hint,
                controller: _confirm,
                password: true,
                enabled: !_loading,
                errorText: (_submitted || _confirm.text.isNotEmpty) &&
                        _confirm.text != p
                    ? l.auth2_password_mismatch
                    : null,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                showPasswordLabel: l.auth2_show_password,
                hidePasswordLabel: l.auth2_hide_password,
                onSubmitted: (_) => _submit(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        BldrAuthRequirements(items: [
          BldrAuthRequirement(l.auth2_req_length, AuthValidators.hasMinLength(p)),
          BldrAuthRequirement(l.auth2_req_upper, AuthValidators.hasUppercase(p)),
          BldrAuthRequirement(l.auth2_req_digit, AuthValidators.hasDigit(p)),
        ]),
        const SizedBox(height: 40),
        BldrAuthCta(
          key: const ValueKey('newpass-cta'),
          label: l.auth2_newpass_cta,
          loading: _loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
