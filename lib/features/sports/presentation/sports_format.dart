import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:bldr_fitness/design_system/bldr_sports_v2_components.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// Formatação localizada das telas de Esportes (números, unidades, datas).
/// Métrica ausente → "—", nunca 0.
class SportsFormat {
  final AppLocalizations l10n;
  final String locale;
  SportsFormat(BuildContext context)
      : l10n = AppLocalizations.of(context),
        locale = Localizations.localeOf(context).toLanguageTag();

  String get none => l10n.sport2_no_data;

  String distance(double? meters) {
    if (meters == null) return none;
    final km = meters / 1000;
    final f = NumberFormat(km >= 100 ? '0' : '0.0', locale);
    return '${f.format(km)} km';
  }

  String duration(int? sec) {
    if (sec == null) return none;
    if (sec < 60) return '$sec s';
    final h = sec ~/ 3600, m = (sec % 3600) ~/ 60;
    if (h == 0) return '$m min';
    return m == 0 ? '${h}h' : '${h}h ${m}min';
  }

  /// Relógio de atividade (00:32:10 / 32:10).
  String clock(int sec) {
    final h = sec ~/ 3600, m = (sec % 3600) ~/ 60, s = sec % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }

  String pace(int? secPerKm) {
    if (secPerKm == null) return none;
    return '${secPerKm ~/ 60}:${(secPerKm % 60).toString().padLeft(2, '0')}/km';
  }

  /// Valores ao vivo do BLDR RUN (unidade em linha separada).
  String kmValue(double meters) => NumberFormat('0.00', locale).format(meters / 1000);
  String decimal1(double v) => NumberFormat('0.0', locale).format(v);
  String paceValue(int secPerKm) =>
      '${secPerKm ~/ 60}:${(secPerKm % 60).toString().padLeft(2, '0')}';

  /// "0m 29s" (trackers).
  String minSec(int sec) => '${sec ~/ 60}m ${sec % 60}s';
  String minutes(int m) => '$m min';

  String speed(double? kmh) {
    if (kmh == null) return none;
    return '${NumberFormat('0.0', locale).format(kmh)} km/h';
  }

  /// "HOJE · 09:00" / "ONTEM · 18:30" / "18 SET · 19:15".
  String when(DateTime t, DateTime now) {
    final local = t.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    final today = DateTime(now.year, now.month, now.day);
    final hm = DateFormat.Hm(locale).format(local);
    final String d;
    if (day == today) {
      d = l10n.sport2_today;
    } else if (day == today.subtract(const Duration(days: 1))) {
      d = l10n.sport2_yesterday;
    } else {
      d = DateFormat('d MMM', locale).format(local).replaceAll('.', '');
    }
    return '$d · $hm';
  }

  String kind(SportKind k) => switch (k) {
        SportKind.run => l10n.sport2_kind_run,
        SportKind.walk => l10n.sport2_kind_walk,
        SportKind.ride => l10n.sport2_kind_ride,
        SportKind.rounds => l10n.sport2_kind_rounds,
        SportKind.match => l10n.sport2_kind_match,
      };

  String startLabel(SportKind k) => switch (k) {
        SportKind.walk => l10n.sport2_start_walk,
        SportKind.ride => l10n.sport2_start_ride,
        _ => l10n.sport2_start_run,
      };

  String result(MatchResult r) => switch (r) {
        MatchResult.win => l10n.sport2_result_win,
        MatchResult.loss => l10n.sport2_result_loss,
        MatchResult.draw => l10n.sport2_result_draw,
      };

  /// Pace (corrida/caminhada) ou velocidade (ciclismo).
  String rate(SportActivity a) => SportMetrics.usesSpeed(a.kind)
      ? speed(a.speedKmh)
      : pace(a.paceSecPerKm);

  Widget kindLabel(SportActivity a) => a.kind.isGps
      ? const BldrSportKindLabel.run()
      : BldrSportKindLabel.text(kind(a.kind));

  String title(SportActivity a) => switch (a.kind) {
        SportKind.rounds =>
          '${a.modality ?? kind(a.kind)} · ${l10n.sport2_rounds_count(a.roundsCompleted ?? 0)}',
        SportKind.match =>
          '${a.modality ?? kind(a.kind)} · ${result(a.matchResult ?? MatchResult.draw)}',
        _ => (a.title?.trim().isNotEmpty ?? false) ? a.title!.trim() : kind(a.kind),
      };

  String detail(SportActivity a) {
    const sep = '   ·   ';
    switch (a.kind) {
      case SportKind.rounds:
        return [
          duration(a.durationSec),
          if (a.workSec != null) l10n.sport2_work_seconds(duration(a.workSec)),
        ].join(sep);
      case SportKind.match:
        return [
          '${a.setsWon ?? 0} × ${a.setsLost ?? 0}',
          if (a.intensity != null) l10n.sport2_intensity(a.intensity!),
          if (a.durationSec != null) duration(a.durationSec),
        ].join(sep);
      default:
        return [distance(a.distanceMeters), duration(a.durationSec), rate(a)].join(sep);
    }
  }

  /// Atividades registradas são sempre concluídas (27:1997: "CONCLUÍDA").
  String status(SportActivity a) => l10n.sport2_status_done_f;
}
