import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/presentation/hub_v2/edit_profile_screen.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/features/profile/presentation/hub_v2/follow_list_screen.dart';
import 'package:bldr_fitness/features/profile/presentation/hub_v2/profile_hub_screen.dart';

import 'profile_fakes.dart';
import 'profile_harness.dart';

void main() {
  setUpAll(loadProfileFonts);
  tearDown(disposeProfileToasts);

  group('Profile HUB (P1)', () {
    testWidgets('mostra dados reais: seguidores, números, nível, melhor streak',
        (tester) async {
      registerProfile(FakeProfileHubRepository());
      await pumpProfile(tester, const ProfileHubScreen());
      await settleProfile(tester);

      expect(find.text('Gabriel Lima'), findsOneWidget);
      expect(find.text('@gabriel'), findsOneWidget);
      expect(find.text('184'), findsOneWidget);
      expect(find.text('90'), findsOneWidget);
      expect(find.text('Nível 5'), findsOneWidget);
      expect(find.text('#8 no ranking'), findsOneWidget);
      expect(find.text('12.666 XP'), findsOneWidget);
      expect(find.text('12 dias'), findsOneWidget);
      // 21 dias seguidos no histórico (mesmo critério da streak atual).
      expect(find.text('Melhor 21'), findsOneWidget);
      expect(find.text('3/4 →'), findsOneWidget);
      expect(find.text('75,0 kg'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('carregamento usa Redacted, sem spinner de tela inteira',
        (tester) async {
      registerProfile(
          FakeProfileHubRepository(latency: const Duration(seconds: 1)));
      await pumpProfile(tester, const ProfileHubScreen());
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byType(BldrRedacted), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await settleProfile(tester, frames: 20);
    });

    testWidgets('revisita não mostra skeleton da identidade (cache SWR)',
        (tester) async {
      registerProfile(FakeProfileHubRepository());
      await pumpProfile(tester, const ProfileHubScreen());
      await settleProfile(tester);
      await tester.pumpWidget(const SizedBox());
      await pumpProfile(tester, const ProfileHubScreen());
      await tester.pump();
      await tester.pump();
      final identity = tester
          .widgetList<BldrRedacted>(find.byType(BldrRedacted))
          .first;
      expect(identity.loading, isFalse);
      await settleProfile(tester);
    });

    testWidgets('erro sem dado mostra estado de erro com tentar de novo',
        (tester) async {
      registerProfile(FakeProfileHubRepository(
          identityFailure: const ServerFailure('x')));
      await pumpProfile(tester, const ProfileHubScreen());
      await settleProfile(tester);
      expect(find.text('Não foi possível carregar seu perfil.'), findsOneWidget);
      expect(find.text('Tentar Novamente'), findsOneWidget);
    });

    testWidgets('seguidores abre a lista; lista vazia de seguindo',
        (tester) async {
      registerProfile(FakeProfileHubRepository());
      await pumpProfile(tester, const ProfileHubScreen());
      await settleProfile(tester);
      await tester.tap(find.text('Seguidores'));
      await settleProfile(tester);
      expect(find.byType(FollowListScreen), findsOneWidget);
      expect(find.text('Ana Souza'), findsOneWidget);
      await profileShot(tester, 'P1', 'followers_440');
      await tester.tap(find.bySemanticsLabel('Voltar'));
      await settleProfile(tester);
      await tester.tap(find.text('Seguindo'));
      await settleProfile(tester);
      expect(find.text('Você ainda não segue ninguém.'), findsOneWidget);
    });

    testWidgets('lista pagina por cursor sem duplicar e para no fim',
        (tester) async {
      final repo = FakeProfileHubRepository(follows: {
        FollowListKind.followers: Result.success([
          for (var i = 0; i < 120; i++)
            FollowEntry(
                userId: 'f$i',
                username: 'atleta$i',
                fullName: 'Atleta $i',
                followedAt: DateTime.utc(2026, 12, 1).subtract(Duration(minutes: i))),
        ]),
        FollowListKind.following: const Result.success([]),
      });
      registerProfile(repo);
      await pumpProfile(tester,
          const FollowListScreen(userId: 'u1', kind: FollowListKind.followers));
      await settleProfile(tester);
      expect(repo.followCalls, [null]);
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -2000));
        await settleProfile(tester);
      }
      expect(repo.followCalls, [null, 'f49', 'f99'],
          reason: '3 páginas de 50/50/20; a última (< 50) encerra');
      expect(find.text('Atleta 119'), findsOneWidget);
      expect(find.byType(BldrOfficialDivider), findsWidgets);
    });

    testWidgets('lista indisponível (RPC não aplicada) mostra aviso',
        (tester) async {
      registerProfile(FakeProfileHubRepository(follows: {
        FollowListKind.followers: const Result.failure(
            ServerFailure('A lista ainda não está disponível.')),
        FollowListKind.following: const Result.success([]),
      }));
      await pumpProfile(
          tester,
          const FollowListScreen(
              userId: 'u1', kind: FollowListKind.followers));
      await settleProfile(tester);
      expect(find.text('Lista indisponível no momento.'), findsOneWidget);
    });

    testWidgets('editar abre a tela de edição', (tester) async {
      registerProfile(FakeProfileHubRepository());
      await pumpProfile(tester, const ProfileHubScreen());
      await settleProfile(tester);
      await tester.tap(find.bySemanticsLabel('Editar perfil'));
      await settleProfile(tester);
      expect(find.byType(EditProfileScreen), findsOneWidget);
    });

    testWidgets('compartilhar abre o sheet sem Profile Link', (tester) async {
      registerProfile(FakeProfileHubRepository());
      await pumpProfile(tester, const ProfileHubScreen());
      await settleProfile(tester);
      await tester.tap(find.bySemanticsLabel('Compartilhar perfil'));
      await settleProfile(tester);
      expect(find.text('Card do perfil'), findsOneWidget);
      expect(find.text('Convite em texto'), findsOneWidget);
      await profileShot(tester, 'P1', 'share_sheet_440');
      await tester.tap(find.text('Card do perfil'));
      await settleProfile(tester);
      expect(find.text('COMPARTILHAR'), findsOneWidget);
      await profileShot(tester, 'P1', 'profile_card_440');
    });

    for (final (w, s, name) in profileConfigs) {
      testWidgets('layout sem overflow em $name', (tester) async {
        registerProfile(FakeProfileHubRepository());
        await pumpProfile(tester, const ProfileHubScreen(),
            width: w, scale: s);
        await settleProfile(tester);
        expect(tester.takeException(), isNull);
        await profileShot(tester, 'P1', 'hub_$name');
      });
    }

    testWidgets('sem treinos e sem peso: estados vazios', (tester) async {
      registerProfile(
          FakeProfileHubRepository(achievementList: const []),
          sessions: const []);
      await pumpProfile(tester, const ProfileHubScreen());
      await settleProfile(tester);
      expect(find.text('0 dias'), findsOneWidget);
      expect(find.text('Melhor 0'), findsOneWidget);
      expect(find.text('Suas conquistas aparecem aqui.'), findsOneWidget);
      await profileShot(tester, 'P1', 'hub_empty_440');
    });
  });
}
