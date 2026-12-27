import { assert, assertEquals } from "https://deno.land/std@0.224.0/assert/mod.ts";
import {
  type GarminDay, garminAiGate, garminDaysFromRows, garminMetrics, garminProvider, type GarminReads, seriesStats,
} from "./garmin.ts";
import { aggregateHealth } from "./health.ts";
import { prepareHavokContext } from "./havok_v3.ts";
import type { AnalyticsSources } from "./tools.ts";

const UID = "11111111-1111-4111-8111-111111111111";
const ON = {
  HAVOK_GARMIN_AI: "true", GARMIN_AI_CONTRACT_AUTHORIZED: "true",
  GARMIN_AI_ALLOWED_PROVIDERS: "anthropic", GARMIN_AI_POLICY_VERSION: "2026-12-26",
};
const env = (m: Record<string, string>) => (k: string) => m[k];
const conn = { status: "connected", permissions: ["HEALTH_EXPORT"] };
const consent: { policy_version: string; revoked_at: string | null } = { policy_version: "2026-12-26", revoked_at: null };
const base = { userId: UID, purpose: "havok_personalized_inference", aiProvider: "anthropic" };
const range = { start: new Date("2026-12-01T00:00:00Z"), end: new Date("2026-12-27T00:00:00Z") };

Deno.test("gate: liberado só com TODAS as condições", () => {
  assertEquals(garminAiGate({ ...base, get: env(ON), connection: conn, consent }), "allowed");
});

Deno.test("gate: fail-closed em cada condição", () => {
  const cases: [Record<string, string>, typeof conn | null, typeof consent | null, string, string][] = [
    [{}, conn, consent, "anthropic", "flag_off"],
    [{ ...ON, HAVOK_GARMIN_AI: "TRUE" }, conn, consent, "anthropic", "flag_off"],
    [{ ...ON, GARMIN_AI_CONTRACT_AUTHORIZED: "" }, conn, consent, "anthropic", "contract_not_authorized"],
    [{ ...ON, GARMIN_AI_ALLOWED_PROVIDERS: "" }, conn, consent, "anthropic", "ai_provider_not_authorized"],
    [ON, conn, consent, "openai", "ai_provider_not_authorized"],
    [{ ...ON, GARMIN_AI_POLICY_VERSION: " " }, conn, consent, "anthropic", "policy_version_missing"],
    [ON, null, consent, "anthropic", "not_connected"],
    [ON, { status: "reauth_required", permissions: ["HEALTH_EXPORT"] }, consent, "anthropic", "connection_not_active"],
    [ON, { status: "connected", permissions: [] }, consent, "anthropic", "permissions_missing"],
    [ON, conn, null, "anthropic", "consent_missing"],
    [ON, conn, { ...consent, revoked_at: "2026-12-26T10:00:00Z" }, "anthropic", "consent_revoked"],
    [ON, conn, { ...consent, policy_version: "old" }, "anthropic", "consent_outdated"],
  ];
  for (const [e, c, k, p, want] of cases) {
    assertEquals(garminAiGate({ ...base, aiProvider: p, get: env(e), connection: c, consent: k }), want);
  }
  assertEquals(garminAiGate({ ...base, purpose: "model_training", get: env(ON), connection: conn, consent }), "purpose_not_allowed");
  assertEquals(garminAiGate({ ...base, userId: null, get: env(ON), connection: conn, consent }), "not_connected");
});

function reads(over: Partial<GarminReads> = {}, calls: string[] = []): GarminReads {
  return {
    connection: () => { calls.push("connection"); return Promise.resolve(conn); },
    consent: () => { calls.push("consent"); return Promise.resolve(consent); },
    days: () => { calls.push("days"); return Promise.resolve([{ date: "2026-12-20", sleepScore: 80, bodyBattery: 70 }]); },
    activities: () => { calls.push("activities"); return Promise.resolve([]); },
    ...over,
  };
}

Deno.test("provider: flag desligada → nenhuma leitura, unavailable", async () => {
  const calls: string[] = [];
  const trace = { reason: null as string | null };
  // deno-lint-ignore no-explicit-any
  const p = garminProvider(reads({}, calls), { ...base, get: env({}) }, trace as any);
  const r = await p.read(range, 30, 50);
  assertEquals([r.state, calls.length, trace.reason], ["unavailable", 0, "flag_off"]);
});

Deno.test("provider: consentimento revogado → sem leitura de métricas", async () => {
  const calls: string[] = [];
  const p = garminProvider(reads({ consent: () => Promise.resolve({ ...consent, revoked_at: "x" }) }, calls), { ...base, get: env(ON) });
  const r = await p.read(range, 30, 50);
  assertEquals(r.state, "unavailable");
  assert(!calls.includes("days") && !calls.includes("activities"));
});

Deno.test("provider: falha de leitura do gate → bloqueado (fail-closed)", async () => {
  const trace = { reason: null as string | null };
  // deno-lint-ignore no-explicit-any
  const p = garminProvider(reads({ consent: () => Promise.reject(new Error("db")) }), { ...base, get: env(ON) }, trace as any);
  assertEquals((await p.read(range, 30, 50)).state, "unavailable");
  assertEquals(trace.reason, "read_failure");
});

Deno.test("provider: liberado → dados atribuídos à Garmin; falha de métricas = failure", async () => {
  const ok = await garminProvider(reads(), { ...base, get: env(ON) }).read(range, 30, 50);
  assertEquals(ok.state, "data");
  assertEquals((ok.metrics as Record<string, unknown>).attribution, "Garmin");
  const bad = await garminProvider(reads({ days: () => Promise.reject(new Error("x")) }), { ...base, get: env(ON) }).read(range, 30, 50);
  assertEquals(bad.state, "failure");
  // unavailable não conta; failure de Garmin com WHOOP ok → partial.
  assertEquals(aggregateHealth({ whoop: { state: "data", metrics: {} }, garmin: bad }), "partial");
  assertEquals(aggregateHealth({ whoop: { state: "data", metrics: {} }, garmin: { state: "unavailable", metrics: {} } }), "success");
});

Deno.test("métricas: ausente fica ausente, período respeitado, sem mistura WHOOP", () => {
  const days: GarminDay[] = [
    { date: "2026-11-30", sleepScore: 10 }, // fora do período
    { date: "2026-12-02", sleepScore: 70, bodyBattery: 60, averageStressLevel: 40 },
    { date: "2026-12-01", sleepScore: 60, bodyBattery: null },
    { date: "2026-12-03", restingHeartRateBpm: 52 },
  ];
  const m = garminMetrics(range, days, [{ startedAt: "2026-12-02T10:00:00Z", durationSeconds: 1800, distanceKm: 5, averageHeartRate: 150, activityType: "RUNNING" }]);
  assertEquals(m.days, 3);
  const met = m.metrics as Record<string, { values: number[] }>;
  assertEquals(met.garmin_sleep_score.values, [60, 70]); // cronológico
  assertEquals(met.garmin_body_battery.values, [60]);
  assertEquals(met.garmin_steps.values, []);
  assert(Object.keys(met).every((k) => k.startsWith("garmin_")));
  assertEquals(m.activities, { count: 1, durationMinutes: 30, distanceKm: 5, averageHeartRate: 150, types: ["RUNNING"] });
  assertEquals(m.correlations.sleep_score_vs_body_battery, null); // < 5 pares
});

Deno.test("estatística: média, mín/máx e tendência determinísticas", () => {
  assertEquals(seriesStats([]), { count: 0, average: null, min: null, max: null, trend: null });
  assertEquals(seriesStats([1, 2, 3]).trend, null);
  assertEquals(seriesStats([50, 52, 60, 62]), { count: 4, average: 56, min: 50, max: 62, trend: 10 });
});

Deno.test("linhas → dias: agrupa por calendar_date com unidades Garmin", () => {
  const days = garminDaysFromRows([
    { summary_type: "dailies", calendar_date: "2026-12-20", metrics: { restingHeartRateInBeatsPerMinute: 50, averageStressLevel: 30, steps: 8000 } },
    { summary_type: "sleeps", calendar_date: "2026-12-20", metrics: { overallSleepScore: 82, sleepDurationInSeconds: 27000 } },
    { summary_type: "stressDetails", calendar_date: "2026-12-20", metrics: { bodyBattery: { value: 64, atSeconds: 1 } } },
    { summary_type: "sleeps", calendar_date: null, metrics: { overallSleepScore: 1 } },
  ]);
  assertEquals(days, [{ date: "2026-12-20", restingHeartRateBpm: 50, averageStressLevel: 30, maxStressLevel: null, steps: 8000, sleepScore: 82, sleepDurationMinutes: 450, bodyBattery: 64 }]);
});

// Integração com o fluxo V3: memória bloqueada e prompt Garmin só quando liberado.
// deno-lint-ignore no-explicit-any
function sources(state: "allowed" | "blocked", trace: any): AnalyticsSources {
  const prov = garminProvider(reads(), { ...base, get: env(state === "allowed" ? ON : {}) }, trace);
  return {
    workoutPages: () => Promise.resolve({ sessions: [], nextCursor: null }),
    measurements: () => Promise.resolve([]),
    healthProviders: [prov],
    // deno-lint-ignore no-explicit-any
  } as any;
}

Deno.test("V3: Garmin liberado → garminUsed e prompt Garmin; bloqueado → nada", async () => {
  for (const state of ["allowed", "blocked"] as const) {
    const trace = { reason: null };
    const r = await prepareHavokContext({
      enabled: true, legacy: {}, client: null, userId: UID, intent: "RECOVERY_ANALYSIS",
      message: "como está minha recuperação e sono?", sources: sources(state, trace),
      // deno-lint-ignore no-explicit-any
      garminTrace: trace as any,
    });
    if (state === "allowed") {
      assertEquals(r.garminUsed, true);
      assert(r.extraSystem.includes("Exceção Garmin"));
      assertEquals(r.telemetry?.garmin, "allowed");
      assert(!JSON.stringify(r.telemetry).includes("80")); // telemetria sem métricas
    } else {
      assertEquals(r.garminUsed, false);
      assert(!r.extraSystem.includes("Exceção Garmin"));
      assert(!JSON.stringify(r.context).includes("\"attribution\":\"Garmin\""));
    }
  }
});

Deno.test("V3 desligado: nenhuma leitura Garmin, garminUsed=false", async () => {
  const r = await prepareHavokContext({ enabled: false, legacy: { a: 1 }, client: null, userId: UID, intent: "RECOVERY_ANALYSIS", message: "sono", get: env(ON) });
  assertEquals([r.garminUsed, r.extraSystem, r.telemetry], [false, "", null]);
});

// Rev 2.5.1: histórico após revogação.
import { historyForTurn, rowsForSummary } from "./garmin.ts";
Deno.test("histórico: derivadas de Garmin só voltam com gate liberado", () => {
  const rows = [
    { role: "assistant", content: "Seu Body Battery caiu", garmin_derived: true },
    { role: "user", content: "como dormi?", garmin_derived: false },
    { role: "assistant", content: "treino ok" },
  ];
  assertEquals(historyForTurn(rows, false), [
    { role: "user", content: "como dormi?" }, { role: "assistant", content: "treino ok" },
  ]);
  assertEquals(historyForTurn(rows, true)!.length, 3);
  assert(!JSON.stringify(historyForTurn(rows, true)).includes("garmin_derived"));
  assertEquals(historyForTurn(null, false), null);
});

Deno.test("resumo persistente nunca contém respostas derivadas de Garmin", () => {
  const out = rowsForSummary([
    { role: "assistant", content: "Body Battery 72", garmin_derived: true },
    { role: "user", content: "oi" },
  ]);
  assertEquals(out, [{ role: "user", content: "oi" }]);
});

Deno.test("index.ts: grava a marca, filtra histórico e resumo", async () => {
  const src = await Deno.readTextFile(new URL("../index.ts", import.meta.url));
  assert(src.includes("garmin_derived: garminUsed || garminAnswered,"));
  assert(src.includes("historyForTurn(history as HistoryRow[] | null, garminUsed)"));
  assert(src.includes("compactThreadSummary(summaryRows)"));
  assert(src.includes("garminUsed || garminAnswered || !memoryFormationEnabled"));
});
