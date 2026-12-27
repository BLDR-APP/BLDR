// Regressões do smoke test físico BAE (2026-12-26): fixtures SINTÉTICAS que
// reproduzem a forma dos dados reais (FREE parado há 37 dias, CLUB há ~113,
// WHOOP com lacuna de sincronização).
import { assert, assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { capabilitiesFor, periodFor, requestedDays } from "./capabilities.ts";
import { applyAnalyticsV3, withRecoveryTraining } from "./havok_v3.ts";
import { whoopHistory, whoopProvider } from "./health.ts";
import { workoutHistory, type CanonicalSession } from "./workout.ts";
import { NUTRITION_HISTORY_UNAVAILABLE } from "./tools.ts";
import type { AnalyticsSources } from "./tools.ts";

const NOW = new Date("2026-12-27T12:00:00Z");
const daysAgo = (n: number) => new Date(NOW.getTime() - n * 86400000);
const sess = (id: string, source: "personal" | "bldrClub", ago: number, kg: number): CanonicalSession => ({
  id: `${source}:${id}`, source, startedAt: daysAgo(ago), completedAt: daysAgo(ago), isCompleted: true, durationSeconds: 3600,
  name: source === "personal" ? "Push A" : "Club Força",
  exercises: [{ internalExerciseId: "ex1", exerciseDbId: null, templateExerciseId: null, primaryMuscleGroup: "chest", name: "Supino reto",
    sets: [{ reps: 8, weightKg: kg, isCompleted: true, isSkipped: false }] }],
});
// FREE: 40–150 dias atrás; CLUB: 113–170 dias atrás.
const ALL = [
  ...[40, 60, 80, 100, 150].map((d, i) => sess(`f${i}`, "personal", d, 60 + i * 5)),
  ...[113, 130, 170].map((d, i) => sess(`c${i}`, "bldrClub", d, 50 + i * 5)),
];
const pages = (all: CanonicalSession[]) => (_c: string | null, _l: number) =>
  Promise.resolve({ sessions: [...all].sort((a, b) => b.completedAt!.getTime() - a.completedAt!.getTime()), hasMore: false, nextCursor: null });
const src = (all = ALL, extra: Partial<AnalyticsSources> = {}): AnalyticsSources => ({
  workoutPages: pages(all), measurements: () => Promise.resolve([]), healthProviders: [],
  latestSession: () => Promise.resolve([...all].sort((a, b) => b.completedAt!.getTime() - a.completedAt!.getTime())[0] ?? null),
  ...extra,
});
// deno-lint-ignore no-explicit-any
const entry = (ctx: any, id: string) => ctx.analytics.entries.find((e: any) => e.capabilityId === id);
import type { HavokIntent } from "../havok_v2.ts";
const run = (message: string, intent: HavokIntent = "WORKOUT_ANALYSIS", s = src()) =>
  applyAnalyticsV3({ workout: { recentSessions: [] }, memories: [] }, { client: null, userId: "u1", intent, message, now: NOW, sources: s });

Deno.test("período pedido é respeitado (não mais janela fixa de 28 dias)", () => {
  assertEquals(requestedDays("meu histórico FREE dos últimos 180 dias"), 180);
  assertEquals(requestedDays("treinos do Club nos últimos 90 dias"), 90);
  assertEquals(requestedDays("últimas 6 semanas"), 42);
  assertEquals(requestedDays("últimos 3 meses"), 90);
  assertEquals(requestedDays("qual foi meu último treino?"), 366);
  assertEquals(requestedDays("500 dias"), 366); // limite do BAE
  assertEquals(requestedDays("como estou?"), null);
  const p = periodFor("WORKOUT_ANALYSIS", NOW, "últimos 180 dias");
  assertEquals(Math.round((p.end.getTime() - p.start.getTime()) / 86400000), 180);
  assertEquals(Math.round((periodFor("WORKOUT_ANALYSIS", NOW).end.getTime() - periodFor("WORKOUT_ANALYSIS", NOW).start.getTime()) / 86400000), 28);
});

Deno.test("FREE 180 dias: sessões encontradas mesmo sem treinos recentes", async () => {
  const { context } = await run("histórico FREE dos últimos 180 dias");
  const w = entry(context, "getWorkoutAnalytics");
  assertEquals(w.status, "success");
  assertEquals(w.history.sessionsBySource.FREE.sessions, 5);
  assertEquals(w.history.sessionsBySource.CLUB.sessions, 3);
  assertEquals(w.history.period.days, 180);
});

Deno.test("CLUB 90 dias vazio de fato → última sessão fora do período (sem pedir registro)", async () => {
  const club = ALL.filter((s) => s.source === "bldrClub");
  const { context } = await run("treinos do Club nos últimos 90 dias", "WORKOUT_ANALYSIS", src(club));
  const w = entry(context, "getWorkoutAnalytics");
  assertEquals(w.status, "empty");
  assertEquals(w.history.lastCompletedSessionOverall.source, "CLUB");
  assertEquals(w.history.lastCompletedSessionOverall.date, daysAgo(113).toISOString().slice(0, 10));
});

Deno.test("consolidado 90 dias: FREE + CLUB, dedupe por id canônico", () => {
  const dup = [...ALL, ALL[0]];
  const h = workoutHistory({ start: daysAgo(180), end: NOW }, dup);
  assertEquals(h.sessionsBySource.FREE.sessions + h.sessionsBySource.CLUB.sessions, 8);
  assertEquals(h.lastCompletedSession!.date, daysAgo(40).toISOString().slice(0, 10));
  assertEquals(h.lastCompletedSession!.source, "FREE");
});

Deno.test("progressão de carga por exercício com nome e datas", () => {
  const h = workoutHistory({ start: daysAgo(180), end: NOW }, ALL);
  const p = h.progression[0];
  assertEquals(p.exercise, "Supino reto");
  assertEquals(p.sessions, 8);
  assertEquals(p.last.date, daysAgo(40).toISOString().slice(0, 10));
  assertEquals(p.bestKg, 80);
});

Deno.test("falha de consulta ≠ ausência de registros", async () => {
  const { context } = await run("histórico 90 dias", "WORKOUT_ANALYSIS", src(ALL, { workoutPages: () => Promise.reject(new Error("db")) }));
  assertEquals(entry(context, "getWorkoutAnalytics").status, "failure");
});

Deno.test("Club/histórico sem palavra 'treino' (GENERAL) aciona o BAE", () => {
  assert(capabilitiesFor("GENERAL", "mostre meu histórico do club").includes("getWorkoutAnalytics"));
  assertEquals(capabilitiesFor("GENERAL", "oi, tudo bem?"), []);
  assertEquals(capabilitiesFor("RECIPE_GENERATION", "receita com histórico"), []);
});

Deno.test("amostra legada só-FREE não vai mais ao modelo", async () => {
  const { context } = await run("treinos dos últimos 90 dias");
  assert(!("recentFreeSessionsSample" in context) && !("workout" in context));
});

Deno.test("WHOOP: datas junto dos scores e lacuna de sincronização", () => {
  const snaps = [24, 25, 26, 27].map((d) => ({ sourceRecordId: `w${d}`, date: new Date(`2026-12-${d}T00:00:00Z`),
    recoveryScore: 60 + d, hrvRmssd: 50, restingHeartRateBpm: 55, strainScore: 10, sleepScore: 80, sleepDurationMinutes: 420 }));
  const h = whoopHistory({ start: new Date("2026-11-27T00:00:00Z"), end: new Date("2026-12-28T00:00:00Z") }, snaps);
  assertEquals(h.coverage.daysWithData, 4);
  assert(h.coverage.gap);
  assertEquals(h.coverage.firstDate, "2026-12-24");
  assertEquals(h.daily[0], { date: "2026-12-24", recoveryPercent: 84, sleepScorePercent: 80, sleepMinutes: 420, hrvMs: 50, restingHrBpm: 55, strain: 10 });
});

Deno.test("WHOOP provider: métricas canônicas intactas (equivalência) + history separado", async () => {
  const p = whoopProvider(() => Promise.resolve({ availability: "data", nextBeforeDate: null, snapshots: [
    { sourceRecordId: "a", date: new Date("2026-12-26T00:00:00Z"), recoveryScore: 70, hrvRmssd: 50, restingHeartRateBpm: 55, strainScore: 9, sleepScore: 81, sleepDurationMinutes: 400 },
  ] }));
  const r = await p.read({ start: new Date("2026-12-20T00:00:00Z"), end: new Date("2026-12-27T00:00:00Z") }, 30, 50);
  assertEquals(Object.keys(r.metrics).sort(), ["days", "metrics"]);
  assert(r.history);
});

Deno.test("correlação recuperação × treino: mesmo período e suficiência", () => {
  const mk = (dates: string[], daily: { date: string; recoveryPercent: number }[]) => ({ entries: [
    { capabilityId: "getWorkoutAnalytics", history: { sessionDates: dates.map((date) => ({ date })) } },
    { capabilityId: "getHealthRecoveryAnalytics", history: { whoop: { daily } } },
  ] });
  const few = withRecoveryTraining(mk(["2026-12-24"], [{ date: "2026-12-25", recoveryPercent: 50 }]));
  assertEquals(few.recoveryVsTraining.status, "insufficient");
  const days = Array.from({ length: 10 }, (_, i) => ({ date: `2026-12-${String(10 + i).padStart(2, "0")}`, recoveryPercent: i % 2 ? 40 : 80 }));
  const ok = withRecoveryTraining(mk(["2026-12-10", "2026-12-12", "2026-12-14", "2026-12-16", "2026-12-18"], days));
  assertEquals(ok.recoveryVsTraining.status, "ok");
  assertEquals(ok.recoveryVsTraining.avgRecoveryAfterTraining, 40);
});

Deno.test("nutrição: histórico indisponível em linguagem do usuário, sem zero", async () => {
  assert(!/firestore/i.test(NUTRITION_HISTORY_UNAVAILABLE));
  const { context } = await run("histórico nutricional das últimas semanas, dieta", "NUTRITION_ANALYSIS");
  const n = entry(context, "getNutritionAnalytics");
  assertEquals(n.status, "unavailable");
  assertEquals(n.metrics, {});
});
