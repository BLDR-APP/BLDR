import 'package:bldr_fitness/core/errors/failure.dart';

/// Uso diário do HAVOK decidido pelo servidor (plano grátis: 3/dia).
class HavokQuota {
  final int limit;
  final int used;
  final bool unlimited;
  const HavokQuota({
    required this.limit,
    required this.used,
    required this.unlimited,
  });

  static const freeLimit = 3;

  int get remaining => unlimited ? limit : (limit - used).clamp(0, limit);
  bool get exhausted => !unlimited && used >= limit;

  static HavokQuota? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final limit = (raw['limit'] as num?)?.toInt() ?? freeLimit;
    return HavokQuota(
      limit: limit,
      used: ((raw['used'] as num?)?.toInt() ?? 0).clamp(0, 999),
      unlimited: raw['unlimited'] == true,
    );
  }
}

/// HTTP 429 do gerar-resposta-havok: limite do plano grátis atingido.
class HavokDailyLimitFailure extends Failure {
  final HavokQuota quota;
  const HavokDailyLimitFailure(this.quota)
      : super('Limite diário do plano grátis atingido.');
}

/// Foto anexada (já comprimida pelo app) — câmera do composer ou foto de
/// refeição da Nutrição. Conta no mesmo limite diário.
class HavokImageAttachment {
  final String mediaType;
  final String base64;
  const HavokImageAttachment({required this.mediaType, required this.base64});

  Map<String, dynamic> toMap() => {'mediaType': mediaType, 'base64': base64};
}

/// Ingrediente de [HavokRecipe].
class HavokRecipeIngredient {
  final String name;
  final double? grams;
  const HavokRecipeIngredient(this.name, this.grams);
}

/// Receita/refeição sugerida pelo HAVOK (artifact `recipe` V2).
class HavokRecipe {
  final String title;
  final String? badge;
  final String? mealSlot;
  final double kcal;
  final double protein;
  final double carbs;
  final double fat;
  final List<HavokRecipeIngredient> ingredients;
  final bool fromPhoto;

  const HavokRecipe({
    required this.title,
    this.badge,
    this.mealSlot,
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.ingredients = const [],
    this.fromPhoto = false,
  });

  /// Soma dos gramas dos ingredientes; sem gramas → porção única de 100 g.
  double get totalGrams {
    final g = ingredients
        .map((i) => i.grams ?? 0)
        .fold<double>(0, (a, b) => a + b);
    return g > 0 ? g : 100;
  }

  static double? _n(Object? v) =>
      v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);

  /// null quando faltam campos (card antigo/rascunho não registrável).
  static HavokRecipe? fromArtifact(Map<String, dynamic>? data) {
    if (data == null) return null;
    final title = (data['title'] ?? data['nome'] ?? data['name'])?.toString();
    final kcal = _n(data['kcal'] ?? data['calorias'] ?? data['calories']);
    final p = _n(data['protein'] ?? data['proteina']);
    final c = _n(data['carbs'] ?? data['carboidratos']);
    final f = _n(data['fat'] ?? data['gordura']);
    if (title == null || title.trim().isEmpty) return null;
    if (kcal == null || p == null || c == null || f == null) return null;
    final raw = data['ingredients'] ?? data['ingredientes'];
    final ingredients = <HavokRecipeIngredient>[];
    if (raw is List) {
      for (final i in raw) {
        if (i is String && i.trim().isNotEmpty) {
          ingredients.add(HavokRecipeIngredient(i.trim(), null));
        } else if (i is Map && i['name'] != null) {
          ingredients.add(HavokRecipeIngredient(
              i['name'].toString(), _n(i['grams'])));
        }
      }
    }
    final slot = data['mealSlot']?.toString();
    return HavokRecipe(
      title: title.trim(),
      badge: data['badge']?.toString(),
      mealSlot: HavokMealWindow.keys.contains(slot) ? slot : null,
      kcal: kcal,
      protein: p,
      carbs: c,
      fat: f,
      ingredients: ingredients,
      fromPhoto: data['fromPhoto'] == true,
    );
  }
}

/// Janelas das 6 refeições do sheet "Em qual refeição registrar?" (frame
/// 63:261). Chaves = meal_type gravado pela Nutrição.
class HavokMealWindow {
  static const keys = [
    'breakfast',
    'snack',
    'lunch',
    'pre_workout',
    'post_workout',
    'dinner',
  ];

  /// Faixa exibida no tile (null = sem horário fixo, como Pós-treino).
  static ({int start, int end})? range(String key) => switch (key) {
        'breakfast' => (start: 7, end: 10),
        'snack' => (start: 10, end: 12),
        'lunch' => (start: 12, end: 15),
        'pre_workout' => (start: 15, end: 18),
        'dinner' => (start: 19, end: 22),
        _ => null,
      };

  /// Pré-seleção: a refeição indicada pelo HAVOK; senão, pelo horário.
  static String suggested(DateTime now, {String? recipeSlot}) {
    if (recipeSlot != null && keys.contains(recipeSlot)) return recipeSlot;
    final h = now.hour;
    if (h < 10) return 'breakfast';
    if (h < 12) return 'snack';
    if (h < 15) return 'lunch';
    if (h < 18) return 'pre_workout';
    if (h < 19) return 'post_workout';
    return 'dinner';
  }
}
