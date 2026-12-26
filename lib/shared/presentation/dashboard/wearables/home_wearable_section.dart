import 'package:flutter/material.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/design_system/bldr_v2_components.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';
import 'package:bldr_fitness/features/integrations/domain/entities/whoop_entities.dart';
import 'package:bldr_fitness/features/integrations/domain/usecases/whoop_usecases.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_connect_wearable_card.dart';
import 'package:bldr_fitness/features/integrations/presentation/widgets/bldr_whoop_card.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearable_card_state.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_registry.dart';

/// Seção de wearables da Home (Garmin Rev 2.1, R4): WHOOP (lógica original,
/// inalterada) + fornecedores do [HomeWearableRegistry] + "Conecte outro
/// dispositivo" por último. Sem fornecedor extra conectado, o resultado é
/// idêntico ao `WhoopDashboardWidget` anterior (goldens em
/// test/shared/dashboard/goldens/).
class HomeWearableSection extends StatefulWidget {
  const HomeWearableSection({super.key});

  @override
  State<HomeWearableSection> createState() => _HomeWearableSectionState();
}

class _HomeWearableSectionState extends State<HomeWearableSection> {
  static const _providerTimeout = Duration(seconds: 15);
  static const _providerRetryDelay = Duration(seconds: 3);
  static const _throttleMinutes = 30;

  bool _checked = false;
  bool _connected = false;
  bool _syncing = false;
  WhoopDailyData? _data;

  /// Fornecedores extras conectados (por id), na ordem do registro.
  late final List<HomeWearableProvider> _providers;
  final Map<String, bool> _extraConnected = {};

  static const _snapshotKey = 'home/whoop';

  @override
  void initState() {
    super.initState();
    // Redacted Loading v1.0: o card do wearable não vira skeleton (selo e
    // wordmark do WHOOP seguem as guidelines). Ao voltar à Home, mostra o
    // último estado conhecido na hora; a lógica de sincronização abaixo não
    // muda.
    final snap = getIt<SwrCache>()
        .peek<({bool connected, WhoopDailyData? data})>(_snapshotKey);
    if (snap != null) {
      _checked = true;
      _connected = snap.connected;
      _data = snap.data;
    }
    _providers = getIt.isRegistered<HomeWearableRegistry>()
        ? getIt<HomeWearableRegistry>().providers
        : const [];
    for (final p in _providers) {
      final peek = _safePeek(p);
      if (peek != null) _extraConnected[p.id] = peek;
    }
    _load();
    for (final p in _providers) {
      _loadProvider(p);
    }
  }

  static bool? _safePeek(HomeWearableProvider p) {
    try {
      return p.peekConnected();
    } catch (_) {
      return null;
    }
  }

  /// Isolado: erro ou timeout de um fornecedor nunca afeta os outros.
  /// Falha ≠ desconexão: mantém o último estado conhecido; sem nenhum,
  /// tenta mais uma vez antes de desistir (Rev 2.2, S7). Métricas
  /// indisponíveis não escondem o card — só a conexão decide.
  Future<void> _loadProvider(HomeWearableProvider p, {bool retry = true}) async {
    bool connected;
    try {
      connected = await p.loadConnected().timeout(_providerTimeout);
    } catch (_) {
      final known = _extraConnected[p.id];
      if (known != null) return;
      if (retry) {
        await Future<void>.delayed(_providerRetryDelay);
        if (mounted) await _loadProvider(p, retry: false);
      }
      return;
    }
    if (!mounted || _extraConnected[p.id] == connected) return;
    setState(() => _extraConnected[p.id] = connected);
  }

  void _saveSnapshot() => getIt<SwrCache>().put(
        _snapshotKey,
        (connected: _connected, data: _data),
        ttl: SwrTtl.medium,
      );

  Future<void> _load() async {
    final connResult = await getIt<GetWhoopConnection>()();
    final conn = connResult.valueOrNull;

    if (!mounted) return;
    if (conn == null || !conn.isConnected) {
      setState(() {
        _checked = true;
        _connected = false;
        _data = null;
      });
      _saveSnapshot();
      return;
    }

    setState(() {
      _checked = true;
      _connected = true;
      _syncing = true;
    });

    final localResult = await getIt<GetTodayWhoopData>()();
    final local = localResult.valueOrNull;

    if (!mounted) return;

    if (local != null && _hasMeaningfulData(local)) {
      final age = DateTime.now().difference(local.syncedAt).inMinutes;
      if (age < _throttleMinutes) {
        setState(() {
          _data = local;
          _syncing = false;
        });
        _saveSnapshot();
        return;
      }
    }

    // Dado ausente, antigo ou sem valores reais — sincroniza
    final syncResult = await getIt<SyncWhoopData>()();
    if (!mounted) return;
    final synced = syncResult.valueOrNull;
    debugPrint('WHOOP sync result: $synced, failure: ${syncResult.isFailure ? (syncResult as dynamic).failure : null}');
    setState(() {
      _data = (_hasMeaningfulData(synced) ? synced : null) ?? (_hasMeaningfulData(local) ? local : null);
      _syncing = false;
    });
    _saveSnapshot();
  }

  bool _hasMeaningfulData(WhoopDailyData? d) =>
      d != null && (d.recoveryScore != null || d.strainScore != null || d.sleepScore != null);

  @override
  Widget build(BuildContext context) {
    final state = resolveWhoopCardState(
      checked: _checked,
      connected: _connected,
      syncing: _syncing,
      hasData: _data != null,
    );
    if (state == WhoopCardState.unknown) return const SizedBox.shrink();

    // Pilha v2: WHOOP primeiro (posição original), depois os fornecedores
    // do registro na ordem dele, e "Conectar" SEMPRE por último.
    final whoopConnected = state != WhoopCardState.disconnected;
    final extras = [
      for (final p in _providers)
        if (_extraConnected[p.id] == true) p,
    ];
    final cards = <Widget>[
      if (whoopConnected)
        BldrWhoopCard(
          data: _data,
          isConnected: true,
          isSyncing: state == WhoopCardState.syncing,
        ),
      for (final p in extras)
        KeyedSubtree(key: ValueKey('wearable-${p.id}'), child: p.buildCard(context)),
      BldrConnectWearableCard(
          hasConnectedDevice: whoopConnected || extras.isNotEmpty),
    ];

    final pageX = BldrSpacingV2.pageX(MediaQuery.sizeOf(context).width);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: pageX),
      child: WearableStack(cards: cards),
    );
  }
}
