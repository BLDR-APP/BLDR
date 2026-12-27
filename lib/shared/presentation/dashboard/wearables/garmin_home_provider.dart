import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/garmin_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/home/garmin_home_state.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/garmin_usecases.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/garmin_home_card_section.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_registry.dart';

/// Garmin Rev 2.5 / Ajuste Pontual 01: card ligado em todo build de
/// DESENVOLVIMENTO (`kDebugMode`: Run pelo Xcode/flutter run, sem
/// configuração extra) — mesmo mecanismo de `workout_library_di.dart`.
/// Release (Archive/App Store) só com `--dart-define=GARMIN_HOME_CARD=true`,
/// que depende do aviso prévio de 30 dias à Garmin (FRM-0952 §6.6).
/// Release sem a opção → Home pública idêntica à anterior.
const garminHomeCardEnabled = kDebugMode || _garminHomeCardDefine;
const _garminHomeCardDefine = bool.fromEnvironment('GARMIN_HOME_CARD');

/// Regra pura (testável sem depender do modo do teste).
bool garminHomeCardEnabledFor({required bool debug, required bool define}) =>
    debug || define;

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
    // Métricas reais de garmin_health_summaries; sem dado → "--".
    return const GarminHomeCardSection(statusKey: garminHomeSwrKey);
  }
}
