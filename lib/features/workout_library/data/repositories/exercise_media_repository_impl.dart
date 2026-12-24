import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';
import 'package:bldr_fitness/services/exercise_db_rapid_service.dart';

/// Reusa a integração existente com o ExerciseDB (cache em disco do próprio
/// service). Somente leitura; nenhuma gravação.
class ExerciseMediaRepositoryImpl implements ExerciseMediaRepository {
  ExerciseMediaRepositoryImpl(this._service);
  final ExerciseDbRapidService _service;

  @override
  Future<Result<String?>> gifUrl(String exerciseDbId) async {
    try {
      final ex = await _service.getById(exerciseDbId);
      final url = ex?.gifUrl;
      return Result.success(url == null || url.isEmpty ? null : url);
    } catch (e) {
      return Result.failure(
          NetworkFailure('Não foi possível carregar a demonstração.', e));
    }
  }
}
