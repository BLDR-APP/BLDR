import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/toast_controller.dart';
import 'package:bldr_fitness/design_system/bldr_sports_v2_components.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';
import 'package:bldr_fitness/features/sports/domain/usecases/sports_usecases.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_activities_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_agenda_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_hub_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_evolution_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/screens/sports_routes_screen.dart';
import 'package:bldr_fitness/features/sports/presentation/sports_entry.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

import 'fake_sports_repository.dart';

late FakeSportsRepository repo;

void _register() {
  getIt.reset(dispose: false);
  repo = FakeSportsRepository();
  getIt.registerSingleton<SwrCache>(SwrCache());
  getIt.registerSingleton<ToastController>(ToastController());
  final acts = GetSportActivities(repo);
  getIt.registerSingleton<GetSportActivities>(acts);
  getIt.registerSingleton<GetSportEvolution>(GetSportEvolution(acts));
  getIt.registerSingleton<GetFavoriteRouteIds>(GetFavoriteRouteIds(repo));
  getIt.registerSingleton<GetSportSchedule>(GetSportSchedule(repo));
  SharedPreferences.setMockInitialValues({});
}

Widget _app(Widget child, {double scale = 1, double width = 440}) => MaterialApp(
      locale: const Locale('pt'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData.dark(),
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: w!,
      ),
      home: child,
    );

SportActivity _a(String id, SportKind k, {int daysAgo = 0}) => SportActivity(
      id: id,
      kind: k,
      startedAt: DateTime.now().subtract(Duration(days: daysAgo, minutes: 5)),
      durationSec: 1800,
      distanceMeters: k.isGps ? 5200 : null,
      modality: k.isGps ? null : 'Boxe',
      roundsCompleted: k == SportKind.rounds ? 3 : null,
      roundsPlanned: k == SportKind.rounds ? 6 : null,
      route: k.isGps ? const [GeoPoint(-23.55, -46.63), GeoPoint(-23.551, -46.632)] : const [],
    );

void main() {
  setUp(_register);

  test('SportsEntry: cada pedido é consumido uma única vez', () {
    SportsEntry.consume(); // limpa estado de testes anteriores
    expect(SportsEntry.pending, isFalse);
    SportsEntry.request();
    expect(SportsEntry.pending, isTrue);
    expect(SportsEntry.consume(), isTrue);
    expect(SportsEntry.consume(), isFalse);
  });

  testWidgets('Suas atividades: lista real, filtro e vazio por filtro', (t) async {
    repo.stored = [_a('1', SportKind.run), _a('2', SportKind.rounds, daysAgo: 1)];
    await t.pumpWidget(_app(const SportsActivitiesScreen()));
    await t.pumpAndSettle();
    expect(find.byType(BldrSportActivityCard), findsNWidgets(2));
    await t.tap(find.text('MATCH'));
    await t.pumpAndSettle();
    expect(find.byType(BldrSportActivityCard), findsNothing);
    expect(find.byType(BldrSportEmptyState), findsOneWidget);
  });

  testWidgets('Suas atividades: revisita mostra o cache sem skeleton', (t) async {
    repo.stored = [_a('1', SportKind.run)];
    await t.pumpWidget(_app(const SportsActivitiesScreen()));
    await t.pumpAndSettle();
    await t.pumpWidget(_app(const SizedBox()));
    await t.pumpWidget(_app(const SportsActivitiesScreen()));
    await t.pump();
    final loading = t
        .widgetList<BldrRedacted>(find.byType(BldrRedacted))
        .where((r) => r.loading);
    expect(loading, isEmpty);
    await t.pumpAndSettle();
  });

  testWidgets('Suas atividades: placeholder inerte durante o carregamento', (t) async {
    await t.pumpWidget(_app(const SportsActivitiesScreen()));
    expect(t.widgetList<BldrRedacted>(find.byType(BldrRedacted)).any((r) => r.loading), isTrue);
    final cards = t.widgetList<BldrSportActivityCard>(find.byType(BldrSportActivityCard));
    expect(cards.every((c) => c.onTap == null), isTrue);
    await t.pumpAndSettle();
  });

  testWidgets('Suas atividades: erro sem dado → estado de erro', (t) async {
    repo.fail = true;
    await t.pumpWidget(_app(const SportsActivitiesScreen()));
    await t.pumpAndSettle();
    expect(find.text('TENTAR NOVAMENTE'.toLowerCase()), findsNothing);
    expect(find.byType(BldrSportEmptyState), findsOneWidget);
  });

  for (final w in [320.0, 440.0]) {
    testWidgets('Evolução e Rotas sem overflow em ${w.toInt()} px e texto 1,3', (t) async {
      t.view.physicalSize = Size(w * 3, 956 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      repo.stored = [_a('1', SportKind.run), _a('2', SportKind.ride, daysAgo: 3), _a('3', SportKind.rounds, daysAgo: 10)];
      await t.pumpWidget(_app(const SportsEvolutionScreen(), scale: 1.3));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.pumpWidget(_app(const SportsRoutesScreen(), scale: 1.3));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.text('Seus percursos do BLDR RUN'), findsOneWidget);
      for (final screen in <Widget>[
        SportsHubV2(onHubTab: (_) {}),
        const SportsActivitiesScreen(),
        const SportsAgendaScreen(),
      ]) {
        await t.pumpWidget(_app(screen, scale: 1.3));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '${screen.runtimeType} em ${w.toInt()} px');
      }
    });
  }
}
