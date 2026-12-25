import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/core/async/swr_cache.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_profile_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/design_system/redacted/bldr_redacted.dart';
import 'package:bldr_fitness/features/profile/domain/entities/notification_preferences.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/notification_preferences_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Sheet de Notificações (Figma 158:127): controle geral + 6 categorias.
///
/// Estado operacional: nunca decidido pelo cache — sempre lê do servidor.
class NotificationsSheet extends StatefulWidget {
  const NotificationsSheet({super.key});

  static Future<void> show(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BldrV2Sheet.show<void>(
      context,
      title: l10n.pv2_notif_title,
      subtitle: l10n.pv2_notif_subtitle,
      child: const NotificationsSheet(),
    );
  }

  @override
  State<NotificationsSheet> createState() => _NotificationsSheetState();
}

class _NotificationsSheetState extends State<NotificationsSheet> {
  NotificationPreferences? _prefs;
  bool _failed = false;
  bool _masterBusy = false;
  final Set<NotificationCategory> _busy = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await getIt<GetNotificationPreferences>()();
    if (!mounted) return;
    setState(() {
      _prefs = r.valueOrNull ?? _prefs;
      _failed = r.isFailure && _prefs == null;
    });
  }

  void _invalidate() => getIt<SwrCache>().markStalePrefix('settings/');

  Future<void> _setMaster(bool value) async {
    final prefs = _prefs;
    if (prefs == null || _masterBusy) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _masterBusy = true;
      _prefs = prefs.copyWith(master: value);
    });
    final r = await getIt<SetNotificationsMaster>()(value);
    if (!mounted) return;
    setState(() => _masterBusy = false);
    final f = r.failureOrNull;
    if (f == null) {
      _invalidate();
      return;
    }
    setState(() => _prefs = prefs);
    if (f is NotificationPermissionFailure) {
      final open = await BldrV2ConfirmDialog.show(
        context,
        title: l10n.pv2_notif_title,
        message: l10n.pv2_notif_blocked,
        confirmLabel: l10n.pv2_notif_open_settings,
        cancelLabel: l10n.pv2_settings_cancel,
      );
      if (open) await getIt<OpenNotificationSystemSettings>()();
    } else {
      context.toast.error(f.message, dedupeKey: 'settings.notif.master');
    }
  }

  Future<void> _setCategory(NotificationCategory c, bool value) async {
    final prefs = _prefs;
    if (prefs == null || _busy.contains(c)) return;
    setState(() {
      _busy.add(c);
      _prefs = prefs.withCategory(c, value);
    });
    final r = await getIt<SetNotificationCategory>()(c, value);
    if (!mounted) return;
    setState(() => _busy.remove(c));
    if (r.isFailure) {
      setState(() => _prefs = _prefs?.withCategory(c, !value));
      context.toast.error(r.failureOrNull!.message,
          dedupeKey: 'settings.notif.${c.name}');
    }
  }

  String _label(AppLocalizations l10n, NotificationCategory c) => switch (c) {
        NotificationCategory.workout => l10n.pv2_notif_workout,
        NotificationCategory.rest => l10n.pv2_notif_rest,
        NotificationCategory.progress => l10n.pv2_notif_progress,
        NotificationCategory.community => l10n.pv2_notif_community,
        NotificationCategory.hydration => l10n.pv2_notif_hydration,
        NotificationCategory.havok => l10n.pv2_notif_havok,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Text(l10n.common_load_error,
                textAlign: TextAlign.center, style: BldrProfileTextV2.empty),
            TextButton(
              onPressed: () {
                setState(() => _failed = false);
                _load();
              },
              child: Text(l10n.common_retry, style: BldrProfileTextV2.link),
            ),
          ],
        ),
      );
    }
    final prefs = _prefs ??
        const NotificationPreferences(master: true);
    final categoriesEnabled = prefs.master && prefs.categoriesAvailable;
    return BldrRedacted(
      loading: _prefs == null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleRow(
            title: l10n.pv2_notif_all,
            subtitle: l10n.pv2_notif_all_sub,
            value: prefs.master,
            onChanged: _masterBusy ? null : _setMaster,
          ),
          const _Divider(),
          for (final c in NotificationCategory.values) ...[
            Opacity(
              opacity: categoriesEnabled ? 1 : 0.45,
              child: _ToggleRow(
                title: _label(l10n, c),
                value: prefs.saved(c),
                onChanged: categoriesEnabled && !_busy.contains(c)
                    ? (v) => _setCategory(c, v)
                    : null,
              ),
            ),
            const _Divider(),
          ],
          if (!prefs.categoriesAvailable)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l10n.pv2_notif_unavailable,
                  style: BldrProfileTextV2.rowSub),
            ),
          const SizedBox(height: 4),
          BldrSettingsRowV2(
            icon: TablerIcons.settings,
            title: l10n.pv2_notif_system,
            subtitle: l10n.pv2_notif_system_sub,
            onTap: () => getIt<OpenNotificationSystemSettings>()(),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _ToggleRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 50),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: BldrProfileTextV2.toggleTitle),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child:
                          Text(subtitle!, style: BldrProfileTextV2.subtitle),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            BldrSwitchV2(value: value, onChanged: onChanged, semanticLabel: title),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => const BldrOfficialDivider(height: 1);
}
