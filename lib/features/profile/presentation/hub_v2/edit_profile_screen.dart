import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_community_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_components.dart';
import 'package:bldr_fitness/design_system/bldr_profile_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/profile/domain/entities/profile_hub.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/profile_hub_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/services/profile_notifier.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

enum _UsernameState { idle, checking, available, taken, invalid }

/// Editar Perfil v2 (Figma 158:124). Devolve o [ProfileIdentity] salvo.
class EditProfileScreen extends StatefulWidget {
  final ProfileIdentity identity;

  /// Injeção para testes (seleção de imagem).
  final Future<XFile?> Function(ImageSource source)? pickImage;

  const EditProfileScreen({super.key, required this.identity, this.pickImage});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late ProfileIdentity _identity = widget.identity;
  late final _name = TextEditingController(text: widget.identity.fullName);
  late final _username =
      TextEditingController(text: widget.identity.username ?? '');
  late final _bio = TextEditingController(text: widget.identity.bio ?? '');

  static final _usernamePattern = RegExp(r'^[a-z0-9._]{3,30}$');

  _UsernameState _usernameState = _UsernameState.idle;
  Timer? _debounce;
  int _check = 0;
  bool _saving = false;
  bool _photoBusy = false;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _username, _bio]) {
      c.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _changed() => setState(() {});

  bool get _dirty =>
      _name.text.trim() != widget.identity.fullName.trim() ||
      _username.text.trim().toLowerCase() !=
          (widget.identity.username ?? '').toLowerCase() ||
      (_identity.bioSupported &&
          _bio.text.trim() != (widget.identity.bio ?? '').trim());

  bool get _canSave =>
      _dirty &&
      !_saving &&
      _usernameState != _UsernameState.taken &&
      _usernameState != _UsernameState.invalid &&
      _usernameState != _UsernameState.checking;

  void _onUsername(String raw) {
    _debounce?.cancel();
    final value = raw.trim().toLowerCase();
    if (value.isEmpty ||
        value == (widget.identity.username ?? '').toLowerCase()) {
      setState(() => _usernameState = _UsernameState.idle);
      return;
    }
    if (!_usernamePattern.hasMatch(value)) {
      setState(() => _usernameState = _UsernameState.invalid);
      return;
    }
    setState(() => _usernameState = _UsernameState.checking);
    final id = ++_check;
    _debounce = Timer(const Duration(milliseconds: 450), () async {
      final r = await getIt<CheckUsernameAvailability>()(value);
      if (!mounted || id != _check) return;
      setState(() {
        // Sem resposta (rede): não bloqueia; o servidor recusa duplicado.
        final ok = r.valueOrNull;
        _usernameState = ok == false
            ? _UsernameState.taken
            : (ok == true ? _UsernameState.available : _UsernameState.idle);
      });
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_name.text.trim().length < 2) {
      setState(() => _nameError = l10n.pv2_edit_name_invalid);
      return;
    }
    setState(() {
      _nameError = null;
      _saving = true;
    });
    final r = await getIt<UpdateProfileIdentity>()(
      fullName: _name.text,
      username: _username.text,
      bio: _identity.bioSupported ? _bio.text : null,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    final saved = r.valueOrNull;
    if (saved == null) {
      context.toast.error(r.failureOrNull!.message,
          dedupeKey: 'profile.edit.save');
      if (r.failureOrNull!.message.contains('username')) {
        setState(() => _usernameState = _UsernameState.taken);
      }
      return;
    }
    _notify();
    context.toast.success(l10n.pv2_edit_saved, dedupeKey: 'profile.edit.saved');
    Navigator.of(context).pop(saved.copyWith(avatarUrl: _identity.avatarUrl));
  }

  void _notify() {
    try {
      Provider.of<ProfileNotifier?>(context, listen: false)
          ?.notifyProfileUpdated();
    } catch (_) {}
  }

  Future<void> _photo() async {
    final l10n = AppLocalizations.of(context);
    final choice = await BldrV2Sheet.show<String>(
      context,
      title: l10n.pv2_edit_change_photo,
      child: Builder(
        builder: (ctx) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BldrCommunitySheetRow(
              icon: TablerIcons.camera,
              title: l10n.pv2_edit_photo_camera,
              subtitle: l10n.pv2_edit_photo_sub,
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            const SizedBox(height: 10),
            BldrCommunitySheetRow(
              icon: TablerIcons.photo,
              title: l10n.pv2_edit_photo_gallery,
              subtitle: l10n.pv2_edit_photo_sub,
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            if (_identity.avatarUrl != null) ...[
              const SizedBox(height: 10),
              BldrCommunitySheetRow(
                icon: TablerIcons.trash,
                title: l10n.pv2_edit_photo_remove,
                subtitle: l10n.pv2_edit_photo_sub,
                destructive: true,
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
            ],
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'remove') return _removePhoto();
    XFile? file;
    try {
      final source =
          choice == 'camera' ? ImageSource.camera : ImageSource.gallery;
      file = await (widget.pickImage?.call(source) ??
          ImagePicker().pickImage(
              source: source, maxWidth: 1024, maxHeight: 1024, imageQuality: 85));
    } catch (_) {
      if (mounted) {
        context.toast.error(l10n.pv2_edit_photo_error,
            dedupeKey: 'profile.edit.photo');
      }
      return;
    }
    if (file == null || !mounted) return;
    setState(() => _photoBusy = true);
    final bytes = await file.readAsBytes();
    final ext = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'jpg';
    final r = await getIt<UploadProfileAvatar>()(bytes, ext);
    if (!mounted) return;
    setState(() => _photoBusy = false);
    final url = r.valueOrNull;
    if (url == null) {
      context.toast.error(r.failureOrNull!.message,
          dedupeKey: 'profile.edit.photo');
      return;
    }
    setState(() => _identity = _identity.copyWith(avatarUrl: url));
    _notify();
    context.toast.success(l10n.pv2_edit_photo_updated,
        dedupeKey: 'profile.edit.photo');
  }

  Future<void> _removePhoto() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _photoBusy = true);
    final r = await getIt<RemoveProfileAvatar>()();
    if (!mounted) return;
    setState(() => _photoBusy = false);
    if (r.isFailure) {
      context.toast.error(r.failureOrNull!.message,
          dedupeKey: 'profile.edit.photo');
      return;
    }
    setState(() => _identity = _identity.copyWith(clearAvatar: true));
    _notify();
    context.toast.success(l10n.pv2_edit_photo_removed,
        dedupeKey: 'profile.edit.photo');
  }

  Future<bool> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context);
    return BldrV2ConfirmDialog.show(
      context,
      title: l10n.pv2_edit_discard_title,
      message: l10n.pv2_edit_discard_msg,
      confirmLabel: l10n.pv2_edit_discard,
      cancelLabel: l10n.pv2_edit_keep,
      destructive: true,
    );
  }

  Future<void> _back() async {
    if (_dirty && !_saving) {
      if (!await _confirmDiscard() || !mounted) return;
    }
    // A foto é salva na hora: devolve a identidade com a URL nova.
    Navigator.of(context).pop(
        _identity.avatarUrl != widget.identity.avatarUrl ? _identity : null);
  }

  String? _usernameHelper(AppLocalizations l10n) => switch (_usernameState) {
        _UsernameState.checking => l10n.pv2_edit_username_checking,
        _UsernameState.available => l10n.pv2_edit_username_ok,
        _ => null,
      };

  String? _usernameError(AppLocalizations l10n) => switch (_usernameState) {
        _UsernameState.taken => l10n.pv2_edit_username_taken,
        _UsernameState.invalid => l10n.pv2_edit_username_invalid,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: BldrBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                children: [
                  SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        Semantics(
                          button: true,
                          label:
                              MaterialLocalizations.of(context).backButtonTooltip,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _back,
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(TablerIcons.chevron_left,
                                  size: 24, color: BldrColorsV2.gold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(l10n.pv2_edit_title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: BldrProfileTextV2.title),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16, top: 4),
                    child: Text(l10n.pv2_edit_subtitle,
                        style: BldrProfileTextV2.subtitle),
                  ),
                  const SizedBox(height: 28),
                  _avatar(l10n),
                  const SizedBox(height: 28),
                  BldrTextFieldV2(
                    label: l10n.pv2_edit_name,
                    controller: _name,
                    errorText: _nameError,
                    inputFormatters: [LengthLimitingTextInputFormatter(80)],
                  ),
                  const SizedBox(height: 16),
                  BldrTextFieldV2(
                    label: l10n.pv2_edit_username,
                    controller: _username,
                    onChanged: _onUsername,
                    errorText: _usernameError(l10n),
                    helperText: _usernameHelper(l10n),
                    inputFormatters: [
                      FilteringTextInputFormatter.deny(RegExp(r'\s')),
                      LengthLimitingTextInputFormatter(30),
                    ],
                    suffix: switch (_usernameState) {
                      _UsernameState.available => const Icon(
                          TablerIcons.circle_check,
                          size: 18,
                          color: BldrColorsV2.gold),
                      _UsernameState.taken || _UsernameState.invalid =>
                        const Icon(TablerIcons.alert_circle,
                            size: 18, color: BldrProfileColorsV2.danger),
                      _ => null,
                    },
                  ),
                  const SizedBox(height: 16),
                  BldrTextFieldV2(
                    label: l10n.pv2_edit_bio,
                    controller: _bio,
                    hint: l10n.pv2_edit_bio_hint,
                    maxLines: 4,
                    enabled: _identity.bioSupported,
                    maxLength: kProfileBioMaxLength,
                    helperText: _identity.bioSupported
                        ? null
                        : l10n.pv2_edit_bio_unavailable,
                    counterBuilder: (n, max) => l10n.pv2_edit_counter(n, max),
                  ),
                  const SizedBox(height: 28),
                  const BldrProfileDivider(),
                  const SizedBox(height: 24),
                  Text(l10n.pv2_edit_info_title,
                      style: BldrProfileTextV2.fieldLabel),
                  const SizedBox(height: 10),
                  Text(l10n.pv2_edit_info_1, style: BldrProfileTextV2.subtitle),
                  const SizedBox(height: 6),
                  Text(l10n.pv2_edit_info_2, style: BldrProfileTextV2.subtitle),
                  const SizedBox(height: 36),
                  _saveButton(l10n),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _avatar(AppLocalizations l10n) {
    return Center(
      child: Semantics(
        button: true,
        label: l10n.pv2_edit_change_photo,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _photoBusy ? null : _photo,
          child: Column(
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(1),
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: BldrColorsV2.gold),
                      child: BldrCommunityAvatar(
                        name: _identity.fullName,
                        imageUrl: _identity.avatarUrl,
                        size: 92,
                        initialsStyle: BldrProfileTextV2.title
                            .copyWith(color: BldrColorsV2.goldBright),
                      ),
                    ),
                    if (_photoBusy)
                      const Positioned.fill(
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: BldrColorsV2.gold),
                          ),
                        ),
                      ),
                    Positioned(
                      right: 0,
                      bottom: 4,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: BldrColorsV2.bg,
                          border: Border.all(color: BldrColorsV2.gold),
                        ),
                        child: const Icon(TablerIcons.camera,
                            size: 16, color: BldrColorsV2.gold),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(l10n.pv2_edit_change_photo, style: BldrProfileTextV2.link),
            ],
          ),
        ),
      ),
    );
  }

  Widget _saveButton(AppLocalizations l10n) {
    final enabled = _canSave;
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? _save : null,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: enabled || _saving ? 1 : 0.45,
          child: Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: BldrColorsV2.goldBright),
            ),
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: BldrColorsV2.goldBright),
                  )
                : Text(l10n.pv2_edit_save,
                    style: BldrProfileTextV2.link
                        .copyWith(fontSize: BldrTextV2.s13)),
          ),
        ),
      ),
    );
  }
}
