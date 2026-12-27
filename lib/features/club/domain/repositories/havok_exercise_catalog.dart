/// Exercício do catálogo resolvido a partir do termo em inglês do HAVOK.
class HavokCatalogMatch {
  /// id em public.exercises (upsert mantendo exercise_db_id).
  final String exerciseId;
  final String exerciseDbId;
  const HavokCatalogMatch({required this.exerciseId, required this.exerciseDbId});
}

/// Busca na ExerciseDB pelo `search_en` e garante a linha em
/// public.exercises. null = sem match (o chamador usa free_name).
abstract class HavokExerciseCatalog {
  Future<HavokCatalogMatch?> resolve(String searchEn);
}
