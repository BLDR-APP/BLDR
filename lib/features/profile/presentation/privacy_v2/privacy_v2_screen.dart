import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/async/swr_state_mixin.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/design_system/bldr_profile_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/auth/domain/usecases/auth_usecases.dart';
import 'package:bldr_fitness/features/profile/domain/entities/privacy_settings.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/privacy_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';
import 'package:bldr_fitness/design_system/bldr_input_decoration.dart';

/// Limites do apelido (mesmos da tela legada: máx. 20).
const int kPrivacyNicknameMin = 2;
const int kPrivacyNicknameMax = 20;

/// Configurações — Privacidade v2 (Figma Profile `183:121`).
///
/// Mesmas preferências e mesmo repositório da tela legada
/// (`privacy_screen.dart`, mantida até a aprovação). `reactions_enabled` não
/// está no frame: é preservado como estava ao salvar.
class PrivacyV2Screen extends StatefulWidget {
  final Future<bool> Function(Uri uri)? launcher;
  const PrivacyV2Screen({super.key, this.launcher});

  static final policyUri = Uri.parse('https://www.bldrapp.com.br/privacidade');

  @override
  State<PrivacyV2Screen> createState() => _PrivacyV2ScreenState();
}

class _PrivacyV2ScreenState extends State<PrivacyV2Screen>
    with SwrStateMixin {
  static const _key = 'profile/privacy';

  final _nickname = TextEditingController();
  PrivacySettings? _saved;
  bool _useNickname = false;
  bool _photoPublic = true;
  bool _feed = true;
  bool _ranking = true;
  bool _saving = false;
  String? _error;
  String? _nicknameError;

  String? get _uid => getIt<GetCurrentUser>()()?.id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  void _load({bool force = false}) {
    final uid = _uid;
    if (uid == null) {
      setState(() => _error = 'Sessão expirada.');
      return;
    }
    swrLoad<PrivacySettings>(
      section: 'privacy',
      key: _key,
      ttl: SwrTtl.medium,
      force: force,
      fetch: () => getIt<GetPrivacySettings>()(uid),
      onData: _apply,
      onError: (f, had) {
        if (!had) setState(() => _error = f.message);
      },
    );
  }

  void _apply(PrivacySettings s) {
    _saved = s;
    _error = null;
    _useNickname = (s.displayName ?? '').trim().isNotEmpty;
    _nickname.text = s.displayName ?? '';
    _photoPublic = s.photoVisibility != 'squad';
    _feed = s.feedVisible;
    _ranking = s.rankingVisible;
  }

  PrivacySettings _draft() => PrivacySettings(
        displayName: _useNickname ? _nickname.text.trim() : null,
        photoVisibility: _photoPublic ? 'public' : 'squad',
        feedVisible: _feed,
        reactionsEnabled: _saved?.reactionsEnabled ?? true,
        rankingVisible: _ranking,
      );

  bool get _dirty {
    final s = _saved;
    if (s == null) return false;
    final d = _draft();
    return (d.displayName ?? '') != (s.displayName ?? '').trim() ||
        d.photoVisibility != (s.photoVisibility == 'squad' ? 'squad' : 'public') ||
        d.feedVisible != s.feedVisible ||
        d.rankingVisible != s.rankingVisible;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final uid = _uid;
    if (_saved == null || _saving || uid == null) return;
    final nick = _nickname.text.trim();
    if (_useNickname &&
        (nick.length < kPrivacyNicknameMin || nick.length > kPrivacyNicknameMax)) {
      setState(() => _nicknameError = l10n.pv2_privacy_nickname_invalid);
      return;
    }
    setState(() {
      _nicknameError = null;
      _saving = true;
    });
    final draft = _draft();
    final result = await getIt<SavePrivacySettings>()(uid, draft);
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      onFailure: (f) => context.toast.error(f.message, dedupeKey: 'privacy_save'),
      onSuccess: (_) {
        getIt<SwrCache>().invalidate(_key);
        setState(() => _saved = draft);
        context.toast.success(l10n.privacy_saved, dedupeKey: 'privacy_save');
      },
    );
  }

  Future<void> _openPolicy() async {
    final launch = widget.launcher ??
        (Uri u) => launchUrl(u, mode: LaunchMode.externalApplication);
    await launch(PrivacyV2Screen.policyUri);
  }

  Future<bool> _confirmDiscard() {
    final l10n = AppLocalizations.of(context);
    return BldrV2ConfirmDialog.show(
      context,
      title: l10n.pv2_privacy_discard,
      message: l10n.pv2_privacy_discard_body,
      confirmLabel: l10n.pv2_privacy_discard_cta,
      cancelLabel: l10n.pv2_privacy_keep_cta,
      destructive: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmDiscard() && mounted) {
          setState(() => _saved = _draft());
          nav.pop();
        }
      },
      child: BldrBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: _error != null && _saved == null
                ? _errorState(l10n)
                : ListView(
                    key: const PageStorageKey('privacy_v2_scroll'),
                    padding: const EdgeInsets.fromLTRB(28, 0, 28, 120),
                    children: _content(l10n),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _errorState(AppLocalizations l10n) => Column(
        children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: _header(l10n)),
          const Spacer(),
          Text(_error!,
              textAlign: TextAlign.center, style: BldrProfileTextV2.empty),
          TextButton(
            onPressed: () {
              setState(() => _error = null);
              _load(force: true);
            },
            child: Text(l10n.common_retry, style: BldrProfileTextV2.link),
          ),
          const Spacer(),
        ],
      );

  Widget _header(AppLocalizations l10n) => SizedBox(
        height: 56,
        child: Row(
          children: [
            Semantics(
              button: true,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.maybePop(context),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(TablerIcons.chevron_left,
                        size: 22, color: BldrColorsV2.gold),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(l10n.privacy_title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BldrProfileTextV2.title),
            ),
            if (_saving)
              const SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: BldrColorsV2.gold),
                  ),
                ),
              )
            else
              Semantics(
                button: true,
                enabled: _saved != null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _saved == null ? null : _save,
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(minWidth: 44, minHeight: 44),
                    child: Center(
                      child: Text(l10n.privacy_save_btn,
                          style: BldrProfileTextV2.privacySave),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );

  List<Widget> _content(AppLocalizations l10n) {
    final loading = _saved == null;
    return [
      _header(l10n),
      Padding(
        padding: const EdgeInsets.only(left: 44),
        child: Text(l10n.pv2_privacy_header_sub,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: BldrProfileTextV2.privacySub),
      ),
      const SizedBox(height: 28),
      BldrRedacted(
        loading: loading,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _section(l10n.privacy_section_identity),
            _card([
              _toggle(
                title: l10n.pv2_privacy_nickname_title,
                subtitle: l10n.pv2_privacy_nickname_sub,
                value: _useNickname,
                onChanged: (v) => setState(() {
                  _useNickname = v;
                  _nicknameError = null;
                }),
              ),
              if (_useNickname) ...[
                _NicknameField(
                  label: l10n.pv2_privacy_nickname_label,
                  controller: _nickname,
                  errorText: _nicknameError,
                  onChanged: (_) => setState(() => _nicknameError = null),
                ),
                const SizedBox(height: 12),
              ],
              const BldrOfficialDivider(height: 1),
              _toggle(
                title: l10n.privacy_photo_toggle_title,
                subtitle: _photoPublic
                    ? l10n.privacy_photo_active_subtitle
                    : l10n.pv2_privacy_photo_squad,
                value: _photoPublic,
                onChanged: (v) => setState(() => _photoPublic = v),
              ),
            ]),
            const SizedBox(height: 22),
            _section(l10n.privacy_section_feed),
            _card([
              _toggle(
                title: l10n.privacy_feed_toggle_title,
                subtitle:
                    _feed ? l10n.pv2_privacy_feed_on : l10n.pv2_privacy_feed_off,
                value: _feed,
                onChanged: (v) => setState(() => _feed = v),
              ),
            ]),
            const SizedBox(height: 22),
            _section(l10n.privacy_section_ranking),
            _card([
              _toggle(
                title: l10n.privacy_ranking_toggle_title,
                subtitle: _ranking
                    ? l10n.privacy_ranking_active_subtitle
                    : l10n.pv2_privacy_ranking_off,
                value: _ranking,
                onChanged: (v) => setState(() => _ranking = v),
              ),
            ]),
            const SizedBox(height: 22),
            _section(l10n.pv2_privacy_section_data),
            _card([
              Text(l10n.privacy_legal_text, style: BldrProfileTextV2.privacyPolicy),
              Semantics(
                link: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _openPolicy,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(l10n.pv2_privacy_policy_link,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BldrProfileTextV2.privacyLink),
                    ),
                  ),
                ),
              ),
            ]),
          ],
        ),
      ),
    ];
  }

  Widget _section(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(text.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BldrProfileTextV2.privacySection),
      );

  Widget _card(List<Widget> children) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: BldrProfileColorsV2.privacyCardBg,
          borderRadius: BorderRadius.circular(BldrProfileV2.cardRadius),
          border: Border.all(
              color: BldrProfileColorsV2.privacyCardBorder,
              width: BldrProfileV2.border),
        ),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      );

  Widget _toggle({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) =>
      MergeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 66),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: BldrProfileTextV2.toggleTitle),
                      const SizedBox(height: 5),
                      Text(subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: BldrProfileTextV2.privacySub),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                BldrSwitchV2(
                  value: value,
                  semanticLabel: title,
                  style: BldrSwitchStyle.soft,
                  onChanged: _saved == null ? null : onChanged,
                ),
              ],
            ),
          ),
        ),
      );
}

/// Campo de apelido do frame (rótulo dentro da borda dourada).
class _NicknameField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String> onChanged;

  const _NicknameField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: errorText != null
                    ? BldrProfileColorsV2.danger
                    : BldrColorsV2.gold),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: BldrProfileTextV2.privacySub),
              const SizedBox(height: 5),
              TextField(
                controller: controller,
                onChanged: onChanged,
                maxLines: 1,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(kPrivacyNicknameMax),
                ],
                style: BldrProfileTextV2.privacyFieldValue,
                cursorColor: BldrColorsV2.gold,
                decoration: BldrInputDecoration.bare(const InputDecoration(
                  isDense: true,
                  isCollapsed: true,
                  border: InputBorder.none,
                )),
              ),
            ],
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(errorText!,
                style: BldrProfileTextV2.counter
                    .copyWith(color: BldrProfileColorsV2.danger)),
          ),
      ],
    );
  }
}
