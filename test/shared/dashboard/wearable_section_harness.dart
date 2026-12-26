import 'package:flutter/widgets.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_registry.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_section.dart';

/// Rev 2.1 R4: seção provider-agnostic, com o registro de PRODUÇÃO
/// (sem fornecedor extra habilitado). Os goldens gerados com o
/// WhoopDashboardWidget anterior precisam bater pixel a pixel.
Widget wearableSection() => const HomeWearableSection();
void prepareSection({required bool connectedWhoop}) {
  if (getIt.isRegistered<HomeWearableRegistry>()) {
    getIt.unregister<HomeWearableRegistry>();
  }
  getIt.registerSingleton<HomeWearableRegistry>(HomeWearableRegistry.empty);
}
