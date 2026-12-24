import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import 'package:bldr_fitness/features/workout_library/data/repositories/exercise_media_repository_impl.dart';
import 'package:bldr_fitness/features/workout_library/data/repositories/library_catalog_repositories.dart';
import 'package:bldr_fitness/features/workout_library/data/repositories/library_import_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/services/exercise_db_rapid_service.dart';

/// Dependências da Biblioteca de Treinos.
///
/// Isolamento: em release (`kDebugMode == false`, constante de compilação) o
/// ramo das fixtures é removido pelo tree-shaking e o catálogo é vazio até a
/// Frente 2. Não há flag de navegação: o isolamento é só na camada de dados.
void registerWorkoutLibrary(GetIt getIt, {bool? debug}) {
  // `kDebugMode` é constante: em release a expressão é `false` em tempo de
  // compilação e as fixtures saem do binário. [debug] só serve aos testes.
  final isDebug = kDebugMode && (debug ?? true);
  getIt.registerLazySingleton<LibraryCatalogRepository>(() => isDebug
      ? FixtureLibraryCatalogRepository(state: libraryDevStateFromEnv())
      : const EmptyLibraryCatalogRepository());
  getIt.registerLazySingleton<GetLibraryPlans>(
      () => GetLibraryPlans(getIt<LibraryCatalogRepository>()));
  getIt.registerLazySingleton<ExerciseMediaRepository>(
      () => ExerciseMediaRepositoryImpl(getIt<ExerciseDbRapidService>()));
  getIt.registerLazySingleton<GetExerciseGif>(
      () => GetExerciseGif(getIt<ExerciseMediaRepository>()));
  // Importação simulada em memória só em debug; release = indisponível.
  getIt.registerLazySingleton<LibraryImportRepository>(() => isDebug
      ? InMemoryLibraryImportRepository()
      : const UnavailableLibraryImportRepository());
  getIt.registerLazySingleton<ImportLibraryPlan>(
      () => ImportLibraryPlan(getIt<LibraryImportRepository>()));
}
