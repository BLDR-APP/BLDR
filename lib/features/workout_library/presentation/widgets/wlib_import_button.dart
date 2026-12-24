import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/features/workout_library/presentation/plan_detail_screen.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// Botão "Adicionar a Meus Treinos" com o fluxo da B6 (importação
/// simulada em memória): elegibilidade, duplicata com confirmação, trava
/// de toque duplo, toast de sucesso (sem "Ver") e de erro.
class WlibImportButton extends StatefulWidget {
  const WlibImportButton({
    super.key,
    required this.plan,
    required this.edition,
    this.onImported,
  });

  final LibraryPlan plan;
  final PlanEdition? edition;
  final VoidCallback? onImported;

  @override
  State<WlibImportButton> createState() => _WlibImportButtonState();
}

class _WlibImportButtonState extends State<WlibImportButton> {
  late final ImportLibraryPlan _import = getIt<ImportLibraryPlan>();
  int _copies = 0;
  bool _busy = false; // importação em andamento (rótulo "Adicionando…")
  bool _locked = false; // trava de toque duplo (inclui o diálogo aberto)

  @override
  void initState() {
    super.initState();
    _import.copiesOf(widget.plan.id).then((r) {
      final n = r.valueOrNull;
      if (mounted && n != null) setState(() => _copies = n);
    });
  }

  Future<void> _onTap() async {
    if (_locked) return; // trava de toque duplo
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    switch (LibraryImportRules.check(widget.plan, widget.edition)) {
      case ImportEligibility.editionUnavailable:
        toast.info(l.wlib_import_unavailable_hint);
        return;
      case ImportEligibility.engineIncompatible:
        toast.info(l.wlib_import_incompatible_hint);
        return;
      case ImportEligibility.ok:
        break;
    }
    _locked = true;
    if (_copies > 0) {
      final ok = await BldrV2ConfirmDialog.show(
        context,
        title: l.wlib_import_dup_title,
        message: l.wlib_import_dup_message,
        confirmLabel: l.wlib_import_dup_confirm,
        cancelLabel: l.wlib_cancel,
      );
      if (!ok || !mounted) {
        _locked = false;
        return;
      }
    }
    setState(() => _busy = true);
    final r = await _import(widget.plan, widget.edition);
    if (!mounted) return;
    _locked = false;
    if (r.isFailure) {
      setState(() => _busy = false);
      toast.error(l.wlib_import_error,
          description: r.failureOrNull?.message,
          dedupeKey: 'wlib/import/${widget.plan.id}');
      return;
    }
    setState(() {
      _busy = false;
      _copies++;
    });
    toast.success(l.wlib_import_success,
        dedupeKey: 'wlib/import/${widget.plan.id}');
    widget.onImported?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final eligibility = LibraryImportRules.check(widget.plan, widget.edition);
    final (label, icon) = switch (eligibility) {
      ImportEligibility.editionUnavailable => (
          l.wlib_import_unavailable,
          TablerIcons.lock
        ),
      ImportEligibility.engineIncompatible => (
          l.wlib_import_incompatible,
          TablerIcons.clock
        ),
      ImportEligibility.ok when _busy => (
          l.wlib_import_adding,
          TablerIcons.plus
        ),
      ImportEligibility.ok when _copies > 0 => (
          l.wlib_import_added,
          TablerIcons.check
        ),
      ImportEligibility.ok => (l.wlib_add_to_my_workouts, TablerIcons.plus),
    };
    return Opacity(
      opacity: eligibility == ImportEligibility.ok ? 1 : 0.6,
      child: WlibAddButton(
        label: label,
        icon: icon,
        busy: _busy,
        onPressed: _onTap,
      ),
    );
  }
}
