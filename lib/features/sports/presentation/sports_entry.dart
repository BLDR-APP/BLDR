import 'package:flutter/material.dart';

/// Único caminho oficial para Esportes: NavBar → Treino → Workout HUB →
/// aba Esportes. Rotas legadas (`/bldr-club/esportes`, push `run_synced`,
/// atalho do BLDR Club) só PEDEM a aba; quem decide o acesso (assinatura,
/// paywall) é o próprio Workout HUB (`WorkoutsScreen._onHubTab`).
abstract final class SportsEntry {
  /// Pedido pendente de abrir a aba Esportes. Consumido pelo Dashboard
  /// (vai para a aba Treino) e pelo WorkoutsScreen (troca para Esportes).
  static final ValueNotifier<int> requests = ValueNotifier<int>(0);
  static int _consumed = 0;

  static void request() => requests.value++;

  /// `true` uma única vez por pedido.
  static bool consume() {
    if (requests.value == _consumed) return false;
    _consumed = requests.value;
    return true;
  }

  static bool get pending => requests.value != _consumed;
}

/// Destino das rotas legadas: registra o pedido e volta à raiz (Dashboard),
/// sem abrir uma segunda experiência de Esportes.
class SportsEntryRedirect extends StatefulWidget {
  const SportsEntryRedirect({super.key});

  @override
  State<SportsEntryRedirect> createState() => _SportsEntryRedirectState();
}

class _SportsEntryRedirectState extends State<SportsEntryRedirect> {
  @override
  void initState() {
    super.initState();
    SportsEntry.request();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final nav = Navigator.of(context);
      if (nav.canPop()) {
        nav.popUntil((r) => r.isFirst);
      }
    });
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Colors.black);
}
