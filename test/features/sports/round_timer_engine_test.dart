import 'package:flutter_test/flutter_test.dart';

import 'package:bldr_fitness/features/sports/domain/usecases/round_timer_engine.dart';

void main() {
  RoundTimerEngine e() => RoundTimerEngine(roundSec: 60, restSec: 30, rounds: 2);

  test('preparação → round → descanso → round → fim', () {
    final t = e()..start();
    expect(t.phase, RoundPhase.prep);
    expect(t.advance(3), [RoundPhase.work]);
    expect(t.advance(60), [RoundPhase.rest]);
    expect(t.advance(30), [RoundPhase.work]);
    expect(t.currentRound, 2);
    expect(t.advance(60), [RoundPhase.done]);
    expect((t.completedRounds, t.workDone, t.restDone, t.totalSec), (2, 120, 30, 150));
  });

  test('salto grande (segundo plano) atravessa várias fases sem perder tempo', () {
    final t = e()..start();
    t.advance(3 + 60 + 10);
    expect(t.phase, RoundPhase.rest);
    expect(t.remaining, 20);
    expect(t.workDone, 60);
    expect(t.restDone, 10);
  });

  test('pausa congela; finalizar conta só rounds completos', () {
    final t = e()..start();
    t.advance(3 + 20);
    t.pause();
    expect(t.advance(100), isEmpty);
    expect(t.workDone, 20);
    t.finish();
    expect(t.phase, RoundPhase.done);
    expect(t.completedRounds, 0);
    expect(t.totalSec, 20);
  });

  test('configurar só antes de começar; sem descanso emenda rounds', () {
    final t = RoundTimerEngine(roundSec: 10, restSec: 0, rounds: 3, prepSec: 0)..start();
    t.configure(roundSec: 999);
    expect(t.roundSec, 10);
    t.advance(30);
    expect(t.phase, RoundPhase.done);
    expect(t.completedRounds, 3);
    t.reset();
    t.configure(roundSec: 20);
    expect(t.remaining, 20);
  });
}
