import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_v2.dart';
import 'package:bldr_fitness/features/club/domain/repositories/havok_exercise_catalog.dart';
import 'package:bldr_fitness/features/nutrition/domain/entities/food_item.dart';
import 'package:bldr_fitness/features/nutrition/domain/usecases/nutrition_usecases.dart';

/// Registra a receita do card do HAVOK no diário de hoje, na refeição
/// escolhida no sheet (6 refeições). A receita vira um alimento em memória
/// com macros por 100 g derivados do total; a porção é o total de gramas,
/// então kcal e macros do diário batem com os do card.
class LogHavokRecipe {
  final AuthRepository _auth;
  final LogMeal _logMeal;
  const LogHavokRecipe(this._auth, this._logMeal);

  static FoodItem foodFor(HavokRecipe recipe) {
    final factor = 100 / recipe.totalGrams;
    return FoodItem(
      name: recipe.title,
      caloriesPer100g: recipe.kcal * factor,
      proteinPer100g: recipe.protein * factor,
      carbsPer100g: recipe.carbs * factor,
      fatPer100g: recipe.fat * factor,
    );
  }

  Future<Result<void>> call({
    required HavokRecipe recipe,
    required String mealSlot,
    DateTime? now,
  }) async {
    final userId = _auth.currentUser?.id;
    if (userId == null) {
      return const Result.failure(AuthFailure('Usuário não autenticado.'));
    }
    if (!HavokMealWindow.keys.contains(mealSlot)) {
      return const Result.failure(ValidationFailure('Refeição inválida.'));
    }
    final t = now ?? DateTime.now();
    return _logMeal(
      userId: userId,
      mealType: mealSlot,
      mealDate: DateTime(t.year, t.month, t.day),
      food: foodFor(recipe),
      quantityGrams: recipe.totalGrams,
      unit: 'g',
    );
  }
}

/// HAVOK v2 — exercícios gerados (chat e onboarding) com `name_localized`
/// (idioma do app) e `search_en`. Já resolvidos pelo servidor passam direto;
/// os demais são buscados na ExerciseDB por `search_en`. Sem match: ficam
/// sem exercise_id e o template grava `free_name = name_localized`. Nunca
/// falha (nada de 422 por exercício desconhecido).
class ResolveHavokExercises {
  final HavokExerciseCatalog _catalog;
  const ResolveHavokExercises(this._catalog);

  static String displayName(Map<String, dynamic> e) {
    for (final k in const ['name_localized', 'nome', 'name']) {
      final v = e[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return 'Exercício';
  }

  Future<List<Map<String, dynamic>>> call(List<dynamic> raw) async {
    final cache = <String, HavokCatalogMatch?>{};
    final out = <Map<String, dynamic>>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final e = Map<String, dynamic>.from(item);
      final name = displayName(e);
      e['nome'] = name;
      e['name_localized'] = name;
      if (e['exercise_id'] is String &&
          (e['exercise_id'] as String).isNotEmpty) {
        out.add(e);
        continue;
      }
      final term = (e['search_en'] as String?)?.trim().toLowerCase() ?? '';
      HavokCatalogMatch? match;
      if (term.isNotEmpty) {
        if (!cache.containsKey(term)) {
          try {
            cache[term] = await _catalog.resolve(term);
          } catch (_) {
            cache[term] = null;
          }
        }
        match = cache[term];
      }
      if (match != null) {
        e['exercise_id'] = match.exerciseId;
        e['exercise_db_id'] = match.exerciseDbId;
        e['resolution'] = 'EXERCISEDB';
      } else {
        e['exercise_id'] = null;
        e['exercise_db_id'] = null;
        e['resolution'] = 'FREE_NAME';
      }
      out.add(e);
    }
    return out;
  }
}

/// Melhor candidato da ExerciseDB para [query] (inglês): nome idêntico;
/// senão o mais curto que contém todas as palavras da busca.
T? bestExerciseMatch<T>(String query, List<T> candidates, String Function(T) nameOf) {
  String norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  final q = norm(query);
  if (q.isEmpty) return null;
  final tokens = q.split(' ');
  T? best;
  var bestLen = 1 << 30;
  for (final c in candidates) {
    final n = norm(nameOf(c));
    if (n == q) return c;
    final words = n.split(' ').toSet();
    if (tokens.every(words.contains) && n.length < bestLen) {
      best = c;
      bestLen = n.length;
    }
  }
  return best;
}
