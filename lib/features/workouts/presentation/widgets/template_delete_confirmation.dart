import 'package:flutter/widgets.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/workouts/domain/usecases/week_plan_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// BL-39 (P3) — confirmação de exclusão de template. Se o template está no
/// planejamento, avisa quantos dias ficarão como "Treino indisponível" (o que
/// o banco garante hoje: `ON DELETE SET NULL`). Sem vínculos — ou se a
/// consulta falhar — mantém o diálogo atual da tela ([fallbackTitle] etc.).
Future<bool> confirmTemplateDeletion(
  BuildContext context, {
  required String templateId,
  required String fallbackTitle,
  required String fallbackMessage,
  required String fallbackConfirm,
}) async {
  final l10n = AppLocalizations.of(context);
  final usage = await getIt<GetTemplatePlanUsage>()(templateId);
  if (!context.mounted) return false;
  final linked = usage.valueOrNull ?? 0;
  return BldrV2ConfirmDialog.show(
    context,
    title: linked > 0 ? l10n.workout_delete_linked_title : fallbackTitle,
    message:
        linked > 0 ? l10n.workout_delete_linked_body(linked) : fallbackMessage,
    cancelLabel: l10n.common_cancel,
    confirmLabel:
        linked > 0 ? l10n.workout_delete_linked_confirm : fallbackConfirm,
    destructive: true,
  );
}
