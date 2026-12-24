import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';

/// Importação SIMULADA, só em memória (debug). Não toca Meus Treinos,
/// Supabase nem Firestore; tudo some ao reiniciar o app.
class InMemoryLibraryImportRepository implements LibraryImportRepository {
  InMemoryLibraryImportRepository({
    this.latency = const Duration(milliseconds: 400),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration latency;
  final DateTime Function() _clock;
  final List<LibraryImportRecord> _records = [];
  int _seq = 0;

  /// Somente leitura (testes / inspeção).
  List<LibraryImportRecord> get records => List.unmodifiable(_records);

  @override
  Future<Result<int>> copiesOf(String planId) async =>
      Result.success(_records.where((r) => r.planId == planId).length);

  @override
  Future<Result<LibraryImportRecord>> import(
      LibraryPlan plan, PlanEdition edition) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final record = LibraryImportRecord(
      copyId: 'mem-${plan.id}-${++_seq}',
      planId: plan.id,
      editionKind: edition.kind,
      version: edition.version,
      importedAt: _clock(),
      sessions: [for (final s in edition.sessions) deepCopySession(s)],
    );
    _records.add(record);
    return Result.success(record);
  }
}

/// Release: importação indisponível nesta frente (Frente 2 liga o destino
/// real). Nunca grava.
class UnavailableLibraryImportRepository implements LibraryImportRepository {
  const UnavailableLibraryImportRepository();

  static const message = 'Importação disponível em breve.';

  @override
  Future<Result<int>> copiesOf(String planId) async => const Result.success(0);

  @override
  Future<Result<LibraryImportRecord>> import(
          LibraryPlan plan, PlanEdition edition) async =>
      const Result.failure(ValidationFailure(message));
}

/// Cópia profunda, campo a campo — preserva faixa, unidade, por lado, papel
/// (aquecimento/trabalho), RIR, alternativas, descanso, técnica e notas.
LibrarySession deepCopySession(LibrarySession s) => LibrarySession(
      key: s.key,
      name: s.name,
      estimatedMinutes: s.estimatedMinutes,
      exercises: [
        for (final x in s.exercises)
          SessionExercise(
            name: x.name,
            prescriptions: [
              for (final p in x.prescriptions)
                Prescription(
                  sets: p.sets,
                  min: p.min,
                  max: p.max,
                  unit: p.unit,
                  perSide: p.perSide,
                  role: p.role,
                  rir: p.rir,
                ),
            ],
            primaryMuscles: List.of(x.primaryMuscles),
            secondaryMuscles: List.of(x.secondaryMuscles),
            equipmentOptions: List.of(x.equipmentOptions),
            restSeconds: x.restSeconds,
            technique: x.technique,
            exerciseDbId: x.exerciseDbId,
            notes: x.notes,
          ),
      ],
    );
