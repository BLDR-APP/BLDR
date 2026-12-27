import 'package:bldr_fitness/features/sports/presentation/sports_entry.dart';
import 'package:bldr_fitness/features/profile/presentation/hub_v2/profile_hub_screen.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'package:bldr_fitness/shared/presentation/dashboard/home_profile_loader.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/app_export.dart';
import 'package:bldr_fitness/models/user_profile.dart';
import 'package:bldr_fitness/services/popup_service.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/resolve_club_access.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart'
    as clubUc;
import 'package:bldr_fitness/features/workouts/domain/usecases/workout_usecases.dart'
    as uc;
import 'package:bldr_fitness/widgets/review_modal.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/bldr_club_screen.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/comunidade_screen.dart';
import 'package:bldr_fitness/features/nutrition/presentation/nutrition_screen/nutrition_screen.dart';
import 'package:bldr_fitness/features/subscription/presentation/paywall/club_paywall_sheet.dart';
import 'package:bldr_fitness/features/workouts/presentation/workouts_screen/workouts_screen.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_nav_bar_v3.dart';
import 'package:bldr_fitness/design_system/bldr_v2_components.dart';
import 'package:bldr_fitness/features/club/presentation/bldr_club/havok/havok_sheet.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/active_workout_card_widget.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/level_xp_strip_widget.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/consistency_heatmap_widget.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/goal_card_widget.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/greeting_header_widget.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/havok_insight_widget.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/wearables/home_wearable_section.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/nutrition_progress_widget.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/partnership_widget.dart';
import 'package:bldr_fitness/features/integrations/data/widget_data_service.dart';
import 'package:bldr_fitness/shared/presentation/widgets/bldr_mini_player.dart';
import 'package:bldr_fitness/shared/presentation/dashboard/widgets/today_metrics_widget.dart';
import 'package:bldr_fitness/features/whats_new/domain/usecases/whats_new_usecases.dart';
import 'package:bldr_fitness/features/whats_new/presentation/whats_new_sheet.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({Key? key}) : super(key: key);

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard>
    with TickerProviderStateMixin, SwrStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;
  late TabController _tabController;

  UserProfile? _userProfile;
  bool _hasClubAccess = false;
  bool _isLoading = true;
  int _activeWorkoutCardRevision = 0;
  int _workoutsScreenRevision = 0;
  int _homeRevision = 0;

  /// NAVBAR_V2.md §10 — interruptor da NavBar nova; a v2 fica até o QA.
  static const bool _useNavBarV3 = true;
  final BldrNavBarController _navController = BldrNavBarController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    _loadUserData();
    unawaited(WidgetDataService.updateAll());
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkWhatsNew());
    SportsEntry.requests.addListener(_openSportsTab);
    if (SportsEntry.pending) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openSportsTab());
    }
  }

  /// Rotas legadas de Esportes → aba Treino; o WorkoutsScreen troca para a
  /// aba Esportes aplicando o gating (SportsEntry).
  void _openSportsTab() {
    if (mounted) _onTabSelected(1);
  }

  @override
  void dispose() {
    SportsEntry.requests.removeListener(_openSportsTab);
    _tabController.dispose();
    _navController.dispose();
    super.dispose();
  }

  Future<void> _checkWhatsNew() async {
    final data = await getIt<GetWhatsNew>()();
    if (data == null || !mounted) return;
    await showWhatsNewSheet(context, data, onDismiss: () {
      getIt<MarkWhatsNewSeen>()(data.id);
    });
  }

  // FUNÇÃO ATUALIZADA PARA BUSCAR PERFIL E ASSINATURA
  /// Perfil e acesso ao Club em segundo plano (SWR). A Home não bloqueia
  /// mais a tela inteira: cada seção tem o próprio estado (Redacted Loading
  /// v1.0). O perfil compartilha a chave com a saudação.
  Future<void> _loadUserData({bool force = false}) async {
    swrLoadValue<UserProfile>(
      section: 'profile',
      key: homeProfileKey,
      ttl: SwrTtl.medium,
      force: force,
      compute: fetchHomeProfile,
      onData: (p) => _userProfile = p,
    );
    final done = Completer<void>();
    final cached = swrLoad<bool>(
      section: 'club',
      key: 'home/club_access',
      ttl: SwrTtl.medium,
      force: force,
      fetch: () => getIt<ResolveClubAccess>()()
          .timeout(const Duration(seconds: 8),
              onTimeout: () => const Result.success(false)),
      onData: (v) {
        _hasClubAccess = v;
        _isLoading = false;
        if (!done.isCompleted) done.complete();
      },
      onError: (_, hadData) {
        if (!hadData && mounted) {
          setState(() => _isLoading = false);
          context.toast.error(AppLocalizations.of(context).home_load_error);
        }
        if (!done.isCompleted) done.complete();
      },
    );
    if (!cached || force) await done.future;
    // Verifica critérios do pop-up de avaliação após carregamento
    Future.delayed(const Duration(seconds: 2), _checkReviewCriteria);
  }

  /// Pull-to-refresh: mantém o que está em tela e revalida todas as seções.
  Future<void> _refreshHome() async {
    swrCache.markStalePrefix('home/');
    setState(() {
      _activeWorkoutCardRevision++;
      _homeRevision++;
    });
    await _loadUserData(force: true);
  }

  Future<void> _checkReviewCriteria() async {
    if (!mounted) return;
    try {
      final shouldShow = await PopupService.shouldShowReviewPopup();
      if (!shouldShow || !mounted) return;

      final workoutsResult =
          await getIt<clubUc.GetConsolidatedWorkoutHistory>()(
        completedOnly: true,
        limit: 30,
      );
      final workouts = workoutsResult.valueOrNull ?? [];

      // Critério: 3 ou mais treinos concluídos
      if (workouts.length >= 3 && mounted) {
        await ReviewModal.show(context);
        return;
      }

      // Critério: streak de 5 dias seguidos
      final workedDays = workouts
          .map((w) {
            final dt = w.completedAt?.toLocal();
            if (dt == null) return null;
            return DateTime(dt.year, dt.month, dt.day);
          })
          .whereType<DateTime>()
          .toSet();

      int streak = 0;
      var day = DateTime.now();
      day = DateTime(day.year, day.month, day.day);
      while (workedDays.contains(day)) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      }
      if (streak >= 5 && mounted) {
        await ReviewModal.show(context);
        return;
      }

      // Critério: 7 dias distintos de uso ativo
      if (workedDays.length >= 7 && mounted) {
        await ReviewModal.show(context);
      }
    } catch (_) {}
  }

  bool get _isPremium => _hasClubAccess;

  // FUNÇÃO ATUALIZADA PARA BLOQUEAR A ABA BLDR CLUB
  void _onTabSelected(int index) {
    // O índice da aba 'BLDR CLUB' é 3 (Comunidade entrou como aba 2, sem
    // paywall — gates de feature ficam dentro da própria CommunityScreen).
    if (index == 3 && !_isPremium) {
      // Se o usuário não for premium e clicar na aba do Club, mostre o paywall
      _showClubPaywall();
      return; // Impede a troca de aba
    }

    setState(() {
      _selectedIndex = index;
      if (index == 0) {
        _activeWorkoutCardRevision++;
        // SWR: volta à Home mostra o cache na hora e revalida em segundo
        // plano (sem skeleton) — cobre treinos concluídos em outras telas.
        swrCache.markStalePrefix('home/');
      }
      if (index == 1) _workoutsScreenRevision++;
    });
    _tabController.animateTo(index);
    _navController.expand();
  }

  /// Paywall do BLDR Club — bottom sheet único (substitui o antigo popup
  /// "Exclusivo para Membros" + tela de Checkout separada).
  void _showClubPaywall() {
    ClubPaywallSheet.show(
      context,
      onSubscribed: () {
        // Assinatura confirmada: recarrega o estado e já leva para a aba.
        _loadUserData().then((_) {
          if (mounted) _onTabSelected(3);
        });
      },
    );
  }

  void _startWorkout() async {
    try {
      final templatesResult =
          await getIt<uc.GetWorkoutTemplates>()(publicOnly: true);
      final workouts = templatesResult.valueOrNull ?? [];
      if (workouts.isNotEmpty) {
        Navigator.pushNamed(context, AppRoutes.workoutsScreen);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                AppLocalizations.of(context).dashboard_no_workouts_available),
            backgroundColor: AppTheme.warningAmber,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao carregar treinos: $e'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
    }
  }

  void _logMeal() {
    Navigator.pushNamed(context, AppRoutes.nutritionScreen);
  }

  void _viewProgress() {
    Navigator.pushNamed(context, AppRoutes.progressScreen);
  }

  void _quickLog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.dividerGray,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Text(
              AppLocalizations.of(context).dashboard_quick_log_title,
              style: AppTheme.darkTheme.textTheme.titleLarge?.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            Row(
              children: [
                Expanded(
                    child: _buildQuickLogOption(
                        AppLocalizations.of(context).dashboard_quick_log_meal,
                        'restaurant',
                        AppTheme.successGreen,
                        _logMeal)),
                SizedBox(width: 3.w),
                Expanded(
                    child: _buildQuickLogOption(
                        AppLocalizations.of(context)
                            .dashboard_quick_log_workout,
                        'fitness_center',
                        AppTheme.accentGold,
                        _startWorkout)),
              ],
            ),
            SizedBox(height: 2.h),
            Row(
              children: [
                Expanded(
                  child: _buildQuickLogOption(
                      AppLocalizations.of(context).dashboard_quick_log_weight,
                      'monitor_weight',
                      AppTheme.warningAmber, () async {
                    Navigator.pop(context);
                    try {
                      Navigator.pushNamed(context, AppRoutes.progressScreen);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Erro ao abrir registro de peso: $e'),
                          backgroundColor: AppTheme.errorRed));
                    }
                  }),
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: _buildQuickLogOption(
                      AppLocalizations.of(context).dashboard_quick_log_water,
                      'local_drink',
                      Colors.blue, () async {
                    Navigator.pop(context);
                    try {
                      Navigator.pushNamed(context, AppRoutes.nutritionScreen);
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Erro ao abrir registro de água: $e'),
                          backgroundColor: AppTheme.errorRed));
                    }
                  }),
                ),
              ],
            ),
            SizedBox(height: 4.h),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickLogOption(
      String title, String icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.dividerGray),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(iconName: icon, color: color, size: 6.w),
            ),
            SizedBox(height: 2.h),
            Text(
              title,
              style: AppTheme.darkTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Índice do BldrNavBar (0..4) a partir do índice de aba (0..5).
  /// A aba 3 é o Club, que na nav bar é o botão central — nesse caso
  /// nenhum item lateral fica ativo (-1).
  /// NavBar: 0=Home, 1=Treinos, 2=Comunidade, 3=Nutrição, 4=Perfil.
  int get _navIndex {
    switch (_selectedIndex) {
      case 0:
        return 0; // Home
      case 1:
        return 1; // Treinos
      case 2:
        return 2; // Comunidade
      case 4:
        return 3; // Nutrição
      case 5:
        return 4; // Perfil
      default:
        return -1; // Club (botão central)
    }
  }

  /// Índice de aba (0..5) a partir do índice do BldrNavBar (0..4).
  int _tabFromNav(int navIndex) {
    switch (navIndex) {
      case 0:
        return 0; // Home
      case 1:
        return 1; // Treinos
      case 2:
        return 2; // Comunidade
      case 3:
        return 4; // Nutrição
      default:
        return 5; // Perfil
    }
  }

  /// `origin_screen` do HAVOK aberto pela navbar. Só valores que o app já
  /// envia hoje (o campo é gravado em `havok_threads`).
  String get _havokOriginScreen {
    switch (_selectedIndex) {
      case 1:
        return 'workouts';
      case 4:
        return 'nutrition';
      default:
        return 'dashboard';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: BldrColors.bgBase,
      extendBody: true,
      body: BldrNavBarScope(
        controller: _navController,
        child: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildDashboardTab(), // 0
              WorkoutsScreen(key: ValueKey(_workoutsScreenRevision)), // 1
              ComunidadeScreen(onBack: () => _onTabSelected(0)), // 2
              const BldrClubScreen(), // 3
              const NutritionScreen(), // 4
              const ProfileHubScreen(), // 5
            ],
          ),
          const BldrMiniPlayer(),
        ],
      ),
      ),
      // NavBar v3 (Figma 101:236, NAVBAR_V2.md): Liquid Glass, minimiza no
      // scroll. A v2 (Figma 57:388) continua atrás do interruptor até o QA.
      bottomNavigationBar: _useNavBarV3
          ? BldrNavBarV3(
              selectedIndex: _navIndex,
              controller: _navController,
              onChanged: (i) => _onTabSelected(_tabFromNav(i)),
              onHavokTap: () =>
                  showHavokSheet(context, originScreen: _havokOriginScreen),
            )
          : BldrNavBarV2(
              selectedIndex: _navIndex,
              onChanged: (i) => _onTabSelected(_tabFromNav(i)),
              onHavokTap: () =>
                  showHavokSheet(context, originScreen: _havokOriginScreen),
            ),
    );
  }

  Widget _buildDashboardTab() {
    // Rebranding v2 (Figma 57:388) — fundo #050505 com glows elípticos.
    final pageX = BldrSpacingV2.pageX(MediaQuery.sizeOf(context).width);
    return BldrBackground(
      v2: true,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Positioned.fill(child: _buildDashboardScroll(pageX)),
            // HAVOK_SPEC.md §3.1 — insight (máx. 1 por tela). Banner v2
            // flutuante, fixo no topo da área segura durante a rolagem.
            if (!_isLoading)
              const Positioned.fill(child: HavokInsightWidget()),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardScroll(double pageX) {
    return RefreshIndicator(
                onRefresh: _refreshHome,
                color: BldrColors.goldBright,
                backgroundColor: BldrColors.surface,
                child: BldrNavScrollSource(
                  child: SingleChildScrollView(
                  // R4: posição de scroll preservada entre abas.
                  key: const PageStorageKey('tab_home_scroll'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(
                    bottom: BldrSpacing.navClearance,
                  ),
                  child: Column(
                    key: ValueKey(_homeRevision),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Ordem do mockup: header → nível/XP → chips →
                      // wearable → treino de hoje → grid 2×2.

                      // 01 — header: saudação + nome + avatar.
                      const GreetingHeaderWidget(),

                      // 02 — faixa de Nível/XP (respiro de 12 no widget).
                      const LevelXpStripWidget(),

                      const SizedBox(height: BldrSpacingV2.levelToChips),

                      // 03 — chips de consistência.
                      const TodayMetricsWidget(),

                      const SizedBox(height: BldrSpacingV2.chipsToWearable),

                      // 04 — wearable (WHOOP) na pilha genérica.
                      const HomeWearableSection(),

                      const SizedBox(height: BldrSpacingV2.wearableToTrain),

                      // 05 — treino de hoje.
                      ActiveWorkoutCardWidget(
                        key: ValueKey(_activeWorkoutCardRevision),
                        onStartPressed: _startWorkout,
                      ),

                      const SizedBox(height: BldrSpacingV2.trainToGrid),

                      // 06 — grid 2×2: Peso alvo · Calorias · Macros · 7 dias.
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: pageX),
                        child: Column(
                          children: [
                            SizedBox(
                              height: BldrSpacingV2.tileHeight,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: GoalCardWidget(
                                      onViewProgressPressed: _viewProgress,
                                      onUpdateProgressPressed: _viewProgress,
                                    ),
                                  ),
                                  const SizedBox(width: BldrSpacingV2.gridGapX),
                                  const Expanded(
                                    child: NutritionProgressWidget(
                                      variant: NutritionTile.calories,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: BldrSpacingV2.gridGapY),
                            SizedBox(
                              height: BldrSpacingV2.tileHeight,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Expanded(
                                    child: NutritionProgressWidget(
                                      variant: NutritionTile.macros,
                                    ),
                                  ),
                                  const SizedBox(width: BldrSpacingV2.gridGapX),
                                  Expanded(
                                    child: ConsistencyHeatmapWidget(
                                      onViewAllPressed: _viewProgress,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: BldrSpacing.gapSection),

                      // D9 — Parceiros: o widget já se oculta sozinho
                      // (SizedBox.shrink) enquanto não houver parceiro ativo.
                      PartnershipWidget(
                        onViewAllPressed: () => _onTabSelected(3),
                      ),
                    ],
                  ),
                ),
                ),
              );
  }
}
