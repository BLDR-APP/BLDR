import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_input_decoration.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_v2.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Asset oficial do mascote do HAVOK.
const kHavokV2MascotAsset = 'assets/images/havok_v2/havok_mascot.png';

/// Componentes do HAVOK v2 (Figma 3Vqg68S8823k08VXwRuQMT — 63:29, 63:140,
/// 63:261, 63:418). CTA sempre transparente com borda 1 px dourada, pílula e
/// texto dourado (regra de botões do HAVOK v2).
typedef _C = BldrHavokChatColorsV2;

TextStyle _t(double s, FontWeight w, Color c, {double? ls}) =>
    BldrTextV2.scale(s, w, c, letterSpacing: ls);

/// CTA oficial do HAVOK v2: transparente, borda 1 px #D4AF37, pílula.
class HavokV2OutlineCta extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool busy;
  final bool uppercase;
  final double height;
  const HavokV2OutlineCta({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.busy = false,
    this.uppercase = true,
    this.height = 46,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !busy;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled || busy ? 1 : 0.5,
        child: Material(
          color: Colors.transparent,
          shape: const StadiumBorder(
              side: BorderSide(color: BldrColorsV2.gold, width: 1)),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: enabled ? onTap : null,
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: Center(
                child: busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 1.6, color: BldrColorsV2.gold))
                    : Row(mainAxisSize: MainAxisSize.min, children: [
                        if (icon != null) ...[
                          Icon(icon, size: 16, color: BldrColorsV2.gold),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(uppercase ? label.toUpperCase() : label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _t(
                                  uppercase ? BldrTextV2.s13 : BldrTextV2.s15,
                                  FontWeight.w700,
                                  BldrColorsV2.gold,
                                  ls: uppercase ? 0.8 : 0)),
                        ),
                      ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HavokV2HeaderButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  const HavokV2HeaderButton(
      {super.key, required this.icon, required this.tooltip, this.onTap});

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          label: tooltip,
          child: Material(
            color: _C.headerBtnBg,
            shape: const CircleBorder(
                side: BorderSide(color: _C.headerBtnBorder, width: 1)),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox(
                width: 38,
                height: 38,
                child: Icon(icon,
                    size: 19,
                    color: onTap == null
                        ? _C.composerIcon.withValues(alpha: 0.4)
                        : BldrColorsV2.gold),
              ),
            ),
          ),
        ),
      );
}

/// Cabeçalho: "HAVOK", status de contexto, Nova conversa e Memória.
class HavokV2Header extends StatelessWidget {
  final String status;
  final String newChatLabel;
  final String memoryLabel;
  final VoidCallback? onNewChat;
  final VoidCallback onMemory;

  /// Pensando (56:22): ponto e texto dourados.
  final bool busy;
  const HavokV2Header({
    super.key,
    this.busy = false,
    required this.status,
    required this.newChatLabel,
    required this.memoryLabel,
    required this.onNewChat,
    required this.onMemory,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('HAVOK',
                      style: _t(BldrTextV2.s24, FontWeight.w800,
                          BldrColorsV2.textWhite,
                          ls: 0.5)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                          color: busy ? BldrColorsV2.gold : _C.statusDot,
                          shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _t(BldrTextV2.s12, FontWeight.w500,
                              busy ? _C.thinkingText : _C.statusText)),
                    ),
                  ]),
                ],
              ),
            ),
            HavokV2HeaderButton(
                icon: TablerIcons.message_plus,
                tooltip: newChatLabel,
                onTap: onNewChat),
            const SizedBox(width: 8),
            HavokV2HeaderButton(
                icon: TablerIcons.brain, tooltip: memoryLabel, onTap: onMemory),
          ]),
          const SizedBox(height: 16),
          const BldrOfficialDivider(),
        ],
      );
}

/// Mascote oficial 80 px com brilho dourado e orbe (assets do Figma 63:61).
class HavokV2Mascot extends StatelessWidget {
  final double size;

  /// Brilho externo (hero 80 px). Mini mascote de 34 px (53:285) não tem.
  final bool glow;
  const HavokV2Mascot({super.key, this.size = 80, this.glow = true});

  @override
  Widget build(BuildContext context) {
    final glow = size * 116 / 80;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, children: [
        if (this.glow)
          Positioned(
            left: -(glow - size) / 2,
            top: -(glow - size) / 2,
            child: SvgPicture.asset('assets/images/havok_v2/havok_glow.svg',
                width: glow, height: glow),
          ),
        SvgPicture.asset('assets/images/havok_v2/havok_orb.svg',
            width: size, height: size),
        Positioned(
          left: size * 4 / 80,
          top: size * 4 / 80,
          child: Image.asset(kHavokV2MascotAsset,
              excludeFromSemantics: true,
              width: size * 72 / 80,
              height: size * 72 / 80,
              fit: BoxFit.contain),
        ),
      ]),
    );
  }
}

class HavokV2Hero extends StatelessWidget {
  final String title;
  final String subtitle;
  const HavokV2Hero({super.key, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(children: [
          const HavokV2Mascot(),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center,
              style:
                  _t(BldrTextV2.s24, FontWeight.w700, BldrColorsV2.textWhite)),
          const SizedBox(height: 6),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: _t(BldrTextV2.s13, FontWeight.w400, _C.heroSub)),
        ]),
      );
}

/// Item do Live Context Card.
class HavokV2ContextMetric {
  final String label;
  final String value;
  final bool highlight;
  const HavokV2ContextMetric(this.label, this.value, {this.highlight = false});
}

class HavokV2ContextCard extends StatelessWidget {
  final List<HavokV2ContextMetric> metrics;
  const HavokV2ContextCard({super.key, required this.metrics});

  @override
  Widget build(BuildContext context) {
    // Colunas com a mesma largura (flex 1) e divisores sobrepostos em
    // posições exatas (1/n, 2/n…): o divisor não rouba largura de nenhuma
    // coluna e a do meio fica centralizada.
    final n = metrics.length;
    final children = <Widget>[];
    for (var i = 0; i < n; i++) {
      final m = metrics[i];
      children.add(Expanded(
        flex: 1,
        key: ValueKey('havok-ctx-col-$i'),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(m.label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(BldrTextV2.s11, FontWeight.w600, _C.contextLabel,
                  ls: 0.6)),
          const SizedBox(height: 3),
          Text(m.value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _t(BldrTextV2.s15, FontWeight.w700,
                  m.highlight ? _C.contextHighlight : BldrColorsV2.textWhite)),
        ]),
      ));
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
      decoration: BoxDecoration(
        color: _C.contextBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _C.contextBorder),
      ),
      child: Stack(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: children),
        for (var i = 1; i < n; i++)
          Positioned.fill(
            child: Align(
              alignment: Alignment(-1 + 2 * i / n, 0),
              child: Container(
                  key: ValueKey('havok-ctx-sep-$i'),
                  width: 1,
                  height: 28,
                  color: _C.contextSep),
            ),
          ),
      ]),
    );
  }
}

class HavokV2SectionLabel extends StatelessWidget {
  final String text;
  const HavokV2SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
      style: _t(BldrTextV2.s11, FontWeight.w700, _C.sectionLabel, ls: 1.2));
}

class HavokV2PromptCard extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool active;
  final VoidCallback? onTap;
  const HavokV2PromptCard({
    super.key,
    required this.icon,
    required this.text,
    this.active = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: active ? _C.promptActiveBg : _C.promptBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
              color: active ? _C.promptActiveBorder : _C.promptBorder,
              width: active ? 1.2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    color: _C.promptIconBg,
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 18, color: BldrColorsV2.gold),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _t(BldrTextV2.s15, FontWeight.w500, _C.promptText)),
              ),
              const SizedBox(width: 8),
              const Icon(TablerIcons.chevron_right,
                  size: 16, color: _C.chevron),
            ]),
          ),
        ),
      );
}

/// "Plano grátis · n/3 mensagens restantes hoje" + "BLDR CLUB →".
class HavokV2FreeCounter extends StatelessWidget {
  final String text;
  final String ctaLabel;
  final VoidCallback onCta;
  const HavokV2FreeCounter(
      {super.key,
      required this.text,
      required this.ctaLabel,
      required this.onCta});

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 28),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
        decoration: BoxDecoration(
          color: _C.counterBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _C.counterBorder),
        ),
        child: Row(children: [
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _t(BldrTextV2.s11, FontWeight.w500, _C.counterText)),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onCta,
            behavior: HitTestBehavior.opaque,
            child: Text(ctaLabel,
                style: _t(BldrTextV2.s11, FontWeight.w700, BldrColorsV2.gold,
                    ls: 0.4)),
          ),
        ]),
      );
}

/// Composer: câmera, campo, microfone (speech_to_text) e enviar.
class HavokV2Composer extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String cameraLabel;
  final String micLabel;
  final String sendLabel;
  final bool listening;
  final bool enabled;
  final bool canSend;
  final Uint8List? attachment;
  final VoidCallback? onRemoveAttachment;
  final VoidCallback? onCamera;
  final VoidCallback? onMic;
  final VoidCallback? onSend;

  /// Pensando/Digitando (56:22, 56:131): troca o envio por "Parar".
  final VoidCallback? onStop;
  final String? stopLabel;
  const HavokV2Composer({
    this.onStop,
    this.stopLabel,
    super.key,
    required this.controller,
    required this.hint,
    required this.cameraLabel,
    required this.micLabel,
    required this.sendLabel,
    required this.onCamera,
    required this.onMic,
    required this.onSend,
    this.listening = false,
    this.enabled = true,
    this.canSend = true,
    this.attachment,
    this.onRemoveAttachment,
  });

  Widget _icon(IconData icon, String label, VoidCallback? onTap,
          {Color? color}) =>
      Semantics(
        button: true,
        label: label,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? onTap : null,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 19, color: color ?? _C.composerIcon),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (attachment != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 6),
              child: Stack(clipBehavior: Clip.none, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(attachment!,
                      width: 64, height: 64, fit: BoxFit.cover),
                ),
                Positioned(
                  right: -8,
                  top: -8,
                  child: GestureDetector(
                    onTap: onRemoveAttachment,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: _C.composerBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: _C.composerBorder),
                      ),
                      child: const Icon(TablerIcons.x,
                          size: 12, color: _C.composerIcon),
                    ),
                  ),
                ),
              ]),
            ),
          Container(
            constraints: const BoxConstraints(minHeight: 54),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: ShapeDecoration(
              color: _C.composerBg,
              shape: StadiumBorder(
                  side: BorderSide(
                      color:
                          listening ? BldrColorsV2.gold : _C.composerBorder)),
            ),
            child: Row(children: [
              _icon(TablerIcons.camera, cameraLabel, onCamera),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend?.call(),
                  cursorColor: BldrColorsV2.gold,
                  style: _t(BldrTextV2.s15, FontWeight.w400, _C.promptText),
                  decoration: BldrInputDecoration.bare(InputDecoration(
                    isDense: true,
                    hintText: hint,
                    hintStyle: _t(BldrTextV2.s15, FontWeight.w400, _C.hint),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  )),
                ),
              ),
              _icon(
                  listening
                      ? TablerIcons.player_stop_filled
                      : TablerIcons.microphone,
                  micLabel,
                  onMic,
                  color: listening ? _C.recording : null),
              const SizedBox(width: 6),
              // Ícone de envio (não é CTA de texto): círculo dourado do
              // mockup 63:115.
              if (onStop != null)
                Semantics(
                  button: true,
                  label: stopLabel,
                  child: GestureDetector(
                    key: const ValueKey('havok-stop'),
                    behavior: HitTestBehavior.opaque,
                    onTap: onStop,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: _C.stopBg,
                        shape: BoxShape.circle,
                        border: Border.all(color: _C.stopBorder, width: 1.2),
                      ),
                      child: const Icon(TablerIcons.player_stop,
                          size: 17, color: BldrColorsV2.gold),
                    ),
                  ),
                )
              else
                Semantics(
                  button: true,
                  label: sendLabel,
                  child: GestureDetector(
                    onTap: enabled && canSend ? onSend : null,
                    child: Opacity(
                      opacity: enabled && canSend ? 1 : 0.4,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                            color: BldrColorsV2.gold, shape: BoxShape.circle),
                        child: const Icon(TablerIcons.arrow_up,
                            size: 19, color: BldrHavokChatColorsV2.sheetBg),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ],
      );
}

class HavokV2UserBubble extends StatelessWidget {
  final String text;
  final Uint8List? image;
  const HavokV2UserBubble({super.key, required this.text, this.image});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(left: 48, top: 6, bottom: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: _C.userBubbleBg,
            border: Border.all(color: _C.userBubbleBorder),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
              bottomRight: Radius.circular(6),
              bottomLeft: Radius.circular(20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (image != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(image!,
                      width: 160, height: 160, fit: BoxFit.cover),
                ),
                if (text.isNotEmpty) const SizedBox(height: 8),
              ],
              if (text.isNotEmpty)
                Text(text,
                    style: _t(BldrTextV2.s15, FontWeight.w400,
                        BldrColorsV2.textWhite)),
            ],
          ),
        ),
      );
}

/// Textos do card de receita (vindos do .arb).
class HavokV2RecipeLabels {
  final String badgePrefix;
  final String kcal;
  final String protein;
  final String carbs;
  final String fat;
  final String register;
  final String? loggedIn;
  const HavokV2RecipeLabels({
    required this.badgePrefix,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.register,
    this.loggedIn,
  });
}

class HavokV2RecipeCard extends StatelessWidget {
  final HavokRecipe recipe;
  final HavokV2RecipeLabels labels;
  final VoidCallback? onRegister;
  const HavokV2RecipeCard({
    super.key,
    required this.recipe,
    required this.labels,
    required this.onRegister,
  });

  String _n(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  Widget _macro(String value, String label, {bool kcal = false}) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: kcal ? _C.macroKcalBg : _C.macroBg,
            borderRadius: BorderRadius.circular(12),
            border: kcal ? Border.all(color: _C.macroKcalBorder) : null,
          ),
          child: Column(children: [
            Text(value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _t(BldrTextV2.s15, FontWeight.w700,
                    kcal ? _C.contextHighlight : BldrColorsV2.textWhite)),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _t(BldrTextV2.s11, FontWeight.w500, _C.macroLabel)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final badge = recipe.badge == null || recipe.badge!.trim().isEmpty
        ? labels.badgePrefix
        : '${labels.badgePrefix} • ${recipe.badge}';
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.recipeBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _C.recipeBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(TablerIcons.tools_kitchen_2,
                size: 14, color: BldrColorsV2.gold),
            const SizedBox(width: 6),
            Expanded(
              child: Text(badge.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _t(BldrTextV2.s11, FontWeight.w700, BldrColorsV2.gold,
                      ls: 0.8)),
            ),
          ]),
          const SizedBox(height: 10),
          Text(recipe.title,
              style:
                  _t(BldrTextV2.s17, FontWeight.w700, BldrColorsV2.textWhite)),
          const SizedBox(height: 12),
          Row(children: [
            _macro(_n(recipe.kcal), labels.kcal, kcal: true),
            const SizedBox(width: 6),
            _macro('${_n(recipe.protein)}g', labels.protein),
            const SizedBox(width: 6),
            _macro('${_n(recipe.carbs)}g', labels.carbs),
            const SizedBox(width: 6),
            _macro('${_n(recipe.fat)}g', labels.fat),
          ]),
          if (recipe.ingredients.isNotEmpty) ...[
            const SizedBox(height: 14),
            const BldrOfficialDivider(),
            const SizedBox(height: 12),
            for (final i in recipe.ingredients)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6, right: 8),
                      child: Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                            color: BldrColorsV2.gold, shape: BoxShape.circle),
                      ),
                    ),
                    Expanded(
                      child: Text(
                          i.grams == null
                              ? i.name
                              : '${i.name} · ${_n(i.grams!)}g',
                          style: _t(
                              BldrTextV2.s13, FontWeight.w400, _C.ingredient)),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 14),
          if (labels.loggedIn != null)
            Container(
              height: 46,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _C.loggedBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _C.loggedBorder),
              ),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(TablerIcons.check,
                    size: 16, color: BldrColorsV2.gold),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(labels.loggedIn!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _t(
                          BldrTextV2.s13, FontWeight.w600, BldrColorsV2.gold)),
                ),
              ]),
            )
          else
            HavokV2OutlineCta(
              label: labels.register,
              icon: TablerIcons.notebook,
              onTap: onRegister,
            ),
        ],
      ),
    );
  }
}

/// Card que substitui o composer ao atingir 3/3 (frame 63:418).
class HavokV2LimitCard extends StatelessWidget {
  final String title;
  final String body;
  final String cta;
  final VoidCallback onCta;
  const HavokV2LimitCard({
    super.key,
    required this.title,
    required this.body,
    required this.cta,
    required this.onCta,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _C.limitBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _C.limitBorder, width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const Icon(TablerIcons.lock, size: 18, color: BldrColorsV2.gold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title,
                    style: _t(BldrTextV2.s15, FontWeight.w700,
                        BldrColorsV2.textWhite)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(body,
                style: _t(BldrTextV2.s13, FontWeight.w400, _C.limitBody)),
            const SizedBox(height: 14),
            HavokV2OutlineCta(label: cta, onTap: onCta),
          ],
        ),
      );
}

/// Tile do sheet "Em qual refeição registrar?" (frame 63:261).
class HavokV2MealTile extends StatelessWidget {
  final String label;
  final String? hours;
  final bool selected;
  final String? suggestedLabel;
  final VoidCallback onTap;
  const HavokV2MealTile({
    super.key,
    required this.label,
    required this.hours,
    required this.selected,
    required this.onTap,
    this.suggestedLabel,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: selected ? _C.mealTileSelBg : _C.mealTileBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
                color: selected ? _C.mealTileSelBorder : _C.mealTileBorder,
                width: selected ? 1.5 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _t(
                              BldrTextV2.s13,
                              FontWeight.w700,
                              selected
                                  ? BldrColorsV2.gold
                                  : BldrColorsV2.textWhite)),
                      if ((selected ? suggestedLabel : hours) != null) ...[
                        const SizedBox(height: 2),
                        Text((selected ? suggestedLabel : hours)!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _t(
                                BldrTextV2.s11,
                                FontWeight.w500,
                                selected
                                    ? BldrColorsV2.gold
                                    : _C.mealTileHours)),
                      ],
                    ],
                  ),
                ),
                if (selected)
                  const Icon(TablerIcons.circle_check_filled,
                      size: 18, color: BldrColorsV2.gold),
              ]),
            ),
          ),
        ),
      );
}

// ── Pensando (56:22) / Digitando (56:131) ──────────────────────────────────

/// Três pontos dourados pulsando (camada "Typing Dots", 23 × 5).
class HavokV2TypingDots extends StatefulWidget {
  const HavokV2TypingDots({super.key});
  @override
  State<HavokV2TypingDots> createState() => _HavokV2TypingDotsState();
}

class _HavokV2TypingDotsState extends State<HavokV2TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: BldrColorsV2.gold.withValues(
                    alpha: 0.25 +
                        0.75 *
                            (1 -
                                ((_c.value * 3 - i) % 3)
                                    .clamp(0, 1)
                                    .toDouble())),
              ),
            ),
          ],
        ]),
      );
}

/// Cabeçalho único das respostas (56:22, 56:131, 69:44): badge 30 px com o
/// mascote + "HAVOK" + estado dourado com pontos (Pensando/Digitando) ou
/// horário cinza ("· Agora") na resposta finalizada.
class HavokV2AgentHeader extends StatelessWidget {
  final String? state;
  final String? time;
  const HavokV2AgentHeader({super.key, this.state, this.time});

  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: _C.badgeBg,
            shape: BoxShape.circle,
            border: Border.all(color: _C.badgeBorder),
          ),
          padding: const EdgeInsets.all(2),
          child: Image.asset(kHavokV2MascotAsset,
              fit: BoxFit.contain, excludeFromSemantics: true),
        ),
        const SizedBox(width: 10),
        Text('HAVOK',
            style: _t(BldrTextV2.s13, FontWeight.w600, BldrColorsV2.gold)),
        const SizedBox(width: 8),
        Text('·', style: _t(BldrTextV2.s13, FontWeight.w500, _C.agentSep)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(state ?? time ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: state != null
                  ? _t(BldrTextV2.s13, FontWeight.w500, _C.thinkingText)
                  : _t(BldrTextV2.s12, FontWeight.w400, _C.metaText)),
        ),
        if (state != null) ...[
          const SizedBox(width: 10),
          const HavokV2TypingDots(),
        ],
      ]);
}

/// Texto da resposta finalizada, sem bolha, largura total (69:44).
TextStyle havokV2AnswerStyle() =>
    _t(BldrTextV2.s15, FontWeight.w400, _C.answerText)
        .copyWith(height: 22 / 14.5);

/// Um card de resumo (69:98 / 69:106).
class HavokV2InsightData {
  final IconData icon;
  final String label;
  final String value;
  final String? delta;
  final String? period;
  final bool highlight;
  const HavokV2InsightData({
    required this.icon,
    required this.label,
    required this.value,
    this.delta,
    this.period,
    this.highlight = false,
  });
}

class HavokV2InsightCard extends StatelessWidget {
  final HavokV2InsightData data;
  const HavokV2InsightCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: _C.insightBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.insightBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(data.icon, size: 14, color: _C.insightLabel),
            const SizedBox(width: 6),
            Expanded(
              child: Text(data.label.toUpperCase(),
                  style: _t(BldrTextV2.s11, FontWeight.w600, _C.insightLabel,
                      ls: 0.6)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(data.value,
              style: _t(BldrTextV2.s15, FontWeight.w700,
                  data.highlight ? BldrColorsV2.gold : _C.answerText)),
          if (data.delta != null) ...[
            const SizedBox(height: 3),
            Text(data.delta!,
                style: _t(BldrTextV2.s12, FontWeight.w400, _C.insightSub)),
          ],
          if (data.period != null) ...[
            const SizedBox(height: 3),
            Text(data.period!,
                style: _t(BldrTextV2.s12, FontWeight.w400, _C.insightSub)),
          ],
        ]),
      );
}

/// Pares 50/50 com gap 10 e altura igual na linha; ímpar final ocupa a
/// largura toda.
class HavokV2InsightGrid extends StatelessWidget {
  final List<HavokV2InsightData> items;
  const HavokV2InsightGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: 10));
      rows.add(i + 1 < items.length
          ? IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: HavokV2InsightCard(data: items[i])),
                    const SizedBox(width: 10),
                    Expanded(child: HavokV2InsightCard(data: items[i + 1])),
                  ]),
            )
          : HavokV2InsightCard(data: items[i]));
    }
    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

/// Botão "CONTINUAR CONVERSA" (69:171).
class HavokV2ContinueButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  const HavokV2ContinueButton(
      {super.key, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: _C.continueBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: _C.continueBorder),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 13, 14, 13),
            child: Row(children: [
              Expanded(
                child: Text(text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: _t(BldrTextV2.s13, FontWeight.w400, _C.answerText)
                        .copyWith(height: 19 / 13.5)),
              ),
              const SizedBox(width: 10),
              const Icon(TablerIcons.arrow_up_right,
                  size: 16, color: BldrColorsV2.gold),
            ]),
          ),
        ),
      );
}

/// Um sinal real do usuário cruzado pelo HAVOK (ex.: "Treinos desta
/// semana · 3 de 4"). Só entra na lista se o dado existir.
class HavokV2Signal {
  final String label;
  final String? value;
  const HavokV2Signal(this.label, [this.value]);
}

/// Card "CRUZANDO SEU CONTEXTO BLDR" (56:106).
class HavokV2ThinkingCard extends StatelessWidget {
  final String title;
  final List<HavokV2Signal> signals;
  final String activeLabel;
  const HavokV2ThinkingCard({
    super.key,
    required this.title,
    required this.signals,
    required this.activeLabel,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _C.crossBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _C.crossBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  _t(BldrTextV2.s11, FontWeight.w700, _C.crossTitle, ls: 0.9)),
          for (final s in signals) ...[
            const SizedBox(height: 12),
            Row(children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: _C.crossBorder, width: 1.2),
                ),
                child: const Icon(TablerIcons.check,
                    size: 12, color: BldrColorsV2.gold),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(s.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _t(BldrTextV2.s13, FontWeight.w400, _C.crossRow)),
              ),
              if (s.value != null) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(s.value!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style:
                          _t(BldrTextV2.s12, FontWeight.w500, _C.crossValue)),
                ),
              ],
            ]),
          ],
          const SizedBox(height: 12),
          Row(children: [
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _C.crossActive, width: 1.2),
              ),
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                    color: _C.crossActive, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(activeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _t(BldrTextV2.s13, FontWeight.w500, _C.crossActive)),
            ),
          ]),
        ]),
      );
}

/// Linhas suaves de carregamento (56:125 / 56:216).
class HavokV2ShimmerBars extends StatelessWidget {
  final List<double> widths; // frações da largura
  final bool gold;
  final double height;
  const HavokV2ShimmerBars(
      {super.key,
      this.widths = const [0.9, 0.78, 0.54],
      this.gold = true,
      this.height = 10});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < widths.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            FractionallySizedBox(
              widthFactor: widths[i],
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(height / 2),
                  gradient: LinearGradient(
                    stops: const [0, 0.55, 1],
                    colors: gold && i == 0
                        ? const [
                            _C.shimmerGold,
                            _C.shimmerGoldMid,
                            _C.shimmerEnd
                          ]
                        : const [
                            _C.shimmerWhite,
                            _C.shimmerWhiteMid,
                            _C.shimmerEnd
                          ],
                  ),
                ),
              ),
            ),
          ],
        ],
      );
}

/// Selo "Contexto analisado · …" (56:209).
class HavokV2ContextPill extends StatelessWidget {
  final String text;
  const HavokV2ContextPill({super.key, required this.text});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
        decoration: ShapeDecoration(
          color: _C.pillBg,
          shape: const StadiumBorder(side: BorderSide(color: _C.pillBorder)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
                color: BldrColorsV2.gold, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _t(BldrTextV2.s11, FontWeight.w500, _C.pillText)),
          ),
        ]),
      );
}

/// Texto revelado progressivamente com cursor dourado (56:213).
class HavokV2TypedText extends StatelessWidget {
  final String text;
  final bool cursor;
  const HavokV2TypedText({super.key, required this.text, this.cursor = true});

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(children: [
          TextSpan(text: text),
          if (cursor)
            TextSpan(
                text: ' |',
                style: _t(BldrTextV2.s15, FontWeight.w700, BldrColorsV2.gold)),
        ]),
        style: havokV2AnswerStyle(),
      );
}

/// "PREPARANDO RESUMO E SUGESTÃO" (56:214).
class HavokV2PreparingCard extends StatelessWidget {
  final String title;
  const HavokV2PreparingCard({super.key, required this.title});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: _C.preparingBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _C.preparingBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(TablerIcons.sparkles,
                size: 13, color: _C.preparingTitle),
            const SizedBox(width: 6),
            Flexible(
              child: Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _t(BldrTextV2.s11, FontWeight.w700, _C.preparingTitle,
                      ls: 0.9)),
            ),
          ]),
          const SizedBox(height: 10),
          const HavokV2ShimmerBars(
              widths: [0.88, 0.69], gold: false, height: 9),
        ]),
      );
}

// ── Memória (53:274) ───────────────────────────────────────────────────────

/// Botão circular "×" 36 px.
class HavokV2CloseButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const HavokV2CloseButton(
      {super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: _C.memCardBg,
          shape: const CircleBorder(side: BorderSide(color: _C.memCloseBorder)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: const SizedBox(
              width: 36,
              height: 36,
              child: Icon(TablerIcons.x, size: 18, color: _C.memTitle),
            ),
          ),
        ),
      );
}

/// Item de memória: ícone dourado, rótulo, valor e seta (ou lixeira no
/// modo de gerenciamento).
class HavokV2MemoryItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;
  final bool managing;
  final String? deleteLabel;
  const HavokV2MemoryItem({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
    this.managing = false,
    this.deleteLabel,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: _C.memCardBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: _C.memCardBorder),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _C.memIconBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _C.memIconBorder),
                ),
                child: Icon(icon, size: 20, color: BldrColorsV2.gold),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            _t(BldrTextV2.s15, FontWeight.w700, _C.memTitle)),
                    const SizedBox(height: 4),
                    Text(value,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: _t(BldrTextV2.s13, FontWeight.w400, _C.memText)
                            .copyWith(height: 18 / 13)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              managing
                  ? Semantics(
                      button: true,
                      label: deleteLabel,
                      child: const Icon(TablerIcons.trash,
                          size: 18, color: _C.recording))
                  : const Icon(TablerIcons.chevron_right,
                      size: 16, color: _C.memText),
            ]),
          ),
        ),
      );
}

/// Card informativo com ícone "i" (53:344) — também o estado vazio.
class HavokV2InfoCard extends StatelessWidget {
  final String text;
  final IconData icon;
  const HavokV2InfoCard(
      {super.key, required this.text, this.icon = TablerIcons.info_circle});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _C.memInfoBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.memInfoBorder),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: _C.memText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text,
                style: _t(BldrTextV2.s12, FontWeight.w400, _C.memText)
                    .copyWith(height: 18 / 12.5)),
          ),
        ]),
      );
}
