import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/features/profile/data/repositories/feedback_repository_impl.dart';
import 'package:bldr_fitness/features/profile/domain/entities/feedback_result.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/feedback_repository.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/feedback_usecases.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/report_problem_sheet.dart';

import 'profile_fakes.dart';
import 'profile_harness.dart';

class FakeFeedbackRepository implements FeedbackRepository {
  final calls = <Map<String, Object?>>[];
  Result<FeedbackResult> next = const Result.success(FeedbackResult(protocolo: 'FB-000042'));

  @override
  Future<Result<FeedbackResult>> sendFeedback({
    required String tipo,
    required String mensagem,
    String? screenshotUrl,
    List<int>? screenshotBytes,
  }) async {
    calls.add({'tipo': tipo, 'mensagem': mensagem, 'bytes': screenshotBytes});
    return next;
  }
}

late FakeFeedbackRepository fb;

void main() {
  setUpAll(loadProfileFonts);
  setUp(() {
    fb = FakeFeedbackRepository();
    registerProfile(FakeProfileHubRepository(),
        extra: () => getIt.registerSingleton<SendFeedback>(SendFeedback(fb)));
  });
  tearDown(disposeProfileToasts);

  Future<void> open(WidgetTester t, FeedbackCategory c,
      {double scale = 1, Size size = const Size(440, 956)}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(profileApp(
      Builder(
        builder: (ctx) => Center(
          child: TextButton(
              onPressed: () => ReportProblemSheet.show(ctx, initial: c),
              child: const Text('abrir')),
        ),
      ),
      scale: scale,
    ));
    await t.tap(find.text('abrir'));
    await t.pumpAndSettle();
  }

  testWidgets('abre com a categoria da linha e valida descrição', (t) async {
    await open(t, FeedbackCategory.suggestion);
    expect(find.text('Enviar sugestão'), findsOneWidget);
    await t.tap(find.text('Enviar relatório'));
    await t.pump();
    expect(find.text('Descreva sua solicitação.'), findsOneWidget);
    expect(fb.calls, isEmpty);
  });

  testWidgets('troca categoria e envia o tipo do backend; sucesso fecha', (t) async {
    await open(t, FeedbackCategory.problem);
    await t.tap(find.text('Relatar problema').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Feedback geral'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '  Teste técnico  ');
    await t.tap(find.text('Enviar relatório'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(fb.calls.single['tipo'], 'outro');
    expect(fb.calls.single['mensagem'], 'Teste técnico');
    expect(find.text('Enviar relatório'), findsNothing);
    expect(profileToasts!.current?.message, contains('FB-000042'));
    disposeProfileToasts();
  });

  testWidgets('falha mantém texto e anexo para nova tentativa', (t) async {
    fb.next = const Result.failure(ServerFailure('Fora do ar'));
    Future<Uint8List?> pick() async => Uint8List.fromList(
        base64Png);
    t.view.physicalSize = const Size(440, 956);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(profileApp(Scaffold(
        body: SingleChildScrollView(
            child: ReportProblemForm(
                initial: FeedbackCategory.problem, pickImage: pick)))));
    await t.enterText(find.byType(TextField), 'Erro ao salvar');
    await t.tap(find.text('Anexar captura de tela (opcional)'));
    await t.pumpAndSettle();
    expect(find.byType(Image), findsOneWidget);
    await t.tap(find.text('Enviar relatório'));
    await t.pumpAndSettle();
    expect(find.text('Erro ao salvar'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(fb.calls.single['bytes'], isNotNull);
    expect(profileToasts!.current?.message, 'Fora do ar');
    fb.next = const Result.success(FeedbackResult(protocolo: 'FB-1'));
    await t.tap(find.text('Enviar relatório'));
    await t.pumpAndSettle();
    expect(fb.calls.length, 2);
    disposeProfileToasts();
  });

  testWidgets('sem overflow em 320 pt com texto 1,3', (t) async {
    await open(t, FeedbackCategory.problem, scale: 1.3, size: const Size(320, 700));
    expect(t.takeException(), isNull);
  });

  test('categorias mapeiam só para valores aceitos pelo Admin', () {
    expect(FeedbackCategory.values.map((c) => c.tipo), ['bug', 'sugestao', 'outro']);
  });

  test('erros do servidor viram Failure pt-BR', () {
    expect(feedbackFailure(401, null), isA<AuthFailure>());
    expect(feedbackFailure(400, {'error': 'Tipo inválido'}).message, 'Tipo inválido');
    expect(feedbackFailure(502, 'x'), isA<ServerFailure>());
    expect(feedbackFailure(429, {'error': 'Muitos envios'}).message, 'Muitos envios');
  });
}

/// PNG 1×1 válido.
const base64Png = <int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
];
