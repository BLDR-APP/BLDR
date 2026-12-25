import HealthKit
import Flutter

class HealthKitService: NSObject {
  static let shared = HealthKitService()
  let healthStore = HKHealthStore()
  private var hrObserverQuery: HKObserverQuery?
  private var eventSink: FlutterEventSink?

  // MARK: — Permissão
  func requestPermission(result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else {
      result(false); return
    }
    let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
    let caloriesType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
    let workoutType = HKObjectType.workoutType()
    healthStore.requestAuthorization(
      toShare: [caloriesType],
      read: [hrType, caloriesType, workoutType]
    ) { success, _ in
      DispatchQueue.main.async { result(success) }
    }
  }

  // MARK: — Treinos recentes do Apple Health
  func fetchRecentWorkouts(
      lookbackHours: Double,
      limit: Int,
      result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else {
      result(FlutterError(
        code: "HEALTH_DATA_UNAVAILABLE",
        message: "O Apple Health não está disponível neste dispositivo.",
        details: nil))
      return
    }

    let now = Date()
    let start = now.addingTimeInterval(-max(1, lookbackHours) * 60 * 60)
    let predicate = HKQuery.predicateForSamples(
      withStart: start,
      end: now,
      options: .strictEndDate)
    let sort = NSSortDescriptor(
      key: HKSampleSortIdentifierEndDate,
      ascending: false)
    let query = HKSampleQuery(
      sampleType: HKObjectType.workoutType(),
      predicate: predicate,
      limit: max(1, min(limit, 50)),
      sortDescriptors: [sort]
    ) { _, samples, error in
      if let error = error {
        DispatchQueue.main.async {
          result(FlutterError(
            code: "HEALTH_WORKOUT_QUERY_FAILED",
            message: "Não foi possível consultar os treinos do Apple Health.",
            details: error.localizedDescription))
        }
        return
      }

      let workouts = (samples as? [HKWorkout]) ?? []
      let formatter = ISO8601DateFormatter()
      let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
      let bpmUnit = HKUnit.count().unitDivided(by: .minute())

      let payload: [[String: Any]] = workouts.map { workout in
        var item: [String: Any] = [
          "id": workout.uuid.uuidString,
          "provider": "apple_watch",
          "activity_type": self.activityName(for: workout.workoutActivityType),
          "started_at": formatter.string(from: workout.startDate),
          "ended_at": formatter.string(from: workout.endDate),
          "duration_s": Int(workout.duration.rounded()),
          "source_name": workout.sourceRevision.source.name,
        ]

        if let calories = workout.totalEnergyBurned?.doubleValue(for: .kilocalorie()) {
          item["calories"] = Int(calories.rounded())
        }
        if let distance = workout.totalDistance?.doubleValue(for: .meter()) {
          item["distance_km"] = distance / 1000
        }
        if let averageHeartRate = workout.statistics(for: heartRateType)?
          .averageQuantity()?.doubleValue(for: bpmUnit) {
          item["average_heart_rate"] = Int(averageHeartRate.rounded())
        }
        return item
      }

      DispatchQueue.main.async { result(payload) }
    }
    healthStore.execute(query)
  }

  private func activityName(for type: HKWorkoutActivityType) -> String {
    switch type {
    case .traditionalStrengthTraining, .functionalStrengthTraining:
      return "Musculação"
    case .running:
      return "Corrida"
    case .walking:
      return "Caminhada"
    case .cycling:
      return "Ciclismo"
    case .swimming:
      return "Natação"
    case .highIntensityIntervalTraining:
      return "HIIT"
    case .yoga:
      return "Yoga"
    case .soccer:
      return "Futebol"
    case .tennis:
      return "Tênis"
    case .rowing:
      return "Remo"
    case .stairClimbing:
      return "Escada"
    case .elliptical:
      return "Elíptico"
    case .dance:
      return "Dança"
    case .pilates:
      return "Pilates"
    default:
      return "Treino"
    }
  }

  func checkPermission(result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else {
      result(false); return
    }
    let caloriesType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
    let status = healthStore.authorizationStatus(for: caloriesType)
    result(status == .sharingAuthorized)
  }

  // MARK: — FC em tempo real
  func startHeartRateMonitoring(eventSink: @escaping FlutterEventSink) {
    self.eventSink = eventSink
    let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate)!

    hrObserverQuery = HKObserverQuery(sampleType: hrType, predicate: nil) { [weak self] _, _, error in
      guard error == nil else { return }
      self?.fetchLatestHeartRate()
    }
    healthStore.execute(hrObserverQuery!)
    healthStore.enableBackgroundDelivery(for: hrType, frequency: .immediate) { _, _ in }
  }

  func stopHeartRateMonitoring() {
    if let query = hrObserverQuery {
      healthStore.stop(query)
      hrObserverQuery = nil
    }
    eventSink = nil
  }

  private func fetchLatestHeartRate() {
    let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
    let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
    let query = HKSampleQuery(
      sampleType: hrType,
      predicate: nil,
      limit: 1,
      sortDescriptors: [sort]
    ) { [weak self] _, samples, _ in
      guard let sample = samples?.first as? HKQuantitySample else { return }
      let bpm = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
      DispatchQueue.main.async {
        self?.eventSink?(bpm)
      }
    }
    healthStore.execute(query)
  }

  // MARK: — Calorias do dia
  func fetchTodayCaloriesBurned(result: @escaping FlutterResult) {
    let caloriesType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
    let now = Date()
    let startOfDay = Calendar.current.startOfDay(for: now)
    let predicate = HKQuery.predicateForSamples(
      withStart: startOfDay, end: now, options: .strictStartDate)

    let query = HKStatisticsQuery(
      quantityType: caloriesType,
      quantitySamplePredicate: predicate,
      options: .cumulativeSum
    ) { _, statistics, _ in
      let calories = statistics?.sumQuantity()?.doubleValue(for: .kilocalorie()) ?? 0
      DispatchQueue.main.async { result(calories) }
    }
    healthStore.execute(query)
  }

  // MARK: — Salvar treino no app Saúde
  func saveWorkoutCalories(
      calories: Double,
      startTimestamp: Double,
      endTimestamp: Double,
      result: @escaping FlutterResult) {
    let caloriesType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!
    let startDate = Date(timeIntervalSince1970: startTimestamp / 1000)
    let endDate = Date(timeIntervalSince1970: endTimestamp / 1000)
    let quantity = HKQuantity(unit: .kilocalorie(), doubleValue: calories)
    let sample = HKQuantitySample(
      type: caloriesType,
      quantity: quantity,
      start: startDate,
      end: endDate)
    healthStore.save(sample) { success, _ in
      DispatchQueue.main.async { result(success) }
    }
  }
}


// MARK: — Leitura ampliada (Rev. 1.1): SÓ leitura, sob demanda
//
// Capacidade de acesso, não coleta: nada aqui é chamado automaticamente,
// nada é persistido, sincronizado ou enviado. Não altera as permissões de
// escrita (toShare vazio) nem os métodos acima. Catálogo e classificação em
// docs/profile/APPLE_HEALTH_DATA_CATALOG.md. Chaves espelham
// `HealthReadType.key` no Dart.
extension HealthKitService {
  private static let quantityCatalog: [String: (HKQuantityTypeIdentifier, String)] = [
    // Atividade
    "steps": (.stepCount, "count"),
    "distance_walking_running": (.distanceWalkingRunning, "m"),
    "distance_cycling": (.distanceCycling, "m"),
    "distance_swimming": (.distanceSwimming, "m"),
    "swimming_strokes": (.swimmingStrokeCount, "count"),
    "exercise_time": (.appleExerciseTime, "min"),
    "stand_time": (.appleStandTime, "min"),
    "flights_climbed": (.flightsClimbed, "count"),
    // Energia
    "active_energy": (.activeEnergyBurned, "kcal"),
    "basal_energy": (.basalEnergyBurned, "kcal"),
    // Composição corporal
    "body_mass": (.bodyMass, "kg"),
    "height": (.height, "cm"),
    "body_mass_index": (.bodyMassIndex, "count"),
    "body_fat_percentage": (.bodyFatPercentage, "%"),
    "lean_body_mass": (.leanBodyMass, "kg"),
    // Cardiovascular
    "heart_rate": (.heartRate, "count/min"),
    "resting_heart_rate": (.restingHeartRate, "count/min"),
    "walking_heart_rate_average": (.walkingHeartRateAverage, "count/min"),
    "heart_rate_variability_sdnn": (.heartRateVariabilitySDNN, "ms"),
    "vo2_max": (.vo2Max, "ml/kg*min"),
    "heart_rate_recovery_one_minute": (.heartRateRecoveryOneMinute, "count/min"),
    // Sono e recuperação
    "respiratory_rate": (.respiratoryRate, "count/min"),
    "oxygen_saturation": (.oxygenSaturation, "%"),
    // Nutrição e hidratação
    "dietary_energy": (.dietaryEnergyConsumed, "kcal"),
    "dietary_protein": (.dietaryProtein, "g"),
    "dietary_carbohydrates": (.dietaryCarbohydrates, "g"),
    "dietary_fat_total": (.dietaryFatTotal, "g"),
    "dietary_fiber": (.dietaryFiber, "g"),
    "dietary_sugar": (.dietarySugar, "g"),
    "dietary_water": (.dietaryWater, "mL"),
    // Esportes
    "running_speed": (.runningSpeed, "m/s"),
    "running_power": (.runningPower, "W"),
    "running_stride_length": (.runningStrideLength, "m"),
    "running_vertical_oscillation": (.runningVerticalOscillation, "cm"),
    "running_ground_contact_time": (.runningGroundContactTime, "ms"),
    "cycling_speed": (.cyclingSpeed, "m/s"),
    "cycling_power": (.cyclingPower, "W"),
    "cycling_cadence": (.cyclingCadence, "count/min"),
  ]

  private static let sleepKey = "sleep_analysis"
  private static let workoutKey = "workouts"

  private func readObjectType(_ key: String) -> HKObjectType? {
    if key == Self.sleepKey { return HKObjectType.categoryType(forIdentifier: .sleepAnalysis) }
    if key == Self.workoutKey { return HKObjectType.workoutType() }
    guard let spec = Self.quantityCatalog[key] else { return nil }
    return HKQuantityType.quantityType(forIdentifier: spec.0)
  }

  private func unavailable(_ result: @escaping FlutterResult) {
    result(FlutterError(
      code: "HEALTH_DATA_UNAVAILABLE",
      message: "O Apple Health não está disponível neste dispositivo.",
      details: nil))
  }

  /// Chaves reconhecidas neste dispositivo/versão do iOS.
  func availableReadTypes(result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else { result([String]()); return }
    let keys = (Array(Self.quantityCatalog.keys) + [Self.sleepKey, Self.workoutKey])
      .filter { readObjectType($0) != nil }
      .sorted()
    result(keys)
  }

  /// Pede SÓ leitura dos tipos informados (toShare vazio: escrita intocada).
  /// `true` = a folha do sistema foi concluída; NÃO significa leitura
  /// concedida (o iOS não informa o estado de leitura).
  func requestReadAccess(keys: [String], result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else { unavailable(result); return }
    let types = Set(keys.compactMap { readObjectType($0) })
    guard !types.isEmpty else {
      result(FlutterError(code: "HEALTH_UNKNOWN_TYPE", message: nil, details: keys))
      return
    }
    healthStore.requestAuthorization(toShare: [], read: types) { success, error in
      DispatchQueue.main.async {
        if let error = error {
          result(FlutterError(
            code: "HEALTH_AUTH_FAILED",
            message: "Não foi possível pedir acesso ao Apple Health.",
            details: error.localizedDescription))
        } else {
          result(success)
        }
      }
    }
  }

  /// Estatística de um tipo de quantidade no intervalo. Soma para tipos
  /// cumulativos; média/mín./máx. para discretos. Sem registros →
  /// `hasData: false` (pode ser falta de dados OU leitura negada).
  func readQuantity(key: String, startMs: Double, endMs: Double,
                    result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else { unavailable(result); return }
    guard let spec = Self.quantityCatalog[key],
          let type = HKQuantityType.quantityType(forIdentifier: spec.0) else {
      result(FlutterError(code: "HEALTH_UNKNOWN_TYPE", message: nil, details: key))
      return
    }
    let unit = HKUnit(from: spec.1)
    let start = Date(timeIntervalSince1970: startMs / 1000)
    let end = Date(timeIntervalSince1970: endMs / 1000)
    let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: [])
    let cumulative = type.aggregationStyle == .cumulative
    let options: HKStatisticsOptions = cumulative
      ? [.cumulativeSum, .separateBySource]
      : [.discreteAverage, .discreteMin, .discreteMax, .separateBySource]
    let query = HKStatisticsQuery(
      quantityType: type, quantitySamplePredicate: predicate, options: options
    ) { _, stats, error in
      DispatchQueue.main.async {
        if let error = error as? HKError, error.code == .errorNoData {
          result(["key": key, "unit": spec.1, "hasData": false])
          return
        }
        if let error = error {
          result(FlutterError(
            code: "HEALTH_QUERY_FAILED",
            message: "Não foi possível consultar o Apple Health.",
            details: error.localizedDescription))
          return
        }
        var payload: [String: Any] = [
          "key": key,
          "unit": spec.1,
          "aggregation": cumulative ? "sum" : "discrete",
          "startMs": startMs,
          "endMs": endMs,
        ]
        if cumulative, let sum = stats?.sumQuantity() {
          payload["sum"] = sum.doubleValue(for: unit)
        }
        if !cumulative {
          if let v = stats?.averageQuantity() { payload["average"] = v.doubleValue(for: unit) }
          if let v = stats?.minimumQuantity() { payload["min"] = v.doubleValue(for: unit) }
          if let v = stats?.maximumQuantity() { payload["max"] = v.doubleValue(for: unit) }
        }
        payload["sources"] = (stats?.sources ?? []).map { $0.name }
        payload["hasData"] = payload["sum"] != nil || payload["average"] != nil
        result(payload)
      }
    }
    healthStore.execute(query)
  }

  /// Registro mais recente (ex.: peso, VO₂ máx.) até `endMs`.
  func readLatestQuantity(key: String, endMs: Double, result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else { unavailable(result); return }
    guard let spec = Self.quantityCatalog[key],
          let type = HKQuantityType.quantityType(forIdentifier: spec.0) else {
      result(FlutterError(code: "HEALTH_UNKNOWN_TYPE", message: nil, details: key))
      return
    }
    let unit = HKUnit(from: spec.1)
    let predicate = HKQuery.predicateForSamples(
      withStart: nil, end: Date(timeIntervalSince1970: endMs / 1000), options: [])
    let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
    let query = HKSampleQuery(
      sampleType: type, predicate: predicate, limit: 1, sortDescriptors: [sort]
    ) { _, samples, error in
      DispatchQueue.main.async {
        if let error = error {
          result(FlutterError(
            code: "HEALTH_QUERY_FAILED",
            message: "Não foi possível consultar o Apple Health.",
            details: error.localizedDescription))
          return
        }
        guard let sample = samples?.first as? HKQuantitySample else {
          result(["key": key, "unit": spec.1, "hasData": false])
          return
        }
        result([
          "key": key,
          "unit": spec.1,
          "hasData": true,
          "value": sample.quantity.doubleValue(for: unit),
          "startMs": sample.startDate.timeIntervalSince1970 * 1000,
          "endMs": sample.endDate.timeIntervalSince1970 * 1000,
          "sources": [sample.sourceRevision.source.name],
        ])
      }
    }
    healthStore.execute(query)
  }

  /// Segundos por estágio de sono no intervalo (inBed, asleepUnspecified,
  /// awake, asleepCore, asleepDeep, asleepREM).
  func readSleep(startMs: Double, endMs: Double, result: @escaping FlutterResult) {
    guard HKHealthStore.isHealthDataAvailable() else { unavailable(result); return }
    guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
      result(FlutterError(code: "HEALTH_UNKNOWN_TYPE", message: nil, details: Self.sleepKey))
      return
    }
    let predicate = HKQuery.predicateForSamples(
      withStart: Date(timeIntervalSince1970: startMs / 1000),
      end: Date(timeIntervalSince1970: endMs / 1000),
      options: [])
    let query = HKSampleQuery(
      sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit,
      sortDescriptors: nil
    ) { _, samples, error in
      DispatchQueue.main.async {
        if let error = error {
          result(FlutterError(
            code: "HEALTH_QUERY_FAILED",
            message: "Não foi possível consultar o Apple Health.",
            details: error.localizedDescription))
          return
        }
        var stages: [String: Double] = [:]
        var sources = Set<String>()
        for case let s as HKCategorySample in samples ?? [] {
          let name: String
          switch HKCategoryValueSleepAnalysis(rawValue: s.value) {
          case .inBed: name = "inBed"
          case .awake: name = "awake"
          case .asleepCore: name = "asleepCore"
          case .asleepDeep: name = "asleepDeep"
          case .asleepREM: name = "asleepREM"
          default: name = "asleepUnspecified"
          }
          stages[name, default: 0] += s.endDate.timeIntervalSince(s.startDate)
          sources.insert(s.sourceRevision.source.name)
        }
        result([
          "key": Self.sleepKey,
          "unit": "s",
          "hasData": !stages.isEmpty,
          "stages": stages,
          "startMs": startMs,
          "endMs": endMs,
          "sources": Array(sources).sorted(),
        ])
      }
    }
    healthStore.execute(query)
  }
}
