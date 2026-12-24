import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';

/// Catálogo da Biblioteca (somente leitura). Implementações:
/// - fixtures de desenvolvimento (apenas `kDebugMode`);
/// - vazio (release, até a Frente 2 publicar o catálogo definitivo);
/// - real (Frente 2), trocando só o registro no DI.
abstract class LibraryCatalogRepository {
  /// Fichas visíveis neste ambiente (publicáveis, ou fixtures em dev).
  Future<Result<List<LibraryPlan>>> plans();
}

/// Resultado de uma importação.
class LibraryImportRecord {
  const LibraryImportRecord({
    required this.copyId,
    required this.planId,
    required this.editionKind,
    required this.version,
    required this.importedAt,
    required this.sessions,
  });

  final String copyId;
  final String planId;
  final EditionKind editionKind;
  final String version;
  final DateTime importedAt;

  /// Cópia profunda e independente das sessões, com a prescrição original.
  final List<LibrarySession> sessions;
}

/// Importação para "Meus Treinos".
///
/// Nesta frente existe só a implementação EM MEMÓRIA, desconectada dos
/// repositórios reais de Meus Treinos. Nenhuma gravação em backend.
abstract class LibraryImportRepository {
  /// Quantas cópias da ficha já foram "importadas".
  Future<Result<int>> copiesOf(String planId);

  Future<Result<LibraryImportRecord>> import(
      LibraryPlan plan, PlanEdition edition);
}

/// Mídia demonstrativa do exercício (GIF do ExerciseDB). Só consulta IDs
/// validados; sem ID → sem mídia (nunca inventar IDs).
abstract class ExerciseMediaRepository {
  Future<Result<String?>> gifUrl(String exerciseDbId);
}
