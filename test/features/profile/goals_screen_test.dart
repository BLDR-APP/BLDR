import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/nutrition/domain/entities/user_goals.dart';
import 'package:bldr_fitness/features/nutrition/domain/repositories/nutrition_goals_repository.dart';
import 'package:bldr_fitness/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:bldr_fitness/features/profile/presentation/goals_screen.dart';

import 'profile_fakes.dart';
import 'profile_harness.dart';

class FakeNutritionGoals implements NutritionGoalsRepository {
  UserGoals goals;
  final saved = <UserGoals>[];
  FakeNutritionGoals(this.goals);

  @override
  Future<Result<UserGoals>> getFullGoals(String userId) async =>
      Result.success(goals);

  @override
  Future<Result<void>> saveFullGoals(String userId, UserGoals g) async {
    saved.add(g);
    return const Result.success(null);
  }

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

const _goals = UserGoals(
  calories: 3474,
  protein: 140,
  carbs: 428,
  fat: 97,
  targetWeightKg: 85,
  currentWeightKg: 75,
  goalPace: 'Agressivo',
);

late FakeNutritionGoals repo;

void registerGoals([UserGoals g = _goals]) {
  repo = FakeNutritionGoals(g);
  registerProfile(FakeProfileHubRepository(), extra: () {
    getIt.registerSingleton(GetUserGoals(repo));
    getIt.registerSingleton(SaveUserGoals(repo));
  });
}

void main() {
  setUpAll(loadProfileFonts);
  tearDown(disposeProfileToasts);

  group('GoalsMath (regras preservadas)', () {
    test('kcal dos macros = 4/4/9', () {
      expect(GoalsMath.macroCalories(140, 428, 97), 140 * 4 + 428 * 4 + 97 * 9);
    });
    test('tolerância de 50 kcal', () {
      expect(GoalsMath.macrosValid(0, 0, 0, 0), isTrue);
      // 100 g carbo = 400 kcal
      expect(GoalsMath.macrosValid(0, 100, 0, 350), isTrue);
      expect(GoalsMath.macrosValid(0, 100, 0, 349), isFalse);
    });
    test('percentual com meta zero não divide por zero', () {
      expect(GoalsMath.percent(100, 4, 0), 0);
    });
  });

  testWidgets('mostra valores carregados', (tester) async {
    registerGoals();
    await pumpProfile(tester, const GoalsScreen());
    await settleProfile(tester);
    expect(find.text('Metas'), findsOneWidget);
    expect(find.text('75,0 kg'), findsOneWidget);
    expect(find.text('85,0 kg'), findsOneWidget);
    expect(find.text('3.474 kcal'), findsOneWidget);
    expect(find.text('140 g'), findsOneWidget);
    expect(find.text('Agressivo'), findsOneWidget);
    await profileShot(tester, 'P6', 'goals_440');
    disposeProfileToasts();
  });

  testWidgets('editar peso alvo pelo sheet e salvar', (tester) async {
    registerGoals();
    await pumpProfile(tester, const GoalsScreen());
    await settleProfile(tester);
    await tester.tap(find.text('85,0 kg'));
    await settleProfile(tester, frames: 8);
    expect(find.text('Editar peso alvo'), findsOneWidget);
    await profileShot(tester, 'P6', 'goals_target_sheet');
    await tester.enterText(find.byType(TextField), '82,5');
    await tester.tap(find.text('Atualizar meta'));
    await settleProfile(tester, frames: 8);
    expect(find.text('82,5 kg'), findsOneWidget);
    await tester.tap(find.text('Salvar'));
    await settleProfile(tester, frames: 4);
    expect(repo.saved.single.targetWeightKg, 82.5);
    expect(repo.saved.single.goalPace, 'Agressivo');
    disposeProfileToasts();
  });

  testWidgets('meta calórica manual e volta à recomendação do HAVOK',
      (tester) async {
    registerGoals();
    await pumpProfile(tester, const GoalsScreen());
    await settleProfile(tester);
    await tester.tap(find.text('3.474 kcal'));
    await settleProfile(tester, frames: 8);
    await profileShot(tester, 'P6', 'goals_calorie_sheet');
    await tester.enterText(find.byType(TextField), '3800');
    await tester.tap(find.text('Atualizar meta'));
    await settleProfile(tester, frames: 8);
    expect(find.text('3.800 kcal'), findsOneWidget);
    expect(find.text('Definida por você'), findsOneWidget);

    await tester.tap(find.text('3.800 kcal'));
    await settleProfile(tester, frames: 8);
    await tester.tap(find.text('Usar recomendação do HAVOK'));
    await settleProfile(tester, frames: 8);
    expect(find.text('3.474 kcal'), findsOneWidget);
    await tester.tap(find.text('Salvar'));
    await settleProfile(tester, frames: 4);
    expect(repo.saved.single.customCalories, isFalse);
    expect(repo.saved.single.calories, 3474);
    disposeProfileToasts();
  });

  testWidgets('macros acima da meta bloqueiam o salvar', (tester) async {
    registerGoals(const UserGoals(
        calories: 1000, protein: 100, carbs: 100, fat: 100));
    await pumpProfile(tester, const GoalsScreen());
    await settleProfile(tester);
    expect(find.text('Soma dos macros excede a meta calórica.'), findsOneWidget);
    await tester.tap(find.text('Leve'));
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    await settleProfile(tester, frames: 4);
    expect(repo.saved, isEmpty);
    expect(profileToasts!.current?.message,
        'Soma dos macros excede a meta calórica.');
    disposeProfileToasts();
  });

  testWidgets('valor inválido no sheet mostra erro', (tester) async {
    registerGoals();
    await pumpProfile(tester, const GoalsScreen());
    await settleProfile(tester);
    await tester.tap(find.text('140 g'));
    await settleProfile(tester, frames: 8);
    await tester.enterText(find.byType(TextField), '0');
    await tester.tap(find.text('Atualizar meta'));
    await settleProfile(tester, frames: 4);
    expect(find.text('Informe um valor válido.'), findsOneWidget);
    disposeProfileToasts();
  });

  for (final (w, s, name) in profileConfigs) {
    testWidgets('layout $name sem overflow', (tester) async {
      registerGoals();
      await pumpProfile(tester, const GoalsScreen(), width: w, scale: s);
      await settleProfile(tester);
      expect(tester.takeException(), isNull);
      if (name != '440') await profileShot(tester, 'P6', 'goals_$name');
      disposeProfileToasts();
    });
  }
}
