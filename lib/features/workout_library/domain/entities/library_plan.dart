import 'package:bldr_fitness/features/workouts/domain/entities/bldr_muscle.dart';

/// Domínio da Biblioteca de Treinos (Frente 1).
///
/// Preserva a prescrição ORIGINAL da ficha, inclusive campos que o Workout
/// Engine ainda não representa (faixa de reps, RIR, técnica, por lado,
/// aquecimento, alternativas, ciclos). Nada é convertido ou descartado aqui:
/// a compatibilidade com o Engine é apenas DERIVADA ([engineGaps]).

enum LibraryCollection { classic, goat, home }

enum LibraryGoal { hypertrophy, strength, conditioning }

enum LibraryLevel { beginner, intermediate, advanced }

/// Classe de equipamento da ficha. O filtro "Em casa / equipamentos
/// limitados" agrupa [bodyweight], [dumbbells] e [bands].
enum LibraryEquipment { gym, bodyweight, dumbbells, bands }

/// Unidade do valor prescrito.
enum PrescriptionUnit { reps, seconds, minutes }

/// Papel da série: aquecimento não entra em volume.
enum SetRole { warmup, working }

/// Estado de uma edição (P-U1). Só [available] pode ser exibida como ficha
/// utilizável; as demais aparecem identificadas, nunca como importáveis.
enum EditionStatus { available, unavailable, locked }

enum EditionKind { adapted, historical }

enum SourceKind { primary, secondary, editorial }

enum SourceClassification {
  documented,
  editorialReconstruction,
  bldrAdaptation,
  unavailable,
}

/// Motivos objetivos pelos quais uma ficha não cabe no Workout Engine atual
/// (auditoria A-02: `workout_template.dart` aceita séries, UM valor de reps,
/// duração em segundos, descanso por exercício, carga e notas).
enum EngineGap {
  repRange,
  rir,
  technique,
  perSide,
  warmupSets,
  equipmentAlternatives,
  rotatingCycle,
  weeklyVariants,
  minutesUnit,
}

/// Prescrição de um bloco de séries.
class Prescription {
  const Prescription({
    required this.sets,
    required this.min,
    this.max,
    this.unit = PrescriptionUnit.reps,
    this.perSide = false,
    this.role = SetRole.working,
    this.rir,
  });

  final int sets;

  /// Valor fixo, ou o mínimo da faixa quando [max] != null.
  final int min;
  final int? max;
  final PrescriptionUnit unit;
  final bool perSide;
  final SetRole role;

  /// Repetições em reserva sugeridas (texto livre de faixa: "1–2").
  final String? rir;

  bool get isRange => max != null && max != min;
}

/// Exercício dentro de uma sessão.
class SessionExercise {
  const SessionExercise({
    required this.name,
    required this.prescriptions,
    required this.primaryMuscles,
    this.secondaryMuscles = const [],
    this.equipmentOptions = const [],
    this.restSeconds,
    this.technique,
    this.exerciseDbId,
    this.notes,
  });

  /// Nome exibido (pt-BR; conteúdo editorial).
  final String name;

  /// Aquecimento e trabalho, em ordem.
  final List<Prescription> prescriptions;

  final List<BldrMuscle> primaryMuscles;
  final List<BldrMuscle> secondaryMuscles;

  /// Alternativas de equipamento ("Máquina", "Barra"). Vazio = omitir.
  final List<String> equipmentOptions;

  /// Descanso entre séries; null = omitir na UI (não inventar).
  final int? restSeconds;

  /// Técnica de intensidade (FST-7, drop set…).
  final String? technique;

  /// Referência ao ExerciseDB somente quando validada. Nunca inventar.
  final String? exerciseDbId;

  final String? notes;

  List<Prescription> get workingSets =>
      prescriptions.where((p) => p.role == SetRole.working).toList();
}

/// Sessão (A–G).
class LibrarySession {
  const LibrarySession({
    required this.key,
    required this.name,
    required this.exercises,
    required this.estimatedMinutes,
  });

  final String key;
  final String name;
  final List<SessionExercise> exercises;
  final int estimatedMinutes;

  /// Músculos primários derivados dos exercícios, em ordem de aparição.
  List<BldrMuscle> get muscles {
    final seen = <BldrMuscle>{};
    final out = <BldrMuscle>[];
    for (final e in exercises) {
      for (final m in e.primaryMuscles) {
        if (seen.add(m)) out.add(m);
      }
    }
    return out;
  }
}

/// Padrão de agenda: semanal fixo ou ciclo rotativo.
sealed class SchedulePattern {
  const SchedulePattern();
}

/// N dias por semana; [weekVariants] > 1 = alternância semanal (ABA/BAB).
class WeeklyPattern extends SchedulePattern {
  const WeeklyPattern({required this.daysPerWeek, this.weekVariants = 1});
  final int daysPerWeek;
  final int weekVariants;
}

/// Ciclo rotativo de [cycleLengthDays] dias, independente da semana.
class RotatingPattern extends SchedulePattern {
  const RotatingPattern(
      {required this.cycleLengthDays, required this.sequence});
  final int cycleLengthDays;

  /// Chaves das sessões e descansos (null) na ordem do ciclo.
  final List<String?> sequence;
}

class LibrarySource {
  const LibrarySource({
    required this.title,
    required this.kind,
    required this.classification,
    this.url,
    this.retrievedAt,
  });

  final String title;
  final SourceKind kind;
  final SourceClassification classification;
  final String? url;
  final DateTime? retrievedAt;
}

/// Uma edição (versão) do conteúdo de uma ficha.
class PlanEdition {
  const PlanEdition({
    required this.kind,
    required this.status,
    required this.version,
    this.sessions = const [],
    this.howToUse,
    this.sources = const [],
    this.pattern,
  });

  final EditionKind kind;
  final EditionStatus status;

  /// Versão semântica do conteúdo (origem/versão da cópia importada).
  final String version;
  final List<LibrarySession> sessions;
  final String? howToUse;
  final List<LibrarySource> sources;

  /// Agenda própria da edição; null = usa a da ficha.
  final SchedulePattern? pattern;

  bool get isUsable => status == EditionStatus.available && sessions.isNotEmpty;
}

/// Ficha da Biblioteca.
class LibraryPlan {
  const LibraryPlan({
    required this.id,
    required this.collection,
    required this.title,
    required this.description,
    required this.goal,
    required this.level,
    required this.equipment,
    required this.pattern,
    required this.estimatedMinutes,
    required this.editions,
    this.splitLabel,
    this.publishable = false,
    this.isDevFixture = false,
  });

  /// Slug estável (CL06, GT01…). É o que a cópia importada guarda.
  final String id;
  final LibraryCollection collection;
  final String title;
  final String description;
  final LibraryGoal goal;
  final LibraryLevel level;
  final LibraryEquipment equipment;
  final SchedulePattern pattern;
  final int estimatedMinutes;

  /// Primeira edição utilizável é a padrão.
  final List<PlanEdition> editions;

  /// Rótulo de divisão derivado ("ABC2x"), quando houver.
  final String? splitLabel;

  /// Liberada para importação real (revisada/publicada). Nesta frente,
  /// sempre false: a importação é apenas simulada.
  final bool publishable;

  /// Dado fictício de desenvolvimento. Nunca existe em release.
  final bool isDevFixture;

  PlanEdition? get defaultEdition {
    for (final e in editions) {
      if (e.isUsable) return e;
    }
    return null;
  }

  /// Edições que o seletor P-U1 lista (só faz sentido com 2+).
  List<PlanEdition> get selectableEditions => editions;

  SchedulePattern patternFor(PlanEdition? e) => e?.pattern ?? pattern;

  /// Sessões distintas da edição padrão (pontos A–G).
  List<String> get sessionKeys =>
      defaultEdition?.sessions.map((s) => s.key).toList() ?? const [];

  bool get isRotating => pattern is RotatingPattern;

  /// Lacunas do Engine para a edição informada (padrão se null).
  Set<EngineGap> engineGapsFor([PlanEdition? edition]) {
    final e = edition ?? defaultEdition;
    final gaps = <EngineGap>{};
    final p = patternFor(e);
    if (p is RotatingPattern) gaps.add(EngineGap.rotatingCycle);
    if (p is WeeklyPattern && p.weekVariants > 1) {
      gaps.add(EngineGap.weeklyVariants);
    }
    for (final s in e?.sessions ?? const <LibrarySession>[]) {
      for (final x in s.exercises) {
        if (x.technique != null) gaps.add(EngineGap.technique);
        if (x.equipmentOptions.length > 1) {
          gaps.add(EngineGap.equipmentAlternatives);
        }
        for (final pr in x.prescriptions) {
          if (pr.isRange) gaps.add(EngineGap.repRange);
          if (pr.rir != null) gaps.add(EngineGap.rir);
          if (pr.perSide) gaps.add(EngineGap.perSide);
          if (pr.role == SetRole.warmup) gaps.add(EngineGap.warmupSets);
          if (pr.unit == PrescriptionUnit.minutes) {
            gaps.add(EngineGap.minutesUnit);
          }
        }
      }
    }
    return gaps;
  }

  /// A ficha cabe no Workout Engine atual sem perda de informação.
  bool engineRepresentableFor([PlanEdition? edition]) =>
      (edition ?? defaultEdition) != null && engineGapsFor(edition).isEmpty;

  bool get engineRepresentable => engineRepresentableFor();
}
