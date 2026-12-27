/// Fases do Round Timer (Figma 27:1977–1981).
enum RoundPhase { ready, prep, work, rest, done }

/// Motor puro do Round Timer: avança por segundos de relógio de parede
/// (o app pode ir para segundo plano sem perder tempo) e acumula trabalho,
/// descanso e rounds concluídos.
class RoundTimerEngine {
  int roundSec;
  int restSec;
  int rounds;
  final int prepSec;

  RoundPhase phase = RoundPhase.ready;
  bool paused = false;
  int remaining;
  int currentRound = 1;
  int completedRounds = 0;
  int workDone = 0;
  int restDone = 0;

  RoundTimerEngine({
    required this.roundSec,
    required this.restSec,
    required this.rounds,
    this.prepSec = 3,
  })  : assert(roundSec > 0 && rounds > 0),
        remaining = roundSec;

  bool get running =>
      !paused && (phase == RoundPhase.prep || phase == RoundPhase.work || phase == RoundPhase.rest);
  bool get started => phase != RoundPhase.ready;
  int get totalSec => workDone + restDone;

  /// Ajuste de configuração só antes de começar.
  void configure({int? roundSec, int? restSec, int? rounds}) {
    if (started) return;
    this.roundSec = roundSec ?? this.roundSec;
    this.restSec = restSec ?? this.restSec;
    this.rounds = rounds ?? this.rounds;
    remaining = this.roundSec;
  }

  void start() {
    if (started) return;
    paused = false;
    if (prepSec > 0) {
      phase = RoundPhase.prep;
      remaining = prepSec;
    } else {
      phase = RoundPhase.work;
      remaining = roundSec;
    }
  }

  void pause() {
    if (running) paused = true;
  }

  void resume() {
    if (started && phase != RoundPhase.done) paused = false;
  }

  /// Encerra agora: só rounds completos contam.
  void finish() {
    if (phase == RoundPhase.ready) return;
    phase = RoundPhase.done;
    paused = false;
    remaining = 0;
  }

  void reset() {
    phase = RoundPhase.ready;
    paused = false;
    remaining = roundSec;
    currentRound = 1;
    completedRounds = 0;
    workDone = 0;
    restDone = 0;
  }

  /// Avança [seconds]; devolve as fases em que entrou (para aviso sonoro/
  /// vibração), na ordem.
  List<RoundPhase> advance(int seconds) {
    final entered = <RoundPhase>[];
    var left = seconds;
    while (left > 0 && running) {
      final step = left < remaining ? left : remaining;
      remaining -= step;
      left -= step;
      if (phase == RoundPhase.work) workDone += step;
      if (phase == RoundPhase.rest) restDone += step;
      if (remaining > 0) break;
      switch (phase) {
        case RoundPhase.prep:
          phase = RoundPhase.work;
          remaining = roundSec;
        case RoundPhase.work:
          completedRounds++;
          if (currentRound >= rounds) {
            phase = RoundPhase.done;
            remaining = 0;
          } else if (restSec > 0) {
            phase = RoundPhase.rest;
            remaining = restSec;
          } else {
            currentRound++;
            remaining = roundSec;
          }
        case RoundPhase.rest:
          currentRound++;
          phase = RoundPhase.work;
          remaining = roundSec;
        default:
          break;
      }
      entered.add(phase);
    }
    return entered;
  }
}
