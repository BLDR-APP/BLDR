/// Regras puras do Onboarding V2 (Figma mkRHTqXTGtkkmrhiTD2ZQz).
///
/// Os valores CANÔNICOS persistidos em `user_profiles.onboarding_data` e
/// enviados ao `gerar-plano-havok` continuam os mesmos do onboarding legado
/// (strings em português, peso em kg, altura em cm). Os textos exibidos vêm
/// dos .arb; aqui só há identificadores e números.
library;

import 'dart:math' as math;

// ── valores canônicos (contrato com o backend — NÃO traduzir) ──────────────

abstract final class OnboardingGoal {
  static const loseFat = 'Perder Gordura';
  static const maintain = 'Manter o Peso';
  static const gainMuscle = 'Ganhar Massa Muscular';
  static const all = [loseFat, maintain, gainMuscle];
}

abstract final class OnboardingPace {
  static const light = 'Leve';
  static const moderate = 'Moderado';
  static const aggressive = 'Agressivo';
  static const all = [light, moderate, aggressive];
}

abstract final class OnboardingGender {
  static const male = 'Masculino';
  static const female = 'Feminino';
}

abstract final class OnboardingExperience {
  static const beginner = 'Iniciante (0-6 meses)';
  static const intermediate = 'Intermediário (6 meses - 2 anos)';
  static const advanced = 'Avançado (Mais de 2 anos)';
  static const all = [beginner, intermediate, advanced];
}

abstract final class OnboardingActivity {
  static const sedentary = 'Sedentário';
  static const light = 'Levemente Ativo';
  static const active = 'Ativo';
  static const veryActive = 'Muito Ativo';
  static const all = [sedentary, light, active, veryActive];
}

abstract final class OnboardingDuration {
  static const all = ['30-45 min', '45-60 min', '60-90 min', '90+ min'];
}

abstract final class OnboardingEnvironment {
  static const gym = 'Academia Completa';
  static const home = 'Casa com Equipamentos';

  /// Frame 3:11: "Apenas Peso Corporal". Valor já aceito pelo
  /// `gerar-plano-havok` (texto livre no prompt) — nunca rejeitado.
  static const bodyweight = 'Apenas Peso Corporal';
  static const all = [gym, home, bodyweight];
}

abstract final class OnboardingEquipment {
  static const all = [
    'Halteres',
    'Kettlebell',
    'Elásticos',
    'Barra de Pull-up',
    'Banco',
    'Outro',
  ];
}

abstract final class OnboardingSports {
  static const all = [
    'Musculação',
    'Crossfit',
    'Corrida',
    'Ciclismo',
    'Futebol',
    'Natação',
    'Outro',
  ];
}

abstract final class OnboardingInjury {
  static const none = 'Nenhuma lesão atual';
  static const other = 'Outro';
  static const regions = [
    'Ombro / Rotador',
    'Joelho',
    'Lombar / Coluna',
    'Quadril',
    'Cotovelo / Pulso',
    'Tornozelo / Pé',
  ];
}

const kDefaultSplitPreference = 'Deixa a HAVOK decidir';

/// Grupos do frame 3:107 (ordem do mockup) → IDs gravados em `muscle_focus`
/// (mesmos IDs do onboarding legado).
const Map<String, List<String>> kMuscleGroups = {
  'chest': ['chest'],
  'back': ['lats', 'upper_back'],
  'shoulders': ['shoulder'],
  'biceps': ['biceps'],
  'triceps': ['triceps'],
  'abs': ['abs', 'obliques'],
  'quads': ['quads'],
  'hamstrings': ['harmstrings'],
  'glutes': ['glutes'],
  'lower_back': ['lower_back'],
  'calves': ['calves'],
  'forearm': ['forearm'],
};

// ── unidades ───────────────────────────────────────────────────────────────

enum OnboardingUnits { metric, imperial }

abstract final class UnitConversion {
  static const double lbPerKg = 2.2046226218;
  static const double cmPerInch = 2.54;

  static double kgToLb(double kg) => kg * lbPerKg;
  static double lbToKg(double lb) => lb / lbPerKg;
  static double cmToInches(double cm) => cm / cmPerInch;
  static double inchesToCm(double inches) => inches * cmPerInch;

  /// (pés, polegadas) arredondados para a polegada mais próxima.
  static (int, int) cmToFeetInches(double cm) {
    final total = cmToInches(cm).round();
    return (total ~/ 12, total % 12);
  }

  static double feetInchesToCm(int feet, int inches) =>
      inchesToCm((feet * 12 + inches).toDouble());

  /// Peso na unidade de exibição.
  static double weightIn(OnboardingUnits u, double kg) =>
      u == OnboardingUnits.metric ? kg : kgToLb(kg);

  /// Peso exibido → kg canônico.
  static double weightToKg(OnboardingUnits u, double value) =>
      u == OnboardingUnits.metric ? value : lbToKg(value);

  /// Passo do seletor de peso: 0,5 kg ou 1 lb.
  static double weightStep(OnboardingUnits u) =>
      u == OnboardingUnits.metric ? 0.5 : 1;
}

/// Limites dos seletores (canônicos).
abstract final class OnboardingLimits {
  static const minAge = 14, maxAge = 90;
  static const double minHeightCm = 120, maxHeightCm = 230;
  static const double minWeightKg = 35, maxWeightKg = 250;
}

double _roundTo(double v, double step) => (v / step).round() * step;

// ── fluxo ──────────────────────────────────────────────────────────────────

/// Ritmo só faz sentido quando há mudança de peso (frame 2:141).
bool goalHasPace(String goal) =>
    goal == OnboardingGoal.loseFat || goal == OnboardingGoal.gainMuscle;

/// Etapa 04 (peso alvo) é pulada ao manter o peso.
bool showsTargetWeightStep(String goal) => goalHasPace(goal);

/// Taxa semanal (kg/semana) exibida nos cartões de ritmo e usada na
/// estimativa de prazo. Perda segue o frame (0,3/0,6/0,9); ganho é mais
/// conservador para hipertrofia limpa.
double paceKgPerWeek(String goal, String pace) {
  final i = math.max(0, OnboardingPace.all.indexOf(pace));
  if (goal == OnboardingGoal.loseFat) return const [0.3, 0.6, 0.9][i];
  if (goal == OnboardingGoal.gainMuscle) return const [0.2, 0.3, 0.4][i];
  return 0;
}

/// Peso alvo padrão (kg): -5 kg / -10 lb na perda, +5 kg / +10 lb no ganho,
/// arredondado ao passo do seletor da unidade e dentro dos limites.
double defaultTargetWeightKg(
    String goal, double currentKg, OnboardingUnits units) {
  final current = UnitConversion.weightIn(units, currentKg);
  final offset = units == OnboardingUnits.metric ? 5.0 : 10.0;
  final sign = goal == OnboardingGoal.loseFat
      ? -1
      : goal == OnboardingGoal.gainMuscle
          ? 1
          : 0;
  final shown =
      _roundTo(current + sign * offset, UnitConversion.weightStep(units));
  return clampTargetWeightKg(
      goal, currentKg, UnitConversion.weightToKg(units, shown), units);
}

/// Mantém o alvo na direção do objetivo (abaixo do atual na perda, acima no
/// ganho, pelo menos um passo de distância) e dentro dos limites — o prazo
/// estimado nunca fica zero ou negativo.
double clampTargetWeightKg(
    String goal, double currentKg, double targetKg, OnboardingUnits units) {
  final step =
      UnitConversion.weightToKg(units, UnitConversion.weightStep(units));
  var t = targetKg
      .clamp(OnboardingLimits.minWeightKg, OnboardingLimits.maxWeightKg)
      .toDouble();
  if (goal == OnboardingGoal.loseFat && t > currentKg - step) {
    t = math.max(OnboardingLimits.minWeightKg, currentKg - step);
  } else if (goal == OnboardingGoal.gainMuscle && t < currentKg + step) {
    t = math.min(OnboardingLimits.maxWeightKg, currentKg + step);
  }
  return t;
}

bool isValidTargetWeight(String goal, double currentKg, double targetKg) {
  if (goal == OnboardingGoal.loseFat) return targetKg < currentKg;
  if (goal == OnboardingGoal.gainMuscle) return targetKg > currentKg;
  return true;
}

/// Semanas até a meta (≥ 1) ou null quando não há meta de peso.
int? weeksToGoal(String goal, String pace, double currentKg, double? targetKg) {
  if (targetKg == null || !goalHasPace(goal)) return null;
  if (!isValidTargetWeight(goal, currentKg, targetKg)) return null;
  final rate = paceKgPerWeek(goal, pace);
  if (rate <= 0) return null;
  return math.max(1, ((currentKg - targetKg).abs() / rate).ceil());
}

// ── seleções exclusivas ────────────────────────────────────────────────────

/// Foco muscular (frame 3:107). Lista vazia = "Todos os músculos
/// (equilibrado)". Marcar um grupo desmarca "Todos"; desmarcar o último
/// volta para "Todos". Sem limite de grupos.
Set<String> toggleMuscleGroup(Set<String> selected, String group) {
  final next = {...selected};
  if (!next.remove(group)) next.add(group);
  return next;
}

/// IDs canônicos de `muscle_focus` para os grupos marcados (vazio = todos).
List<String> muscleFocusIds(Set<String> groups) => [
      for (final g in kMuscleGroups.keys)
        if (groups.contains(g)) ...kMuscleGroups[g]!,
    ];

/// Lesões (frame 3:207): "Nenhuma lesão atual" é exclusiva. Marcar uma
/// região tira a "Nenhuma"; esvaziar volta para "Nenhuma".
List<String> toggleInjury(List<String> current, String option) {
  if (option == OnboardingInjury.none) return const [OnboardingInjury.none];
  final next = current.where((e) => e != OnboardingInjury.none).toList();
  if (!next.remove(option)) next.add(option);
  return next.isEmpty ? const [OnboardingInjury.none] : next;
}

/// Lesões canônicas incluindo "Outro" quando há texto livre.
List<String> injuriesWithOther(List<String> injuries, String otherText) {
  final hasText = otherText.trim().isNotEmpty;
  final base = injuries.where((e) => e != OnboardingInjury.other).toList();
  if (!hasText) return base.isEmpty ? const [OnboardingInjury.none] : base;
  return [
    ...base.where((e) => e != OnboardingInjury.none),
    OnboardingInjury.other
  ];
}

// ── nutrição (fórmula do onboarding legado, inalterada) ───────────────────

class NutritionTargets {
  final int tdee;
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final double hydrationLiters;

  const NutritionTargets({
    required this.tdee,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.hydrationLiters,
  });
}

/// Harris-Benedict revisada × NEAT ± ajuste do ritmo (mesmos números do
/// onboarding legado). Sempre recebe kg/cm. Null se faltar dado.
NutritionTargets? calculateNutrition({
  required double weightKg,
  required double heightCm,
  required int age,
  required String gender,
  required String activityLevel,
  required String goal,
  required String pace,
}) {
  if (weightKg <= 0 ||
      heightCm <= 0 ||
      age <= 0 ||
      gender.isEmpty ||
      activityLevel.isEmpty ||
      goal.isEmpty) {
    return null;
  }
  final bmr = gender == OnboardingGender.male
      ? 88.362 + 13.397 * weightKg + 4.799 * heightCm - 5.677 * age
      : 447.593 + 9.247 * weightKg + 3.098 * heightCm - 4.330 * age;
  final neat = switch (activityLevel) {
    OnboardingActivity.light => 1.375,
    OnboardingActivity.active => 1.55,
    OnboardingActivity.veryActive => 1.725,
    _ => 1.2,
  };
  final tdee = bmr * neat;
  final i = OnboardingPace.all.indexOf(pace);
  var target = tdee;
  if (goal == OnboardingGoal.loseFat && i >= 0) {
    target -= const [250, 500, 750][i];
  } else if (goal == OnboardingGoal.gainMuscle && i >= 0) {
    target += const [200, 350, 500][i];
  }
  final protein = weightKg * 2.0;
  final fat = weightKg * 0.8;
  final carbs = math.max(0.0, (target - protein * 4 - fat * 9) / 4);
  return NutritionTargets(
    tdee: tdee.round(),
    calories: target.round(),
    protein: protein.round(),
    carbs: carbs.round(),
    fat: fat.round(),
    hydrationLiters: double.parse((weightKg * 40 / 1000).toStringAsFixed(1)),
  );
}
