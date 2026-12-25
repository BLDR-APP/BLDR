import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/apple_health_data.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/apple_health_read_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// Grupos liberados no "Ampliar acesso" (adaptação mínima aprovada em
/// 25/12/2026; sem frame no Figma). Só AUTORIZAÇÃO: nada é lido, guardado
/// ou sincronizado aqui (CLAUDE.md §Apple Health; BL-27).
const appleHealthExpandGroups = [
  HealthReadGroup.sleepRecovery,
  HealthReadGroup.bodyComposition,
  HealthReadGroup.activity,
];

/// Tipos novos do grupo (os existentes já são pedidos pela conexão).
Set<HealthReadType> appleHealthExpandTypes(HealthReadGroup group) => {
      for (final t in HealthReadType.values)
        if (t.group == group && !t.existing) t,
    };

abstract final class AppleHealthExpandSheet {
  static Future<void> show(BuildContext context) {
    final l = AppLocalizations.of(context);
    return BldrV2Sheet.show<void>(
      context,
      title: l.pv2_health_expand_title,
      subtitle: l.pv2_health_expand_sub,
      child: Builder(
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final g in appleHealthExpandGroups)
              BldrV2SheetOption(
                icon: _icon(g),
                label: _label(l, g),
                subtitle: _purpose(l, g),
                onTap: () => _request(ctx, g),
              ),
          ],
        ),
      ),
    );
  }

  static Future<void> _request(BuildContext context, HealthReadGroup g) async {
    final l = AppLocalizations.of(context);
    final toast = context.toast;
    Navigator.of(context).pop();
    final r =
        await getIt<RequestAppleHealthReadAccess>()(appleHealthExpandTypes(g));
    final failure = r.failureOrNull;
    if (failure != null) {
      toast.error(failure.message, dedupeKey: 'health_expand');
    } else {
      // O iOS não informa se a leitura foi permitida; nunca afirmar.
      toast.success(l.pv2_health_expand_done, dedupeKey: 'health_expand');
    }
  }

  static IconData _icon(HealthReadGroup g) => switch (g) {
        HealthReadGroup.sleepRecovery => TablerIcons.moon,
        HealthReadGroup.bodyComposition => TablerIcons.scale,
        _ => TablerIcons.walk,
      };

  static String _label(AppLocalizations l, HealthReadGroup g) => switch (g) {
        HealthReadGroup.sleepRecovery => l.pv2_health_expand_sleep,
        HealthReadGroup.bodyComposition => l.pv2_health_expand_body,
        _ => l.pv2_health_expand_activity,
      };

  static String _purpose(AppLocalizations l, HealthReadGroup g) => switch (g) {
        HealthReadGroup.sleepRecovery => l.pv2_health_expand_sleep_sub,
        HealthReadGroup.bodyComposition => l.pv2_health_expand_body_sub,
        _ => l.pv2_health_expand_activity_sub,
      };
}
