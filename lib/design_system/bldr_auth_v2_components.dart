// BLDR — Componentes das telas de autenticação v2
// (Figma Gvw6WpZygS8RrocoqjFMyR, frames 18:13–18:18).
//
// Compostos a partir de `BldrAuthColorsV2` / `BldrAuthTextV2` / `BldrAuthV2`
// e do fundo v2 (`BldrBackgroundV2Painter`). Divider: sempre
// `BldrOfficialDivider`. Campos: uma única camada de decoração (o próprio
// `TextField`), sem container decorado por fora.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:pinput/pinput.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/design_system/bldr_v2_components.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Casca das telas de autenticação: fundo v2, SafeArea, rolagem com o
/// teclado aberto e botão voltar opcional (36 px, área de toque 44).
class BldrAuthScaffold extends StatelessWidget {
  final List<Widget> children;
  final VoidCallback? onBack;
  final String? backLabel;
  final bool showLogo;

  const BldrAuthScaffold({
    super.key,
    required this.children,
    this.onBack,
    this.backLabel,
    this.showLogo = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BldrColorsV2.bg,
      body: CustomPaint(
        painter: const BldrBackgroundV2Painter(),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final side = c.maxWidth < BldrSpacingV2.frameWidth
                  ? BldrAuthV2.side * c.maxWidth / BldrSpacingV2.frameWidth
                  : BldrAuthV2.side;
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(side, 0, side, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 72,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          if (onBack != null)
                            Positioned(
                              left: -side + 16,
                              child: BldrAuthBackButton(
                                  onTap: onBack!, label: backLabel),
                            ),
                          if (showLogo) const BldrAuthLogo(),
                        ],
                      ),
                    ),
                    ...children,
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Botão voltar circular "‹" do frame (Tabler chevron-left).
class BldrAuthBackButton extends StatelessWidget {
  final VoidCallback onTap;
  final String? label;
  const BldrAuthBackButton({super.key, required this.onTap, this.label});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label ?? MaterialLocalizations.of(context).backButtonTooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: BldrAuthV2.back,
              height: BldrAuthV2.back,
              decoration: BoxDecoration(
                color: BldrAuthColorsV2.backBg,
                shape: BoxShape.circle,
                border: Border.all(color: BldrAuthColorsV2.backBorder),
              ),
              child: const Icon(TablerIcons.chevron_left,
                  size: 20, color: BldrAuthColorsV2.title),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wordmark "BLDR" dourado do cabeçalho (asset do Figma, 77 × 31).
class BldrAuthLogo extends StatelessWidget {
  const BldrAuthLogo({super.key});

  static const asset = 'assets/images/v2/bldr_wordmark.svg';

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'BLDR',
        image: true,
        child: SvgPicture.asset(asset, width: 77, height: 31),
      );
}

/// Rótulo dourado opcional + título 28 + subtítulo 13.
class BldrAuthHeader extends StatelessWidget {
  final String? eyebrow;
  final String title;
  final String? subtitle;
  const BldrAuthHeader(
      {super.key, this.eyebrow, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(eyebrow!.toUpperCase(), style: BldrAuthTextV2.eyebrow),
          const SizedBox(height: 16),
        ],
        Semantics(
          header: true,
          child: Text(title, style: BldrAuthTextV2.title),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!, style: BldrAuthTextV2.subtitle),
        ],
      ],
    );
  }
}

/// Campo de autenticação: rótulo em caixa alta + `TextField` que desenha a
/// própria moldura (camada única). Senha ganha o botão de visibilidade.
class BldrAuthField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? errorText;
  final String? helperText;
  final bool password;
  final String? suffixText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool enabled;
  final String? showPasswordLabel;
  final String? hidePasswordLabel;

  const BldrAuthField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.errorText,
    this.helperText,
    this.password = false,
    this.suffixText,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.enabled = true,
    this.showPasswordLabel,
    this.hidePasswordLabel,
  });

  @override
  State<BldrAuthField> createState() => _BldrAuthFieldState();
}

class _BldrAuthFieldState extends State<BldrAuthField> {
  bool _obscure = true;

  OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(BldrAuthV2.fieldRadius),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final idle =
        hasError ? BldrAuthColorsV2.danger : BldrAuthColorsV2.fieldBorder;
    final focus = hasError ? BldrAuthColorsV2.danger : BldrColorsV2.gold;

    Widget? suffix;
    if (widget.password) {
      suffix = IconButton(
        tooltip: _obscure ? widget.showPasswordLabel : widget.hidePasswordLabel,
        onPressed: () => setState(() => _obscure = !_obscure),
        icon: Icon(_obscure ? TablerIcons.eye : TablerIcons.eye_off,
            size: 18, color: BldrAuthColorsV2.suffix),
      );
    } else if (widget.suffixText != null) {
      suffix = Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Text(widget.suffixText!,
            style: BldrAuthTextV2.hint.copyWith(
                color: BldrAuthColorsV2.suffix, fontWeight: FontWeight.w500)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label.toUpperCase(), style: BldrAuthTextV2.label),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: BldrAuthV2.fieldHeight),
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            obscureText: widget.password && _obscure,
            autocorrect: false,
            enableSuggestions: !widget.password,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            autofillHints: widget.autofillHints,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            inputFormatters: widget.inputFormatters,
            style: BldrAuthTextV2.field,
            cursorColor: BldrColorsV2.gold,
            decoration: InputDecoration(
              isDense: true,
              hintText: widget.hint,
              hintStyle: BldrAuthTextV2.hint,
              filled: true,
              fillColor: BldrAuthColorsV2.fieldBg,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 15, vertical: 17),
              suffixIcon: suffix,
              suffixIconConstraints:
                  const BoxConstraints(minWidth: 44, minHeight: 44),
              border: _border(idle),
              enabledBorder: _border(idle),
              disabledBorder: _border(BldrAuthColorsV2.fieldBorder),
              focusedBorder: _border(focus),
              errorBorder: _border(BldrAuthColorsV2.danger),
              focusedErrorBorder: _border(BldrAuthColorsV2.danger),
            ),
          ),
        ),
        if (widget.errorText != null || widget.helperText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              widget.errorText ?? widget.helperText!,
              style: hasError ? BldrAuthTextV2.error : BldrAuthTextV2.helper,
            ),
          ),
      ],
    );
  }
}

/// CTA principal: borda dourada, altura 56, raio 18. Com [loading] mostra
/// um indicador pequeno e ignora toques (sem envio duplicado).
class BldrAuthCta extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  const BldrAuthCta(
      {super.key, required this.label, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(BldrAuthV2.ctaRadius),
          child: Container(
            constraints:
                const BoxConstraints(minHeight: BldrAuthV2.ctaHeight),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(BldrAuthV2.ctaRadius),
              border: Border.all(
                  color: onPressed == null
                      ? BldrColorsV2.gold.withValues(alpha: 0.4)
                      : BldrColorsV2.gold),
            ),
            child: loading
                ? const SizedBox(
                    key: ValueKey('auth-cta-loading'),
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: BldrColorsV2.gold),
                  )
                : Text(label.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BldrAuthTextV2.cta),
          ),
        ),
      ),
    );
  }
}

/// "Pergunta? Ação" centralizado (ex.: "Ainda não tem uma conta? Criar
/// conta"). A ação tem área de toque de 44 px.
class BldrAuthLinkRow extends StatelessWidget {
  final String? prefix;
  final String action;
  final VoidCallback? onTap;
  final bool gold;
  const BldrAuthLinkRow({
    super.key,
    this.prefix,
    required this.action,
    this.onTap,
    this.gold = false,
  });

  @override
  Widget build(BuildContext context) {
    final prefixStyle = gold ? BldrAuthTextV2.link : BldrAuthTextV2.linkMuted;
    final actionStyle = gold
        ? BldrAuthTextV2.link
        : (onTap == null
            ? BldrAuthTextV2.linkMuted
            : BldrAuthTextV2.linkMuted
                .copyWith(color: BldrAuthColorsV2.title));
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (prefix != null) Text('$prefix ', style: prefixStyle),
        Semantics(
          button: onTap != null,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Center(
                  widthFactor: 1,
                  child: Text(action,
                      style: gold || onTap == null
                          ? actionStyle
                          : actionStyle.copyWith(
                              color: prefix == null
                                  ? BldrAuthColorsV2.title
                                  : BldrAuthColorsV2.link)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Separador "ou" entre os logins sociais e o formulário. As linhas são o
/// divider oficial.
class BldrAuthOrDivider extends StatelessWidget {
  final String label;
  const BldrAuthOrDivider({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: BldrOfficialDivider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(label, style: BldrAuthTextV2.divider),
        ),
        const Expanded(child: BldrOfficialDivider()),
      ],
    );
  }
}

/// Requisito de senha exibido como "✓ texto".
class BldrAuthRequirement {
  final String label;
  final bool met;
  const BldrAuthRequirement(this.label, this.met);
}

/// Linha de requisitos de senha (✓ em verde quando atendido).
class BldrAuthRequirements extends StatelessWidget {
  final List<BldrAuthRequirement> items;
  const BldrAuthRequirements({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 4,
      children: [
        for (final r in items)
          Semantics(
            label: r.label,
            checked: r.met,
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(TablerIcons.check,
                    size: 12,
                    color: r.met
                        ? BldrAuthColorsV2.ok
                        : BldrAuthColorsV2.requirement),
                const SizedBox(width: 4),
                Text(r.label,
                    style: BldrAuthTextV2.requirement.copyWith(
                        color: r.met
                            ? BldrAuthColorsV2.title
                            : BldrAuthColorsV2.requirement)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Seis caixas de código (Pinput): colar o código inteiro, autofill de
/// código único (iOS/Android) e teclado numérico.
class BldrAuthOtpField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final bool hasError;
  final bool enabled;
  final int length;

  const BldrAuthOtpField({
    super.key,
    required this.controller,
    this.focusNode,
    this.onCompleted,
    this.onChanged,
    this.hasError = false,
    this.enabled = true,
    this.length = 6,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      const gap = 8.0;
      final size = ((c.maxWidth - gap * (length - 1)) / length)
          .clamp(40.0, BldrAuthV2.otpBox + 4);
      PinTheme theme(Color border) => PinTheme(
            width: size,
            height: size,
            textStyle: BldrAuthTextV2.otpDigit,
            decoration: BoxDecoration(
              color: BldrAuthColorsV2.fieldBg,
              borderRadius: BorderRadius.circular(BldrAuthV2.otpRadius),
              border: Border.all(color: border),
            ),
          );
      final idle =
          hasError ? BldrAuthColorsV2.danger : BldrAuthColorsV2.fieldBorder;
      return Pinput(
        controller: controller,
        focusNode: focusNode,
        length: length,
        enabled: enabled,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        autofillHints: const [AutofillHints.oneTimeCode],
        separatorBuilder: (_) => const SizedBox(width: gap),
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        defaultPinTheme: theme(idle),
        focusedPinTheme:
            theme(hasError ? BldrAuthColorsV2.danger : BldrColorsV2.gold),
        submittedPinTheme: theme(idle),
        errorPinTheme: theme(BldrAuthColorsV2.danger),
        forceErrorState: hasError,
        onCompleted: onCompleted,
        onChanged: onChanged,
      );
    });
  }
}

/// "Não recebeu? Reenviar código" + "Reenviar em 00:42". A contagem começa
/// ao montar e a cada reenvio bem-sucedido.
class BldrAuthResend extends StatefulWidget {
  final String prompt;
  final String action;
  final String Function(String mmss) countdownLabel;
  final Future<bool> Function() onResend;
  final int cooldownSeconds;

  const BldrAuthResend({
    super.key,
    required this.prompt,
    required this.action,
    required this.countdownLabel,
    required this.onResend,
    this.cooldownSeconds = 60,
  });

  @override
  State<BldrAuthResend> createState() => _BldrAuthResendState();
}

class _BldrAuthResendState extends State<BldrAuthResend> {
  Timer? _timer;
  int _left = 0;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    setState(() => _left = widget.cooldownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left = _left > 0 ? _left - 1 : 0);
      if (_left == 0) t.cancel();
    });
  }

  Future<void> _resend() async {
    if (_sending || _left > 0) return;
    setState(() => _sending = true);
    final ok = await widget.onResend();
    if (!mounted) return;
    setState(() => _sending = false);
    if (ok) _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_left ~/ 60).toString().padLeft(2, '0');
    final ss = (_left % 60).toString().padLeft(2, '0');
    final waiting = _left > 0 || _sending;
    return Column(
      children: [
        BldrAuthLinkRow(
          prefix: widget.prompt,
          action: widget.action,
          onTap: waiting ? null : _resend,
        ),
        if (_left > 0)
          Text(widget.countdownLabel('$mm:$ss'),
              key: const ValueKey('auth-resend-countdown'),
              style: BldrAuthTextV2.helper),
      ],
    );
  }
}

/// Botão "Continuar com a Apple" — botão oficial do pacote
/// `sign_in_with_apple` (logo e proporções da Apple), estilo preto com
/// contorno cinza, como no frame.
class BldrAppleSignInButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const BldrAppleSignInButton(
      {super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: IgnorePointer(
        ignoring: onPressed == null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: BldrAuthColorsV2.appleBorder),
          ),
          child: SignInWithAppleButton(
            text: label,
            height: BldrAuthV2.socialHeight,
            style: SignInWithAppleButtonStyle.black,
            borderRadius: const BorderRadius.all(Radius.circular(12)),
            onPressed: onPressed ?? () {},
          ),
        ),
      ),
    );
  }
}

/// Botão "Fazer login com o Google" no formato oficial (azul #4285F4 com o
/// "G" num quadro branco), como no frame.
class BldrGoogleSignInButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const BldrGoogleSignInButton(
      {super.key, required this.label, this.onPressed});

  static const logo = 'assets/images/google_logo.png';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Material(
          color: BldrAuthColorsV2.googleBlue,
          child: InkWell(
            onTap: onPressed,
            child: Container(
              height: BldrAuthV2.socialHeight,
              decoration: BoxDecoration(
                  border: Border.all(
                      color: BldrAuthColorsV2.googleBlue, width: 1.5)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: BldrAuthV2.socialHeight - 3,
                    color: BldrAuthColorsV2.googleWhite,
                    alignment: Alignment.center,
                    child: Image.asset(logo, width: 24, height: 24),
                  ),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BldrAuthTextV2.google),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Texto legal com "Termos de Uso" e "Política de Privacidade" tocáveis.
class BldrAuthLegalText extends StatelessWidget {
  final String prefix;
  final String terms;
  final String middle;
  final String privacy;
  final String suffix;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;
  final WrapAlignment alignment;

  const BldrAuthLegalText({
    super.key,
    required this.prefix,
    required this.terms,
    required this.middle,
    required this.privacy,
    required this.suffix,
    required this.onTerms,
    required this.onPrivacy,
    this.alignment = WrapAlignment.center,
  });

  Widget _link(String text, VoidCallback onTap) => Semantics(
        link: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(text,
                  style: BldrAuthTextV2.legal.copyWith(
                      color: BldrAuthColorsV2.label,
                      decoration: TextDecoration.underline,
                      decorationColor: BldrAuthColorsV2.label)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: alignment,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('$prefix ', style: BldrAuthTextV2.legal),
        _link(terms, onTerms),
        Text(' $middle ', style: BldrAuthTextV2.legal),
        _link(privacy, onPrivacy),
        if (suffix.isNotEmpty) Text(suffix, style: BldrAuthTextV2.legal),
      ],
    );
  }
}
