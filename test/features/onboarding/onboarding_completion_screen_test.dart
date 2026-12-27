import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/onboarding/domain/entities/onboarding_plan.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/workout_template.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/routes/app_routes.dart';
import 'package:bldr_fitness/shared/presentation/onboarding_completion_screen.dart';

OnboardingPlan _plan() => OnboardingPlan(
      plano: [
        for (var d = 1; d <= 7; d++)
          d.isOdd
              ? PlanDay(
                  diaSemana: d,
                  tipo: 'treino',
                  treino: WorkoutTemplate(
                    name: 'Treino $d',
                    exercises: [
                      TemplateExercise(
                          orderIndex: 1, sets: 3, freeName: 'Supino'),
                    ],
                  ))
              : PlanDay(diaSemana: d, tipo: 'descanso'),
      ],
      resumo: '',
      metaCalorica: 2180,
      metaProteina: 168,
      metaCarboidrato: 215,
      metaGordura: 68,
    );

const _data = {
  'weight': 84.0,
  'target_weight': 76.0,
  'main_goal': 'Perder Gordura',
  'goal_pace': 'Moderado',
  'workout_frequency_days': 4,
  'target_hydration_liters': 3.1,
  'calculated_tdee': 2740,
};

Widget _host(Widget screen) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      routes: {
        AppRoutes.dashboard: (_) => const Scaffold(body: Text('HOME')),
      },
      home: screen,
    );

void main() {
  testWidgets('etapa 10: falha na geração → retry → plano pronto', (t) async {
    var calls = 0;
    await t.pumpWidget(_host(OnboardingCompletionScreen(
      onboardingData: _data,
      stepInterval: Duration.zero,
      generate: (_) async {
        calls++;
        return calls == 1
            ? const Result.failure(NetworkFailure('sem rede'))
            : Result.success(_plan());
      },
      hasClubAccess: () async => true,
    )));
    await t.pump();
    await t.pump();
    expect(find.text('Não conseguimos gerar seu plano'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('onb2-retry')));
    await t.pump();
    await t.pump();
    expect(calls, 2);
    expect(find.text('Tudo pronto para começar'), findsOneWidget);
    expect(find.textContaining('84,0 kg'), findsOneWidget);
    expect(find.text('2.180'), findsOneWidget);
    expect(find.text('Regenerar plano (2 restantes)'), findsOneWidget);
    await t.pump(const Duration(seconds: 1)); // drena os passos narrativos
  });

  testWidgets('assinante CLUB: COMEÇAR AGORA vai direto para a Home',
      (t) async {
    var paywallOpened = false;
    await t.pumpWidget(_host(OnboardingCompletionScreen(
      onboardingData: _data,
      stepInterval: Duration.zero,
      generate: (_) async => Result.success(_plan()),
      hasClubAccess: () async => true,
      openPaywall: (_) async => paywallOpened = true,
    )));
    await t.pump();
    await t.pump();
    await t.tap(find.byKey(const ValueKey('onb2-start-now')));
    await t.pumpAndSettle();
    expect(paywallOpened, isFalse);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('sem CLUB: abre o Paywall e, ao fechar, vai para a Home',
      (t) async {
    var paywallOpened = false;
    await t.pumpWidget(_host(OnboardingCompletionScreen(
      onboardingData: _data,
      stepInterval: Duration.zero,
      generate: (_) async => Result.success(_plan()),
      hasClubAccess: () async => false,
      openPaywall: (_) async => paywallOpened = true,
    )));
    await t.pump();
    await t.pump();
    await t.tap(find.byKey(const ValueKey('onb2-start-now')));
    await t.pumpAndSettle();
    expect(paywallOpened, isTrue);
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('falha ao checar CLUB não trava: mostra Paywall e segue',
      (t) async {
    var paywallOpened = false;
    await t.pumpWidget(_host(OnboardingCompletionScreen(
      onboardingData: _data,
      stepInterval: Duration.zero,
      generate: (_) async => const Result.failure(NetworkFailure('x')),
      hasClubAccess: () async => throw Exception('offline'),
      openPaywall: (_) async => paywallOpened = true,
    )));
    await t.pump();
    await t.pump();
    await t.tap(find.byKey(const ValueKey('onb2-continue-without-plan')));
    await t.pumpAndSettle();
    expect(paywallOpened, isTrue);
    expect(find.text('HOME'), findsOneWidget);
  });
}
