import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_filter.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';

class GetLibraryPlans {
  const GetLibraryPlans(this._repo);
  final LibraryCatalogRepository _repo;
  Future<Result<List<LibraryPlan>>> call() => _repo.plans();
}

/// Resultado da filtragem: seções na ordem Clássicos → GOAT → Em casa
/// (seção sem ficha some) e contagem para o P-U4.
class LibraryView {
  const LibraryView({
    required this.sections,
    required this.visible,
    required this.total,
  });

  final Map<LibraryCollection, List<LibraryPlan>> sections;
  final int visible;
  final int total;

  bool get isEmpty => visible == 0;
}

abstract final class FilterLibraryPlans {
  static LibraryView apply(List<LibraryPlan> plans, LibraryFilter filter) {
    final sections = <LibraryCollection, List<LibraryPlan>>{};
    var visible = 0;
    for (final c in LibraryCollection.values) {
      final list = plans.where((p) => p.collection == c && filter.matches(p));
      if (list.isNotEmpty) {
        sections[c] = list.toList();
        visible += sections[c]!.length;
      }
    }
    return LibraryView(
        sections: sections, visible: visible, total: plans.length);
  }
}

/// Se a ficha pode ser adicionada (nesta frente: simulada).
enum ImportEligibility { ok, editionUnavailable, engineIncompatible }

abstract final class LibraryImportRules {
  static ImportEligibility check(LibraryPlan plan, PlanEdition? edition) {
    if (edition == null || !edition.isUsable) {
      return ImportEligibility.editionUnavailable;
    }
    // Compatibilidade com o Engine ≠ autorização de importação real: a
    // importação real fica para a Frente 2. Incompatíveis ficam bloqueadas
    // até haver suporte (sem converter faixas nem jogar dados em notes).
    if (!plan.engineRepresentableFor(edition)) {
      return ImportEligibility.engineIncompatible;
    }
    return ImportEligibility.ok;
  }
}

class ImportLibraryPlan {
  const ImportLibraryPlan(this._repo);
  final LibraryImportRepository _repo;

  Future<Result<int>> copiesOf(String planId) => _repo.copiesOf(planId);

  Future<Result<LibraryImportRecord>> call(
      LibraryPlan plan, PlanEdition? edition) async {
    final eligibility = LibraryImportRules.check(plan, edition);
    if (eligibility != ImportEligibility.ok) {
      return Result.failure(ValidationFailure(
          eligibility == ImportEligibility.editionUnavailable
              ? 'Edição indisponível para importação.'
              : 'Ficha ainda não compatível com Meus Treinos.'));
    }
    return _repo.import(plan, edition!);
  }
}

class GetExerciseGif {
  const GetExerciseGif(this._repo);
  final ExerciseMediaRepository _repo;

  Future<Result<String?>> call(String? exerciseDbId) async {
    if (exerciseDbId == null || exerciseDbId.isEmpty) {
      return const Result.success(null);
    }
    return _repo.gifUrl(exerciseDbId);
  }
}
