import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bldr_fitness/features/profile/presentation/settings_v2/report_problem_sheet.dart';
import 'package:bldr_fitness/design_system/bldr_auth_v2_components.dart';
import 'package:bldr_fitness/features/auth/domain/entities/auth_v2_outcomes.dart';
import 'package:bldr_fitness/features/auth/domain/repositories/auth_repository.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/reauthenticate_user.dart';
import 'package:bldr_fitness/features/profile/domain/rules/account_deletion_rules.dart';
import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_community_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_profile_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/profile/presentation/goals_screen.dart';
import 'package:bldr_fitness/features/profile/presentation/privacy_v2/privacy_v2_screen.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/integrations_screen.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/language_sheet.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/notifications_sheet.dart';
import 'package:bldr_fitness/features/profile/presentation/settings_v2/plan_subscription_screen.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/resolve_club_access.dart';
import 'package:bldr_fitness/features/subscription/domain/usecases/subscription_usecases.dart'
    as sub_uc;
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/models/subscription_plan.dart';
import 'package:bldr_fitness/routes/app_routes.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Rótulo do plano atual (mesma regra da tela anterior).
class SettingsPlanInfo {
  final bool clubAccess;
  final UserSubscription? subscription;
  const SettingsPlanInfo({this.clubAccess = false, this.subscription});

  String label(String free, String premium) {
    if (clubAccess) return 'BLDR CLUB';
    final s = subscription;
    if (s == null || s.status != 'active') return free;
    return switch (s.planId) {
      'ffa05840-0212-46eb-9f80-2dbab9c362a8' => 'BLDR CORE',
      'd082af8c-216a-4499-a1f6-1fb84ac08a5f' => 'BLDR CLUB',
      _ => premium,
    };
  }
}

/// Configurações v2 (Figma 158:125). Editar/Compartilhar perfil foram para o
/// HUB. Privacidade e Central de ajuda não estão no frame, mas são mantidas
/// (handoff §P3). Frames ocultos 55:110 e 83:141 não são implementados.
class SettingsV2Screen extends StatefulWidget {
  /// Injeção para testes.
  final Future<String?> Function()? appVersion;
  final Future<bool> Function(Uri uri)? launcher;

  const SettingsV2Screen({super.key, this.appVersion, this.launcher});

  @override
  State<SettingsV2Screen> createState() => _SettingsV2ScreenState();
}

class _SettingsV2ScreenState extends State<SettingsV2Screen>
    with SwrStateMixin {
  SettingsPlanInfo? _plan;
  String? _version;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    (widget.appVersion?.call() ?? _packageVersion()).then((v) {
      if (mounted) setState(() => _version = v);
    });
  }

  static Future<String?> _packageVersion() async {
    try {
      return (await PackageInfo.fromPlatform()).version;
    } catch (_) {
      return null;
    }
  }

  void _load() {
    // Assinatura é estado operacional: sempre revalida.
    swrLoad<SettingsPlanInfo>(
      section: 'plan',
      key: 'settings/plan',
      ttl: SwrTtl.realtime,
      force: true,
      fetch: () async {
        final results = await Future.wait([
          getIt<sub_uc.GetCurrentSubscription>()(),
          getIt<ResolveClubAccess>()(),
        ]);
        return Result.success(SettingsPlanInfo(
          subscription:
              (results[0] as Result<UserSubscription?>).valueOrNull,
          clubAccess: (results[1] as Result<bool>).valueOrNull ?? false,
        ));
      },
      onData: (v) => _plan = v,
    );
  }

  Future<void> _open(Uri uri) async {
    final launch = widget.launcher ??
        (Uri u) => launchUrl(u, mode: LaunchMode.externalApplication);
    try {
      await launch(uri);
    } catch (_) {}
  }

  void _push(Widget screen) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => screen));

  // Sheet v2 (Figma 158:128). A rota legada /feedback segue para a tela antiga.
  void _feedback(FeedbackCategory c) =>
      ReportProblemSheet.show(context, initial: c);

  Future<void> _openPlan() async {
    await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const PlanSubscriptionScreen()));
    if (mounted) _load();
  }

  Future<void> _helpSheet() async {
    final l10n = AppLocalizations.of(context);
    await BldrV2Sheet.show<void>(
      context,
      title: l10n.pv2_help_title,
      subtitle: l10n.pv2_help_subtitle,
      child: Builder(
        builder: (ctx) => BldrCommunitySheetRow(
          icon: TablerIcons.mail,
          title: l10n.pv2_help_email,
          subtitle: l10n.pv2_help_email_sub,
          onTap: () async {
            Navigator.pop(ctx);
            final uri = Uri.parse('mailto:suporte@bldrapp.com.br');
            final launch = widget.launcher ?? launchUrl;
            var ok = false;
            try {
              ok = await launch(uri);
            } catch (_) {}
            if (!ok && mounted) {
              context.toast.info(l10n.pv2_help_email_error,
                  dedupeKey: 'settings.help');
            }
          },
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context);
    final ok = await BldrV2ConfirmDialog.show(
      context,
      title: l10n.pv2_settings_sign_out_title,
      message: l10n.pv2_settings_sign_out_msg,
      confirmLabel: l10n.pv2_settings_sign_out,
      cancelLabel: l10n.pv2_settings_cancel,
    );
    if (!ok || !mounted) return;
    final navigator = Navigator.of(context, rootNavigator: true);
    final r = await getIt<SignOut>()();
    if (!mounted) return;
    if (r.isFailure) {
      context.toast.error(l10n.pv2_settings_sign_out_error,
          dedupeKey: 'settings.signout');
      return;
    }
    getIt<SwrCache>().clear();
    navigator.pushNamedAndRemoveUntil(AppRoutes.loginScreen, (_) => false);
  }

  /// Exclusão (P7): confirmação (frame 158:137) com aviso de assinatura
  /// pelo canal real → reautenticação pelo provedor do login → backend
  /// `delete-user-account` (revoga Garmin, cancela Stripe legado, apaga).
  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final plan = _plan;
    final notice = deletionSubscriptionNotice(
      clubAccess: plan?.clubAccess ?? false,
      subscriptionStatus: plan?.subscription?.status,
      stripeSubscriptionId: plan?.subscription?.stripeSubscriptionId,
    );
    final noticeText = switch (notice) {
      DeletionSubscriptionNotice.none => null,
      DeletionSubscriptionNotice.stripeCanceledByBldr =>
        l10n.pv2_settings_delete_notice_stripe,
      DeletionSubscriptionNotice.storeManagedByUser => Platform.isIOS
          ? l10n.pv2_settings_delete_notice_ios
          : l10n.pv2_settings_delete_notice_android,
    };
    final ok = await BldrV2ConfirmDialog.show(
      context,
      title: l10n.pv2_settings_delete_title,
      message: noticeText == null
          ? l10n.pv2_settings_delete_msg_base
          : '${l10n.pv2_settings_delete_msg_base}\n\n$noticeText',
      confirmLabel: l10n.pv2_settings_delete_confirm,
      cancelLabel: l10n.pv2_settings_cancel,
      destructive: true,
    );
    if (!ok || !mounted) return;

    final user = getIt<AuthRepository>().currentUser;
    if (user == null) return;
    final method = reauthMethodFor(user.provider);
    String? password;
    if (method == ReauthMethod.password) {
      password = await _askPassword(l10n);
      if (password == null || !mounted) return;
    }
    final reauth = await getIt<ReauthenticateUser>()(
      expectedUserId: user.id,
      method: method,
      email: user.email,
      password: password,
    );
    if (!mounted) return;
    final reauthFailure = reauth.failureOrNull;
    if (reauthFailure != null) {
      context.toast.error(reauthFailure.message, dedupeKey: 'settings.reauth');
      return;
    }

    // C3.3: Apple vinculado a uma conta reautenticada por outro método →
    // pede autorização Apple (sem trocar a sessão) para revogar. Pular ou
    // cancelar nunca impede a exclusão; nesse caso, orientação manual.
    if (user.hasAppleIdentity && method != ReauthMethod.apple) {
      final authorize = await BldrV2ConfirmDialog.show(
        context,
        title: l10n.auth2_apple_authorize_title,
        message: l10n.auth2_apple_authorize_body,
        confirmLabel: l10n.auth2_apple_authorize_confirm,
        cancelLabel: l10n.auth2_apple_authorize_skip,
      );
      if (!mounted) return;
      if (authorize) await getIt<PrepareAppleRevocation>()();
      if (!mounted) return;
    }

    final navigator = Navigator.of(context, rootNavigator: true);
    final r = await getIt<DeleteAccount>()();
    if (!mounted) return;
    final status = r.valueOrNull;
    if (status == null) {
      context.toast.error(l10n.pv2_settings_delete_error,
          dedupeKey: 'settings.delete');
      return;
    }
    getIt<SwrCache>().clear();
    if (status == AppleRevocationStatus.manualRequired) {
      await _showAppleManualRevocation(l10n);
    }
    navigator.pushNamedAndRemoveUntil(AppRoutes.loginScreen, (_) => false);
  }

  /// Orientação oficial (Apple TN3194) quando a revogação automática não
  /// foi possível: o usuário remove o BLDR em Iniciar Sessão com a Apple.
  Future<void> _showAppleManualRevocation(AppLocalizations l10n) =>
      BldrV2Sheet.show<void>(
        context,
        title: l10n.auth2_apple_manual_title,
        child: Builder(
          builder: (ctx) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.auth2_apple_manual_body,
                  key: const ValueKey('apple-manual-revocation'),
                  style: BldrConfirmV2Text.message),
              const SizedBox(height: 24),
              BldrAuthCta(
                label: l10n.auth2_apple_manual_ok,
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );

  Future<String?> _askPassword(AppLocalizations l10n) =>
      BldrV2Sheet.show<String>(
        context,
        title: l10n.pv2_settings_reauth_title,
        subtitle: l10n.pv2_settings_reauth_body,
        child: const _ReauthPasswordForm(),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final plan = _plan;
    return BldrBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            key: const PageStorageKey('settings_v2_scroll'),
            padding: const EdgeInsets.fromLTRB(28, 0, 20, 48),
            children: [
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    Semantics(
                      button: true,
                      label: MaterialLocalizations.of(context).backButtonTooltip,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.maybePop(context),
                        child: const SizedBox(
                          width: 36,
                          height: 44,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Icon(TablerIcons.chevron_left,
                                size: 24, color: BldrColorsV2.gold),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(l10n.pv2_settings_title,
                            style: BldrProfileTextV2.title),
                      ),
                    ),
                  ],
                ),
              ),
              Text(l10n.pv2_settings_subtitle,
                  style: BldrProfileTextV2.settingsSub),
              _group(l10n.pv2_settings_account, [
                _row(TablerIcons.credit_card, l10n.pv2_settings_plan,
                    subtitle: plan?.label(
                        l10n.pv2_settings_free, l10n.profile_plan_premium),
                    onTap: _openPlan),
              ]),
              _group(l10n.pv2_settings_preferences, [
                _row(TablerIcons.bell, l10n.pv2_settings_notifications,
                    onTap: () => NotificationsSheet.show(context)),
                _row(TablerIcons.language, l10n.pv2_settings_language,
                    onTap: () => LanguageSheet.show(context)),
                _row(TablerIcons.lock, l10n.pv2_settings_privacy,
                    subtitle: l10n.pv2_settings_privacy_sub,
                    onTap: () => _push(const PrivacyV2Screen())),
              ]),
              _group(l10n.pv2_settings_training, [
                _row(TablerIcons.list_check, l10n.pv2_settings_onboarding,
                    subtitle: l10n.pv2_settings_onboarding_sub,
                    onTap: () => Navigator.pushNamed(
                        context, AppRoutes.onboardingFlow)),
                _row(TablerIcons.clipboard_list, l10n.pv2_settings_goals,
                    subtitle: l10n.pv2_settings_goals_sub,
                    onTap: () => _push(const GoalsScreen())),
              ]),
              _group(l10n.pv2_settings_connections, [
                _row(TablerIcons.link, l10n.pv2_settings_integrations,
                    onTap: () => _push(const IntegrationsScreen())),
              ]),
              _group(l10n.pv2_settings_support, [
                _row(TablerIcons.zoom_exclamation, l10n.pv2_settings_report,
                    onTap: () => _feedback(FeedbackCategory.problem)),
                _row(TablerIcons.bulb, l10n.pv2_settings_suggest,
                    onTap: () => _feedback(FeedbackCategory.suggestion)),
                _row(TablerIcons.info_circle, l10n.pv2_settings_feedback,
                    onTap: () => _feedback(FeedbackCategory.general)),
                _row(TablerIcons.help_circle, l10n.pv2_settings_help,
                    onTap: _helpSheet),
              ]),
              _group(l10n.pv2_settings_legal, [
                _row(TablerIcons.file_certificate, l10n.pv2_settings_policy,
                    onTap: () => _open(
                        Uri.parse('https://www.bldrapp.com.br/privacidade'))),
                _row(TablerIcons.clipboard_text, l10n.pv2_settings_terms,
                    onTap: () => _open(
                        Uri.parse('https://www.bldrapp.com.br/termos'))),
              ]),
              _group(l10n.pv2_settings_danger, [
                _row(TablerIcons.logout, l10n.pv2_settings_sign_out,
                    style: BldrProfileTextV2.settingsSignOut,
                    iconColor: BldrProfileColorsV2.signOut,
                    onTap: _signOut),
                _row(TablerIcons.trash, l10n.pv2_settings_delete,
                    style: BldrProfileTextV2.settingsDanger,
                    iconColor: BldrProfileColorsV2.danger,
                    onTap: _delete),
              ]),
              const SizedBox(height: 40),
              Center(child: Text('BLDR', style: BldrProfileTextV2.footerBrand)),
              Center(
                child: Text(
                  l10n.pv2_settings_version(_version ?? '—'),
                  style: BldrProfileTextV2.settingsSub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _group(String title, List<Widget> rows) => Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: BldrProfileTextV2.settingsGroup),
            const SizedBox(height: 2),
            ...rows,
          ],
        ),
      );

  Widget _row(
    IconData icon,
    String title, {
    String? subtitle,
    VoidCallback? onTap,
    TextStyle? style,
    Color? iconColor,
  }) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(icon, size: 22, color: iconColor ?? BldrColorsV2.gold),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style ?? BldrProfileTextV2.settingsRow),
                      if (subtitle != null)
                        Text(subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BldrProfileTextV2.settingsSub),
                    ],
                  ),
                ),
                const Icon(TablerIcons.chevron_right,
                    size: 16, color: BldrProfileColorsV2.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Campo de senha da reautenticação (dono do próprio controller, descartado
/// só quando o sheet sai da árvore).
class _ReauthPasswordForm extends StatefulWidget {
  const _ReauthPasswordForm();

  @override
  State<_ReauthPasswordForm> createState() => _ReauthPasswordFormState();
}

class _ReauthPasswordFormState extends State<_ReauthPasswordForm> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BldrTextFieldV2(
          label: l10n.pv2_settings_reauth_password,
          controller: _controller,
          obscureText: true,
          keyboardType: TextInputType.visiblePassword,
        ),
        const SizedBox(height: 16),
        BldrV2SheetButton(
          label: l10n.pv2_settings_reauth_confirm,
          onTap: () => Navigator.pop(context, _controller.text),
        ),
      ],
    );
  }
}
