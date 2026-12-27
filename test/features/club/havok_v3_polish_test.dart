import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/design_system/bldr_havok_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_markdown.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_thread.dart';
import 'package:bldr_fitness/features/club/domain/entities/havok_v2.dart';
import 'package:bldr_fitness/features/club/domain/repositories/havok_repository.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_memory_sheet.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_sheet.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_thinking_signals.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/resolve_club_access.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/l10n/app_localizations_en.dart';
import 'package:bldr_fitness/l10n/app_localizations_it.dart';
import 'package:bldr_fitness/l10n/app_localizations_pt.dart';

class FakeHavokRepo implements HavokRepository {
  List<HavokMemory> memories = [];
  final forgotten = <String>[];
  bool cleared = false;
  Completer<Result<HavokMessage>>? reply;

  @override
  Future<Result<List<HavokMemory>>> getMemories() async =>
      Result.success(List.of(memories));
  @override
  Future<Result<void>> forgetMemory(String id) async {
    forgotten.add(id);
    memories = memories.where((m) => m.id != id).toList();
    return const Result.success(null);
  }

  @override
  Future<Result<void>> clearMemories() async {
    cleared = true;
    memories = [];
    return const Result.success(null);
  }

  @override
  Future<Result<void>> updateMemory(HavokMemory m, dynamic v) async =>
      const Result.success(null);
  @override
  Future<Result<int>> getDailyMessageCount() async => const Result.success(0);
  @override
  Future<Result<HavokThread>> getOrCreateTodayThread(String o) async =>
      Result.success(HavokThread(
          id: 't1',
          userId: 'u1',
          createdAt: DateTime(2026),
          lastMessageAt: DateTime(2026),
          originScreen: o));
  @override
  Future<Result<List<HavokMessage>>> getThreadMessages(String id) async =>
      const Result.success([]);
  @override
  Future<Result<HavokMessage>> sendMessage({
    required String threadId,
    required String userMessage,
    required String originScreen,
    required Map<String, dynamic> context,
    HavokImageAttachment? image,
  }) =>
      (reply = Completer()).future;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class FakeClubAccess implements ResolveClubAccess {
  @override
  Future<Result<bool>> call() async => const Result.success(true);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

HavokMemory _mem(String id, String key, String cat, String v) => HavokMemory(
    id: id,
    category: cat,
    key: key,
    value: v,
    confidence: 1,
    updatedAt: DateTime(2026));

late FakeHavokRepo repo;

void _register() {
  repo = FakeHavokRepo();
  getIt.allowReassignment = true;
  getIt.registerFactory(() => GetHavokMemories(repo));
  getIt.registerFactory(() => ForgetHavokMemory(repo));
  getIt.registerFactory(() => ClearHavokMemories(repo));
  getIt.registerFactory(() => UpdateHavokMemory(repo));
  getIt.registerFactory(() => GetHavokDailyCount(repo));
  getIt.registerFactory(() => GetOrCreateTodayThread(repo));
  getIt.registerFactory(() => GetThreadMessages(repo));
  getIt.registerFactory(() => SendHavokMessage(repo));
  getIt.registerFactory<ResolveClubAccess>(() => FakeClubAccess());
}

Widget _app(Widget child,
        {Size size = const Size(440, 956), double scale = 1}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('pt'),
      builder: (c, w) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(size: size, textScaler: TextScaler.linear(scale)),
          child: w!),
      home: Scaffold(body: child),
    );

void _view(WidgetTester t, Size size) {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  setUp(_register);

  group('3ª sugestão de Nutrição no Dashboard', () {
    test('PT / EN / IT exatas e só no dashboard', () {
      final pt = havokInitialSuggestions('dashboard', AppLocalizationsPt());
      expect(pt, hasLength(3));
      expect(pt[2], 'Monta uma refeição para bater minha proteína');
      expect(havokInitialSuggestions('dashboard', AppLocalizationsEn())[2],
          'Build a meal to hit my protein');
      expect(havokInitialSuggestions('dashboard', AppLocalizationsIt())[2],
          'Crea un pasto per raggiungere le proteine');
      expect(havokInitialSuggestions('progress', AppLocalizationsPt()),
          hasLength(2));
      // Origem desconhecida cai no dashboard.
      expect(havokInitialSuggestions('x', AppLocalizationsEn()), hasLength(3));
    });
  });

  testWidgets('card de métricas em terços exatos', (t) async {
    _view(t, const Size(400, 300));
    await t.pumpWidget(_app(const Padding(
      padding: EdgeInsets.all(20),
      child: HavokV2ContextCard(metrics: [
        HavokV2ContextMetric('Restante', '1.240 kcal', highlight: true),
        HavokV2ContextMetric('Proteína', '62 g faltando'),
        HavokV2ContextMetric('IQD hoje', '78 · Muito bom'),
      ]),
    )));
    final w = [
      for (var i = 0; i < 3; i++)
        t.getSize(find.byKey(ValueKey('havok-ctx-col-$i'))).width
    ];
    expect(w[0], closeTo(w[1], 0.01));
    expect(w[1], closeTo(w[2], 0.01));
    final left = t.getTopLeft(find.byKey(const ValueKey('havok-ctx-col-0'))).dx;
    for (var i = 1; i <= 2; i++) {
      final sep = t.getCenter(find.byKey(ValueKey('havok-ctx-sep-$i'))).dx;
      expect(sep, closeTo(left + w[0] * i, 1));
    }
  });

  group('sinais do Pensando — só os que existem', () {
    final l = AppLocalizationsPt();
    test('sem wearable: treinos e nutrição, nunca sono', () {
      final s = havokThinkingSignals({
        'workouts': {'completedThisWeek': 3},
        'planAdherence': {'plannedThisWeek': 4},
        'nutrition': {'protein': 92.4, 'proteinGoal': 160},
        'streak': {'days': 0},
      }, l);
      expect(s.kinds, [HavokSignalKind.workouts, HavokSignalKind.nutrition]);
      expect(s.rows.first.value, '3 de 4');
      expect(s.rows[1].value, '92 de 160 g proteína');
      expect(s.rows.any((r) => r.label.contains('Sono')), isFalse);
      expect(havokContextPillText(s.kinds, l),
          'Contexto analisado · Treinos, nutrição');
    });

    test('WHOOP com dado de hoje mostra sono; sem dado, não', () {
      final withSleep = havokThinkingSignals({
        'whoop': {'sleep': 84, 'recovery': 70},
        'streak': {'days': 5},
      }, l);
      expect(withSleep.kinds, [HavokSignalKind.sleep, HavokSignalKind.streak]);
      expect(withSleep.rows.first.label, 'Sono recente (WHOOP)');
      final noSleep = havokThinkingSignals({
        'whoop': {'sleep': null, 'recovery': 70},
      }, l);
      expect(noSleep.kinds, isEmpty);
      expect(havokContextPillText(noSleep.kinds, l), 'Contexto analisado');
    });

    test('nutrição sem meta de proteína não entra', () {
      expect(
          havokThinkingSignals({
            'nutrition': {'protein': 40, 'proteinGoal': 0}
          }, l)
              .kinds,
          isEmpty);
    });
  });

  group('Memória do HAVOK', () {
    testWidgets('estado vazio: 0 itens ativos + card explicativo', (t) async {
      _view(t, const Size(440, 956));
      await t.pumpWidget(_app(const HavokMemorySheet()));
      await t.pump();
      expect(find.text('Memória do HAVOK'), findsOneWidget);
      expect(find.text('0 itens ativos'), findsOneWidget);
      expect(find.byKey(const ValueKey('havok-mem-empty')), findsOneWidget);
      // Sem itens, "Gerenciar memória" fica desativado.
      await t.tap(find.byKey(const ValueKey('havok-mem-manage')));
      await t.pump();
      expect(find.byKey(const ValueKey('havok-mem-clear-all')), findsNothing);
    });

    testWidgets('gerenciar: exclui item na hora e limpa tudo com confirmação',
        (t) async {
      _view(t, const Size(440, 956));
      repo.memories = [
        _mem('a', 'objetivo', 'goal', 'Ganhar massa mantendo a corrida'),
        _mem('b', 'horario_treino', 'routine', 'Treina à noite'),
        _mem('c', 'dieta', 'nutrition_preference', 'Sem lactose'),
      ];
      await t.pumpWidget(_app(const HavokMemorySheet()));
      await t.pump();
      expect(find.text('3 itens ativos'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('havok-mem-manage')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('havok-mem-a')));
      await t.pump();
      await t.pump();
      expect(repo.forgotten, ['a']);
      expect(find.text('2 itens ativos'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('havok-mem-clear-all')));
      await t.pumpAndSettle();
      expect(find.text('Limpar toda a memória?'), findsOneWidget);
      await t.tap(find.text('Limpar'));
      await t.pumpAndSettle();
      expect(repo.cleared, isTrue);
      expect(find.text('0 itens ativos'), findsOneWidget);
    });

    testWidgets('fora do gerenciamento, tocar abre o item (não exclui)',
        (t) async {
      _view(t, const Size(440, 956));
      repo.memories = [_mem('a', 'objetivo', 'goal', 'Ganhar massa')];
      await t.pumpWidget(_app(const HavokMemorySheet()));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('havok-mem-a')));
      await t.pumpAndSettle();
      expect(find.text('Editar'), findsOneWidget);
      expect(find.text('Esquecer'), findsOneWidget);
      expect(repo.forgotten, isEmpty);
    });

    testWidgets('sem overflow em 320 px com fonte 1,3×', (t) async {
      _view(t, const Size(320, 700));
      repo.memories = [
        _mem('a', 'objetivo', 'goal',
            'Ganhar massa muscular mantendo a corrida 2× por semana, com foco em pernas'),
      ];
      await t.pumpWidget(_app(const HavokMemorySheet(),
          size: const Size(320, 700), scale: 1.3));
      await t.pump();
      expect(t.takeException(), isNull);
    });
  });

  group('Pensando / Digitando com Parar', () {
    Future<void> openAndSend(WidgetTester t) async {
      _view(t, const Size(440, 956));
      await t.pumpWidget(_app(const HavokSheet(originScreen: 'dashboard')));
      await t.pump();
      await t.pump();
      await t.tap(find.text('Monta uma refeição para bater minha proteína'));
      for (var i = 0; i < 5; i++) {
        await t.pump();
      }
    }

    testWidgets('Pensando: Parar cancela o aguardo e libera o campo',
        (t) async {
      await openAndSend(t);
      expect(find.byKey(const ValueKey('havok-thinking')), findsOneWidget);
      expect(find.text('Analisando seu contexto BLDR...'), findsOneWidget);
      expect(find.text('HAVOK está analisando...'), findsOneWidget);
      expect(find.text('CRUZANDO SEU CONTEXTO BLDR'), findsOneWidget);
      // Sem dados de wearable no contexto: nenhuma linha de sono.
      expect(find.textContaining('Sono recente'), findsNothing);

      await t.tap(find.byKey(const ValueKey('havok-stop')));
      await t.pump();
      expect(find.byKey(const ValueKey('havok-thinking')), findsNothing);
      expect(find.byKey(const ValueKey('havok-stop')), findsNothing);
      expect(find.text('HAVOK está analisando...'), findsNothing);

      // A resposta que chegar depois não aparece nesta tela.
      repo.reply!.complete(Result.success(HavokMessage(
          id: 'r1',
          threadId: 't1',
          role: 'assistant',
          content: 'RESPOSTA TARDIA',
          createdAt: DateTime(2026))));
      await t.pump();
      await t.pump(const Duration(seconds: 3));
      expect(find.textContaining('RESPOSTA TARDIA', findRichText: true),
          findsNothing);
    });

    testWidgets('Digitando: Parar mantém só o texto já mostrado', (t) async {
      await openAndSend(t);
      final long = 'Você está em boa condição. ' * 30 + 'FIM_DA_RESPOSTA';
      repo.reply!.complete(Result.success(HavokMessage(
          id: 'r1',
          threadId: 't1',
          role: 'assistant',
          content: long,
          createdAt: DateTime(2026))));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const ValueKey('havok-typing')), findsOneWidget);
      expect(find.text('Respondendo com seu contexto BLDR'), findsOneWidget);
      expect(find.text('Gerando resposta...'), findsOneWidget);
      expect(find.text('Contexto analisado'), findsOneWidget);

      await t.tap(find.byKey(const ValueKey('havok-stop')));
      await t.pump();
      expect(find.byKey(const ValueKey('havok-typing')), findsNothing);
      expect(find.byKey(const ValueKey('havok-stop')), findsNothing);
      expect(find.textContaining('FIM_DA_RESPOSTA', findRichText: true),
          findsNothing);
      expect(find.textContaining('boa condição', findRichText: true),
          findsWidgets);
    });

    testWidgets('Digitando sem Parar termina com o texto completo', (t) async {
      await openAndSend(t);
      repo.reply!.complete(Result.success(HavokMessage(
          id: 'r1',
          threadId: 't1',
          role: 'assistant',
          content: 'Resposta curta FIM',
          createdAt: DateTime(2026))));
      await t.pump();
      await t.pump(const Duration(seconds: 3));
      expect(find.byKey(const ValueKey('havok-typing')), findsNothing);
      expect(find.textContaining('Resposta curta FIM', findRichText: true),
          findsWidgets);
    });
  });

  testWidgets('Pensando e Digitando sem overflow em 320 px / 1,3×', (t) async {
    _view(t, const Size(320, 700));
    await t.pumpWidget(_app(const HavokSheet(originScreen: 'dashboard'),
        size: const Size(320, 700), scale: 1.3));
    await t.pump();
    await t.pump();
    await t.dragUntilVisible(find.text('Como está minha semana?'),
        find.byType(ListView).first, const Offset(0, -150));
    await t.pump();
    await t.tap(find.text('Como está minha semana?'));
    for (var i = 0; i < 5; i++) {
      await t.pump();
    }
    expect(find.byKey(const ValueKey('havok-thinking')), findsOneWidget);
    expect(t.takeException(), isNull);
    repo.reply!.complete(Result.success(HavokMessage(
        id: 'r1',
        threadId: 't1',
        role: 'assistant',
        content: 'Texto ' * 80,
        createdAt: DateTime(2026))));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const ValueKey('havok-typing')), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pump(const Duration(seconds: 3));
  });

  group('Resposta finalizada (69:44 / 69:114)', () {
    Future<void> sendAndFinish(
        WidgetTester t, Map<String, dynamic>? data) async {
      _view(t, const Size(440, 956));
      await t.pumpWidget(_app(const HavokSheet(originScreen: 'dashboard')));
      await t.pump();
      await t.pump();
      await t.tap(find.text('Como está minha semana?'));
      for (var i = 0; i < 5; i++) {
        await t.pump();
      }
      repo.reply!.complete(Result.success(HavokMessage(
          id: 'r1',
          threadId: 't1',
          role: 'assistant',
          content: 'Sua semana está **boa**.',
          createdAt: DateTime.now(),
          responseData: data)));
      await t.pump();
      await t.pump(const Duration(seconds: 3));
    }

    testWidgets('sem bolha cinza: cabeçalho V2, selo e texto direto',
        (t) async {
      await sendAndFinish(t, null);
      expect(find.byKey(const ValueKey('havok-answer-r1')), findsOneWidget);
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('havok-answer-r1')),
              matching: find.text('Agora')),
          findsOneWidget);
      expect(find.text('Contexto analisado'), findsOneWidget);
      final legacy = find.byWidgetPredicate((w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName.contains('havoknew'));
      expect(legacy, findsNothing);
      final greyBubble = find.ancestor(
          of: find.byType(BldrMarkdownText),
          matching: find.byWidgetPredicate((w) =>
              w is Container &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).border != null));
      expect(greyBubble, findsNothing);
    });

    testWidgets('CONTINUAR CONVERSA some assim que a próxima é enviada',
        (t) async {
      await sendAndFinish(t, {
        'followUpSuggestions': ['Revisar meu plano', 'Ajustar o tornozelo'],
      });
      expect(find.text('CONTINUAR CONVERSA'), findsOneWidget);
      expect(find.byKey(const ValueKey('havok-continue-1')), findsOneWidget);
      await t.tap(find.text('Revisar meu plano'));
      await t.pump();
      expect(find.byKey(const ValueKey('havok-continue')), findsNothing);
      expect(find.byKey(const ValueKey('havok-thinking')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('havok-stop')));
      await t.pump();
      expect(find.byKey(const ValueKey('havok-continue')), findsNothing);
    });
  });

  test('insight zerado vira texto amigável (PT/EN/IT); 50/50 com destaque', () {
    final item = {
      'title': 'Treinos recentes',
      'value': '0 sessões',
      'period': 'Últimos 28 dias'
    };
    final pt = HavokInsightCards.toData(item, AppLocalizationsPt());
    expect(pt.value, 'Nenhum treino ainda');
    expect(pt.period, 'Comece quando quiser');
    expect(HavokInsightCards.toData(item, AppLocalizationsEn()).value,
        'No workouts yet');
    expect(HavokInsightCards.toData(item, AppLocalizationsIt()).period,
        'Inizia quando vuoi');
    expect(
        HavokInsightCards.toData(
                {'title': 'Peso', 'value': 0}, AppLocalizationsPt())
            .value,
        'Nada registrado ainda');
    final plan = HavokInsightCards.toData(
        {'title': 'Plano ativo', 'value': 'Push/Pull/Legs 2x'},
        AppLocalizationsPt());
    expect(plan.highlight, isTrue);
    expect(
        HavokInsightCards.toData(
                {'title': 'Volume', 'value': '10 séries'}, AppLocalizationsPt())
            .value,
        '10 séries');
  });

  testWidgets('cards de insight em pares com altura igual', (t) async {
    _view(t, const Size(400, 600));
    await t.pumpWidget(_app(const SingleChildScrollView(
      child: HavokInsightCards(insights: [
        {
          'title': 'Plano ativo',
          'value': 'Push/Pull/Legs 2x',
          'period':
              '6 dias treino · 1 descanso · semana longa demais para caber'
        },
        {'title': 'Treinos recentes', 'value': '0 sessões'},
        {'title': 'Volume', 'value': '10 séries'},
      ]),
    )));
    final cards = find.byType(HavokV2InsightCard);
    expect(cards, findsNWidgets(3));
    expect(t.getSize(cards.at(0)).height, t.getSize(cards.at(1)).height);
    expect(t.getSize(cards.at(0)).width,
        closeTo(t.getSize(cards.at(1)).width, 0.01));
    expect(t.getSize(cards.at(2)).width,
        greaterThan(t.getSize(cards.at(0)).width));
    expect(find.text('Nenhum treino ainda'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
