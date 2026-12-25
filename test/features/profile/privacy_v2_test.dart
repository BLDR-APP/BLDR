import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/design_system/bldr_profile_v2_components.dart';
import 'package:bldr_fitness/features/profile/domain/entities/privacy_settings.dart';
import 'package:bldr_fitness/features/profile/domain/repositories/privacy_repository.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/privacy_usecases.dart';
import 'package:bldr_fitness/features/profile/presentation/privacy_v2/privacy_v2_screen.dart';

import 'profile_fakes.dart';
import 'profile_harness.dart';

class FakePrivacyRepo implements PrivacyRepository {
  PrivacySettings stored;
  Failure? loadFailure;
  Failure? saveFailure;
  final List<PrivacySettings> saves = [];
  FakePrivacyRepo(this.stored);

  @override
  Future<Result<PrivacySettings>> getPrivacySettings(String userId) async =>
      loadFailure != null ? Result.failure(loadFailure!) : Result.success(stored);

  @override
  Future<Result<void>> savePrivacySettings(String userId, PrivacySettings s) async {
    if (saveFailure != null) return Result.failure(saveFailure!);
    saves.add(s);
    stored = s;
    return const Result.success(null);
  }
}

const _initial = PrivacySettings(
  displayName: 'BLDR',
  photoVisibility: 'public',
  feedVisible: false,
  reactionsEnabled: false,
  rankingVisible: true,
);

FakePrivacyRepo _register([PrivacySettings s = _initial]) {
  final repo = FakePrivacyRepo(s);
  registerProfile(FakeProfileHubRepository(), extra: () {
    getIt.unregister<GetPrivacySettings>();
    getIt.registerSingleton(GetPrivacySettings(repo));
    getIt.registerSingleton(SavePrivacySettings(repo));
  });
  return repo;
}

Finder _switchFor(String title) => find.byWidgetPredicate(
    (w) => w is BldrSwitchV2 && w.semanticLabel == title);

void main() {
  setUpAll(loadProfileFonts);
  tearDown(disposeProfileToasts);

  group('Privacidade v2', () {
    testWidgets('carrega preferências reais no frame', (tester) async {
      _register();
      await pumpProfile(tester, const PrivacyV2Screen());
      await settleProfile(tester);
      for (final t in [
        'Privacidade', 'Controle como você aparece no BLDR', 'Salvar',
        'IDENTIDADE NO RANKING E FEED', 'Usar apelido', 'Apelido',
        'Foto de perfil visível', 'FEED DE ATIVIDADE', 'RANKING', 'SEUS DADOS',
        'Ver política de privacidade →',
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      expect(find.text('BLDR'), findsOneWidget);
      expect(find.text('Suas atividades não aparecem para outros'), findsOneWidget);
      expect(find.byType(BldrOfficialDivider), findsOneWidget,
          reason: 'divider oficial entre apelido e foto');
      await profileShot(tester, 'STAB', 'privacy_440');
    });

    testWidgets('salvar persiste e preserva reações fora do frame',
        (tester) async {
      final repo = _register();
      await pumpProfile(tester, const PrivacyV2Screen());
      await settleProfile(tester);
      await tester.tap(_switchFor('Aparecer no feed da comunidade'));
      await tester.tap(_switchFor('Foto de perfil visível'));
      await tester.pump();
      expect(find.text('Visível só para o seu squad'), findsOneWidget);
      await tester.tap(find.text('Salvar'));
      await settleProfile(tester);
      expect(repo.saves, hasLength(1));
      final s = repo.saves.single;
      expect(s.feedVisible, isTrue);
      expect(s.photoVisibility, 'squad');
      expect(s.displayName, 'BLDR');
      expect(s.reactionsEnabled, isFalse, reason: 'preservado');
      expect(profileToasts!.current?.message, 'Privacidade atualizada.');
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('desligar apelido salva sem nome; reabrir reflete',
        (tester) async {
      final repo = _register();
      await pumpProfile(tester, const PrivacyV2Screen());
      await settleProfile(tester);
      await tester.tap(_switchFor('Usar apelido'));
      await tester.pump();
      expect(find.text('Apelido'), findsNothing);
      await tester.tap(find.text('Salvar'));
      await settleProfile(tester);
      expect(repo.saves.single.displayName, isNull);
      await tester.pump(const Duration(seconds: 4));

      _register(repo.stored);
      await pumpProfile(tester, const PrivacyV2Screen());
      await settleProfile(tester);
      final sw = tester.widget<BldrSwitchV2>(_switchFor('Usar apelido'));
      expect(sw.value, isFalse);
    });

    testWidgets('apelido inválido não salva e mostra erro', (tester) async {
      final repo = _register();
      await pumpProfile(tester, const PrivacyV2Screen());
      await settleProfile(tester);
      await tester.enterText(find.byType(TextField), 'x');
      await tester.tap(find.text('Salvar'));
      await settleProfile(tester);
      expect(repo.saves, isEmpty);
      expect(find.text('Use de 2 a 20 caracteres no apelido.'), findsOneWidget);
    });

    testWidgets('falha ao salvar vira toast e mantém a edição', (tester) async {
      final repo = _register()..saveFailure = const ServerFailure('Sem conexão.');
      await pumpProfile(tester, const PrivacyV2Screen());
      await settleProfile(tester);
      await tester.tap(_switchFor('Participar do ranking público'));
      await tester.tap(find.text('Salvar'));
      await settleProfile(tester);
      expect(profileToasts!.current?.message, 'Sem conexão.');
      expect(find.text('Não aparece no ranking geral'), findsOneWidget);
      expect(repo.saves, isEmpty);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('erro de carga mostra tentar novamente', (tester) async {
      _register().loadFailure = const ServerFailure('Falha ao carregar.');
      await pumpProfile(tester, const PrivacyV2Screen());
      await settleProfile(tester);
      expect(find.text('Falha ao carregar.'), findsOneWidget);
      expect(find.text('Tentar Novamente'), findsOneWidget);
    });

    testWidgets('link abre a política de privacidade', (tester) async {
      _register();
      Uri? opened;
      await pumpProfile(tester, PrivacyV2Screen(launcher: (u) async {
        opened = u;
        return true;
      }));
      await settleProfile(tester);
      await tester.ensureVisible(find.text('Ver política de privacidade →'));
      await tester.tap(find.text('Ver política de privacidade →'));
      await tester.pump();
      expect(opened, PrivacyV2Screen.policyUri);
    });

    testWidgets('alteração não salva pede confirmação ao voltar',
        (tester) async {
      _register();
      await pumpProfile(tester, const PrivacyV2Screen());
      await settleProfile(tester);
      await tester.tap(_switchFor('Participar do ranking público'));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await settleProfile(tester);
      expect(find.text('Descartar alterações?'), findsOneWidget);
    });

    for (final (w, s, name) in profileConfigs) {
      testWidgets('layout $name sem overflow e toque ≥ 44', (tester) async {
        _register();
        await pumpProfile(tester, const PrivacyV2Screen(), width: w, scale: s);
        await settleProfile(tester);
        expect(tester.takeException(), isNull);
        final save = tester.getSize(find.ancestor(
            of: find.text('Salvar'), matching: find.byType(ConstrainedBox)).first);
        expect(save.height, greaterThanOrEqualTo(44));
        await profileShot(tester, 'STAB', 'privacy_$name');
      });
    }
  });
}
