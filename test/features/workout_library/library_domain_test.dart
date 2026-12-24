import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:bldr_fitness/features/workout_library/data/dev_fixtures/library_dev_fixtures.dart';
import 'package:bldr_fitness/features/workout_library/data/repositories/library_catalog_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_filter.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/features/workout_library/workout_library_di.dart';

LibraryPlan _byId(String id) =>
    LibraryDevFixtures.all.firstWhere((p) => p.id == id);

void main() {
  final all = LibraryDevFixtures.all;

  group('isolamento das fixtures', () {
    test('release registra catálogo vazio (sem fixtures)', () async {
      final g = GetIt.asNewInstance();
      registerWorkoutLibrary(g, debug: false);
      expect(g<LibraryCatalogRepository>(), isA<EmptyLibraryCatalogRepository>());
      final r = await g<GetLibraryPlans>()();
      expect(r.valueOrNull, isEmpty);
    });

    test('debug registra fixtures, todas marcadas isDevFixture', () async {
      final g = GetIt.asNewInstance();
      registerWorkoutLibrary(g, debug: true);
      expect(g<LibraryCatalogRepository>(),
          isA<FixtureLibraryCatalogRepository>());
      expect(all.every((p) => p.isDevFixture), isTrue);
      expect(all.every((p) => !p.publishable), isTrue);
    });

    test('estados de dev simuláveis', () async {
      final err = await FixtureLibraryCatalogRepository(
              state: LibraryDevState.error, latency: Duration.zero)
          .plans();
      expect(err.isFailure, isTrue);
      final empty = await FixtureLibraryCatalogRepository(
              state: LibraryDevState.empty, latency: Duration.zero)
          .plans();
      expect(empty.valueOrNull, isEmpty);
    });
  });

  group('cobertura mínima das fixtures', () {
    test('3 coleções, 3 objetivos, 3 níveis, dias 2–6, 4 equipamentos', () {
      expect(all.map((p) => p.collection).toSet(), LibraryCollection.values.toSet());
      expect(all.map((p) => p.goal).toSet(), LibraryGoal.values.toSet());
      expect(all.map((p) => p.level).toSet(), LibraryLevel.values.toSet());
      expect(all.map((p) => p.equipment).toSet(), LibraryEquipment.values.toSet());
      final days = all
          .map((p) => p.pattern)
          .whereType<WeeklyPattern>()
          .map((w) => w.daysPerWeek)
          .toSet();
      expect(days.containsAll({2, 3, 4, 5, 6}), isTrue);
    });

    test('1 sessão, 7 sessões (A–G), ciclo rotativo e alternância semanal', () {
      expect(all.any((p) => p.sessionKeys.length == 1), isTrue);
      expect(_byId('DEV-GT01').sessionKeys, ['A', 'B', 'C', 'D', 'E', 'F', 'G']);
      expect(_byId('DEV-GT01').isRotating, isTrue);
      expect((_byId('DEV-CL05').pattern as WeeklyPattern).weekVariants, 2);
    });

    test('edições, referências e não importável', () {
      final two = _byId('DEV-GT02');
      expect(two.editions.where((e) => e.isUsable).length, 2);
      expect(_byId('DEV-GT03').editions.any((e) => !e.isUsable), isTrue);
      expect(all.any((p) => p.defaultEdition!.sources.isNotEmpty), isTrue);
      expect(all.any((p) => p.defaultEdition!.sources.isEmpty), isTrue);
    });

    test('nenhum exerciseDbId inventado', () {
      for (final p in all) {
        for (final e in p.editions) {
          for (final s in e.sessions) {
            for (final x in s.exercises) {
              expect(x.exerciseDbId, isNull);
              expect(x.primaryMuscles, isNotEmpty);
            }
          }
        }
      }
    });
  });

  group('engineRepresentable (auditoria A-02)', () {
    test('reps fixas, segundos e descanso cabem no Engine', () {
      expect(_byId('DEV-CL01').engineRepresentable, isTrue);
    });

    test('lacunas detectadas sem converter a prescrição', () {
      expect(_byId('DEV-CL03').engineGapsFor(),
          containsAll({EngineGap.repRange, EngineGap.rir, EngineGap.warmupSets, EngineGap.perSide}));
      expect(_byId('DEV-CL02').engineGapsFor(), contains(EngineGap.equipmentAlternatives));
      expect(_byId('DEV-CL05').engineGapsFor(), contains(EngineGap.weeklyVariants));
      expect(_byId('DEV-CL06').engineGapsFor(), contains(EngineGap.minutesUnit));
      expect(_byId('DEV-CL07').engineGapsFor(), contains(EngineGap.technique));
      expect(_byId('DEV-GT01').engineGapsFor(), contains(EngineGap.rotatingCycle));
      // A faixa original continua intacta no domínio.
      final p = _byId('DEV-CL03').defaultEdition!.sessions.first.exercises.first
          .workingSets.first;
      expect((p.min, p.max, p.rir), (6, 10, '1–2'));
    });

    test('regras de importação', () {
      final locked = _byId('DEV-GT03');
      final hist = locked.editions.last;
      expect(LibraryImportRules.check(locked, hist),
          ImportEligibility.editionUnavailable);
      expect(LibraryImportRules.check(_byId('DEV-GT01'), _byId('DEV-GT01').defaultEdition),
          ImportEligibility.engineIncompatible);
      final ok = _byId('DEV-CL01');
      expect(LibraryImportRules.check(ok, ok.defaultEdition),
          ImportEligibility.ok);
    });
  });

  group('filtros: OU no grupo, E entre grupos', () {
    int count(LibraryFilter f) => FilterLibraryPlans.apply(all, f).visible;

    test('sem filtro mostra tudo, em ordem Clássicos → GOAT → Em casa', () {
      final v = FilterLibraryPlans.apply(all, LibraryFilter.none);
      expect(v.visible, all.length);
      expect(v.total, all.length);
      expect(v.sections.keys.toList(), LibraryCollection.values);
    });

    test('OU dentro do grupo de dias', () {
      final d2 = count(const LibraryFilter(days: {2}));
      final d3 = count(const LibraryFilter(days: {3}));
      expect(count(const LibraryFilter(days: {2, 3})), d2 + d3);
    });

    test('E entre grupos', () {
      final f = const LibraryFilter(
          days: {3}, goals: {LibraryGoal.hypertrophy}, levels: {LibraryLevel.beginner});
      final v = FilterLibraryPlans.apply(all, f);
      expect(v.sections.values.expand((e) => e).map((p) => p.id), ['DEV-CL01']);
    });

    test('rotativas só aparecem sem chip de dias', () {
      final withDays = FilterLibraryPlans.apply(all, const LibraryFilter(days: {2, 3, 4, 5, 6}));
      expect(withDays.sections.values.expand((e) => e).any((p) => p.isRotating), isFalse);
      expect(FilterLibraryPlans.apply(all, LibraryFilter.none)
          .sections.values.expand((e) => e).any((p) => p.isRotating), isTrue);
    });

    test('equipamento: academia × em casa (peso corporal, halteres, elásticos)', () {
      final gym = FilterLibraryPlans.apply(all, const LibraryFilter(equipment: EquipmentFilter.fullGym));
      expect(gym.sections.values.expand((e) => e)
          .every((p) => p.equipment == LibraryEquipment.gym), isTrue);
      final home = FilterLibraryPlans.apply(all, const LibraryFilter(equipment: EquipmentFilter.homeLimited));
      expect(home.sections.values.expand((e) => e).map((p) => p.equipment).toSet(),
          {LibraryEquipment.bodyweight, LibraryEquipment.dumbbells, LibraryEquipment.bands});
    });

    test('combinação sem resultados e seção vazia some', () {
      final v = FilterLibraryPlans.apply(all,
          const LibraryFilter(days: {6}, goals: {LibraryGoal.strength}));
      expect(v.isEmpty, isTrue);
      final goatless = FilterLibraryPlans.apply(all,
          const LibraryFilter(levels: {LibraryLevel.beginner}));
      expect(goatless.sections.containsKey(LibraryCollection.goat), isFalse);
    });

    test('isActive', () {
      expect(LibraryFilter.none.isActive, isFalse);
      expect(const LibraryFilter(equipment: EquipmentFilter.fullGym).isActive, isTrue);
    });
  });
}
