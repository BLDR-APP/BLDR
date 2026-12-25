import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_community_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_nav_bar_v3.dart';
import 'package:bldr_fitness/design_system/bldr_profile_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/club/domain/usecases/club_usecases.dart';
import 'package:bldr_fitness/features/community/domain/entities/community_social_profile.dart';
import 'package:bldr_fitness/features/community/domain/repositories/community_feed_repository.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/profile_hub_usecases.dart';
import 'package:bldr_fitness/features/profile/presentation/hub_v2/edit_profile_screen.dart';
import 'package:bldr_fitness/features/profile/presentation/hub_v2/follow_list_screen.dart';
import 'package:bldr_fitness/features/profile/presentation/hub_v2/profile_share_sheet.dart';
import 'package:bldr_fitness/features/progress/domain/entities/body_measurement.dart';
import 'package:bldr_fitness/features/progress/domain/usecases/progress_usecases.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/resolve_club_access.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/routes/app_routes.dart';
import 'package:bldr_fitness/services/profile_notifier.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Peso dos últimos 30 dias para o card "Seu progresso".
class ProfileWeightTrend {
  final List<double> series;
  final double? latest;
  final double? change;
  const ProfileWeightTrend(
      {this.series = const [], this.latest, this.change});
}

/// Profile HUB v2 (Figma 158:123). Aba 5 do dashboard.
class ProfileHubScreen extends StatefulWidget {
  const ProfileHubScreen({super.key});

  @override
  State<ProfileHubScreen> createState() => _ProfileHubScreenState();
}

class _ProfileHubScreenState extends State<ProfileHubScreen>
    with SwrStateMixin {
  ProfileIdentity? _identity;
  bool _identityFailed = false;
  CommunityFollowCounts? _counts;
  ProfileWorkoutTotals? _totals;
  StreakSummary? _streak;
  ProfileProgression? _progression;
  List<ProfileAchievement>? _achievements;
  ProfileWeightTrend? _weight;
  bool _club = false;
  ProfileNotifier? _notifier;

  String? get _uid => getIt<GetCurrentUser>()()?.id;
  String _k(String section) => 'profile/$section/${_uid ?? '-'}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final n = Provider.of<ProfileNotifier?>(context, listen: false);
    if (n != _notifier) {
      _notifier?.removeListener(_onProfileChanged);
      _notifier = n?..addListener(_onProfileChanged);
    }
  }

  @override
  void dispose() {
    _notifier?.removeListener(_onProfileChanged);
    super.dispose();
  }

  void _onProfileChanged() {
    if (!mounted) return;
    swrCache.markStalePrefix('profile/');
    _load(force: true);
  }

  void _toastError(bool hadData) {
    if (!hadData || !mounted) return;
    context.toast.error(AppLocalizations.of(context).common_load_error,
        dedupeKey: 'profile.hub.refresh');
  }

  Future<void> _load({bool force = false}) async {
    final uid = _uid;
    if (uid == null) return;
    swrLoad<ProfileIdentity>(
      section: 'identity',
      key: _k('identity'),
      ttl: SwrTtl.short,
      force: force,
      fetch: () => getIt<GetProfileIdentity>()(),
      onData: (v) {
        _identity = v;
        _identityFailed = false;
      },
      onError: (_, had) {
        if (!had) setState(() => _identityFailed = true);
        _toastError(had);
      },
    );
    swrLoad<CommunityFollowCounts>(
      section: 'follows',
      key: _k('follows'),
      ttl: SwrTtl.short,
      force: force,
      fetch: () => getIt<CommunityFeedRepository>().fetchFollowCounts(uid),
      onData: (v) => _counts = v,
      onError: (_, had) {
        if (!had) setState(() => _counts = const CommunityFollowCounts());
      },
    );
    swrLoad<ProfileWorkoutTotals>(
      section: 'totals',
      key: _k('totals'),
      ttl: SwrTtl.short,
      force: force,
      fetch: () async {
        final r = await getIt<GetConsolidatedWorkoutHistory>()(
            userId: uid, completedOnly: true, limit: 1000);
        return r.fold(
          onSuccess: (list) => Result.success(ProfileWorkoutTotals(
            workouts: list.length,
            totalSeconds: list.fold<int>(
                0, (sum, s) => sum + (s.totalDurationSeconds ?? 0)),
          )),
          onFailure: Result.failure,
        );
      },
      onData: (v) => _totals = v,
      onError: (_, had) {
        if (!had) setState(() => _totals = const ProfileWorkoutTotals());
      },
    );
    swrLoad<StreakSummary>(
      section: 'streak',
      key: _k('streak'),
      ttl: SwrTtl.short,
      force: force,
      fetch: () => getIt<GetStreakSummary>()(),
      onData: (v) => _streak = v,
      onError: (_, had) {
        if (!had) setState(() => _streak = const StreakSummary());
      },
    );
    swrLoad<ProfileProgression>(
      section: 'progression',
      key: _k('progression'),
      ttl: SwrTtl.medium,
      force: force,
      fetch: () => getIt<GetProfileProgression>()(uid),
      onData: (v) => _progression = v,
      onError: (_, had) {
        if (!had) setState(() => _progression = const ProfileProgression());
      },
    );
    swrLoad<List<ProfileAchievement>>(
      section: 'achievements',
      key: _k('achievements'),
      ttl: SwrTtl.medium,
      force: force,
      fetch: () => getIt<GetProfileAchievements>()(uid),
      onData: (v) => _achievements = v,
      onError: (_, had) {
        if (!had) setState(() => _achievements = const []);
      },
    );
    swrLoadValue<ProfileWeightTrend>(
      section: 'weight',
      key: _k('weight'),
      ttl: SwrTtl.medium,
      force: force,
      compute: () async {
        final now = DateTime.now();
        final m = await getIt<GetMeasurements>()(
          measurementType: 'weight',
          startDate: now.subtract(const Duration(days: 30)),
          endDate: now,
          limit: 30,
        );
        final p = await getIt<GetMeasurementProgress>()(
            measurementType: 'weight', daysPeriod: 30);
        final list = m.valueOrNull ?? const <BodyMeasurement>[];
        final progress = p.valueOrNull ?? const MeasurementProgress();
        return ProfileWeightTrend(
          series: list.reversed.map((e) => e.value).toList(),
          latest: progress.latestValue,
          change: progress.change,
        );
      },
      onData: (v) => _weight = v,
      onError: (_, had) {
        if (!had) setState(() => _weight = const ProfileWeightTrend());
      },
    );
    // Estado operacional (assinatura): sempre revalida.
    swrLoad<bool>(
      section: 'club',
      key: _k('club'),
      ttl: SwrTtl.realtime,
      force: true,
      fetch: () => getIt<ResolveClubAccess>()(),
      onData: (v) => _club = v,
    );
  }

  Future<void> _openEdit() async {
    final identity = _identity;
    if (identity == null) return;
    final updated = await Navigator.of(context).push<ProfileIdentity>(
      MaterialPageRoute(builder: (_) => EditProfileScreen(identity: identity)),
    );
    if (updated != null && mounted) {
      setState(() => _identity = updated);
      swrCache.put(_k('identity'), updated, ttl: SwrTtl.short);
    }
  }

  void _openFollows(FollowListKind kind) {
    final uid = _uid;
    if (uid == null) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FollowListScreen(userId: uid, kind: kind),
    ));
  }

  void _share() {
    final identity = _identity;
    if (identity == null) return;
    ProfileShareSheet.show(
      context,
      data: ProfileCardData(
        identity: identity,
        level: (_progression ?? const ProfileProgression()).level,
        xp: (_progression ?? const ProfileProgression()).xpTotal,
        workouts: _totals?.workouts ?? 0,
        hours: _totals?.hours ?? 0,
        streak: _streak?.current ?? 0,
        bestStreak: _streak?.best ?? 0,
        achievements:
            _achievements?.where((a) => a.unlocked).length ?? 0,
        isClubMember: _club,
      ),
    );
  }

  void _openAchievements() {
    final list = _achievements ?? const <ProfileAchievement>[];
    if (list.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final unlocked = list.where((a) => a.unlocked).length;
    BldrV2Sheet.show<void>(
      context,
      title: l10n.pv2_achievements,
      subtitle: '$unlocked/${list.length}',
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.3,
        children: [
          for (final a in list)
            BldrProfileBadge(label: a.name, unlocked: a.unlocked),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: _identityFailed && _identity == null
              ? _ErrorState(
                  message: l10n.pv2_load_error,
                  retry: l10n.common_retry,
                  onRetry: () => _load(force: true),
                )
              : BldrNavScrollSource(
                  child: RefreshIndicator(
                    color: BldrColorsV2.gold,
                    backgroundColor: BldrColorsV2.avatarBg,
                    onRefresh: () async {
                      swrCache.markStalePrefix('profile/');
                      await _load(force: true);
                    },
                    child: ListView(
                      key: const PageStorageKey('tab_profile_scroll'),
                      padding: const EdgeInsets.only(bottom: 140),
                      children: [
                        _header(l10n),
                        _identityBlock(l10n),
                        const SizedBox(height: 20),
                        const BldrProfileDivider(),
                        const SizedBox(height: 22),
                        _highlights(l10n),
                        const SizedBox(height: 18),
                        const BldrProfileDivider(),
                        const SizedBox(height: 20),
                        _section(_progress(l10n)),
                        const SizedBox(height: 22),
                        _section(_levelBlock(l10n)),
                        const SizedBox(height: 18),
                        const BldrProfileDivider(),
                        const SizedBox(height: 8),
                        _section(_achievementsBlock(l10n)),
                        const SizedBox(height: 16),
                        _section(_consistency(l10n)),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _section(Widget child) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: _pageX),
        child: child,
      );

  static const double _pageX = 24;

  Widget _header(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_pageX + 4, 8, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(l10n.pv2_title,
                  maxLines: 1, style: BldrProfileTextV2.title),
            ),
          ),
          BldrProfileIconButton(
            icon: TablerIcons.edit,
            size: 24,
            label: l10n.pv2_edit_label,
            onTap: _identity == null ? null : _openEdit,
          ),
          BldrProfileIconButton(
            icon: TablerIcons.settings,
            label: l10n.pv2_settings_label,
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.settingsScreen),
          ),
          BldrProfileIconButton(
            icon: TablerIcons.share_2,
            label: l10n.pv2_share_label,
            onTap: _identity == null ? null : _share,
          ),
        ],
      ),
    );
  }

  Widget _identityBlock(AppLocalizations l10n) {
    final id = _identity ??
        const ProfileIdentity(id: '', fullName: 'BLDR Atleta', username: 'bldr');
    final counts = _counts ?? const CommunityFollowCounts();
    return BldrRedacted(
      loading: _identity == null,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(1),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: BldrColorsV2.gold,
            ),
            child: BldrCommunityAvatar(
              name: id.fullName,
              imageUrl: id.avatarUrl,
              size: BldrProfileV2.avatar,
              initialsStyle: BldrProfileTextV2.title
                  .copyWith(color: BldrColorsV2.goldBright),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: _pageX),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(id.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BldrProfileTextV2.name),
                ),
                if (_club) ...[
                  const SizedBox(width: 6),
                  const Icon(TablerIcons.rosette_discount_check,
                      size: 21, color: BldrColorsV2.gold),
                ],
              ],
            ),
          ),
          if ((id.username ?? '').isNotEmpty)
            Text('@${id.username}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BldrProfileTextV2.handle),
          if ((id.bio ?? '').trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(_pageX + 16, 8, _pageX + 16, 0),
              child: Text(id.bio!.trim(),
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: BldrProfileTextV2.rowSub),
            ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _FollowCount(
                value: counts.followers,
                label: l10n.pv2_followers,
                onTap: () => _openFollows(FollowListKind.followers),
              ),
              const SizedBox(width: 30),
              _FollowCount(
                value: counts.following,
                label: l10n.pv2_following,
                onTap: () => _openFollows(FollowListKind.following),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _highlights(AppLocalizations l10n) {
    final t = _totals ?? const ProfileWorkoutTotals(workouts: 36);
    final s = _streak ?? const StreakSummary(current: 12);
    final ach = _achievements;
    final unlocked = ach?.where((a) => a.unlocked).length ?? 16;
    final loading = _totals == null || _streak == null || ach == null;
    final items = [
      (TablerIcons.barbell, '${t.workouts}', l10n.pv2_unit_workouts),
      (TablerIcons.clock, l10n.pv2_hours(t.hours), l10n.pv2_unit_time),
      (TablerIcons.flame, '${s.current}', l10n.pv2_unit_days),
      (TablerIcons.award, '$unlocked', l10n.pv2_unit_achievements),
    ];
    return _section(BldrRedacted(
      loading: loading,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: BldrProfileStatChip(
                icon: items[i].$1,
                value: items[i].$2,
                unit: items[i].$3,
              ),
            ),
          ],
        ],
      ),
    ));
  }

  String _kg(double v) =>
      v.toStringAsFixed(1).replaceAll('.', ',');

  Widget _progress(AppLocalizations l10n) {
    final w = _weight ??
        const ProfileWeightTrend(
            series: [76.8, 76.6, 76.9, 76.2, 76.3, 75.6, 75.7, 75.0],
            latest: 75.0,
            change: -1.8);
    final hasData = w.latest != null || w.series.isNotEmpty;
    final change = w.change;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BldrProfileSectionHeader(
          title: l10n.pv2_progress,
          action: l10n.pv2_see_all,
          onAction: () =>
              Navigator.pushNamed(context, AppRoutes.progressScreen),
        ),
        BldrRedacted(
          loading: _weight == null,
          child: BldrProfileCard(
            onTap: () =>
                Navigator.pushNamed(context, AppRoutes.progressScreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.pv2_weight_30d,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrProfileTextV2.chartLabel),
                const SizedBox(height: 6),
                if (!hasData)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(l10n.pv2_weight_empty,
                        style: BldrProfileTextV2.empty),
                  )
                else ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.pv2_weight_value(
                              _kg(w.latest ?? w.series.last)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BldrProfileTextV2.weight,
                        ),
                      ),
                      if (change != null && change.abs() >= 0.05)
                        Text(
                          '${change < 0 ? '−' : '+'}${l10n.pv2_weight_value(_kg(change.abs()))}',
                          style: BldrProfileTextV2.link,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BldrProfileSparkline(values: w.series),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _thousands(int v) {
    final s = v.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  Widget _levelBlock(AppLocalizations l10n) {
    final p = _progression ??
        const ProfileProgression(xpTotal: 12666, rankPosition: 8);
    return BldrRedacted(
      loading: _progression == null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.pv2_bldr_progression, style: BldrProfileTextV2.section),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(l10n.pv2_level(p.level),
                    style: BldrProfileTextV2.level),
              ),
              if (p.rankPosition > 0)
                Text(l10n.pv2_rank(p.rankPosition),
                    style: BldrProfileTextV2.link),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(l10n.pv2_xp(_thousands(p.xpTotal)),
                    style: BldrProfileTextV2.xpCurrent),
              ),
              Text(l10n.pv2_xp(_thousands(p.nextLevelXp)),
                  style: BldrProfileTextV2.xpTarget),
            ],
          ),
          const SizedBox(height: 8),
          BldrProfileXpBar(progress: p.progress),
        ],
      ),
    );
  }

  Widget _achievementsBlock(AppLocalizations l10n) {
    final list = _achievements ??
        const [
          ProfileAchievement(name: 'Iniciante', unlocked: true),
          ProfileAchievement(name: 'Consistente', unlocked: true),
          ProfileAchievement(name: 'Veterano', unlocked: true),
          ProfileAchievement(name: 'Centurião'),
        ];
    final unlocked = list.where((a) => a.unlocked).toList();
    final locked = list.where((a) => !a.unlocked).toList();
    final shown = [...unlocked, ...locked].take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BldrProfileSectionHeader(
          title: l10n.pv2_achievements,
          action: list.isEmpty
              ? null
              : l10n.pv2_achievements_count(unlocked.length, list.length),
          onAction: _openAchievements,
        ),
        BldrRedacted(
          loading: _achievements == null,
          child: list.isEmpty
              ? Text(l10n.pv2_achievements_empty,
                  style: BldrProfileTextV2.empty)
              : Row(
                  children: [
                    for (var i = 0; i < 4; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: i < shown.length
                            ? BldrProfileBadge(
                                label: shown[i].name,
                                unlocked: shown[i].unlocked)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }

  String _weekday(AppLocalizations l10n, int wd) => switch (wd) {
        1 => l10n.pv2_wd_1,
        2 => l10n.pv2_wd_2,
        3 => l10n.pv2_wd_3,
        4 => l10n.pv2_wd_4,
        5 => l10n.pv2_wd_5,
        6 => l10n.pv2_wd_6,
        _ => l10n.pv2_wd_7,
      };

  Widget _consistency(AppLocalizations l10n) {
    final s = _streak ??
        const StreakSummary(
            current: 12,
            best: 21,
            lastSevenDays: [true, true, true, true, true, true, false]);
    final locale = MaterialLocalizations.of(context);
    return BldrRedacted(
      loading: _streak == null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.pv2_consistency, style: BldrProfileTextV2.section),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, c) {
            final dots = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 7; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  BldrProfileDayDot(
                    letter: _weekday(l10n, s.lastSevenWeekdays[i]),
                    done: s.lastSevenDays[i],
                    semanticLabel: (s.lastSevenDays[i]
                        ? l10n.pv2_day_done
                        : l10n.pv2_day_missed)(locale.narrowWeekdays[
                        s.lastSevenWeekdays[i] % 7]),
                  ),
                ],
              ],
            );
            final best = Text(
              s.bestIsLowerBound
                  ? l10n.pv2_best_lower(s.best)
                  : l10n.pv2_best(s.best),
              style: BldrProfileTextV2.streakBest,
            );
            final streak = Text(l10n.pv2_streak_days(s.current),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: BldrProfileTextV2.streak);
            // Em telas estreitas (ou fonte grande) as bolinhas descem.
            if (c.maxWidth < 360 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.15) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Expanded(child: streak), best]),
                  const SizedBox(height: 8),
                  FittedBox(fit: BoxFit.scaleDown, child: dots),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: streak),
                dots,
                const SizedBox(width: 8),
                best,
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _FollowCount extends StatelessWidget {
  final int value;
  final String label;
  final VoidCallback onTap;
  const _FollowCount(
      {required this.value, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$value $label',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 64),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$value', style: BldrProfileTextV2.followValue),
              Text(label, style: BldrProfileTextV2.followLabel),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final String retry;
  final VoidCallback onRetry;
  const _ErrorState(
      {required this.message, required this.retry, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(TablerIcons.cloud_off,
                size: 32, color: BldrProfileColorsV2.muted),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center, style: BldrProfileTextV2.empty),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onRetry,
              child: Text(retry, style: BldrProfileTextV2.link),
            ),
          ],
        ),
      ),
    );
  }
}
