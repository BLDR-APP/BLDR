import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/auth/domain/entities/auth_user.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_v2.dart';
import 'package:bldr_fitness/features/club/domain/repositories/havok_exercise_catalog.dart';
import 'package:bldr_fitness/features/club/domain/usecases/havok_v2_usecases.dart';
import 'package:bldr_fitness/features/nutrition/domain/usecases/nutrition_usecases.dart';
import 'package:bldr_fitness/features/onboarding/domain/usecases/onboarding_usecases.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/workouts/domain/usecases/workout_usecases.dart';

import '../auth/auth_usecases_test.dart' show FakeAuthRepository;
import '../nutrition/nutrition_usecases_test.dart'
    show FakeDiaryRepository, FakeXpRepository;
import '../onboarding/onboarding_usecases_test.dart'
    show FakeOnboardingRepository, FakeWorkoutTemplateRepository;

class FakeCatalog implements HavokExerciseCatalog {
  final Map<String, HavokCatalogMatch> known;
  final List<String> calls = [];
  FakeCatalog(this.known);
  @override
  Future<HavokCatalogMatch?> resolve(String searchEn) async {
    calls.add(searchEn);
    return known[searchEn];
  }
}

void main() {
  group('HavokQuota', () {
    test('restantes e esgotado', () {
      const q = HavokQuota(limit: 3, used: 2, unlimited: false);
      expect(q.remaining, 1);
      expect(q.exhausted, isFalse);
      expect(const HavokQuota(limit: 3, used: 3, unlimited: false).exhausted,
          isTrue);
      expect(const HavokQuota(limit: 3, used: 9, unlimited: true).exhausted,
          isFalse);
    });

    test('fromMap do corpo do servidor', () {
      final q = HavokQuota.fromMap({'limit': 3, 'used': 3, 'unlimited': false})!;
      expect(q.exhausted, isTrue);
      expect(HavokQuota.fromMap(null), isNull);
    });
  });

  group('HavokRecipe / HavokMealWindow', () {
    final data = {
      'title': 'Bowl de frango',
      'badge': 'Pós-treino',
      'mealSlot': 'post_workout',
      'kcal': 520,
      'protein': 42,
      'carbs': 55,
      'fat': 12,
      'ingredients': [
        {'name': 'Frango', 'grams': 150},
        {'name': 'Arroz', 'grams': 250},
        'Salada',
      ],
    };

    test('parse e total de gramas', () {
      final r = HavokRecipe.fromArtifact(data)!;
      expect(r.ingredients.length, 3);
      expect(r.totalGrams, 400);
      expect(HavokRecipe.fromArtifact({'title': 'x'}), isNull);
    });

    test('pré-seleção: refeição do HAVOK, senão horário', () {
      expect(HavokMealWindow.suggested(DateTime(2026, 1, 1, 8)), 'breakfast');
      expect(HavokMealWindow.suggested(DateTime(2026, 1, 1, 11)), 'snack');
      expect(HavokMealWindow.suggested(DateTime(2026, 1, 1, 13)), 'lunch');
      expect(HavokMealWindow.suggested(DateTime(2026, 1, 1, 16)), 'pre_workout');
      expect(HavokMealWindow.suggested(DateTime(2026, 1, 1, 18, 30)),
          'post_workout');
      expect(HavokMealWindow.suggested(DateTime(2026, 1, 1, 20)), 'dinner');
      expect(
          HavokMealWindow.suggested(DateTime(2026, 1, 1, 8),
              recipeSlot: 'post_workout'),
          'post_workout');
      expect(HavokMealWindow.keys.length, 6);
    });

    test('LogHavokRecipe grava no diário de hoje com os macros do card',
        () async {
      final auth = FakeAuthRepository()..user = const AuthUser(id: 'u1');
      final diary = FakeDiaryRepository();
      final xp = FakeXpRepository();
      final result = await LogHavokRecipe(auth, LogMeal(diary, xp))(
        recipe: HavokRecipe.fromArtifact(data)!,
        mealSlot: 'post_workout',
        now: DateTime(2026, 12, 27, 18),
      );
      expect(result.isSuccess, isTrue);
      final e = diary.entries.single;
      expect(e.mealType, 'post_workout');
      expect(e.date, DateTime(2026, 12, 27));
      expect(e.foodName, 'Bowl de frango');
      expect(e.macros.calories, closeTo(520, 1));
      expect(e.macros.protein, closeTo(42, 1));
    });

    test('LogHavokRecipe recusa refeição inválida e sem usuário', () async {
      final diary = FakeDiaryRepository();
      final use = LogHavokRecipe(
          FakeAuthRepository()..user = const AuthUser(id: 'u1'),
          LogMeal(diary, FakeXpRepository()));
      final r = HavokRecipe.fromArtifact(data)!;
      expect((await use(recipe: r, mealSlot: 'brunch')).isFailure, isTrue);
      final noUser =
          LogHavokRecipe(FakeAuthRepository(), LogMeal(diary, FakeXpRepository()));
      expect((await noUser(recipe: r, mealSlot: 'lunch')).isFailure, isTrue);
      expect(diary.entries, isEmpty);
    });
  });

  group('ResolveHavokExercises', () {
    test('ExerciseDB por search_en; sem match → free_name localizado',
        () async {
      final catalog = FakeCatalog({
        'barbell bench press':
            const HavokCatalogMatch(exerciseId: 'ex-1', exerciseDbId: 'db-1'),
      });
      final out = await ResolveHavokExercises(catalog)([
        {'name_localized': 'Supino reto', 'search_en': 'Barbell Bench Press'},
        {'nome': 'Remada exótica', 'search_en': 'weird row'},
        {'nome': 'Agachamento', 'exercise_id': 'ex-0'},
      ]);
      expect(out[0]['exercise_id'], 'ex-1');
      expect(out[0]['exercise_db_id'], 'db-1');
      expect(out[0]['nome'], 'Supino reto');
      expect(out[1]['exercise_id'], isNull);
      expect(out[1]['resolution'], 'FREE_NAME');
      expect(out[1]['name_localized'], 'Remada exótica');
      expect(out[2]['exercise_id'], 'ex-0');
      expect(catalog.calls, ['barbell bench press', 'weird row']);
    });

    test('bestExerciseMatch: idêntico, senão o mais curto com todas as palavras',
        () {
      final names = ['barbell bench press', 'incline barbell bench press'];
      expect(bestExerciseMatch('Barbell bench press', names, (n) => n),
          'barbell bench press');
      expect(bestExerciseMatch('incline bench', names, (n) => n),
          'incline barbell bench press');
      expect(bestExerciseMatch('deadlift', names, (n) => n), isNull);
    });

    test('onboarding: exercício resolvido vira canônico; o resto, free_name',
        () async {
      final repo = FakeOnboardingRepository()
        ..generatePlanResult = const Result.success({
          'semana': [
            {
              'dia': 'Segunda',
              'tipo': 'treino',
              'nome': 'Treino A',
              'exercicios': [
                {
                  'nome': 'Supino reto',
                  'name_localized': 'Supino reto',
                  'search_en': 'barbell bench press',
                  'series': 4,
                  'repeticoes': '8-12'
                },
                {
                  'nome': 'Panca strana',
                  'search_en': 'nothing here',
                  'series': 3,
                  'repeticoes': '10'
                },
              ],
            },
          ],
        });
      final templates = FakeWorkoutTemplateRepository();
      final result = await GenerateOnboardingPlan(
        repo,
        CreateWorkoutTemplate(templates),
        resolveExercises: ResolveHavokExercises(FakeCatalog({
          'barbell bench press':
              const HavokCatalogMatch(exerciseId: 'ex-1', exerciseDbId: 'db-1'),
        })),
      )({});
      expect(result.isSuccess, isTrue);
      final ex = templates.created.single.exercises;
      expect(ex[0].exercise?.id, 'ex-1');
      expect(ex[0].freeName, isNull);
      expect(ex[1].exercise, isNull);
      expect(ex[1].freeName, 'Panca strana');
    });
  });
}
