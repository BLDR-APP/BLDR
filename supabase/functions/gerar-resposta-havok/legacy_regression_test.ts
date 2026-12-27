// Regressão do HAVOK legado com HAVOK_ANALYTICS_V3 desligada (Fase 12.6.1).
// As funções `legacy*` abaixo são cópia literal do index.ts do commit 775f7f0
// (antes da Fase 12) e servem de snapshot determinístico.
import { assert, assertEquals, assertStrictEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { responseIntentConstraint, responseSchemaPrompt } from "./havok_v2.ts";
import { buildSystemPrompt, buildUserPrompt } from "./system_prompt.ts";
import { analyticsV3EnabledFor, parseAllowlist, prepareHavokContext } from "./analytics/havok_v3.ts";
import type { AnalyticsSources } from "./analytics/tools.ts";

// ── Snapshot (cópia literal do fluxo anterior) ──────────────────────────────
const labels: Record<string, string> = { pt: "português do Brasil", en: "English", it: "italiano" };
const legacySystem = (locale: string) =>
  `Você é HAVOK, o coach de performance do BLDR. Responda em ${
    labels[locale] ?? labels.pt
  }. BLDR calcula; você interpreta apenas fatos no contexto. Não invente métricas, não diagnostique, não execute ações e não transforme atividades WHOOP em treinos BLDR. ${responseSchemaPrompt()}`;
// deno-lint-ignore no-explicit-any
const legacyUser = (intent: any, context: unknown, summary: any, history: any, message: string) => {
  // deno-lint-ignore no-explicit-any
  const transcript = ((history as any[] | null) ?? []).reverse().map((item) =>
    `${item.role === "user" ? "Usuário" : "HAVOK"}: ${item.content}`
  ).join("\n");
  return `${responseIntentConstraint(intent)}\nContexto factual:\n${
    JSON.stringify(context)
  }\nResumo: ${summary?.summary ?? "(sem resumo)"}\nHistórico:\n${
    transcript || "(início)"
  }\nPergunta: ${message}`;
};

const LEGACY_CONTEXT = {
  domains: ["user", "workout", "progress", "whoop", "memory", "nutrition"],
  user: { name: "Ana", goals: { weekly: 4 } },
  nutrition: { targets: { calories: 2000 }, summary: { caloriesConsumed: 1500 } },
  workout: { recentSessions: [{ name: "Push A", completed_at: "2026-01-10T00:00:00Z" }] },
  workoutAnalytics: { sessions: 3, volumeKg: 4200, currentWeeklyPlan: [{ dia: 1 }] },
  progress: { measurements: [{ measurement_type: "weight", value: 80 }] },
  whoop: { freshness: "fresh", days: [] },
  whoopActivities: [{ provider: "whoop" }],
  memories: [{ category: "preference", memory_key: "horario", value: "manhã" }],
  device: { appleHealth: { steps: 1000 }, nutritionSummary: { caloriesConsumed: 1500 } },
};

// Fontes/cliente que falham ao primeiro uso: provam que nada novo é executado.
const explode = () => { throw new Error("ferramenta analítica executada com flag OFF"); };
const tripwire: AnalyticsSources = { workoutPages: explode, measurements: explode, healthProviders: [] };
const tripClient = new Proxy({}, { get: explode });
const USER = "11111111-2222-3333-4444-555555555555";

Deno.test("flag OFF: system prompt idêntico ao snapshot em todos os locales", () => {
  for (const l of ["pt", "en", "it", "es", ""]) assertStrictEquals(buildSystemPrompt(l), legacySystem(l));
  assertStrictEquals(buildSystemPrompt("pt", ""), legacySystem("pt"));
});

Deno.test("flag OFF: prompt do usuário idêntico ao snapshot", () => {
  const history = () => [{ role: "assistant", content: "Oi" }, { role: "user", content: "treino?" }];
  for (const intent of ["GENERAL", "WORKOUT_ANALYSIS", "NUTRITION_ANALYSIS"] as const) {
    for (const summary of [null, { summary: "resumo" }]) {
      assertStrictEquals(
        buildUserPrompt(responseIntentConstraint(intent), LEGACY_CONTEXT, summary, history(), "como foi?"),
        legacyUser(intent, LEGACY_CONTEXT, summary, history(), "como foi?"),
      );
    }
  }
  assertStrictEquals(
    buildUserPrompt(responseIntentConstraint("GENERAL"), {}, null, null, "oi"),
    legacyUser("GENERAL", {}, null, null, "oi"),
  );
});

Deno.test("flag OFF: contexto legado é o mesmo objeto, inalterado, sem ferramenta executada", async () => {
  const snapshot = structuredClone(LEGACY_CONTEXT);
  for (const intent of ["GENERAL", "WORKOUT_ANALYSIS", "RECOVERY_ANALYSIS", "PROGRESS_ANALYSIS", "NUTRITION_ANALYSIS"] as const) {
    const r = await prepareHavokContext({
      enabled: false, legacy: LEGACY_CONTEXT, client: tripClient, userId: USER, intent,
      message: "treino sono peso", sources: tripwire,
    });
    assertStrictEquals(r.context, LEGACY_CONTEXT);
    assertEquals(r.extraSystem, "");
    assertEquals(r.telemetry, null);
    assertEquals(r.garminUsed, false);
  }
  assertEquals(LEGACY_CONTEXT, snapshot); // memórias, Apple Health, nutrição etc. intocados
});

Deno.test("fluxo pós-modelo (validação V2, memória, ações, resumo) e havok_v2.ts sem alteração", async () => {
  const sha = async (t: string) =>
    Array.from(new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(t))))
      .map((b) => b.toString(16).padStart(2, "0")).join("");
  const index = await Deno.readTextFile(new URL("./index.ts", import.meta.url));
  // Garmin Rev 2.5: a ÚNICA mudança pós-modelo é o bloqueio de memória em
  // turnos com dados Garmin; com garminUsed=false é a chamada original.
  const garminGuard = [
    "    // Garmin Rev 2.5 (FRM-0952 §15.11 c/e): turno com dados Garmin não cria",
    "    // memória persistente — nada derivado de Garmin sobrevive à revogação.",
    "    await saveMemoryCandidates(client, user.id, garminUsed ? [] : safe.memoryCandidates);",
  ].join("\n");
  const raw = index.slice(index.indexOf('    stage = "v2_response_validation";'));
  assert(raw.includes(garminGuard));
  // Rev 2.5.1: marca garmin_derived na resposta (false fora de turnos Garmin).
  const derivedMark = "      garmin_derived: garminUsed,\n";
  assert(raw.includes(derivedMark));
  const tail = raw.replace(garminGuard, "    await saveMemoryCandidates(client, user.id, safe.memoryCandidates);")
    .replace(derivedMark, "");
  // Hashes do commit 775f7f0 (antes da Fase 12).
  assertEquals(await sha(tail), "5d3024ad740f9c5310ae4542da09bdc7bb9f1ad947ee34e91cf7d6577abba9a4");
  assertEquals(await sha(await Deno.readTextFile(new URL("./havok_v2.ts", import.meta.url))),
    "42c05934525a054828c7c073af186da1665fb4bfc99967fc95e49df7f5d45153");
});

// ── Rollout restrito ────────────────────────────────────────────────────────
const env = (m: Record<string, string>) => (k: string) => m[k];

Deno.test("rollout: OFF por padrão e allowlist vazia não ativa ninguém", () => {
  assertEquals(analyticsV3EnabledFor(env({}), USER), false);
  assertEquals(analyticsV3EnabledFor(env({ HAVOK_ANALYTICS_V3: "true" }), USER), false);
  assertEquals(analyticsV3EnabledFor(env({ HAVOK_ANALYTICS_V3: "true", HAVOK_ANALYTICS_V3_ALLOWLIST: "" }), USER), false);
});
Deno.test("rollout: flag OFF vence a allowlist (rollback imediato)", () => {
  for (const v of ["false", "1", "TRUE", "yes", ""]) {
    assertEquals(analyticsV3EnabledFor(env({ HAVOK_ANALYTICS_V3: v, HAVOK_ANALYTICS_V3_ALLOWLIST: USER }), USER), false);
  }
});
Deno.test("rollout: só usuário autenticado listado entra; demais ficam no legado", () => {
  const e = env({ HAVOK_ANALYTICS_V3: "true", HAVOK_ANALYTICS_V3_ALLOWLIST: ` ${USER.toUpperCase()} , lixo,*, ` });
  assertEquals(analyticsV3EnabledFor(e, USER), true);
  assertEquals(analyticsV3EnabledFor(e, "99999999-2222-3333-4444-555555555555"), false);
  assertEquals(analyticsV3EnabledFor(e, ""), false);
  assertEquals(analyticsV3EnabledFor(e, "*"), false);
  assertEquals([...parseAllowlist(`*,${USER},all`)], [USER]);
});
Deno.test("rollout: decisão no index.ts usa só env + user.id do auth.getUser", async () => {
  const index = await Deno.readTextFile(new URL("./index.ts", import.meta.url));
  assert(index.includes("const v3 = analyticsV3EnabledFor((k) => Deno.env.get(k), user.id);"));
  assert(index.includes("const { data: { user } } = await client.auth.getUser();"));
  assert(!/body\.[a-zA-Z]*(analytics|allowlist|v3)/i.test(index));
  assertEquals((index.match(/analyticsV3EnabledFor\(/g) ?? []).length, 1);
});
