import 'package:flutter/widgets.dart';

/// Fornecedor de card da seção de wearables da Home (Garmin Rev 2.1, R4).
///
/// O WHOOP é o primeiro card, embutido na seção com a lógica original
/// intacta. Os demais entram por aqui, na ordem do registro, sempre antes
/// do "Conecte outro dispositivo" (sempre o último). Decisão em
/// docs/integrations/WEARABLE_INTEGRATION_CAROUSEL.md.
abstract class HomeWearableProvider {
  /// Identificador estável (dedupe e chave de snapshot).
  String get id;

  /// Último estado conhecido (snapshot por usuário) para a revisita da Home
  /// não piscar. null = desconhecido.
  bool? peekConnected();

  /// Consulta real. Falha de um fornecedor nunca afeta os outros: a seção
  /// trata exceção/timeout como "não mostrar".
  Future<bool> loadConnected();

  /// Card do fornecedor (carrega os próprios dados).
  Widget buildCard(BuildContext context);
}

/// Fornecedores habilitados. Em produção: vazio até a aprovação visual do
/// card Garmin (HOLD R4.5) — ver [garminHomeCardEnabled].
class HomeWearableRegistry {
  final List<HomeWearableProvider> providers;

  HomeWearableRegistry(List<HomeWearableProvider> providers)
      : providers = _dedupe(providers);

  static List<HomeWearableProvider> _dedupe(List<HomeWearableProvider> list) {
    final seen = <String>{'whoop'};
    return [
      for (final p in list)
        if (seen.add(p.id)) p,
    ];
  }

  static final empty = HomeWearableRegistry(const []);
}
