import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/integrations/presentation/wearables/apple_health_expand_sheet.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/features/integrations/data/health_kit_service.dart';
import 'package:bldr_fitness/features/integrations/data/repositories/apple_health_reader_impl.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/apple_health_data.dart';

/// Rev. 1.1 — leitura ampliada do Apple Health. Canal nativo simulado;
/// valores fictícios apenas aqui.
const channel = MethodChannel('bldr/healthkit');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  Object? Function(MethodCall) handler = (_) => null;

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (c) async {
      calls.add(c);
      final r = handler(c);
      if (r is PlatformException) throw r;
      return r;
    });
  });

  AppleHealthReaderImpl reader({bool ios = true}) =>
      AppleHealthReaderImpl(HealthKitService(), isIOS: ios);
  final start = DateTime.utc(2026, 12, 24);
  final end = DateTime.utc(2026, 12, 25);

  group('catálogo', () {
    test('chaves únicas e espelhadas no Swift', () {
      final keys = HealthReadType.values.map((t) => t.key).toList();
      expect(keys.toSet().length, keys.length);
      final swift = File('ios/Runner/HealthKitService.swift').readAsStringSync();
      for (final t in HealthReadType.values) {
        expect(swift.contains('"${t.key}"'), isTrue, reason: t.key);
      }
    });

    test('3 tipos existentes preservados; 37 novos', () {
      final existing =
          HealthReadType.values.where((t) => t.existing).toSet();
      expect(existing, {
        HealthReadType.heartRate,
        HealthReadType.activeEnergy,
        HealthReadType.workouts,
      });
      expect(HealthReadType.values.length - existing.length, 37);
    });

    test('nada clínico, reprodutivo ou de localização', () {
      final keys = HealthReadType.values.map((t) => t.key).join(' ');
      for (final banned in [
        'menstrual', 'sexual', 'ovulation', 'pregnancy', 'clinical',
        'route', 'electrocardiogram', 'blood_glucose', 'wrist_temperature',
      ]) {
        expect(keys.contains(banned), isFalse, reason: banned);
      }
    });
  });

  test('pedido de acesso envia só leitura dos tipos escolhidos', () async {
    handler = (_) => true;
    final r = await reader().requestReadAccess(
        HealthReadType.ofGroup(HealthReadGroup.bodyComposition));
    expect(r.valueOrNull!.sheetCompleted, isTrue);
    expect(calls.single.method, 'requestReadAccess');
    expect((calls.single.arguments as Map)['keys'],
        containsAll(['body_mass', 'height', 'lean_body_mass']));
    expect(calls.any((c) => c.method == 'requestPermission'), isFalse);
  });

  test('pedido vazio é recusado sem chamar o iOS', () async {
    final r = await reader().requestReadAccess({});
    expect(r.failureOrNull, isA<ValidationFailure>());
    expect(calls, isEmpty);
  });

  test('quantidade cumulativa: soma, unidade e origens preservadas', () async {
    handler = (_) => {
          'key': 'steps',
          'unit': 'count',
          'hasData': true,
          'sum': 1234.0,
          'sources': ['iPhone', 'Apple Watch'],
          'startMs': start.millisecondsSinceEpoch.toDouble(),
          'endMs': end.millisecondsSinceEpoch.toDouble(),
        };
    final r = (await reader().readQuantity(HealthReadType.steps, start, end))
        .valueOrNull!;
    expect(r.sum, 1234);
    expect(r.unit, 'count');
    expect(r.sources, ['iPhone', 'Apple Watch']);
    expect(r.start, start.toLocal());
  });

  test('sem registros: hasData false (não é "negado")', () async {
    handler = (_) => {'key': 'vo2_max', 'unit': 'ml/kg*min', 'hasData': false};
    final r = (await reader().readLatest(HealthReadType.vo2Max, end))
        .valueOrNull!;
    expect(r.hasData, isFalse);
    expect(r.latest, isNull);
  });

  test('sono: estágios em duração e total dormindo', () async {
    handler = (_) => {
          'hasData': true,
          'stages': {'asleepCore': 3600.0, 'asleepDeep': 1800.0, 'awake': 600.0},
          'sources': ['Apple Watch'],
        };
    final r = (await reader().readSleep(start, end)).valueOrNull!;
    expect(r.asleep, const Duration(minutes: 90));
    expect(r.stages[SleepStage.awake], const Duration(minutes: 10));
  });

  test('tipo indisponível na versão do iOS vira DataFailure', () async {
    handler = (_) => PlatformException(code: 'HEALTH_UNKNOWN_TYPE');
    final r = await reader().readQuantity(HealthReadType.cyclingPower, start, end);
    expect(r.failureOrNull, isA<DataFailure>());
  });

  test('sem HealthKit no aparelho', () async {
    handler = (_) => PlatformException(code: 'HEALTH_DATA_UNAVAILABLE');
    final r = await reader().readableTypes();
    expect(r.failureOrNull!.message, contains('não está disponível'));
  });

  test('fora do iOS não chama o canal', () async {
    final r = await reader(ios: false).readSleep(start, end);
    expect(r.isFailure, isTrue);
    expect(calls, isEmpty);
  });

  test('sono e treinos não são lidos como quantidade', () async {
    final r = await reader().readQuantity(HealthReadType.sleepAnalysis, start, end);
    expect(r.failureOrNull, isA<ValidationFailure>());
    expect(calls, isEmpty);
  });

  test('intervalo inválido', () async {
    final r = await reader().readQuantity(HealthReadType.steps, end, start);
    expect(r.failureOrNull, isA<ValidationFailure>());
  });

  test('Ampliar acesso: só os 3 grupos aprovados e só tipos novos', () {
    expect(appleHealthExpandGroups, [
      HealthReadGroup.sleepRecovery,
      HealthReadGroup.bodyComposition,
      HealthReadGroup.activity,
    ]);
    for (final g in appleHealthExpandGroups) {
      final types = appleHealthExpandTypes(g);
      expect(types, isNotEmpty);
      expect(types.every((t) => t.group == g && !t.existing), isTrue);
    }
  });

  test('nenhum consumidor usa a leitura ampliada (só DI e a própria camada)',
      () {
    const allowed = {
      'lib/core/di/injection.dart',
      'lib/features/integrations/domain/usecases/apple_health_read_usecases.dart',
      'lib/features/integrations/domain/repositories/apple_health_reader.dart',
      'lib/features/integrations/data/repositories/apple_health_reader_impl.dart',
      'lib/features/integrations/domain/entities/apple_health_data.dart',
      // Único consumidor aprovado: "Ampliar acesso" (só autorização).
      'lib/features/integrations/presentation/wearables/apple_health_expand_sheet.dart',
    };
    final offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !allowed.contains(f.path))
        .where((f) {
      final s = f.readAsStringSync();
      return RegExp(r'AppleHealthReader|apple_health_read_usecases|'
              r'apple_health_data\.dart|readSleep\(|readLatestQuantity\(|'
              r'requestReadAccess\(|availableReadTypes\(')
          .hasMatch(s) &&
          !f.path.endsWith('health_kit_service.dart');
    }).map((f) => f.path);
    expect(offenders, isEmpty);
  });
}
