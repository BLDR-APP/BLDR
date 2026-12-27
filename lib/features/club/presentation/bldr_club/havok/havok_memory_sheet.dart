import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_havok_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_input_decoration.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted_placeholders.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_thread.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_memory_labels.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

typedef _C = BldrHavokChatColorsV2;

/// Abre a Memória do HAVOK (Figma 53:274) como painel escuro sobre o chat.
Future<void> showHavokMemorySheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: BldrSheetV2Colors.scrim,
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * 0.93,
        child: const HavokMemorySheet(),
      ),
    );

/// Ícone Tabler por tema da memória.
IconData havokMemoryIcon(HavokMemory m) =>
    switch (havokMemoryTopic(m.key, m.category)) {
      HavokMemoryTopic.goal => TablerIcons.target,
      HavokMemoryTopic.trainingPreference => TablerIcons.barbell,
      HavokMemoryTopic.routine ||
      HavokMemoryTopic.trainingTime =>
        TablerIcons.moon,
      HavokMemoryTopic.music => TablerIcons.music,
      HavokMemoryTopic.equipment => TablerIcons.barbell,
      HavokMemoryTopic.location => TablerIcons.map_pin,
      HavokMemoryTopic.diet => TablerIcons.salad,
      HavokMemoryTopic.communication => TablerIcons.message_circle,
      HavokMemoryTopic.constraint => TablerIcons.shield_check,
      HavokMemoryTopic.preference ||
      HavokMemoryTopic.other =>
        TablerIcons.sparkles,
    };

/// Memórias explícitas do HAVOK. Mostra só o que o usuário declarou —
/// nunca métricas de desempenho ou saúde.
class HavokMemorySheet extends StatefulWidget {
  const HavokMemorySheet({super.key});

  @override
  State<HavokMemorySheet> createState() => _HavokMemorySheetState();
}

class _HavokMemorySheetState extends State<HavokMemorySheet> {
  bool _loading = true;
  bool _failed = false;
  bool _managing = false;
  List<HavokMemory> _memories = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await getIt<GetHavokMemories>()();
    if (!mounted) return;
    // BL-43: falha de leitura não pode parecer "sem memórias".
    setState(() {
      _failed = result.valueOrNull == null;
      _memories = result.valueOrNull ?? _memories;
      _loading = false;
      if (_memories.isEmpty) _managing = false;
    });
  }

  /// Só recarrega (e confirma) depois da resposta do backend.
  Future<void> _afterWrite(bool ok) async {
    if (!ok && mounted) {
      context.toast
          .error(AppLocalizations.of(context).havok_memory_write_error);
    }
    await _load();
  }

  Future<void> _forget(HavokMemory memory) async {
    final r = await getIt<ForgetHavokMemory>()(memory.id);
    await _afterWrite(r.isSuccess);
  }

  /// Toque no item: ver o valor e escolher Editar ou Esquecer.
  Future<void> _open(HavokMemory memory) async {
    final l = AppLocalizations.of(context);
    final action = await BldrV2Sheet.show<String>(
      context,
      eyebrow: l.havok3_mem_title.toUpperCase(),
      title: havokMemoryLabel(memory, l),
      subtitle: memory.displayValue,
      closeLabel: l.havok3_mem_close,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Builder(
          builder: (ctx) => BldrV2SheetOption(
              icon: TablerIcons.pencil,
              label: l.havok3_mem_edit,
              onTap: () => Navigator.pop(ctx, 'edit')),
        ),
        Builder(
          builder: (ctx) => BldrV2SheetOption(
              icon: TablerIcons.trash,
              label: l.havok3_mem_forget,
              onTap: () => Navigator.pop(ctx, 'forget')),
        ),
      ]),
    );
    if (!mounted) return;
    if (action == 'edit') await _edit(memory);
    if (action == 'forget') await _forget(memory);
  }

  Future<void> _edit(HavokMemory memory) async {
    final l = AppLocalizations.of(context);
    final controller = TextEditingController(text: memory.displayValue);
    final value = await BldrV2Sheet.show<String>(
      context,
      eyebrow: havokMemoryLabel(memory, l).toUpperCase(),
      title: l.havok3_mem_edit_title,
      closeLabel: l.havok3_mem_close,
      child: Builder(
        builder: (ctx) => Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: _C.memCardBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _C.memIconBorder),
            ),
            child: TextField(
              key: const ValueKey('havok-mem-edit-field'),
              controller: controller,
              autofocus: true,
              minLines: 1,
              maxLines: 4,
              cursorColor: BldrColorsV2.gold,
              style: BldrTextV2.scale(
                  BldrTextV2.s15, FontWeight.w400, _C.memTitle),
              decoration: BldrInputDecoration.bare(const InputDecoration()),
            ),
          ),
          const SizedBox(height: 16),
          HavokV2OutlineCta(
            label: l.havok3_mem_save,
            uppercase: false,
            height: 48,
            onTap: () => Navigator.pop(ctx, controller.text.trim()),
          ),
        ]),
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty || value == memory.displayValue) return;
    final r =
        await getIt<UpdateHavokMemory>()(memory, memory.valueWithText(value));
    await _afterWrite(r.isSuccess);
  }

  Future<void> _clearAll() async {
    final l = AppLocalizations.of(context);
    final ok = await BldrV2ConfirmDialog.show(
      context,
      title: l.havok3_mem_clear_title,
      message: l.havok3_mem_clear_body,
      confirmLabel: l.havok3_mem_clear_confirm,
      cancelLabel: l.havok3_cancel,
      destructive: true,
    );
    if (!ok) return;
    final r = await getIt<ClearHavokMemories>()();
    await _afterWrite(r.isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return BldrV2TopEdgePanel(
      color: _C.sheetBg,
      borderColor: _C.sheetBorder,
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: _C.contextSep,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
          child: _header(l),
        ),
        Expanded(child: _body(l)),
        Padding(
          padding: EdgeInsets.fromLTRB(24, 12, 24, bottom + 16),
          child: _footer(l),
        ),
      ]),
    );
  }

  Widget _header(AppLocalizations l) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            const HavokV2Mascot(size: 34, glow: false),
            const SizedBox(width: 10),
            Expanded(
              child: Text(l.havok3_mem_title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BldrTextV2.scale(
                      BldrTextV2.s24, FontWeight.w800, _C.memTitle,
                      letterSpacing: -0.3)),
            ),
            const SizedBox(width: 8),
            HavokV2CloseButton(
                label: l.havok3_mem_close,
                onTap: () => Navigator.maybePop(context)),
          ]),
          const SizedBox(height: 16),
          Text(l.havok3_mem_subtitle,
              style:
                  BldrTextV2.scale(BldrTextV2.s13, FontWeight.w400, _C.memText)
                      .copyWith(height: 19 / 13.5)),
          const SizedBox(height: 16),
          const BldrOfficialDivider(),
        ],
      );

  Widget _body(AppLocalizations l) {
    if (_loading) {
      return const BldrRedacted(
          loading: true,
          child: BldrRedactedRows(
              count: 4,
              leading: BldrRedactedLeading.avatar,
              leadingSize: 40,
              padding: EdgeInsets.all(24),
              scrollable: true));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
      children: [
        Row(children: [
          Expanded(
            child: Text(l.havok3_mem_section,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BldrTextV2.scale(
                    BldrTextV2.s11, FontWeight.w600, _C.memMuted,
                    letterSpacing: 0.9)),
          ),
          const SizedBox(width: 8),
          Text(l.havok3_mem_count(_memories.length),
              key: const ValueKey('havok-mem-count'),
              style: BldrTextV2.scale(
                  BldrTextV2.s11, FontWeight.w500, BldrColorsV2.gold)),
        ]),
        const SizedBox(height: 12),
        if (_failed && _memories.isEmpty)
          _error(l)
        else if (_memories.isEmpty)
          HavokV2InfoCard(
              key: const ValueKey('havok-mem-empty'),
              icon: TablerIcons.sparkles,
              text: l.havok3_mem_empty)
        else
          for (var i = 0; i < _memories.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            HavokV2MemoryItem(
              key: ValueKey('havok-mem-${_memories[i].id}'),
              icon: havokMemoryIcon(_memories[i]),
              title: havokMemoryLabel(_memories[i], l),
              value: _memories[i].displayValue,
              managing: _managing,
              deleteLabel:
                  l.havok3_mem_delete_item(havokMemoryLabel(_memories[i], l)),
              // Gerenciar: toque exclui na hora; fora dele, abre o item.
              onTap: () =>
                  _managing ? _forget(_memories[i]) : _open(_memories[i]),
            ),
          ],
        const SizedBox(height: 22),
        HavokV2InfoCard(text: l.havok3_mem_info),
      ],
    );
  }

  Widget _error(AppLocalizations l) => Column(children: [
        HavokV2InfoCard(
            icon: TablerIcons.alert_circle, text: l.havok_memory_load_error),
        const SizedBox(height: 12),
        HavokV2OutlineCta(
          label: l.havok_memory_retry,
          uppercase: false,
          onTap: () {
            setState(() => _loading = true);
            _load();
          },
        ),
      ]);

  Widget _footer(AppLocalizations l) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_managing) ...[
            HavokV2OutlineCta(
              key: const ValueKey('havok-mem-clear-all'),
              label: l.havok3_mem_clear_all,
              icon: TablerIcons.trash,
              uppercase: false,
              height: 48,
              onTap: _clearAll,
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const ValueKey('havok-mem-manage-done'),
              onPressed: () => setState(() => _managing = false),
              child: Text(l.havok3_mem_manage_done,
                  style: BldrTextV2.scale(
                      BldrTextV2.s13, FontWeight.w600, _C.memText)),
            ),
          ] else
            HavokV2OutlineCta(
              key: const ValueKey('havok-mem-manage'),
              label: l.havok3_mem_manage,
              uppercase: false,
              height: 48,
              onTap: _memories.isEmpty || _loading
                  ? null
                  : () => setState(() => _managing = true),
            ),
          const SizedBox(height: 12),
          Text(l.havok3_mem_footer,
              textAlign: TextAlign.center,
              style:
                  BldrTextV2.scale(BldrTextV2.s11, FontWeight.w400, _C.memMuted)
                      .copyWith(height: 15 / 11)),
        ],
      );
}
