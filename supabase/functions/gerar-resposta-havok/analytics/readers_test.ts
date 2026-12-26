// Validação dos readers TS (12.6.1) contra um fake de PostgREST que aplica
// de fato os filtros usados (eq/not/gte/lt/lte/or/in/order/limit/range) e o
// teto de 1.000 linhas por resposta. Sem acesso a Production.
import { assert, assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { healthProviders, measurementsReader, sortableTs, workoutPageReader } from "./readers.ts";
import { readUntil } from "./workout.ts";
import { executeTool } from "./tools.ts";
import { TOOL_IDS } from "./contracts.ts";

type Row = Record<string, unknown>;
const MAX_ROWS = 1000;
const cmpVal = (a: unknown, b: unknown, col: string) => {
  if (col.endsWith("_at")) return sortableTs(String(a)) < sortableTs(String(b)) ? -1 : sortableTs(String(a)) > sortableTs(String(b)) ? 1 : 0;
  return String(a) < String(b) ? -1 : String(a) > String(b) ? 1 : 0;
};

function fakeDb(tables: Record<string, Row[]>, opts: { ignoreUserFilterOn?: string } = {}) {
  const calls: string[] = [];
  const from = (table: string) => {
    const preds: ((r: Row) => boolean)[] = [];
    const orders: [string, boolean][] = [];
    let lim = Infinity, off = 0;
    const cmp = (col: string, v: unknown, ok: (c: number) => boolean) =>
      preds.push((r) => r[col] != null && ok(cmpVal(r[col], v, col)));
    const run = () => {
      let rows = (tables[table] ?? []).filter((r) => preds.every((p) => p(r)));
      rows = [...rows].sort((a, b) => {
        for (const [c, asc] of orders) { const d = cmpVal(a[c], b[c], c); if (d) return asc ? d : -d; }
        return 0;
      });
      return { data: rows.slice(off, Math.min(off + lim, off + MAX_ROWS)), error: null };
    };
    // deno-lint-ignore no-explicit-any
    const b: any = {
      select: () => b,
      eq: (c: string, v: unknown) => {
        calls.push(`${table}.${c}=${v}`);
        if (!(c === "user_id" && opts.ignoreUserFilterOn === table)) preds.push((r) => String(r[c]) === String(v));
        return b;
      },
      not: (c: string) => { preds.push((r) => r[c] != null); return b; },
      gte: (c: string, v: unknown) => { cmp(c, v, (x) => x >= 0); return b; },
      lt: (c: string, v: unknown) => { cmp(c, v, (x) => x < 0); return b; },
      lte: (c: string, v: unknown) => { cmp(c, v, (x) => x <= 0); return b; },
      in: (c: string, vs: unknown[]) => {
        assert(vs.length <= 100, "lista IN grande demais"); preds.push((r) => vs.map(String).includes(String(r[c]))); return b;
      },
      or: (expr: string) => {
        const m = /^completed_at\.lt\.(.+),and\(completed_at\.eq\.(.+),id\.gt\.(.+)\)$/.exec(expr)!;
        assert(m, `or() inesperado: ${expr}`);
        preds.push((r) => r.completed_at != null && (cmpVal(r.completed_at, m[1], "completed_at") < 0 ||
          (cmpVal(r.completed_at, m[2], "completed_at") === 0 && String(r.id) > m[3])));
        return b;
      },
      order: (c: string, o: { ascending: boolean }) => { orders.push([c, o.ascending]); return b; },
      limit: (n: number) => { lim = n; return Promise.resolve(run()); },
      range: (a: number, z: number) => { off = a; lim = z - a + 1; return Promise.resolve(run()); },
      maybeSingle: () => Promise.resolve({ data: run().data[0] ?? null, error: null }),
      then: (res: (x: unknown) => void, rej: (e: unknown) => void) => Promise.resolve(run()).then(res, rej),
    };
    return b;
  };
  return { calls, client: { from, schema: () => ({ from }) } };
}

const U = "u1";
const range = { start: new Date("2026-01-01T00:00:00Z"), end: new Date("2026-02-01T00:00:00Z") };

function sessions() {
  const rows: Record<string, Row[]> = { user_workouts: [], club_user_workouts: [], workout_exercise_sets: [], club_workout_exercise_sets: [], exercises: [{ id: "ex1", primary_muscle_group: "chest" }] };
  const stamps = [
    "2026-01-10T09:00:00+00:00", "2026-01-10T09:00:00+00:00", "2026-01-10T09:00:00.1234+00:00",
    "2026-01-10T09:00:00.123+00:00", "2026-01-12T07:30:00.5+00:00", "2026-01-05T00:00:00+00:00",
  ];
  let n = 0;
  for (const [table, sets] of [["user_workouts", "workout_exercise_sets"], ["club_user_workouts", "club_workout_exercise_sets"]]) {
    for (const ts of stamps) {
      const id = `${table[0]}${String(n++).padStart(2, "0")}`;
      rows[table].push({ id, user_id: U, completed_at: ts, started_at: ts, is_completed: true, total_duration_seconds: 60 });
      rows[sets].push({ id: `${id}-s`, user_workout_id: id, exercise_id: "ex1", order_index: 0, set_number: 1, reps: 1, weight_kg: 10, completed_at: ts, is_skipped: false });
    }
    // Fora do período, sem conclusão e de outro usuário.
    rows[table].push({ id: `${table}-old`, user_id: U, completed_at: "2025-12-31T23:59:59.999999+00:00", is_completed: true });
    rows[table].push({ id: `${table}-open`, user_id: U, completed_at: null, started_at: "2026-01-15T00:00:00Z", is_completed: false });
    rows[table].push({ id: `${table}-x`, user_id: "intruso", completed_at: "2026-01-11T00:00:00Z", is_completed: true });
  }
  return rows;
}

Deno.test("treinos FREE+CLUB: paginação keyset sem perda nem duplicata, com empates e microssegundos", async () => {
  for (const pageSize of [1, 2, 3, 5, 50]) {
    const { client } = fakeDb(sessions());
    const all = await readUntil(workoutPageReader(client, U, range.start, range.end), range.start, pageSize, 50);
    assertEquals(all.length, 12, `pageSize ${pageSize}`);
    assertEquals(new Set(all.map((s) => s.id)).size, 12);
    assertEquals(all.filter((s) => s.source === "bldrClub").length, 6);
    assert(all.every((s) => s.exercises[0]?.sets.length === 1 && s.exercises[0].primaryMuscleGroup === "chest"));
    // Ordem estável: não crescente no tempo.
    for (let i = 1; i < all.length; i++) assert(all[i - 1].completedAt!.getTime() >= all[i].completedAt!.getTime());
  }
});

Deno.test("treinos: mesma leitura com pageSize diferente produz a mesma ordem", async () => {
  const order = async (p: number) => {
    const { client } = fakeDb(sessions());
    return (await readUntil(workoutPageReader(client, U, range.start, range.end), range.start, p, 50)).map((s) => s.id);
  };
  const ref = await order(50);
  for (const p of [1, 2, 4]) assertEquals(await order(p), ref);
});

Deno.test("treinos: limites temporais [from, to) e sessões sem conclusão fora", async () => {
  const { client } = fakeDb(sessions());
  const all = await readUntil(workoutPageReader(client, U, range.start, range.end), range.start, 50, 50);
  assert(!all.some((s) => s.id.endsWith("-old") || s.id.endsWith("-open")));
  const { client: c2 } = fakeDb(sessions());
  const narrow = await readUntil(workoutPageReader(c2, U, new Date("2026-01-10T09:00:00.1235Z"), range.end), range.start, 50, 50);
  // .1234 fica dentro (>= from em ms .123), .123 e 09:00:00 ficam fora apenas se < from.
  assert(narrow.every((s) => s.completedAt!.getTime() >= Date.parse("2026-01-10T09:00:00.123Z")));
});

Deno.test("treinos: isolamento — filtro por user_id e descarte mesmo se a RLS falhar", async () => {
  const { client, calls } = fakeDb(sessions(), { ignoreUserFilterOn: "user_workouts" });
  const all = await readUntil(workoutPageReader(client, U, range.start, range.end), range.start, 50, 50);
  assert(!all.some((s) => s.id.endsWith("-x")));
  assert(calls.includes("user_workouts.user_id=u1") && calls.includes("club_user_workouts.user_id=u1"));
});

Deno.test("treinos: mais de 1.000 séries numa página são lidas por completo", async () => {
  const db = sessions();
  for (let i = 0; i < 2500; i++) {
    db.workout_exercise_sets.push({ id: `bulk-${String(i).padStart(5, "0")}`, user_workout_id: "u00", exercise_id: "ex1", order_index: 1, set_number: i, reps: 1, weight_kg: 1, completed_at: "2026-01-10T09:00:00Z", is_skipped: false });
  }
  const { client } = fakeDb(db);
  const all = await readUntil(workoutPageReader(client, U, range.start, range.end), range.start, 50, 50);
  const s = all.find((x) => x.id === "personal:u00")!;
  assertEquals(s.exercises.reduce((n, e) => n + e.sets.length, 0), 2501);
});

Deno.test("treinos: cursor adulterado vira falha, não leitura de outro escopo", async () => {
  const { client } = fakeDb(sessions());
  const reader = workoutPageReader(client, U, range.start, range.end);
  let failed = false;
  try { await reader('["2026-01-01","admin","x"]', 5); } catch { failed = true; }
  assert(failed);
});

Deno.test("WHOOP: desconectado, paginação limit+1, limites de data e user_id", async () => {
  const days = Array.from({ length: 40 }, (_, i) => ({
    id: `w${i}`, user_id: U, date: new Date(Date.UTC(2025, 11, 20 + i)).toISOString().slice(0, 10), recovery_score: i,
  }));
  const db = { whoop_tokens: [{ user_id: U }], whoop_daily_data: [...days, { id: "x", user_id: "intruso", date: "2026-01-10", recovery_score: 99 }] };
  const { client, calls } = fakeDb(db);
  const [whoop] = healthProviders(client, U, range);
  const r = await whoop.read(range, 7, 50);
  assertEquals(r.state, "data");
  assertEquals(r.metrics.days, 28); // 20/12 + 40 dias → 01/01..28/01 no período
  // deno-lint-ignore no-explicit-any
  assert(!(r.metrics as any).metrics.recovery_score.values.includes(99));
  assert(calls.includes("whoop_tokens.user_id=u1") && calls.includes("whoop_daily_data.user_id=u1"));
  const { client: off } = fakeDb({ whoop_tokens: [], whoop_daily_data: days });
  assertEquals((await healthProviders(off, U, range)[0].read(range, 7, 50)).state, "disconnected");
});

Deno.test("medições: user_id, limite e completude", async () => {
  const rows = Array.from({ length: 5 }, (_, i) => ({
    user_id: U, measurement_type: "weight", value: 80 - i, unit: "kg", measured_at: `2026-01-1${i}T00:00:00+00:00`,
  }));
  const { client, calls } = fakeDb({ user_measurements: [...rows, { ...rows[0], user_id: "intruso", value: 1 }] });
  const sources = { workoutPages: () => Promise.reject(), measurements: measurementsReader(client, U), healthProviders: [] };
  const at = await executeTool(TOOL_IDS.progress, { start: range.start.toISOString(), end: range.end.toISOString(), limit: 5 }, { userId: U }, sources, 0);
  assertEquals(at.metrics.completeness, "possibly_truncated");
  const below = await executeTool(TOOL_IDS.progress, { start: range.start.toISOString(), end: range.end.toISOString(), limit: 10 }, { userId: U }, sources, 0);
  assertEquals(below.metrics.completeness, "complete");
  // deno-lint-ignore no-explicit-any
  assertEquals((below.metrics as any).measurements.weight.points.length, 5);
  assert(calls.includes("user_measurements.user_id=u1"));
});

Deno.test("schemas: colunas lidas no TS existem nas projeções do datasource Dart", async () => {
  const dart = await Deno.readTextFile(new URL(
    "../../../../lib/features/workouts/data/datasources/supabase_canonical_workout_datasource.dart", import.meta.url,
  ));
  const proj = (name: string) => new Set(new RegExp(`${name} = '''([^']+)'''`).exec(dart)![1].split(",").map((c) => c.trim()));
  const ts = await Deno.readTextFile(new URL("./readers.ts", import.meta.url));
  const cols = (name: string) => new RegExp(`const ${name} = "([^"]+)"`).exec(ts)![1].split(",").map((c) => c.trim());
  for (const c of cols("PERSONAL_SETS")) assert(proj("personalSetsProjection").has(c), `FREE: ${c}`);
  for (const c of cols("CLUB_SETS")) assert(proj("clubSetsProjection").has(c), `CLUB: ${c}`);
  assert(!cols("CLUB_SETS").includes("exercise_db_id"));
  const sessionsDart = /select\('''\s*(id, user_id[^']+)'''/.exec(dart)![1].split(",").map((c) => c.trim());
  for (const c of cols("SESSION_COLS")) assert(sessionsDart.includes(c), `sessão: ${c}`);
});

// Garmin Rev 2.5: leitores reais (fake PostgREST), isolamento e gate.
const GARMIN_ON = {
  HAVOK_GARMIN_AI: "true", GARMIN_AI_CONTRACT_AUTHORIZED: "true",
  GARMIN_AI_ALLOWED_PROVIDERS: "anthropic", GARMIN_AI_POLICY_VERSION: "v1",
};
function garminTables(over: Record<string, Row[]> = {}) {
  return {
    garmin_tokens: [{ user_id: U, status: "connected", permissions: ["HEALTH_EXPORT"] }],
    wearable_ai_consents: [{ user_id: U, provider: "garmin", purpose: "havok_personalized_inference", policy_version: "v1", revoked_at: null }],
    garmin_health_summaries: [
      { user_id: U, summary_type: "sleeps", calendar_date: "2026-01-10", metrics: { overallSleepScore: 80, sleepDurationInSeconds: 28800 } },
      { user_id: "u2", summary_type: "sleeps", calendar_date: "2026-01-11", metrics: { overallSleepScore: 11 } },
    ],
    wearable_activities: [
      { user_id: U, provider: "garmin", started_at: "2026-01-10T10:00:00+00:00", duration_seconds: 600, distance_km: 2, average_heart_rate: 140, activity_type: "RUNNING" },
      { user_id: U, provider: "whoop", started_at: "2026-01-10T12:00:00+00:00", duration_seconds: 999, distance_km: 9, average_heart_rate: 99, activity_type: "X" },
    ],
    ...over,
  };
}
const garminOf = (client: unknown, get: Record<string, string>) =>
  // deno-lint-ignore no-explicit-any
  healthProviders(client as any, U, range, { get: (k) => get[k], trace: { reason: null } })[2];

Deno.test("Garmin reader: só o próprio usuário e só provider garmin", async () => {
  const { client } = fakeDb(garminTables(), { ignoreUserFilterOn: "garmin_health_summaries" });
  const r = await garminOf(client, GARMIN_ON).read(range, 30, 50);
  assertEquals(r.state, "data");
  const m = r.metrics as { days: number; metrics: Record<string, { values: number[] }>; activities: { count: number } };
  assertEquals(m.metrics.garmin_sleep_score.values, [80]); // u2 descartado mesmo sem filtro do banco
  assertEquals(m.activities.count, 1); // WHOOP não vira Garmin
});

Deno.test("Garmin reader: sem opções/flag → nenhuma consulta Garmin", async () => {
  const { client, calls } = fakeDb(garminTables());
  // deno-lint-ignore no-explicit-any
  assertEquals((await healthProviders(client as any, U, range)[2].read(range, 30, 50)).state, "unavailable");
  assertEquals((await garminOf(client, {}).read(range, 30, 50)).state, "unavailable");
  assert(!calls.some((c) => c.startsWith("garmin_") || c.startsWith("wearable_")));
});

Deno.test("Garmin reader: consentimento revogado/ausente bloqueia antes das métricas", async () => {
  for (const consents of [[], [{ user_id: U, provider: "garmin", purpose: "havok_personalized_inference", policy_version: "v1", revoked_at: "2026-01-01" }]]) {
    const { client, calls } = fakeDb(garminTables({ wearable_ai_consents: consents }));
    assertEquals((await garminOf(client, GARMIN_ON).read(range, 30, 50)).state, "unavailable");
    assert(!calls.some((c) => c.startsWith("garmin_health_summaries")));
  }
});
