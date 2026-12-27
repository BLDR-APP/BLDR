import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';

enum ScheduleStatus {
  planned,
  done,
  skipped;

  static ScheduleStatus fromDb(String? v) => switch (v) {
        'done' => ScheduleStatus.done,
        'skipped' => ScheduleStatus.skipped,
        _ => ScheduleStatus.planned,
      };
}

/// Atividade planejada na Agenda (bldr_club.sport_schedule).
class ScheduledSport {
  final String id;
  final SportKind kind;
  final String? title;

  /// Instante absoluto (UTC no banco); a UI mostra no fuso do aparelho.
  final DateTime scheduledAt;
  final int? durationMin;
  final String? notes;

  /// Meta de distância opcional (só GPS).
  final int? goalMeters;
  final ScheduleStatus status;
  final DateTime? completedAt;

  const ScheduledSport({
    required this.id,
    required this.kind,
    required this.scheduledAt,
    this.title,
    this.durationMin,
    this.notes,
    this.goalMeters,
    this.status = ScheduleStatus.planned,
    this.completedAt,
  });

  /// Planejada e já no passado (sem marcar como feita).
  bool isOverdue(DateTime now) =>
      status == ScheduleStatus.planned && scheduledAt.isBefore(now);
}

/// Dados de criação/edição, validados por [ScheduleInput.validate].
class ScheduleInput {
  final SportKind kind;
  final DateTime scheduledAt;
  final String? title;
  final int? durationMin;
  final String? notes;
  final int? goalMeters;

  const ScheduleInput({
    required this.kind,
    required this.scheduledAt,
    this.title,
    this.durationMin,
    this.notes,
    this.goalMeters,
  });

  static const int titleMax = 80;
  static const int notesMax = 280;

  /// Código de erro (ou `null` se válido). A UI traduz o código.
  ScheduleInputError? validate(DateTime now) {
    final t = title?.trim();
    if (t != null && t.length > titleMax) return ScheduleInputError.titleTooLong;
    final n = notes?.trim();
    if (n != null && n.length > notesMax) return ScheduleInputError.notesTooLong;
    final d = durationMin;
    if (d != null && (d < 5 || d > 600)) return ScheduleInputError.duration;
    final g = goalMeters;
    if (g != null && (!kind.isGps || g < 100 || g > 500000)) {
      return ScheduleInputError.goal;
    }
    // Agendar no passado: tolerância de 5 min (relógio/ajuste do picker).
    if (scheduledAt.isBefore(now.subtract(const Duration(minutes: 5)))) {
      return ScheduleInputError.past;
    }
    return null;
  }

  ScheduleInput normalized() => ScheduleInput(
        kind: kind,
        scheduledAt: scheduledAt,
        title: (title?.trim().isEmpty ?? true) ? null : title!.trim(),
        durationMin: durationMin,
        notes: (notes?.trim().isEmpty ?? true) ? null : notes!.trim(),
        goalMeters: kind.isGps ? goalMeters : null,
      );
}

enum ScheduleInputError { titleTooLong, notesTooLong, duration, goal, past }
