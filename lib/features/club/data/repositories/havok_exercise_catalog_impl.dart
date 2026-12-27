import 'package:bldr_fitness/features/club/domain/repositories/havok_exercise_catalog.dart';
import 'package:bldr_fitness/features/club/domain/usecases/havok_v2_usecases.dart';
import 'package:bldr_fitness/services/exercise_db_rapid_service.dart';

/// ExerciseDB (catálogo em cache do [ExerciseDbRapidService]) + upsert em
/// public.exercises mantendo exercise_db_id.
class HavokExerciseCatalogImpl implements HavokExerciseCatalog {
  final ExerciseDbRapidService _service;
  const HavokExerciseCatalogImpl(this._service);

  @override
  Future<HavokCatalogMatch?> resolve(String searchEn) async {
    final all = await _service.listAllExercises();
    final ex = bestExerciseMatch(searchEn, all, (e) => e.name);
    if (ex == null || ex.exerciseId.isEmpty) return null;
    final id = await _service.upsertToSupabase(ex);
    if (id == null) return null;
    return HavokCatalogMatch(exerciseId: id, exerciseDbId: ex.exerciseId);
  }
}
