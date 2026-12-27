import 'package:flutter/material.dart';

import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Garmin → BAE → HAVOK interno. Mostra o `garminInsight` que o servidor
/// calculou com o BLDR Analytics Engine (determinístico, sem IA externa).
/// Identificado como cálculo do BLDR — nunca como interpretação do modelo —
/// e com a atribuição oficial Garmin (Garmin Tag). Só exibe métricas que
/// existem no período: ausência é omitida, zero é mostrado como zero.
class HavokGarminInsightCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const HavokGarminInsightCard({super.key, required this.data});

  static String label(String key, AppLocalizations l) => switch (key) {
        'garmin_sleep_score' => l.havok_garmin_sleep_score,
        'garmin_sleep_duration' => l.havok_garmin_sleep_duration,
        'garmin_body_battery' => l.havok_garmin_body_battery,
        'garmin_resting_heart_rate' => l.havok_garmin_resting_hr,
        'garmin_average_stress' => l.havok_garmin_stress,
        'garmin_steps' => l.havok_garmin_steps,
        _ => l.havok_mem_other,
      };

  static String format(num v, String unit) {
    if (unit == 'minutes') {
      final m = v.round();
      return '${m ~/ 60}h ${(m % 60).toString().padLeft(2, '0')}min';
    }
    if (unit == 'bpm') return '${v.round()} bpm';
    if (unit == 'steps') return v.round().toString();
    return v.round().toString();
  }

  static String trend(num? t, String unit) {
    if (t == null || t.abs() < 0.5) return '';
    final sign = t > 0 ? '↑' : '↓';
    return ' $sign ${format(t.abs(), unit)}';
  }

  static String correlation(String key, AppLocalizations l) => switch (key) {
        'sleep_score_vs_body_battery' => l.havok_garmin_corr_sleep_battery,
        'average_stress_vs_sleep_score' => l.havok_garmin_corr_stress_sleep,
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = (data['items'] as List? ?? const []).whereType<Map>().toList();
    final acts = data['activities'] is Map
        ? Map<String, dynamic>.from(data['activities'] as Map)
        : null;
    final corrs = (data['correlations'] as List? ?? const [])
        .whereType<Map>()
        .map((c) => correlation('${c['key']}', l))
        .where((s) => s.isNotEmpty)
        .toList();
    final days = (data['periodDays'] as num?)?.round() ?? 7;
    return Padding(
      padding: const EdgeInsets.only(left: 34, bottom: 8),
      child: BldrGlassCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Image.asset('assets/images/garmin/garmin_logo_tag_white.jpg',
                  width: 58, height: 20, fit: BoxFit.cover, semanticLabel: 'Garmin'),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.havok_garmin_period(days),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrText.description),
              ),
            ]),
            const SizedBox(height: 10),
            for (final raw in items)
              Builder(builder: (_) {
                final i = Map<String, dynamic>.from(raw);
                final unit = '${i['unit']}';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: [
                    Expanded(
                        child: Text(label('${i['key']}', l),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BldrText.description)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                          '${format(i['average'] as num, unit)}${trend(i['trend'] as num?, unit)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: BldrText.body.copyWith(fontWeight: FontWeight.w600)),
                    ),
                  ]),
                );
              }),
            if (acts != null)
              Text(
                  l.havok_garmin_activities(
                      (acts['count'] as num).round(),
                      (acts['durationMinutes'] as num).round()),
                  style: BldrText.description),
            for (final c in corrs) ...[
              const SizedBox(height: 6),
              Text(c, style: BldrText.description),
            ],
            const SizedBox(height: 8),
            Text(l.havok_garmin_computed_by,
                style: BldrText.description.copyWith(
                    fontSize: 11, color: BldrColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
