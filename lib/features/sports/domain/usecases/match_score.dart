import 'package:bldr_fitness/features/sports/domain/entities/sport_activity.dart';

/// Placar do Match Tracker (Figma 27:1984–1987): o último set é o ativo;
/// sets sem nenhum ponto não contam.
class MatchScore {
  final List<(int, int)> _sets = [(0, 0)];

  List<(int, int)> get sets => List.unmodifiable(_sets);
  int get setNumber => _sets.length;
  (int, int) get current => _sets.last;

  List<(int, int)> get validSets =>
      _sets.where((s) => s.$1 > 0 || s.$2 > 0).toList();

  int get setsWon => validSets.where((s) => s.$1 > s.$2).length;
  int get setsLost => validSets.where((s) => s.$2 > s.$1).length;

  MatchResult get result => setsWon > setsLost
      ? MatchResult.win
      : setsLost > setsWon
          ? MatchResult.loss
          : MatchResult.draw;

  /// Rótulo esperado por `SaveMatchSession` (mapeado para win/loss/draw).
  String get resultLabel => switch (result) {
        MatchResult.win => 'Vitória',
        MatchResult.loss => 'Derrota',
        MatchResult.draw => 'Empate',
      };

  void point({required bool me, int delta = 1}) {
    final (a, b) = _sets.last;
    _sets[_sets.length - 1] =
        me ? ((a + delta).clamp(0, 99), b) : (a, (b + delta).clamp(0, 99));
  }

  /// Fecha o set atual (se teve pontos) e abre outro. Máximo 9 sets.
  bool addSet() {
    final (a, b) = _sets.last;
    if ((a == 0 && b == 0) || _sets.length >= 9) return false;
    _sets.add((0, 0));
    return true;
  }

  void reset() {
    _sets
      ..clear()
      ..add((0, 0));
  }

  List<Map<String, int>> toJson() => [for (final s in validSets) {'me': s.$1, 'opp': s.$2}];
}
