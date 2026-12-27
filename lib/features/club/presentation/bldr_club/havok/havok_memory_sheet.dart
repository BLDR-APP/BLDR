import 'package:bldr_fitness/design_system/redacted/bldr_redacted_placeholders.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:flutter/material.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_thread.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_memory_labels.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// User-facing management for persistent HAVOK context. This intentionally
/// displays only explicit memories, never live performance/health metrics.
class HavokMemorySheet extends StatefulWidget {
  const HavokMemorySheet({super.key});

  @override
  State<HavokMemorySheet> createState() => _HavokMemorySheetState();
}

class _HavokMemorySheetState extends State<HavokMemorySheet> {
  bool _loading = true;
  bool _failed = false;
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
    });
  }

  /// Só recarrega (e confirma) depois da resposta do backend.
  Future<void> _afterWrite(bool ok) async {
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context).havok_memory_write_error)));
    }
    await _load();
  }

  Future<void> _forget(HavokMemory memory) async {
    final r = await getIt<ForgetHavokMemory>()(memory.id);
    await _afterWrite(r.isSuccess);
  }

  Future<void> _edit(HavokMemory memory) async {
    final controller = TextEditingController(text: memory.displayValue);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: BldrColors.surface,
        title: const Text('Editar memória', style: BldrText.sectionTitle),
        content: TextField(
            controller: controller, autofocus: true, style: BldrText.body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text('Salvar')),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty) return;
    final r = await getIt<UpdateHavokMemory>()(
        memory, memory.valueWithText(value));
    await _afterWrite(r.isSuccess);
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: BldrColors.surface,
        title: const Text('Limpar memórias?', style: BldrText.sectionTitle),
        content: const Text(
            'O HAVOK deixará de usar todas as suas preferências e contextos salvos.',
            style: BldrText.body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Limpar')),
        ],
      ),
    );
    if (confirmed != true) return;
    final r = await getIt<ClearHavokMemories>()();
    await _afterWrite(r.isSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<HavokMemory>>{};
    for (final memory in _memories) {
      (groups[memory.category] ??= []).add(memory);
    }
    return Scaffold(
      backgroundColor: BldrColors.bgBase,
      appBar: AppBar(
        backgroundColor: BldrColors.bgBase,
        title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Memória HAVOK', style: BldrText.sectionTitle),
              Text('O que seu coach lembra sobre você',
                  style: TextStyle(fontSize: 11, color: BldrColors.textMuted)),
            ]),
        actions: [
          IconButton(
              onPressed: _memories.isEmpty ? null : _clearAll,
              icon: const Icon(Icons.delete_sweep_outlined))
        ],
      ),
      body: _loading
          ? const BldrRedacted(loading: true, child: BldrRedactedRows(count: 6, leading: BldrRedactedLeading.none, leadingSize: 40, padding: EdgeInsets.all(20), scrollable: true))
          : _failed && _memories.isEmpty
              ? Center(
                  child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(AppLocalizations.of(context).havok_memory_load_error,
                            textAlign: TextAlign.center,
                            style: BldrText.description),
                        const SizedBox(height: 12),
                        BldrChip(
                            label: AppLocalizations.of(context).havok_memory_retry,
                            onTap: () {
                              setState(() => _loading = true);
                              _load();
                            }),
                      ])))
              : _memories.isEmpty
              ? const Center(
                  child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                          'Ainda não há memórias salvas. Você pode contar suas preferências ao HAVOK quando quiser.',
                          textAlign: TextAlign.center,
                          style: BldrText.description)))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    for (final entry in groups.entries) ...[
                      Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 8),
                          child: Text(
                              havokMemoryCategoryLabel(
                                  entry.key, AppLocalizations.of(context)),
                              style: BldrText.sectionTitle
                                  .copyWith(fontSize: 15))),
                      ...entry.value.map((memory) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: BldrGlassCard(
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              // F3: rótulo localizado; a chave técnica
                              // fica só na persistência.
                              title: Text(
                                  havokMemoryLabel(
                                      memory, AppLocalizations.of(context)),
                                  style: BldrText.cardTitle),
                              subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(memory.displayValue,
                                      style: BldrText.description)),
                              trailing: PopupMenuButton<String>(
                                onSelected: (action) => action == 'edit'
                                    ? _edit(memory)
                                    : _forget(memory),
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                      value: 'edit', child: Text('Editar')),
                                  PopupMenuItem(
                                      value: 'forget', child: Text('Esquecer'))
                                ],
                              ),
                            ),
                          ))),
                    ]
                  ],
                ),
    );
  }
}
