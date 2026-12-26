import 'package:flutter/widgets.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/home/garmin_home_state.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/garmin_usecases.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_garmin_card.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_registry.dart';

/// HOLD R4.5: o card Garmin na Home só é habilitado após a aprovação dos
/// estados visuais (spec em docs/integrations/GARMIN_HOME_VISUAL_SPEC.md).
/// Enquanto false, a Home de produção é idêntica à anterior.
const garminHomeCardEnabled = false;

const garminHomeSwrKey = 'home/wearable/garmin';

class GarminHomeProvider implements HomeWearableProvider {
  @override
  String get id => 'garmin';

  @override
  bool? peekConnected() {
    final s = getIt<SwrCache>().peek<GarminStatus>(garminHomeSwrKey);
    return s == null ? null : _visible(s);
  }

  @override
  Future<bool> loadConnected() async {
    final r = await getIt<GetGarminStatus>()();
    final s = r.valueOrNull;
    // Falha de leitura ≠ desconectado: a seção decide (último estado
    // conhecido / nova tentativa). Nunca esconder uma conexão por erro.
    if (s == null) throw StateError('garmin status indisponível');
    getIt<SwrCache>().put(garminHomeSwrKey, s, ttl: SwrTtl.medium);
    return _visible(s);
  }

  static bool _visible(GarminStatus s) =>
      resolveGarminHomeState(s, DateTime.now()) != GarminHomeState.hidden;

  @override
  Widget buildCard(BuildContext context) {
    // Métricas reais chegam com a leitura de garmin_health_summaries (após
    // a migration 046). Até lá, "--" — nunca valores fictícios.
    return const BldrGarminCard();
  }
}
