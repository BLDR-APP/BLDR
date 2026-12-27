import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_input_decoration.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_v2.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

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
  const HavokV2OutlineCta({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.busy = false,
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
              height: 46,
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
                          child: Text(label.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _t(BldrTextV2.s13, FontWeight.w700,
                                  BldrColorsV2.gold,
                                  ls: 0.8)),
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
  const HavokV2Header({
    super.key,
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
                      decoration: const BoxDecoration(
                          color: _C.statusDot, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _t(
                              BldrTextV2.s12, FontWeight.w500, _C.statusText)),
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
  const HavokV2Mascot({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) {
    final glow = size * 116 / 80;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(clipBehavior: Clip.none, children: [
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
          child: Image.asset('assets/images/havok_v2/havok_mascot.png',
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
              style: _t(BldrTextV2.s24, FontWeight.w700, BldrColorsV2.textWhite)),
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
    final children = <Widget>[];
    for (var i = 0; i < metrics.length; i++) {
      if (i > 0) {
        children.add(Container(width: 1, height: 28, color: _C.contextSep));
      }
      final m = metrics[i];
      children.add(Expanded(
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
      child: Row(children: children),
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
              const Icon(TablerIcons.chevron_right, size: 16, color: _C.chevron),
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
      {super.key, required this.text, required this.ctaLabel, required this.onCta});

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
  const HavokV2Composer({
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
                      color: listening ? BldrColorsV2.gold : _C.composerBorder)),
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
              style: _t(BldrTextV2.s17, FontWeight.w700, BldrColorsV2.textWhite)),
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
                          i.grams == null ? i.name : '${i.name} · ${_n(i.grams!)}g',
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
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(TablerIcons.check, size: 16, color: BldrColorsV2.gold),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(labels.loggedIn!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _t(BldrTextV2.s13, FontWeight.w600,
                          BldrColorsV2.gold)),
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
            Text(body, style: _t(BldrTextV2.s13, FontWeight.w400, _C.limitBody)),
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
