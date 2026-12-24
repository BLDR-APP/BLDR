import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';

/// Opção única do grupo Equipamentos (frame 14:454).
enum EquipmentFilter { all, fullGym, homeLimited }

/// Filtros da Biblioteca: OU dentro do grupo, E entre grupos.
class LibraryFilter {
  const LibraryFilter({
    this.days = const {},
    this.goals = const {},
    this.levels = const {},
    this.equipment = EquipmentFilter.all,
  });

  static const none = LibraryFilter();

  /// Dias por semana (2–6). Fichas rotativas não casam com nenhum chip:
  /// só aparecem quando [days] está vazio (P-U5).
  final Set<int> days;
  final Set<LibraryGoal> goals;
  final Set<LibraryLevel> levels;
  final EquipmentFilter equipment;

  bool get isActive =>
      days.isNotEmpty ||
      goals.isNotEmpty ||
      levels.isNotEmpty ||
      equipment != EquipmentFilter.all;

  LibraryFilter copyWith({
    Set<int>? days,
    Set<LibraryGoal>? goals,
    Set<LibraryLevel>? levels,
    EquipmentFilter? equipment,
  }) =>
      LibraryFilter(
        days: days ?? this.days,
        goals: goals ?? this.goals,
        levels: levels ?? this.levels,
        equipment: equipment ?? this.equipment,
      );

  bool matches(LibraryPlan p) {
    if (days.isNotEmpty) {
      final pattern = p.pattern;
      if (pattern is! WeeklyPattern) return false;
      if (!days.contains(pattern.daysPerWeek)) return false;
    }
    if (goals.isNotEmpty && !goals.contains(p.goal)) return false;
    if (levels.isNotEmpty && !levels.contains(p.level)) return false;
    switch (equipment) {
      case EquipmentFilter.all:
        break;
      case EquipmentFilter.fullGym:
        if (p.equipment != LibraryEquipment.gym) return false;
      case EquipmentFilter.homeLimited:
        if (p.equipment == LibraryEquipment.gym) return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is LibraryFilter &&
      _setEq(other.days, days) &&
      _setEq(other.goals, goals) &&
      _setEq(other.levels, levels) &&
      other.equipment == equipment;

  @override
  int get hashCode => Object.hash(
      Object.hashAllUnordered(days),
      Object.hashAllUnordered(goals),
      Object.hashAllUnordered(levels),
      equipment);

  static bool _setEq<T>(Set<T> a, Set<T> b) =>
      a.length == b.length && a.containsAll(b);
}
