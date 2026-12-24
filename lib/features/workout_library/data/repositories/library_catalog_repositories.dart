import 'dart:async';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/data/dev_fixtures/library_dev_fixtures.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';

/// Release (até a Frente 2): nenhuma ficha publicada → estado vazio.
class EmptyLibraryCatalogRepository implements LibraryCatalogRepository {
  const EmptyLibraryCatalogRepository();
  @override
  Future<Result<List<LibraryPlan>>> plans() async =>
      const Result.success(<LibraryPlan>[]);
}

/// Estados simuláveis em dev: `--dart-define=WLIB_DEV_STATE=loading|error|empty`.
enum LibraryDevState { normal, loading, error, empty }

LibraryDevState libraryDevStateFromEnv() =>
    switch (const String.fromEnvironment('WLIB_DEV_STATE')) {
      'loading' => LibraryDevState.loading,
      'error' => LibraryDevState.error,
      'empty' => LibraryDevState.empty,
      _ => LibraryDevState.normal,
    };

/// Desenvolvimento: fixtures fictícias. Registrado só sob `kDebugMode`.
class FixtureLibraryCatalogRepository implements LibraryCatalogRepository {
  FixtureLibraryCatalogRepository({
    this.state = LibraryDevState.normal,
    this.latency = const Duration(milliseconds: 500),
  });

  final LibraryDevState state;
  final Duration latency;

  @override
  Future<Result<List<LibraryPlan>>> plans() async {
    if (state == LibraryDevState.loading) {
      // Nunca completa: mantém o skeleton na tela para revisão visual.
      return Completer<Result<List<LibraryPlan>>>().future;
    }
    await Future<void>.delayed(latency);
    return switch (state) {
      LibraryDevState.error => const Result.failure(
          NetworkFailure('Falha simulada de desenvolvimento.')),
      LibraryDevState.empty => const Result.success(<LibraryPlan>[]),
      _ => Result.success(LibraryDevFixtures.all),
    };
  }
}
