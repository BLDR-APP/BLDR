import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:bldr_fitness/design_system/bldr_official_divider.dart';
import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_community_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_logo_mark.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/profile/domain/entities/privacy_settings.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/privacy_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Dados exibidos no Profile Card (somente números do próprio usuário).
class ProfileCardData {
  final ProfileIdentity identity;
  final int level;
  final int xp;
  final int workouts;
  final int hours;
  final int streak;
  final int bestStreak;
  final int achievements;
  final bool isClubMember;

  const ProfileCardData({
    required this.identity,
    required this.level,
    required this.xp,
    required this.workouts,
    required this.hours,
    required this.streak,
    required this.bestStreak,
    required this.achievements,
    required this.isClubMember,
  });
}

/// Profile Share (P1). Profile Link fica fora: não há deep link/universal
/// link de perfil (ver TECHNICAL_AUDIT §2) — não geramos link quebrado.
abstract final class ProfileShareSheet {
  static Future<void> show(BuildContext context,
      {required ProfileCardData data}) {
    final l10n = AppLocalizations.of(context);
    return BldrV2Sheet.show<void>(
      context,
      title: l10n.pv2_share_title,
      child: Builder(
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BldrCommunitySheetRow(
              icon: TablerIcons.id_badge_2,
              title: l10n.pv2_share_card,
              subtitle: l10n.pv2_share_card_sub,
              onTap: () {
                Navigator.pop(ctx);
                ProfileCardPreview.show(context, data);
              },
            ),
            const SizedBox(height: 10),
            BldrCommunitySheetRow(
              icon: TablerIcons.message_share,
              title: l10n.pv2_share_text,
              subtitle: l10n.pv2_share_text_sub,
              onTap: () async {
                Navigator.pop(ctx);
                try {
                  await SharePlus.instance.share(ShareParams(
                    text: l10n.pv2_share_message,
                    subject: l10n.pv2_share_subject(data.identity.fullName),
                  ));
                } catch (_) {}
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Prévia do card + exportação PNG.
class ProfileCardPreview extends StatefulWidget {
  final ProfileCardData data;
  const ProfileCardPreview({super.key, required this.data});

  static Future<void> show(BuildContext context, ProfileCardData data) {
    final l10n = AppLocalizations.of(context);
    return BldrV2Sheet.show<void>(
      context,
      title: l10n.pv2_share_preview,
      child: ProfileCardPreview(data: data),
    );
  }

  @override
  State<ProfileCardPreview> createState() => _ProfileCardPreviewState();
}

class _ProfileCardPreviewState extends State<ProfileCardPreview> {
  final _boundary = GlobalKey();
  PrivacySettings _privacy = PrivacySettings.defaults;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    getIt<GetPrivacySettings>()(widget.data.identity.id).then((r) {
      final p = r.valueOrNull;
      if (p != null && mounted) setState(() => _privacy = p);
    });
  }

  Future<void> _share() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      final obj = _boundary.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (obj == null) throw StateError('card');
      final image = await obj.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('png');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/bldr_profile_card.png');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        subject: l10n.pv2_share_subject(widget.data.identity.fullName),
      ));
    } catch (_) {
      if (mounted) {
        context.toast.error(l10n.pv2_share_error, dedupeKey: 'profile.card');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RepaintBoundary(
          key: _boundary,
          child: ProfileCard(data: widget.data, privacy: _privacy),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: _busy ? null : _share,
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: BldrColorsV2.gold),
              backgroundColor: BldrColorsV2.goldFill,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
            ),
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: BldrColorsV2.gold),
                  )
                : Text(l10n.pv2_share_send, style: BldrShareTextV2.cta),
          ),
        ),
      ],
    );
  }
}

/// Card do perfil na identidade do Share Engine (fundo #0B0B0B, dourado).
class ProfileCard extends StatelessWidget {
  final ProfileCardData data;
  final PrivacySettings privacy;
  const ProfileCard({super.key, required this.data, required this.privacy});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = data.identity;
    final display = (privacy.displayName?.trim().isNotEmpty ?? false)
        ? privacy.displayName!.trim()
        : id.fullName;
    final showPhoto = privacy.photoVisibility == 'public';
    final stats = [
      ('${data.workouts}', l10n.pv2_unit_workouts),
      (l10n.pv2_hours(data.hours), l10n.pv2_unit_time),
      ('${data.streak}', l10n.pv2_unit_days),
      ('${data.achievements}', l10n.pv2_unit_achievements),
    ];
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
        decoration: BoxDecoration(
          color: BldrShareColorsV2.panelBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: BldrShareColorsV2.panelBorder),
        ),
        child: Column(
          children: [
            const BldrLogoMark(height: 24),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(1),
              decoration: const BoxDecoration(
                  shape: BoxShape.circle, color: BldrShareColorsV2.gold),
              child: BldrCommunityAvatar(
                name: display,
                imageUrl: showPhoto ? id.avatarUrl : null,
                size: 76,
                initialsStyle: BldrProfileTextV2.title
                    .copyWith(color: BldrShareColorsV2.goldBright),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(display,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BldrProfileTextV2.name),
                ),
                if (data.isClubMember) ...[
                  const SizedBox(width: 6),
                  const Icon(TablerIcons.rosette_discount_check,
                      size: 18, color: BldrShareColorsV2.gold),
                ],
              ],
            ),
            if ((id.username ?? '').isNotEmpty)
              Text('@${id.username}', style: BldrProfileTextV2.handle),
            const SizedBox(height: 8),
            Text(l10n.pv2_card_level(data.level),
                style: BldrShareTextV2.tabActive),
            const Spacer(),
            const BldrOfficialDivider(height: 1),
            const SizedBox(height: 14),
            Row(
              children: [
                for (final s in stats)
                  Expanded(
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(s.$1,
                              style: BldrProfileTextV2.level
                                  .copyWith(color: BldrShareColorsV2.text)),
                        ),
                        Text(s.$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: BldrShareTextV2.subtitle),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(l10n.pv2_best(data.bestStreak),
                style: BldrShareTextV2.subtitle),
            const SizedBox(height: 4),
            Text(l10n.pv2_card_footer, style: BldrShareTextV2.note),
          ],
        ),
      ),
    );
  }
}
