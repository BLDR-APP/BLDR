import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/bldr_muscle.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/muscle_normalizer.dart';
import 'package:bldr_fitness/l10n/app_localizations.dart';

/// Grupos textuais (cabeçalho da sessão) sobre o enum oficial `BldrMuscle`.
enum WlibMuscleGroup {
  chest,
  back,
  shoulders,
  rearDelts,
  biceps,
  triceps,
  forearms,
  quads,
  hamstrings,
  glutes,
  calves,
  core,
  adductors;

  static WlibMuscleGroup of(BldrMuscle m) => switch (m) {
        BldrMuscle.chest => chest,
        BldrMuscle.lats || BldrMuscle.lowerBack || BldrMuscle.traps => back,
        BldrMuscle.frontDelts || BldrMuscle.sideDelts => shoulders,
        BldrMuscle.rearDelts => rearDelts,
        BldrMuscle.biceps => biceps,
        BldrMuscle.triceps => triceps,
        BldrMuscle.forearms => forearms,
        BldrMuscle.quads => quads,
        BldrMuscle.hamstrings => hamstrings,
        BldrMuscle.glutes => glutes,
        BldrMuscle.calves => calves,
        BldrMuscle.abs || BldrMuscle.obliques => core,
        BldrMuscle.adductors => adductors,
      };

  String label(AppLocalizations l) => switch (this) {
        chest => l.wlib_muscle_chest,
        back => l.wlib_muscle_back,
        shoulders => l.wlib_muscle_shoulders,
        rearDelts => l.wlib_muscle_rear_delts,
        biceps => l.wlib_muscle_biceps,
        triceps => l.wlib_muscle_triceps,
        forearms => l.wlib_muscle_forearms,
        quads => l.wlib_muscle_quads,
        hamstrings => l.wlib_muscle_hamstrings,
        glutes => l.wlib_muscle_glutes,
        calves => l.wlib_muscle_calves,
        core => l.wlib_muscle_core,
        adductors => l.wlib_muscle_adductors,
      };
}

List<String> wlibGroupLabels(AppLocalizations l, Iterable<BldrMuscle> ms) {
  final seen = <WlibMuscleGroup>{};
  return [
    for (final m in ms)
      if (seen.add(WlibMuscleGroup.of(m))) WlibMuscleGroup.of(m).label(l),
  ];
}

/// Intensidades por exercício com os mesmos pesos do `MuscleNormalizer`
/// oficial (primário 1, secundário 0,55).
Map<BldrMuscle, double> wlibExerciseMuscles(SessionExercise x) => {
      for (final m in x.secondaryMuscles) m: 0.55,
      for (final m in x.primaryMuscles) m: 1.0,
    };

/// Vista anatômica pela lógica oficial (`MuscleNormalizer.viewScores` /
/// `dominantView`). BOTH quando as duas faces têm participação relevante
/// (a menor ≥ 60% da maior) e [allowBoth] (espaço suficiente).
BldrMuscleMapView wlibViewFor(Map<BldrMuscle, double> muscles,
    {bool allowBoth = true}) {
  final s = MuscleNormalizer.viewScores(muscles);
  final hi = s.front > s.back ? s.front : s.back;
  final lo = s.front > s.back ? s.back : s.front;
  if (allowBoth && hi > 0 && lo / hi >= 0.6) return BldrMuscleMapView.both;
  return MuscleNormalizer.dominantView(muscles);
}

/// Prescrição em duas partes, como no Figma: destaque ouro ("3 × 8–12") e
/// complemento cinza ("Máquina ou Barra • 90s • RIR 1–2 • Drop set").
/// Nada é convertido: faixa, por lado, unidade e aquecimento aparecem como
/// estão no domínio.
({String strong, String rest}) wlibPrescription(
    AppLocalizations l, SessionExercise x) {
  String value(Prescription p) {
    final v = p.isRange ? '${p.min}–${p.max}' : '${p.min}';
    final unit = switch (p.unit) {
      PrescriptionUnit.reps => v,
      PrescriptionUnit.seconds => '${v}s',
      PrescriptionUnit.minutes => '${v}min',
    };
    return '${p.sets} × $unit${p.perSide ? l.wlib_per_side : ''}';
  }

  final working = x.workingSets;
  final warmups = x.prescriptions
      .where((p) => p.role == SetRole.warmup)
      .fold<int>(0, (a, p) => a + p.sets);
  final strong = working.map(value).join(' + ');
  final rir = working.map((p) => p.rir).whereType<String>().toSet();
  final rest = [
    if (warmups > 0) l.wlib_warmup_sets(warmups),
    if (x.equipmentOptions.isNotEmpty)
      x.equipmentOptions.join(' ${l.wlib_or} '),
    if (x.restSeconds != null) l.wlib_seconds(x.restSeconds!),
    for (final r in rir) l.wlib_rir(r),
    if (x.technique != null) x.technique!,
  ].join(' • ');
  return (strong: strong, rest: rest);
}
