import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/core/toast/toast_controller.dart';
import 'package:bldr_fitness/features/workout_library/data/dev_fixtures/library_dev_fixtures.dart';
import 'package:bldr_fitness/features/workout_library/data/repositories/library_import_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/repositories/library_repositories.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/features/workout_library/presentation/library_screen.dart';
import 'package:bldr_fitness/features/workout_library/workout_library_di.dart';

import 'wlib_harness.dart';

class _NoMedia implements ExerciseMediaRepository {
  @override
  Future<Result<String?>> gifUrl(String id) async => const Result.success(null);
}

class _FailingImport implements LibraryImportRepository {
  @override
  Future<Result<int>> copiesOf(String planId) async => const Result.success(0);
  @override
  Future<Result<LibraryImportRecord>> import(
          LibraryPlan plan, PlanEdition edition) async =>
      const Result.failure(NetworkFailure('Sem conexão.'));
}

ToastController? _toasts;

/// Cancela os temporizadores dos toasts antes da verificação do binding.
void _drain() {
  _toasts?.dispose();
  _toasts = null;
}

/// Toasts mantêm temporizadores/animações; avança o relógio em passos
/// fixos em vez de `pumpAndSettle`.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

LibraryPlan _plan(String id) =>
    LibraryDevFixtures.all.firstWhere((p) => p.id == id);

void main() {
  setUpAll(loadWlibFonts);
  tearDown(() {
    _toasts?.dispose();
    _toasts = null;
    getIt.reset(dispose: false);
  });

  LibraryImportRepository register({LibraryImportRepository? repo}) {
    final importRepo =
        repo ?? InMemoryLibraryImportRepository(latency: Duration.zero);
    _toasts = ToastController(gap: Duration.zero);
    registerWlib(
      FakeCatalog(() async => Result.success(LibraryDevFixtures.all)),
      extra: () {
        getIt.registerSingleton<GetExerciseGif>(GetExerciseGif(_NoMedia()));
        getIt.registerSingleton<ImportLibraryPlan>(
            ImportLibraryPlan(importRepo));
        getIt.registerSingleton<ToastController>(_toasts!);
      },
    );
    return importRepo;
  }

  group('domínio da importação', () {
    test('cópia profunda preserva a prescrição completa', () async {
      final repo = InMemoryLibraryImportRepository(latency: Duration.zero);
      final plan = _plan('DEV-CL03');
      final ed = plan.defaultEdition!;
      final r = (await repo.import(plan, ed)).valueOrNull!;
      expect(r.sessions.length, ed.sessions.length);
      for (var i = 0; i < ed.sessions.length; i++) {
        final a = ed.sessions[i].exercises, b = r.sessions[i].exercises;
        for (var j = 0; j < a.length; j++) {
          expect(identical(a[j], b[j]), isFalse);
          expect(b[j].restSeconds, a[j].restSeconds);
          expect(b[j].technique, a[j].technique);
          expect(b[j].equipmentOptions, a[j].equipmentOptions);
          for (var k = 0; k < a[j].prescriptions.length; k++) {
            final p = a[j].prescriptions[k], q = b[j].prescriptions[k];
            expect([q.sets, q.min, q.max, q.unit, q.perSide, q.role, q.rir],
                [p.sets, p.min, p.max, p.unit, p.perSide, p.role, p.rir]);
          }
        }
      }
    });

    test('bloqueia indisponível e incompatível sem gravar', () async {
      final repo = InMemoryLibraryImportRepository(latency: Duration.zero);
      final uc = ImportLibraryPlan(repo);
      final gt03 = _plan('DEV-GT03');
      final hist =
          gt03.editions.firstWhere((e) => e.kind == EditionKind.historical);
      expect((await uc(gt03, hist)).isFailure, isTrue);
      final cl02 = _plan('DEV-CL02');
      expect((await uc(cl02, cl02.defaultEdition)).isFailure, isTrue);
      expect(repo.records, isEmpty);
    });

    test('release: importação indisponível (sem memória, sem gravação)', () {
      final g = GetIt.asNewInstance();
      registerWorkoutLibrary(g, debug: false);
      expect(g<LibraryImportRepository>(),
          isA<UnavailableLibraryImportRepository>());
    });

    test('debug: importação simulada em memória', () {
      final g = GetIt.asNewInstance();
      registerWorkoutLibrary(g, debug: true);
      expect(g<LibraryImportRepository>(),
          isA<InMemoryLibraryImportRepository>());
    });
  });

  Future<void> openDetail(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await _settle(tester);
    await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -400));
    await _settle(tester);
  }

  testWidgets('fluxo: adicionar → toast → Adicionada na Biblioteca → duplicata',
      (tester) async {
    // Latência real para o 2º toque cair com a importação em andamento.
    final repo = register(
            repo: InMemoryLibraryImportRepository(
                latency: const Duration(milliseconds: 300)))
        as InMemoryLibraryImportRepository;
    await pumpWlib(tester, const LibraryScreen(), height: 1400);
    await _settle(tester);

    await openDetail(tester, 'Full Body 3x');
    await wlibShot(tester, 'B6', 'import_ready_440');
    await tester.tap(find.text('Adicionar a Meus Treinos'));
    await tester.tap(find.text('Adicionar a Meus Treinos'),
        warnIfMissed: false); // toque duplo
    await _settle(tester);
    expect(repo.records.length, 1);
    expect(_toasts!.current?.message, 'Ficha adicionada a Meus Treinos');
    expect(_toasts!.current?.actionLabel, isNull); // sem "Ver"
    expect(find.text('Adicionada'), findsOneWidget);
    await wlibShot(tester, 'B6', 'import_added_button_440');

    await tester.tap(find.bySemanticsLabel('Voltar').first);
    await _settle(tester);
    expect(find.text('ADICIONADA'), findsOneWidget);
    await wlibShot(tester, 'B6', 'library_added_badge_440');

    await openDetail(tester, 'Full Body 3x');
    await tester.tap(find.text('Adicionada'));
    await _settle(tester);
    expect(find.text('Ficha já adicionada'), findsOneWidget);
    await wlibShot(tester, 'B6', 'import_duplicate_confirm_440');
    await tester.tap(find.text('Cancelar'));
    await _settle(tester);
    expect(repo.records.length, 1);

    await tester.tap(find.text('Adicionada'));
    await _settle(tester);
    await tester.tap(find.text('Adicionar cópia'));
    await _settle(tester);
    expect(repo.records.length, 2);
    expect(repo.records[0].copyId, isNot(repo.records[1].copyId));
    _drain();
  });

  testWidgets('incompatível com o engine: bloqueado com explicação',
      (tester) async {
    final repo = register() as InMemoryLibraryImportRepository;
    await pumpWlib(tester, const LibraryScreen(), height: 1400);
    await _settle(tester);
    await openDetail(tester, 'Push • Pull • Legs');
    expect(find.text('Em breve em Meus Treinos'), findsOneWidget);
    await tester.tap(find.text('Em breve em Meus Treinos'));
    await _settle(tester);
    expect(repo.records, isEmpty);
    expect(_toasts!.current?.message, contains('ainda não suporta'));
    await wlibShot(tester, 'B6', 'import_incompatible_440');
    _drain();
  });

  testWidgets('erro: toast de erro, sem estado Adicionada', (tester) async {
    register(repo: _FailingImport());
    await pumpWlib(tester, const LibraryScreen(), height: 1400);
    await _settle(tester);
    await openDetail(tester, 'Full Body 3x');
    await tester.tap(find.text('Adicionar a Meus Treinos'));
    await _settle(tester);
    expect(_toasts!.current?.message, 'Não foi possível adicionar a ficha');
    expect(find.text('Adicionada'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Voltar').first);
    await _settle(tester);
    expect(find.text('ADICIONADA'), findsNothing);
    _drain();
  });
}
