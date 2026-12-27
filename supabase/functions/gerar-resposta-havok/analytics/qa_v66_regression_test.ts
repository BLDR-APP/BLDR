// Regressões do QA físico v66 (2026-12-27). Fixtures SINTÉTICAS.
import { assert, assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { composeGarminAnswer, composeGarminStatus, detectGarminQuestion } from "./garmin_answer.ts";
import { garminInternalGate } from "./garmin_internal.ts";
import { garminReads } from "./readers.ts";
import { exerciseIdentity, workoutHistory, type CanonicalExercise, type CanonicalSession } from "./workout.ts";
import { historyForTurn } from "./garmin.ts";
import { ANALYTICS_PROMPT } from "./havok_v3.ts";
import { HAVOK_CONTEXT_POLICY } from "../context_policy.ts";

// ── Garmin ──────────────────────────────────────────────────────────────────
Deno.test("pergunta informal do QA é reconhecida como Garmin explícita", () => {
  const q = detectGarminQuestion("Garmin não há dados para você me informar né?")!;
  assert(q.explicit);
  assertEquals(q.topics, ["overview"]);
});

Deno.test("causa do QA: conexão lida pelo cliente de serviço (garmin_tokens sem SELECT p/ authenticated)", async () => {
  const calls: string[] = [];
  // deno-lint-ignore no-explicit-any
  const fake = (name: string, row: any, err: unknown = null): any => ({
    schema: () => fake(name, row, err),
    from: (t: string) => { calls.push(`${name}:${t}`); return fake(name, row, err); },
    select: () => fake(name, row, err), eq: () => fake(name, row, err),
    maybeSingle: () => Promise.resolve({ data: row, error: err }),
  });
  const user = fake("user", null, { code: "42501" }); // permission denied, como em produção
  const service = fake("service", { status: "connected", permissions: ["HEALTH_EXPORT"] });
  const r = garminReads(user, "u1", "havok_internal_analytics", service);
  assertEquals(await r.connection(), { status: "connected", permissions: ["HEALTH_EXPORT"] });
  assert(calls.includes("service:garmin_tokens") && !calls.includes("user:garmin_tokens"));
  // Sem cliente de serviço: falha → fail-closed (era o comportamento do QA).
  let failed = false;
  try { await garminReads(user, "u1", "havok_internal_analytics").connection(); } catch { failed = true; }
  assert(failed);
});

const env = { get: (k: string) => ({ HAVOK_GARMIN_INTERNAL: "true", GARMIN_INTERNAL_POLICY_VERSION: "2026-12-26" } as Record<string, string>)[k], baeEnabled: true, internalUser: true, intent: "GENERAL" as const, garminQuestion: true };
const conn = { status: "connected", permissions: ["HEALTH_EXPORT"] };

Deno.test("estados distintos: desconectada, sem consentimento, revogado, falha, rollout", () => {
  assertEquals(garminInternalGate(env, null, null), "not_connected");
  assertEquals(garminInternalGate(env, conn, null), "consent_missing");
  assertEquals(garminInternalGate(env, conn, { policy_version: "2026-12-26", revoked_at: "x" }), "consent_revoked");
  assertEquals(garminInternalGate(env, conn, { policy_version: "2026-12-26", revoked_at: null }), "allowed");
  const msgs = ["not_connected", "connection_not_active", "permissions_missing", "consent_missing", "consent_revoked", "consent_outdated", "read_failure", "flag_off"]
    .map((r) => composeGarminStatus(r)!);
  assertEquals(new Set(msgs.slice(0, 7)).size, 7); // cada estado tem sua explicação
  assert(msgs.every((m) => !/nesta fase/.test(m) && m.includes("sem IA externa")));
  assert(msgs[3].includes("Análises do HAVOK"));
});

Deno.test("consentimento + sem dados: reconhece a integração; com dados: números", () => {
  const q = detectGarminQuestion("Garmin não há dados para você me informar né?")!;
  const range = { start: new Date("2026-11-27T00:00:00Z"), end: new Date("2026-12-27T00:00:00Z") };
  const none = composeGarminAnswer({ question: q, range, days: [], activities: [], trainingDates: [], today: null });
  assert(none.message.includes("conectada") && none.message.includes("autorizadas"));
  const some = composeGarminAnswer({ question: q, range, days: [{ date: "2026-12-26", bodyBattery: 55, sleepScore: 70 }], activities: [], trainingDates: [], today: null });
  assert(some.message.includes("Body Battery: 55"));
});

Deno.test("histórico com resposta antiga 'indisponível' não decide: resposta Garmin é interna e o prompt não afirma indisponibilidade", async () => {
  assert(!/Garmin não estão disponíveis/.test(ANALYTICS_PROMPT));
  assert(ANALYTICS_PROMPT.includes("não afirme que a Garmin está indisponível"));
  const src = await Deno.readTextFile(new URL("../index.ts", import.meta.url));
  assert(src.includes("garminQuestion?.explicit && garminInternal !== \"allowed\""));
  assert(src.includes("const rawResponse = internalRaw ?? await askClaude("));
  // respostas Garmin gravadas garmin_derived nunca voltam ao modelo
  assertEquals(historyForTurn([{ role: "assistant", content: "Body Battery: 55", garmin_derived: true }], false), []);
});

// ── Progressão ──────────────────────────────────────────────────────────────
const ex = (o: Partial<CanonicalExercise>, kg: number): CanonicalExercise => ({
  internalExerciseId: null, exerciseDbId: null, templateExerciseId: null, primaryMuscleGroup: null,
  sets: [{ reps: 8, weightKg: kg, isCompleted: true, isSkipped: false }], ...o,
});
const sess = (id: string, source: "personal" | "bldrClub", day: string, exercises: CanonicalExercise[]): CanonicalSession => ({
  id: `${source}:${id}`, source, startedAt: new Date(day), completedAt: new Date(day), isCompleted: true, durationSeconds: 3600, exercises,
});
const range = { start: new Date("2026-06-01T00:00:00Z"), end: new Date("2026-12-27T00:00:00Z") };

Deno.test("identidade: id+nome; db id com nome resolvido; personalizado; sem nome → excluído", () => {
  assertEquals(exerciseIdentity(ex({ internalExerciseId: "a", name: "Supino reto" }, 1)), { key: "ex:a", name: "Supino reto" });
  assertEquals(exerciseIdentity(ex({ exerciseDbId: "0025", name: "Barbell Bench Press" }, 1)), { key: "db:0025", name: "Barbell Bench Press" });
  assertEquals(exerciseIdentity(ex({ freeName: "Remada no TRX" }, 1)), { key: "custom:remada no trx", name: "Remada no TRX" });
  assertEquals(exerciseIdentity(ex({ exerciseDbId: "0099" }, 1)), null); // id sem nome resolvível
  assertEquals(exerciseIdentity(ex({ freeName: "Exercício" }, 1)), null); // nome genérico
  assertEquals(exerciseIdentity(ex({ internalExerciseId: "b", name: "sem nome" }, 1)), null);
});

Deno.test("exercícios distintos sem nome NÃO viram um grupo 'sem nome'; FREE + CLUB do mesmo exercício somam", () => {
  const sessions = [
    sess("1", "personal", "2026-08-24T10:00:00Z", [ex({ exerciseDbId: "x1" }, 10), ex({ internalExerciseId: "s", name: "Supino reto" }, 60)]),
    sess("2", "bldrClub", "2026-09-10T10:00:00Z", [ex({ exerciseDbId: "x2" }, 15), ex({ internalExerciseId: "s", name: "Supino reto" }, 65)]),
    sess("3", "personal", "2026-11-17T10:00:00Z", [ex({ exerciseDbId: "x1" }, 8), ex({ internalExerciseId: "s", name: "Supino reto" }, 70)]),
  ];
  const h = workoutHistory(range, sessions);
  assertEquals(h.progression.length, 1);
  const p = h.progression[0];
  assertEquals(p.exercise, "Supino reto");
  assertEquals(p.sessions, 3);
  assertEquals([p.first.date, p.first.maxKg, p.last.date, p.last.maxKg], ["2026-08-24", 60, "2026-11-17", 70]);
  assert(!h.progression.some((x) => /sem nome/i.test(x.exercise)));
  assertEquals(h.progressionExcludedUnidentified, 3);
  assert(h.loadCriterion.includes("kg"));
});

// ── Nutrição ────────────────────────────────────────────────────────────────
Deno.test("nutrição sem refeições: '0 kcal registradas', nunca 'consumidas'", () => {
  assert(HAVOK_CONTEXT_POLICY.includes('"0 kcal registradas"'));
});
