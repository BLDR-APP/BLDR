import 'package:flutter/material.dart';

import 'package:bldr_fitness/core/di/injection.dart';
import 'package:bldr_fitness/core/errors/result.dart';
import 'package:bldr_fitness/design_system/bldr_v2_sheet.dart';
import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workout_library/domain/usecases/library_usecases.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_exercise_labels.dart';
import 'package:bldr_fitness/features/workout_library/presentation/widgets/wlib_tokens.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/bldr_muscle.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';
import 'package:bldr_fitness/shared/presentation/widgets/bldr_muscle_map.dart';
import 'package:bldr_fitness/theme/bldr_tokens.dart';

/// Linha de exercício (Figma 27:91) + evolução aprovada: GIF do ExerciseDB e
/// mini silhueta do Muscle Map oficial lado a lado, mesmo acabamento
/// (caixa 28×24, raio 7, borda ouro 0,5).
class WlibExerciseRow extends StatelessWidget {
  const WlibExerciseRow({super.key, required this.exercise});
  final SessionExercise exercise;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = wlibPrescription(l, exercise);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Figma 10 → 11.
              Text(exercise.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: BldrTextV2.scale(
                      BldrTextV2.s11, FontWeight.w400, BldrColorsV2.textWhite)),
              const SizedBox(height: 1),
              // Figma 7 → 11; ouro em negrito + complemento cinza.
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: p.strong,
                      style: BldrTextV2.scale(
                          BldrTextV2.s11, FontWeight.w700, WlibColors.gold)),
                  if (p.rest.isNotEmpty)
                    TextSpan(
                        text: ' • ${p.rest}',
                        style: BldrTextV2.scale(BldrTextV2.s11, FontWeight.w400,
                            WlibColors.textMuted)),
                ]),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        WlibGifBox(exercise: exercise),
        const SizedBox(width: WlibSizes.mediaGap),
        WlibMiniMuscleMap(exercise: exercise),
      ],
    );
  }
}

class _MediaFrame extends StatelessWidget {
  const _MediaFrame({required this.child, this.onTap, this.label});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    // Visual 28×24; folga de toque de 5 px acima/abaixo (alvo ~34×34 com o
    // vão entre GIF e mapa). 44 completos dobrariam a altura das linhas.
    return Semantics(
      button: onTap != null,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Container(
            width: WlibSizes.mediaW,
            height: WlibSizes.mediaH,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: WlibColors.cardBg,
              borderRadius: BorderRadius.circular(WlibSizes.mediaRadius),
              border: Border.all(color: WlibColors.gold, width: 0.5),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// GIF do ExerciseDB via [GetExerciseGif]. Sem ID validado → rótulo "GIF"
/// do Figma (não inventa mídia).
class WlibGifBox extends StatefulWidget {
  const WlibGifBox({super.key, required this.exercise});
  final SessionExercise exercise;

  @override
  State<WlibGifBox> createState() => _WlibGifBoxState();
}

class _WlibGifBoxState extends State<WlibGifBox> {
  String? _url;

  @override
  void initState() {
    super.initState();
    final id = widget.exercise.exerciseDbId;
    if (id != null) {
      getIt<GetExerciseGif>()(id).then((r) {
        if (mounted && r is Success<String?>) setState(() => _url = r.value);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return _MediaFrame(
      label: '${l.wlib_gif} • ${widget.exercise.name}',
      onTap: () => BldrV2Sheet.show<void>(
        context,
        title: widget.exercise.name,
        closeLabel: l.wlib_close,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: _url == null
              ? Text(l.wlib_gif_unavailable,
                  textAlign: TextAlign.center,
                  style: BldrTextV2.scale(
                      BldrTextV2.s13, FontWeight.w400, WlibColors.textMuted))
              : ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(_url!, fit: BoxFit.contain),
                ),
        ),
      ),
      child: _url == null
          ? Center(
              child: Text(l.wlib_gif,
                  textScaler: TextScaler.noScaling,
                  style: BldrTextV2.scale(
                      BldrTextV2.s11, FontWeight.w400, WlibColors.textMuted)),
            )
          : Image.network(_url!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink()),
    );
  }
}

/// Mini silhueta: o `BldrMuscleMap` oficial (tamanho card) reduzido para a
/// caixa 28×24, com vista escolhida pela lógica oficial (FRONT/BACK; BOTH
/// quando as duas faces contam). Toque abre a versão ampliada.
class WlibMiniMuscleMap extends StatelessWidget {
  const WlibMiniMuscleMap({super.key, required this.exercise});
  final SessionExercise exercise;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final muscles = wlibExerciseMuscles(exercise);
    final view = wlibViewFor(muscles);
    return _MediaFrame(
      label: l.wlib_open_muscle_map,
      onTap: () => _openEnlarged(context, muscles),
      child: Padding(
        padding: const EdgeInsets.all(1.5),
        child: FittedBox(
          child: BldrMuscleMap(
              muscles: muscles, view: view, size: BldrMuscleMapSize.card),
        ),
      ),
    );
  }

  void _openEnlarged(BuildContext context, Map<BldrMuscle, double> muscles) {
    final l = AppLocalizations.of(context);
    final primary = wlibGroupLabels(l, exercise.primaryMuscles);
    final secondary = wlibGroupLabels(l, exercise.secondaryMuscles);
    BldrV2Sheet.show<void>(
      context,
      title: exercise.name,
      eyebrow: l.wlib_muscles_worked.toUpperCase(),
      closeLabel: l.wlib_close,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BldrMuscleMap(
                muscles: muscles,
                view: BldrMuscleMapView.both,
                size: BldrMuscleMapSize.hero),
            const SizedBox(height: 16),
            _legend(l.wlib_primary, primary, WlibColors.gold),
            if (secondary.isNotEmpty) ...[
              const SizedBox(height: 6),
              _legend(l.wlib_secondary, secondary, WlibColors.textMuted),
            ],
          ],
        ),
      ),
    );
  }

  Widget _legend(String title, List<String> items, Color color) => Text.rich(
        TextSpan(children: [
          TextSpan(
              text: '$title: ',
              style: BldrTextV2.scale(BldrTextV2.s13, FontWeight.w700, color)),
          TextSpan(
              text: items.join(' • '),
              style: BldrTextV2.scale(
                  BldrTextV2.s13, FontWeight.w400, BldrColorsV2.textWhite)),
        ]),
        textAlign: TextAlign.center,
      );
}
