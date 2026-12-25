/// Catálogo de leitura do Apple Health (Rev. 1.1 — ampliação de ACESSO).
///
/// Só capacidade técnica de autorização e leitura sob demanda. Nenhum
/// consumidor (Home, Treino, Nutrição, HAVOK, Analytics…) usa estes tipos;
/// o uso futuro depende de autorização específica do responsável. Nada é
/// coletado automaticamente, persistido, sincronizado ou compartilhado.
/// Classificação completa: docs/profile/APPLE_HEALTH_DATA_CATALOG.md.
library;

enum HealthReadGroup {
  activity,
  energy,
  workouts,
  bodyComposition,
  cardiovascular,
  sleepRecovery,
  nutrition,
  hydration,
  sports,
}

/// Como o HealthKit agrega o tipo.
enum HealthAggregation { sum, discrete, category, workout }

/// Tipos ELIGIBLE/EXISTING. `key` espelha o catálogo nativo
/// (`ios/Runner/HealthKitService.swift`); `unit` é a unidade HealthKit
/// devolvida, preservada como veio.
enum HealthReadType {
  // Atividade
  steps('steps', HealthReadGroup.activity, 'count', HealthAggregation.sum),
  distanceWalkingRunning('distance_walking_running', HealthReadGroup.activity,
      'm', HealthAggregation.sum),
  distanceCycling(
      'distance_cycling', HealthReadGroup.activity, 'm', HealthAggregation.sum),
  distanceSwimming('distance_swimming', HealthReadGroup.activity, 'm',
      HealthAggregation.sum),
  swimmingStrokes('swimming_strokes', HealthReadGroup.activity, 'count',
      HealthAggregation.sum),
  exerciseTime(
      'exercise_time', HealthReadGroup.activity, 'min', HealthAggregation.sum),
  standTime(
      'stand_time', HealthReadGroup.activity, 'min', HealthAggregation.sum),
  flightsClimbed('flights_climbed', HealthReadGroup.activity, 'count',
      HealthAggregation.sum),
  // Energia
  activeEnergy(
      'active_energy', HealthReadGroup.energy, 'kcal', HealthAggregation.sum,
      existing: true),
  basalEnergy(
      'basal_energy', HealthReadGroup.energy, 'kcal', HealthAggregation.sum),
  // Treinos
  workouts('workouts', HealthReadGroup.workouts, '', HealthAggregation.workout,
      existing: true),
  // Composição corporal
  bodyMass('body_mass', HealthReadGroup.bodyComposition, 'kg',
      HealthAggregation.discrete),
  height('height', HealthReadGroup.bodyComposition, 'cm',
      HealthAggregation.discrete),
  bodyMassIndex('body_mass_index', HealthReadGroup.bodyComposition, 'count',
      HealthAggregation.discrete),
  bodyFatPercentage('body_fat_percentage', HealthReadGroup.bodyComposition, '%',
      HealthAggregation.discrete),
  leanBodyMass('lean_body_mass', HealthReadGroup.bodyComposition, 'kg',
      HealthAggregation.discrete),
  // Cardiovascular
  heartRate('heart_rate', HealthReadGroup.cardiovascular, 'count/min',
      HealthAggregation.discrete,
      existing: true),
  restingHeartRate('resting_heart_rate', HealthReadGroup.cardiovascular,
      'count/min', HealthAggregation.discrete),
  walkingHeartRateAverage('walking_heart_rate_average',
      HealthReadGroup.cardiovascular, 'count/min', HealthAggregation.discrete),
  heartRateVariabilitySdnn('heart_rate_variability_sdnn',
      HealthReadGroup.cardiovascular, 'ms', HealthAggregation.discrete),
  vo2Max('vo2_max', HealthReadGroup.cardiovascular, 'ml/kg*min',
      HealthAggregation.discrete),
  heartRateRecoveryOneMinute('heart_rate_recovery_one_minute',
      HealthReadGroup.cardiovascular, 'count/min', HealthAggregation.discrete),
  // Sono e recuperação
  sleepAnalysis('sleep_analysis', HealthReadGroup.sleepRecovery, 's',
      HealthAggregation.category),
  respiratoryRate('respiratory_rate', HealthReadGroup.sleepRecovery,
      'count/min', HealthAggregation.discrete),
  oxygenSaturation('oxygen_saturation', HealthReadGroup.sleepRecovery, '%',
      HealthAggregation.discrete),
  // Nutrição
  dietaryEnergy('dietary_energy', HealthReadGroup.nutrition, 'kcal',
      HealthAggregation.sum),
  dietaryProtein(
      'dietary_protein', HealthReadGroup.nutrition, 'g', HealthAggregation.sum),
  dietaryCarbohydrates('dietary_carbohydrates', HealthReadGroup.nutrition, 'g',
      HealthAggregation.sum),
  dietaryFatTotal('dietary_fat_total', HealthReadGroup.nutrition, 'g',
      HealthAggregation.sum),
  dietaryFiber(
      'dietary_fiber', HealthReadGroup.nutrition, 'g', HealthAggregation.sum),
  dietarySugar(
      'dietary_sugar', HealthReadGroup.nutrition, 'g', HealthAggregation.sum),
  // Hidratação
  dietaryWater(
      'dietary_water', HealthReadGroup.hydration, 'mL', HealthAggregation.sum),
  // Esportes
  runningSpeed('running_speed', HealthReadGroup.sports, 'm/s',
      HealthAggregation.discrete),
  runningPower(
      'running_power', HealthReadGroup.sports, 'W', HealthAggregation.discrete),
  runningStrideLength('running_stride_length', HealthReadGroup.sports, 'm',
      HealthAggregation.discrete),
  runningVerticalOscillation('running_vertical_oscillation',
      HealthReadGroup.sports, 'cm', HealthAggregation.discrete),
  runningGroundContactTime('running_ground_contact_time',
      HealthReadGroup.sports, 'ms', HealthAggregation.discrete),
  cyclingSpeed('cycling_speed', HealthReadGroup.sports, 'm/s',
      HealthAggregation.discrete),
  cyclingPower(
      'cycling_power', HealthReadGroup.sports, 'W', HealthAggregation.discrete),
  cyclingCadence('cycling_cadence', HealthReadGroup.sports, 'count/min',
      HealthAggregation.discrete);

  final String key;
  final HealthReadGroup group;
  final String unit;
  final HealthAggregation aggregation;

  /// Já era lido antes desta etapa (requestPermission original).
  final bool existing;

  const HealthReadType(this.key, this.group, this.unit, this.aggregation,
      {this.existing = false});

  bool get isQuantity =>
      aggregation == HealthAggregation.sum ||
      aggregation == HealthAggregation.discrete;

  static HealthReadType? fromKey(String key) {
    for (final t in values) {
      if (t.key == key) return t;
    }
    return null;
  }

  static Set<HealthReadType> ofGroup(HealthReadGroup g) =>
      values.where((t) => t.group == g).toSet();
}

/// Leitura de quantidade. `hasData == false` NÃO significa permissão negada:
/// o iOS devolve vazio tanto sem registros quanto com leitura negada.
class HealthQuantityReading {
  final HealthReadType type;
  final bool hasData;
  final String unit;
  final double? sum;
  final double? average;
  final double? min;
  final double? max;

  /// Para leituras do registro mais recente.
  final double? latest;
  final DateTime? start;
  final DateTime? end;

  /// Nomes das origens (iPhone, Apple Watch, apps) como o HealthKit informou.
  final List<String> sources;

  const HealthQuantityReading({
    required this.type,
    required this.hasData,
    required this.unit,
    this.sum,
    this.average,
    this.min,
    this.max,
    this.latest,
    this.start,
    this.end,
    this.sources = const [],
  });
}

enum SleepStage {
  inBed,
  asleepUnspecified,
  awake,
  asleepCore,
  asleepDeep,
  asleepRem
}

class HealthSleepReading {
  final bool hasData;
  final Map<SleepStage, Duration> stages;
  final List<String> sources;

  const HealthSleepReading({
    required this.hasData,
    this.stages = const {},
    this.sources = const [],
  });

  /// Tempo dormindo (todos os estágios de sono, sem "na cama" e "acordado").
  Duration get asleep => [
        SleepStage.asleepUnspecified,
        SleepStage.asleepCore,
        SleepStage.asleepDeep,
        SleepStage.asleepRem,
      ].fold(Duration.zero, (a, s) => a + (stages[s] ?? Duration.zero));
}

/// Resultado do pedido de acesso. `sheetCompleted` só diz que a folha do
/// sistema foi concluída; o iOS não informa se a LEITURA foi concedida.
class HealthReadAccessRequest {
  final bool sheetCompleted;
  final Set<HealthReadType> requested;
  const HealthReadAccessRequest(
      {required this.sheetCompleted, required this.requested});
}
