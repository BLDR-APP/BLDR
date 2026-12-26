import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:image_picker/image_picker.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/toast/bldr_toaster.dart';
import 'package:bldr_fitness/design_system/bldr_profile_v2_components.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/profile/domain/usecases/feedback_usecases.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Categorias aprovadas → valores aceitos por public.feedback do Admin
/// (CHECK tipo ∈ bug|sugestao|reclamacao|outro). `reclamacao` não é
/// oferecido no app (não aprovado).
enum FeedbackCategory {
  problem('bug'),
  suggestion('sugestao'),
  general('outro');

  final String tipo;
  const FeedbackCategory(this.tipo);
}

/// Sheet "Relatar problema" (Figma Profile 158:128). Abre com a categoria da
/// linha tocada; sucesso só com protocolo devolvido pelo servidor.
abstract final class ReportProblemSheet {
  static const maxLength = 2000;

  static Future<void> show(BuildContext context,
      {required FeedbackCategory initial}) {
    final l = AppLocalizations.of(context);
    return BldrV2Sheet.show<void>(
      context,
      title: _title(l, initial),
      subtitle: l.pv2_report_subtitle,
      child: ReportProblemForm(initial: initial),
    );
  }

  static String _title(AppLocalizations l, FeedbackCategory c) => switch (c) {
        FeedbackCategory.problem => l.pv2_settings_report,
        FeedbackCategory.suggestion => l.pv2_settings_suggest,
        FeedbackCategory.general => l.pv2_settings_feedback,
      };
}

class ReportProblemForm extends StatefulWidget {
  final FeedbackCategory initial;

  /// Testes: substitui o seletor de imagem.
  final Future<Uint8List?> Function()? pickImage;
  const ReportProblemForm({super.key, required this.initial, this.pickImage});

  @override
  State<ReportProblemForm> createState() => _ReportProblemFormState();
}

class _ReportProblemFormState extends State<ReportProblemForm> {
  final _message = TextEditingController();
  late FeedbackCategory? _category = widget.initial;
  bool _choosing = false;
  bool _sending = false;
  bool _attempted = false;
  Uint8List? _image;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  String _label(AppLocalizations l, FeedbackCategory c) => switch (c) {
        FeedbackCategory.problem => l.pv2_report_cat_problem,
        FeedbackCategory.suggestion => l.pv2_report_cat_suggestion,
        FeedbackCategory.general => l.pv2_report_cat_general,
      };

  Future<Uint8List?> _defaultPick() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return null;
    // JPEG ≤ ~1 MB: dentro do limite de 5 MB do servidor.
    return FlutterImageCompress.compressWithFile(file.path,
        minWidth: 1080, minHeight: 0, quality: 70);
  }

  Future<void> _attach() async {
    final l = AppLocalizations.of(context);
    try {
      final bytes = await (widget.pickImage ?? _defaultPick)();
      if (bytes != null && mounted) setState(() => _image = bytes);
    } catch (_) {
      if (mounted) {
        context.toast.error(l.pv2_report_attach_error, dedupeKey: 'report');
      }
    }
  }

  Future<void> _submit() async {
    final l = AppLocalizations.of(context);
    setState(() => _attempted = true);
    final text = _message.text.trim();
    if (_category == null || text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final toast = context.toast;
    final r = await getIt<SendFeedback>()(
      tipo: _category!.tipo,
      mensagem: text,
      screenshotBytes: _image,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    final protocolo = r.valueOrNull?.protocolo;
    if (protocolo != null) {
      Navigator.of(context).pop();
      toast.success(l.pv2_report_sent(protocolo), dedupeKey: 'report');
    } else {
      // Texto, categoria e anexo ficam para nova tentativa.
      toast.error(r.failureOrNull?.message ?? l.pv2_report_error,
          dedupeKey: 'report');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final noCategory = _attempted && _category == null;
    final noText = _attempted && _message.text.trim().isEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.pv2_report_category.toUpperCase(),
            style: BldrProfileTextV2.fieldLabel),
        const SizedBox(height: 8),
        _CategoryField(
          label: _category == null
              ? l.pv2_report_category_hint
              : _label(l, _category!),
          open: _choosing,
          error: noCategory,
          onTap: _sending ? null : () => setState(() => _choosing = !_choosing),
        ),
        if (_choosing)
          for (final c in FeedbackCategory.values)
            _CategoryOption(
              label: _label(l, c),
              selected: c == _category,
              onTap: () => setState(() {
                _category = c;
                _choosing = false;
              }),
            ),
        const SizedBox(height: 20),
        BldrTextFieldV2(
          label: l.pv2_report_description,
          controller: _message,
          hint: l.pv2_report_description_hint,
          maxLines: 4,
          maxLength: ReportProblemSheet.maxLength,
          enabled: !_sending,
          errorText: noText ? l.pv2_report_description_required : null,
          onChanged: (_) {
            if (_attempted) setState(() {});
          },
        ),
        const SizedBox(height: 12),
        _Attachment(
          image: _image,
          label: l.pv2_report_attach,
          removeLabel: l.pv2_report_attach_remove,
          onAdd: _sending ? null : _attach,
          onRemove: _sending ? null : () => setState(() => _image = null),
        ),
        const SizedBox(height: 20),
        BldrV2SheetButton(
          label: _sending ? l.pv2_report_sending : l.pv2_report_submit,
          onTap: _sending ? null : _submit,
        ),
      ],
    );
  }
}

class _CategoryField extends StatelessWidget {
  final String label;
  final bool open;
  final bool error;
  final VoidCallback? onTap;
  const _CategoryField(
      {required this.label,
      required this.open,
      required this.error,
      this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        expanded: open,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: BldrProfileColorsV2.fieldBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: error
                    ? BldrProfileColorsV2.danger
                    : open
                        ? BldrColorsV2.gold
                        : BldrProfileColorsV2.fieldBorder,
                width: BldrProfileV2.border,
              ),
            ),
            child: Row(children: [
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrProfileTextV2.field),
              ),
              Icon(open ? TablerIcons.chevron_up : TablerIcons.chevron_down,
                  size: 18, color: BldrSheetV2Colors.unit),
            ]),
          ),
        ),
      );
}

class _CategoryOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryOption(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(children: [
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BldrProfileTextV2.field),
              ),
              if (selected)
                const Icon(TablerIcons.check,
                    size: 18, color: BldrColorsV2.gold),
            ]),
          ),
        ),
      );
}

class _Attachment extends StatelessWidget {
  final Uint8List? image;
  final String label;
  final String removeLabel;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  const _Attachment(
      {required this.image,
      required this.label,
      required this.removeLabel,
      this.onAdd,
      this.onRemove});

  @override
  Widget build(BuildContext context) {
    if (image == null) {
      return Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onAdd,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(children: [
              const Icon(TablerIcons.photo_plus,
                  size: 20, color: BldrColorsV2.gold),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: BldrSheetV2Text.label),
              ),
            ]),
          ),
        ),
      );
    }
    return Row(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(image!, width: 56, height: 56, fit: BoxFit.cover),
      ),
      const Spacer(),
      Semantics(
        button: true,
        label: removeLabel,
        child: IconButton(
          onPressed: onRemove,
          tooltip: removeLabel,
          icon: const Icon(TablerIcons.x,
              size: 20, color: BldrSheetV2Colors.close),
        ),
      ),
    ]);
  }
}
