import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_integrations_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/subscription/domain/rules/plan_overview.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/subscription_usecases.dart';
import 'package:bldr_fitness/features/subscription/presentation/paywall/club_paywall_sheet.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Configurações > Plano e assinatura (Figma 158:135). Tela completa (antes
/// era um bottom sheet). Dados 100% reais via [GetPlanOverview]; o que não é
/// informado aparece como "—". Gerenciar segue o canal real da assinatura;
/// o fluxo de cancelamento anterior (instruções) é preservado para Stripe e
/// canais desconhecidos. Nenhuma ação comercial é feita pelo app.
class PlanSubscriptionScreen extends StatefulWidget {
  /// Injeção para testes.
  final Future<bool> Function(Uri uri)? launcher;
  const PlanSubscriptionScreen({super.key, this.launcher});

  @override
  State<PlanSubscriptionScreen> createState() => _PlanSubscriptionScreenState();
}

class _PlanSubscriptionScreenState extends State<PlanSubscriptionScreen>
    with SwrStateMixin {
  PlanOverview? _plan;
  bool _failed = false;
  bool _restoring = false;

  static const swrKey = 'settings/plan_overview';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    // Assinatura é estado operacional: snapshot realtime, sempre revalida.
    swrLoad<PlanOverview>(
      section: 'plan',
      key: swrKey,
      ttl: SwrTtl.realtime,
      force: true,
      fetch: () => getIt<GetPlanOverview>()(),
      onData: (v) {
        _plan = v;
        _failed = false;
      },
      onError: (f, hadData) {
        if (hadData) {
          context.toast.error(f.message, dedupeKey: 'plan_load');
        } else {
          setState(() => _failed = true);
        }
      },
    );
  }

  void _refreshAll() {
    swrCache.invalidate(swrKey);
    swrCache.invalidate('settings/plan');
    _load();
  }

  Future<void> _launch(Uri uri) async {
    final launch = widget.launcher ??
        (Uri u) => launchUrl(u, mode: LaunchMode.externalApplication);
    try {
      await launch(uri);
    } catch (_) {}
  }

  Future<void> _manage(PlanOverview p) async {
    final l = AppLocalizations.of(context);
    final storeUrl = switch (p.channel) {
      PlanChannel.appStore => 'https://apps.apple.com/account/subscriptions',
      PlanChannel.playStore =>
        'https://play.google.com/store/account/subscriptions',
      _ => null,
    };
    final url = p.managementUrl ?? storeUrl;
    if (url != null &&
        (p.channel == PlanChannel.appStore ||
            p.channel == PlanChannel.playStore)) {
      await _launch(Uri.parse(url));
      return;
    }
    // Stripe legado / canal desconhecido: fluxo anterior preservado.
    await BldrV2Sheet.show<void>(
      context,
      title: l.pv2_plan_cancel,
      child: Text(l.pv2_plan_cancel_info, style: BldrIntegrationsTextV2.rowSub),
    );
  }

  Future<void> _upgrade() async {
    await ClubPaywallSheet.show(context, onSubscribed: _refreshAll);
    if (mounted) _refreshAll();
  }

  Future<void> _restore() async {
    final l = AppLocalizations.of(context);
    setState(() => _restoring = true);
    final r = await getIt<RestoreClubPurchases>()();
    if (!mounted) return;
    setState(() => _restoring = false);
    final f = r.failureOrNull;
    if (f != null) {
      context.toast.error(f.message, dedupeKey: 'plan_restore');
    } else if (r.valueOrNull == true) {
      context.toast.success(l.pv2_planv2_restore_ok, dedupeKey: 'plan_restore');
      _refreshAll();
    } else {
      context.toast.info(l.pv2_planv2_restore_none, dedupeKey: 'plan_restore');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = _plan;
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            key: const PageStorageKey('plan_subscription'),
            padding: const EdgeInsets.fromLTRB(BldrIntegrationsV2.planPageX - 2,
                0, BldrIntegrationsV2.planPageX, 48),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 6),
                child: BldrV2PageHeader(
                  title: l.pv2_planv2_title,
                  subtitle: l.pv2_planv2_subtitle,
                  subtitleUnderTitle: true,
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.only(left: 2),
                child: _failed && p == null
                    ? BldrV2ActionCard(
                        icon: TablerIcons.refresh,
                        label: l.pv2_int_retry,
                        subtitle: l.pv2_planv2_error,
                        onTap: () {
                          setState(() => _failed = false);
                          _load();
                        },
                      )
                    : BldrRedacted(
                        loading: p == null,
                        child: _content(l, p ?? _placeholder,
                            interactive: p != null),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _placeholder = PlanOverview(
      state: PlanState.active, period: PlanPeriod.monthly);

  Widget _content(AppLocalizations l, PlanOverview p,
      {required bool interactive}) {
    final restore = getIt.isRegistered<RestoreClubPurchases>() &&
        getIt<RestoreClubPurchases>().available;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: BldrV2SectionLabel(l.pv2_planv2_current, gold: true),
        ),
        _currentPlan(l, p),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: BldrV2SectionLabel(
              p.hasClubAccess ? l.pv2_planv2_benefits : l.pv2_planv2_benefits_club,
              gold: true),
        ),
        _benefits(l),
        const SizedBox(height: 34),
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: BldrV2SectionLabel(l.pv2_planv2_subscription, gold: true),
        ),
        if (p.canUpgrade)
          _primaryAction(
            icon: TablerIcons.crown,
            title: l.pv2_planv2_upgrade,
            subtitle: l.pv2_planv2_upgrade_sub,
            onTap: interactive ? _upgrade : null,
          )
        else
          _primaryAction(
            icon: TablerIcons.receipt,
            title: l.pv2_planv2_manage,
            subtitle: l.pv2_planv2_manage_sub,
            onTap: interactive ? () => _manage(p) : null,
          ),
        if (restore && (p.canUpgrade || p.channel != PlanChannel.stripe)) ...[
          const SizedBox(height: 14),
          BldrV2ActionCard(
            icon: TablerIcons.restore,
            label: l.pv2_planv2_restore,
            subtitle: l.pv2_planv2_restore_sub,
            showChevron: true,
            busy: _restoring,
            onTap: interactive ? _restore : null,
          ),
        ],
        const SizedBox(height: 22),
        BldrV2SolidCard(
          background: BldrIntegrationsColorsV2.infoBg,
          border: BldrIntegrationsColorsV2.infoBorder,
          radius: 16,
          minHeight: 60,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Text(
            p.state == PlanState.billingIssue
                ? l.pv2_planv2_billing_note
                : '${l.pv2_planv2_info1}\n${l.pv2_planv2_info2}',
            textAlign: TextAlign.center,
            style: BldrIntegrationsTextV2.planMuted,
          ),
        ),
      ],
    );
  }

  Widget _currentPlan(AppLocalizations l, PlanOverview p) {
    final club = p.hasClubAccess || p.state == PlanState.expired;
    final (stateLabel, badge) = switch (p.state) {
      PlanState.free => (l.pv2_planv2_state_free, l.pv2_planv2_badge_free),
      PlanState.active => (l.pv2_planv2_state_active, l.pv2_planv2_badge_active),
      PlanState.trial => (l.pv2_planv2_state_trial, l.pv2_planv2_badge_trial),
      PlanState.canceledActive => (
          l.pv2_planv2_state_canceled,
          l.pv2_planv2_badge_canceled
        ),
      PlanState.expired => (l.pv2_planv2_state_expired, l.pv2_planv2_badge_expired),
      PlanState.billingIssue => (
          l.pv2_planv2_state_billing,
          l.pv2_planv2_badge_billing
        ),
    };
    final period = switch (p.period) {
      PlanPeriod.monthly => l.pv2_planv2_monthly,
      PlanPeriod.annual => l.pv2_planv2_annual,
      null => null,
    };
    final dateLabel = switch (p.state) {
      PlanState.trial => l.pv2_planv2_trial_until,
      _ when p.nextDateIsRenewal => l.pv2_planv2_next_charge,
      PlanState.active => l.pv2_planv2_next_charge,
      _ => l.pv2_planv2_access_until,
    };
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date =
        p.nextDate == null ? null : DateFormat.yMMMd(locale).format(p.nextDate!);
    final highlighted = p.state == PlanState.active ||
        p.state == PlanState.trial;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(5, 10, 0, 0),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.asset('assets/images/v2/plan_club_logo.jpg',
                    width: 53.4, height: 52, fit: BoxFit.cover),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(club ? l.pv2_planv2_club_name : l.pv2_planv2_free_name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: BldrIntegrationsTextV2.planName),
                    const SizedBox(height: 3),
                    Text(stateLabel,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: BldrIntegrationsTextV2.planMuted),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                constraints: const BoxConstraints(minWidth: 72, minHeight: 25),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                      color: highlighted
                          ? BldrIntegrationsColorsV2.planBadgeBorder
                          : BldrIntegrationsColorsV2.borderNeutral,
                      width: 0.7),
                ),
                child: Text(badge,
                    maxLines: 1,
                    style: highlighted
                        ? BldrIntegrationsTextV2.planBadge
                        : BldrIntegrationsTextV2.planBadge
                            .copyWith(color: BldrIntegrationsColorsV2.planMuted)),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
        if (club) ...[
          const BldrOfficialDivider(height: 21, indent: 20, endIndent: 20),
          _detailRow(l.pv2_planv2_renewal, period),
          _detailRow(dateLabel, date),
        ],
      ],
    );
  }

  Widget _detailRow(String label, String? value) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BldrIntegrationsTextV2.planMuted),
              ),
              const SizedBox(width: 8),
              Text(value ?? '—',
                  maxLines: 1,
                  style: value == null
                      ? BldrIntegrationsTextV2.planValue
                          .copyWith(color: BldrIntegrationsColorsV2.planMuted)
                      : BldrIntegrationsTextV2.planValue),
            ],
          ),
        ),
      );

  Widget _benefits(AppLocalizations l) {
    final items = [
      (l.pv2_planv2_b1, l.pv2_planv2_b1_sub),
      (l.pv2_planv2_b2, l.pv2_planv2_b2_sub),
      (l.pv2_planv2_b3, l.pv2_planv2_b3_sub),
    ];
    return BldrV2SolidCard(
      background: BldrIntegrationsColorsV2.benefitsBg,
      border: BldrIntegrationsColorsV2.benefitsBorder,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const BldrOfficialDivider(height: 25),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(TablerIcons.check,
                    size: 19, color: BldrIntegrationsColorsV2.accent),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(items[i].$1,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: BldrIntegrationsTextV2.itemTitle),
                      const SizedBox(height: 4),
                      Text(items[i].$2,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: BldrIntegrationsTextV2.rowSub),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _primaryAction({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: BldrV2SolidCard(
        background: Colors.transparent,
        border: BldrIntegrationsColorsV2.accent,
        radius: 18,
        minHeight: 82,
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(20, 16, 22, 16),
        child: Row(
          children: [
            Icon(icon, size: 21, color: BldrIntegrationsColorsV2.accent),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BldrIntegrationsTextV2.itemTitle),
                  const SizedBox(height: 5),
                  Text(subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: BldrIntegrationsTextV2.rowSub),
                ],
              ),
            ),
            const Icon(TablerIcons.chevron_right,
                size: 19, color: BldrIntegrationsColorsV2.muted),
          ],
        ),
      ),
    );
  }
}
