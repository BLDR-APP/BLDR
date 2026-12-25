import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/core/errors/failure.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/presentation/hub_v2/edit_profile_screen.dart';

import 'profile_fakes.dart';
import 'profile_harness.dart';

const _identity = ProfileIdentity(
  id: 'u1',
  fullName: 'Gabriel Lima',
  username: 'gabriel',
  bio: 'Performance, treino e evolução.',
);

/// Abre a edição por cima de uma tela, para testar o retorno (pop).
class _Host extends StatefulWidget {
  final ProfileIdentity identity;
  const _Host(this.identity);
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  ProfileIdentity? result;
  @override
  Widget build(BuildContext context) => Scaffold(
        body: Column(children: [
          TextButton(
            onPressed: () async {
              final r = await Navigator.of(context).push<ProfileIdentity>(
                  MaterialPageRoute(
                      builder: (_) =>
                          EditProfileScreen(identity: widget.identity)));
              setState(() => result = r);
            },
            child: const Text('abrir'),
          ),
          Text('resultado:${result?.fullName}|${result?.bio}'),
        ]),
      );
}

void main() {
  setUpAll(loadProfileFonts);
  tearDown(disposeProfileToasts);

  Future<void> open(WidgetTester tester, {ProfileIdentity identity = _identity,
      double width = 440, double scale = 1}) async {
    await pumpProfile(tester, _Host(identity), width: width, scale: scale);
    await tester.tap(find.text('abrir'));
    await settleProfile(tester, frames: 6);
  }

  Finder field(int i) => find.byType(TextField).at(i);

  testWidgets('contador da bio mostra n / 160 e limita em 160', (tester) async {
    registerProfile(FakeProfileHubRepository());
    await open(tester);
    expect(find.text('31 / 160'), findsOneWidget);
    await tester.enterText(field(2), 'x' * 200);
    await tester.pump();
    expect(find.text('160 / 160'), findsOneWidget);
    disposeProfileToasts();
  });

  testWidgets('salvar desabilitado sem alteração; salva e devolve', (tester) async {
    final repo = FakeProfileHubRepository();
    registerProfile(repo);
    await open(tester);
    await tester.tap(find.text('Salvar alterações'));
    await tester.pump();
    expect(repo.updates, isEmpty);

    await tester.enterText(field(2), 'Nova bio');
    await tester.pump();
    await tester.tap(find.text('Salvar alterações'));
    await settleProfile(tester, frames: 8);
    expect(repo.updates.single['bio'], 'Nova bio');
    expect(find.text('resultado:Gabriel Lima|Nova bio'), findsOneWidget);
    expect(profileToasts!.current?.message, 'Perfil atualizado');
    disposeProfileToasts();
  });

  testWidgets('username ocupado bloqueia o salvar', (tester) async {
    final repo = FakeProfileHubRepository();
    registerProfile(repo);
    await open(tester);
    await tester.enterText(field(1), 'ocupado');
    await settleProfile(tester, frames: 6);
    expect(find.text('Username já em uso'), findsOneWidget);
    await tester.tap(find.text('Salvar alterações'));
    await tester.pump();
    expect(repo.updates, isEmpty);
    await profileShot(tester, 'P2', 'edit_username_taken_440');
    disposeProfileToasts();
  });

  testWidgets('username disponível mostra confirmação', (tester) async {
    registerProfile(FakeProfileHubRepository());
    await open(tester);
    await tester.enterText(field(1), 'livre_123');
    await settleProfile(tester, frames: 6);
    expect(find.text('Username disponível'), findsOneWidget);
    disposeProfileToasts();
  });

  testWidgets('voltar com alterações pede confirmação', (tester) async {
    registerProfile(FakeProfileHubRepository());
    await open(tester);
    await tester.enterText(field(0), 'Outro Nome');
    await tester.pump();
    await tester.tap(find.byIcon(TablerIcons.chevron_left));
    await settleProfile(tester, frames: 4);
    expect(find.text('Descartar alterações?'), findsOneWidget);
    await profileShot(tester, 'P2', 'edit_discard_440');
    await tester.tap(find.text('Continuar editando'));
    await settleProfile(tester, frames: 8);
    expect(find.text('Descartar alterações?'), findsNothing);
    expect(find.byType(EditProfileScreen), findsOneWidget);
    await tester.tap(find.byIcon(TablerIcons.chevron_left));
    await settleProfile(tester, frames: 4);
    await tester.tap(find.text('Descartar'));
    await settleProfile(tester, frames: 6);
    expect(find.byType(EditProfileScreen), findsNothing);
    expect(find.text('resultado:null|null'), findsOneWidget);
    disposeProfileToasts();
  });

  testWidgets('erro ao salvar mostra toast e mantém a tela', (tester) async {
    registerProfile(FakeProfileHubRepository(
        updateFailure: const ServerFailure('Não foi possível salvar seu perfil.')));
    await open(tester);
    await tester.enterText(field(0), 'Outro Nome');
    await tester.pump();
    await tester.tap(find.text('Salvar alterações'));
    await settleProfile(tester, frames: 6);
    expect(profileToasts!.current?.message, 'Não foi possível salvar seu perfil.');
    expect(find.byType(EditProfileScreen), findsOneWidget);
    disposeProfileToasts();
  });

  testWidgets('bio indisponível (coluna ausente) desliga o campo', (tester) async {
    final repo = FakeProfileHubRepository();
    registerProfile(repo);
    await open(tester,
        identity: const ProfileIdentity(
            id: 'u1', fullName: 'Gabriel', bioSupported: false));
    final bio = tester.widget<TextField>(field(2));
    expect(bio.enabled, isFalse);
    expect(find.textContaining('bio fica disponível'), findsOneWidget);
    await tester.enterText(field(0), 'Gabriel Lima');
    await tester.pump();
    await tester.tap(find.text('Salvar alterações'));
    await settleProfile(tester, frames: 6);
    expect(repo.updates.single['bio'], isNull);
    disposeProfileToasts();
  });

  for (final (w, s, name) in profileConfigs) {
    testWidgets('layout sem overflow em $name', (tester) async {
      registerProfile(FakeProfileHubRepository());
      await open(tester, width: w, scale: s);
      expect(tester.takeException(), isNull);
      await profileShot(tester, 'P2', 'edit_$name');
    });
  }
}
