import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_auth_v2_components.dart';
import 'package:bldr_fitness/features/auth/domain/auth_validators.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/auth_navigation.dart';
import 'package:bldr_fitness/features/auth/presentation/v2/verify_email_screen.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Cadastro v2 (Figma 18:14). Mesmo contrato de antes: `SignUp` com nome
/// em `full_name` e o redirect do link de confirmação (builds antigos e o
/// deep link continuam funcionando). Em seguida, verificação por OTP.
///
/// Username é opcional (o contrato de cadastro não muda): salvo no perfil
/// depois da verificação, com a regra e a checagem de unicidade do perfil.
/// Requisitos de senha: os que o app já aplicava (8+, 1 maiúscula,
/// 1 número) — o Figma mostra "1 caractere especial"; divergência
/// registrada em docs/authentication/PARIDADE_FUNCIONAL.md.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _accepted = false;
  bool _loading = false;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _username, _email, _password, _confirm]) {
      c.addListener(_refresh);
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final c in [_name, _username, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _nameError(AppLocalizations l) =>
      _submitted && !AuthValidators.isName(_name.text)
          ? l.auth2_name_invalid
          : null;
  String? _usernameError(AppLocalizations l) =>
      (_submitted || _username.text.isNotEmpty) &&
              !AuthValidators.isUsernameOrEmpty(_username.text)
          ? l.auth2_username_invalid
          : null;
  String? _emailError(AppLocalizations l) =>
      _submitted && !AuthValidators.isEmail(_email.text)
          ? l.auth2_email_invalid
          : null;
  String? _passwordError(AppLocalizations l) =>
      _submitted && !AuthValidators.isStrongPassword(_password.text)
          ? l.auth2_password_weak
          : null;
  String? _confirmError(AppLocalizations l) =>
      (_submitted || _confirm.text.isNotEmpty) &&
              _confirm.text != _password.text
          ? l.auth2_password_mismatch
          : null;

  Future<void> _submit() async {
    if (_loading) return;
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    setState(() => _submitted = true);
    final invalid = [
      _nameError(l),
      _usernameError(l),
      _emailError(l),
      _passwordError(l),
      _confirmError(l),
    ].any((e) => e != null);
    if (invalid) {
      HapticFeedback.lightImpact();
      return;
    }
    if (!_accepted) {
      toast.error(l.auth2_terms_required, dedupeKey: 'auth-terms');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final email = _email.text.trim();
    final name = _name.text.trim();
    final username = AuthValidators.normalizeUsername(_username.text);
    final result = await getIt<SignUp>()(
      email: email,
      password: _password.text,
      fullName: name,
      emailRedirectTo: kEmailConfirmationRedirect,
      // C1: o username opcional viaja no metadado do cadastro e é aplicado
      // na primeira sessão confirmada (código, link, outro aparelho).
      additionalData:
          username.isEmpty ? null : {'requested_username': username},
    );
    if (!mounted) return;
    setState(() => _loading = false);
    final failure = result.failureOrNull;
    if (failure != null) {
      toast.error(failure.message, dedupeKey: 'auth-signup');
      return;
    }
    TextInput.finishAutofillContext();
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => VerifyEmailScreen(email: email),
    ));
  }

  Future<void> _open(String url) async {
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    if (!await AuthNavigator.openUrl(url)) toast.error(l.auth2_link_error);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = _password.text;
    return BldrAuthScaffold(
      showLogo: true,
      onBack: _loading ? null : () => Navigator.of(context).maybePop(),
      backLabel: l.auth2_back,
      children: [
        const SizedBox(height: 14),
        BldrAuthHeader(
            title: l.auth2_signup_title, subtitle: l.auth2_signup_subtitle),
        const SizedBox(height: 24),
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BldrAuthField(
                key: const ValueKey('signup-name'),
                label: l.auth2_name_label,
                hint: l.auth2_name_hint,
                controller: _name,
                errorText: _nameError(l),
                enabled: !_loading,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: 12),
              BldrAuthField(
                key: const ValueKey('signup-username'),
                label: l.auth2_username_label,
                hint: l.auth2_username_hint,
                controller: _username,
                suffixText: '@',
                errorText: _usernameError(l),
                helperText: l.auth2_username_helper,
                enabled: !_loading,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newUsername],
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._@]')),
                  LengthLimitingTextInputFormatter(31),
                ],
              ),
              const SizedBox(height: 12),
              BldrAuthField(
                key: const ValueKey('signup-email'),
                label: l.auth2_email_label,
                hint: l.auth2_email_hint,
                controller: _email,
                errorText: _emailError(l),
                enabled: !_loading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 12),
              BldrAuthField(
                key: const ValueKey('signup-password'),
                label: l.auth2_password_label,
                hint: l.auth2_password_hint,
                controller: _password,
                password: true,
                errorText: _passwordError(l),
                enabled: !_loading,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                showPasswordLabel: l.auth2_show_password,
                hidePasswordLabel: l.auth2_hide_password,
              ),
              const SizedBox(height: 12),
              BldrAuthField(
                key: const ValueKey('signup-confirm'),
                label: l.auth2_confirm_password_label,
                hint: l.auth2_password_hint,
                controller: _confirm,
                password: true,
                errorText: _confirmError(l),
                enabled: !_loading,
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
        const SizedBox(height: 16),
        _TermsCheck(
          value: _accepted,
          onChanged: _loading ? null : (v) => setState(() => _accepted = v),
          child: BldrAuthLegalText(
            prefix: l.auth2_signup_legal_prefix,
            terms: l.auth2_terms,
            middle: l.auth2_and,
            privacy: l.auth2_privacy,
            suffix: l.auth2_legal_suffix,
            onTerms: () => _open(kBldrTermsUrl),
            onPrivacy: () => _open(kBldrPrivacyUrl),
            alignment: WrapAlignment.start,
          ),
        ),
        const SizedBox(height: 16),
        BldrAuthCta(
          key: const ValueKey('signup-cta'),
          label: l.auth2_signup_cta,
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: 20),
        BldrAuthLinkRow(
          prefix: l.auth2_have_account,
          action: l.auth2_login_link,
          onTap: _loading ? null : () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

/// Aceite explícito (já existia no cadastro anterior; o Figma mostra só o
/// texto — divergência mantida por exigência de consentimento explícito).
class _TermsCheck extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget child;
  const _TermsCheck(
      {required this.value, required this.onChanged, required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          checked: value,
          button: true,
          child: InkResponse(
            key: const ValueKey('signup-terms'),
            onTap: onChanged == null ? null : () => onChanged!(!value),
            radius: 22,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: value ? BldrColorsV2.gold : BldrAuthColorsV2.fieldBg,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                        color: value
                            ? BldrColorsV2.gold
                            : BldrAuthColorsV2.fieldBorder),
                  ),
                  child: value
                      ? const Icon(TablerIcons.check, size: 14, color: BldrColorsV2.bg)
                      : null,
                ),
              ),
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
