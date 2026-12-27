import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/onboarding/domain/onboarding_v2_rules.dart';
import 'package:bldr_fitness/shared/presentation/onboarding_flow/onboarding_flow.dart';

void main() {
  group('conversão métrico ↔ imperial', () {
    test('kg ↔ lb ida e volta', () {
      expect(UnitConversion.kgToLb(100), closeTo(220.46, 0.01));
      expect(
          UnitConversion.lbToKg(UnitConversion.kgToLb(84)), closeTo(84, 1e-9));
    });

    test('cm ↔ pés/polegadas', () {
      expect(UnitConversion.cmToFeetInches(178), (5, 10));
      expect(UnitConversion.feetInchesToCm(5, 10), closeTo(177.8, 0.01));
    });

    test('payload sempre canônico em kg/cm, mesmo em lb · ft', () {
      final a = OnboardingV2Answers()
        ..units = OnboardingUnits.imperial
        ..weightKg = UnitConversion.lbToKg(180)
        ..heightCm = UnitConversion.feetInchesToCm(5, 11)
        ..goal = OnboardingGoal.loseFat;
      a.targetWeightKg = UnitConversion.lbToKg(170);
      final p = a.toPayload(a.nutrition());
      expect(p['weight'], closeTo(81.6, 0.05));
      expect(p['height'], closeTo(180.3, 0.05));
      expect(p['target_weight'], closeTo(77.1, 0.05));
      expect(p['preferred_units'], 'imperial');
      expect(p['target_calories'], isA<int>());
    });
  });

  group('etapa 04 — peso alvo', () {
    test('pulada ao manter o peso, exibida na perda/ganho', () {
      expect(showsTargetWeightStep(OnboardingGoal.maintain), isFalse);
      expect(showsTargetWeightStep(OnboardingGoal.loseFat), isTrue);
      expect(showsTargetWeightStep(OnboardingGoal.gainMuscle), isTrue);
      expect(goalHasPace(OnboardingGoal.maintain), isFalse);
    });

    test('manter o peso não grava target_weight nem ritmo', () {
      final a = OnboardingV2Answers()
        ..goal = OnboardingGoal.maintain
        ..targetWeightKg = 70;
      final p = a.toPayload(null);
      expect(p.containsKey('target_weight'), isFalse);
      expect(p['goal_pace'], '');
    });

    test('alvo padrão: -5 kg / -10 lb na perda, +5 kg / +10 lb no ganho', () {
      expect(
          defaultTargetWeightKg(
              OnboardingGoal.loseFat, 84, OnboardingUnits.metric),
          79);
      expect(
          defaultTargetWeightKg(
              OnboardingGoal.gainMuscle, 70, OnboardingUnits.metric),
          75);
      final lbTarget = defaultTargetWeightKg(OnboardingGoal.loseFat,
          UnitConversion.lbToKg(180), OnboardingUnits.imperial);
      expect(UnitConversion.kgToLb(lbTarget), closeTo(170, 0.01));
    });

    test('direção inválida é corrigida para o lado do objetivo', () {
      final lose = clampTargetWeightKg(
          OnboardingGoal.loseFat, 80, 90, OnboardingUnits.metric);
      expect(lose, lessThan(80));
      final gain = clampTargetWeightKg(
          OnboardingGoal.gainMuscle, 80, 70, OnboardingUnits.metric);
      expect(gain, greaterThan(80));
      expect(isValidTargetWeight(OnboardingGoal.loseFat, 80, 80), isFalse);
      expect(isValidTargetWeight(OnboardingGoal.gainMuscle, 80, 81), isTrue);
    });

    test('prazo sempre positivo e realista', () {
      expect(
          weeksToGoal(OnboardingGoal.loseFat, OnboardingPace.moderate, 84, 76),
          14);
      expect(
          weeksToGoal(
              OnboardingGoal.loseFat, OnboardingPace.aggressive, 80, 79.9),
          1);
      expect(
          weeksToGoal(OnboardingGoal.loseFat, OnboardingPace.moderate, 80, 85),
          isNull);
      expect(
          weeksToGoal(OnboardingGoal.maintain, OnboardingPace.moderate, 80, 75),
          isNull);
    });
  });

  group('foco muscular — "Todos os músculos" exclusivo', () {
    test('padrão = todos (vazio) e grava muscle_focus vazio', () {
      final a = OnboardingV2Answers();
      expect(a.muscleGroups, isEmpty);
      final p = a.toPayload(null);
      expect(p['muscle_focus'], isEmpty);
      expect(p['muscle_focus_all'], isTrue);
    });

    test('marcar um grupo desmarca "Todos"; desmarcar o último volta', () {
      var s = toggleMuscleGroup({}, 'chest');
      expect(s, {'chest'});
      s = toggleMuscleGroup(s, 'back');
      expect(s, {'chest', 'back'});
      s = toggleMuscleGroup(s, 'chest');
      s = toggleMuscleGroup(s, 'back');
      expect(s, isEmpty, reason: 'sem grupos = Todos');
    });

    test('sem limite de grupos e IDs canônicos legados', () {
      var s = <String>{};
      for (final g in kMuscleGroups.keys) {
        s = toggleMuscleGroup(s, g);
      }
      expect(s.length, 12);
      expect(muscleFocusIds({'back', 'hamstrings'}),
          ['lats', 'upper_back', 'harmstrings']);
    });
  });

  group('lesões — "Nenhuma lesão atual" exclusiva', () {
    test('padrão é Nenhuma', () {
      expect(OnboardingV2Answers().injuries, [OnboardingInjury.none]);
    });

    test('marcar região tira Nenhuma; esvaziar volta para Nenhuma', () {
      var l = toggleInjury(const [OnboardingInjury.none], 'Joelho');
      expect(l, ['Joelho']);
      l = toggleInjury(l, 'Quadril');
      expect(l, ['Joelho', 'Quadril']);
      expect(toggleInjury(l, OnboardingInjury.none), [OnboardingInjury.none]);
      expect(toggleInjury(['Joelho'], 'Joelho'), [OnboardingInjury.none]);
    });

    test('texto livre vira "Outro" canônico', () {
      expect(injuriesWithOther(const [OnboardingInjury.none], 'tendinite'),
          [OnboardingInjury.other]);
      expect(injuriesWithOther(const ['Joelho'], ''), ['Joelho']);
    });
  });

  test('valores canônicos do backend preservados', () {
    final p = (OnboardingV2Answers()
          ..environment = OnboardingEnvironment.bodyweight)
        .toPayload(null);
    expect(p['workout_environment'], 'Apenas Peso Corporal');
    expect(p['split_preference'], 'Deixa a HAVOK decidir');
    expect(p['experience_level'], 'Intermediário (6 meses - 2 anos)');
    expect(p['home_equipment'], isEmpty);
  });

  test('nutrição: mesma fórmula do onboarding legado', () {
    final n = calculateNutrition(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        gender: OnboardingGender.male,
        activityLevel: OnboardingActivity.active,
        goal: OnboardingGoal.loseFat,
        pace: OnboardingPace.moderate)!;
    expect(n.tdee, 2873);
    expect(n.calories, 2373);
    expect(n.protein, 160);
    expect(n.fat, 64);
    expect(n.hydrationLiters, 3.2);
  });
}
