import { assert, assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import {
  composeGarminInsight, GARMIN_INTERNAL_MODEL_NOTE, GARMIN_INTERNAL_PURPOSE, garminInternalEnvGate, garminInternalGate,
} from "./garmin_internal.ts";
import { GARMIN_AI_PURPOSE, garminEnvGate, historyForTurn, rowsForSummary } from "./garmin.ts";

const env = (vars: Record<string, string>, extra: Partial<{ baeEnabled: boolean; internalUser: boolean; intent: string }> = {}) => ({
  get: (k: string) => vars[k], baeEnabled: true, internalUser: true, intent: "RECOVERY_ANALYSIS" as const, ...extra,
  // deno-lint-ignore no-explicit-any
} as any);
const ON = { HAVOK_GARMIN_INTERNAL: "true", GARMIN_INTERNAL_POLICY_VERSION: "2026-12-26" };
const conn = { status: "connected", permissions: ["HEALTH_EXPORT"] };
const consent = { policy_version: "2026-12-26", revoked_at: null };

Deno.test("gate interno: fail-closed em ordem", () => {
  assertEquals(garminInternalEnvGate(env({})), "flag_off");
  assertEquals(garminInternalEnvGate(env(ON, { baeEnabled: false })), "bae_off");
  assertEquals(garminInternalEnvGate(env(ON, { internalUser: false })), "scope_internal_only");
  assertEquals(garminInternalEnvGate(env({ ...ON, HAVOK_GARMIN_INTERNAL_SCOPE: "GLOBAL" }, { internalUser: false })), null);
  assertEquals(garminInternalEnvGate(env({ HAVOK_GARMIN_INTERNAL: "true" })), "policy_version_missing");
  assertEquals(garminInternalEnvGate(env(ON, { intent: "RECIPE_GENERATION" })), "intent_not_supported");
  assertEquals(garminInternalGate(env(ON), null, consent), "not_connected");
  assertEquals(garminInternalGate(env(ON), { status: "revoked", permissions: [] }, consent), "connection_not_active");
  assertEquals(garminInternalGate(env(ON), { status: "connected", permissions: [] }, consent), "permissions_missing");
  assertEquals(garminInternalGate(env(ON), conn, null), "consent_missing");
  assertEquals(garminInternalGate(env(ON), conn, { ...consent, revoked_at: "2026-12-26" }), "consent_revoked");
  assertEquals(garminInternalGate(env(ON), conn, { ...consent, policy_version: "old" }), "consent_outdated");
  assertEquals(garminInternalGate(env(ON), conn, consent), "allowed");
});

Deno.test("consentimento interno ≠ autorização de IA externa", () => {
  assert((GARMIN_INTERNAL_PURPOSE as string) !== GARMIN_AI_PURPOSE);
  // Flags internas ligadas não abrem o gate externo.
  const g = garminEnvGate({ get: (k) => (ON as Record<string, string>)[k], userId: "u", purpose: GARMIN_AI_PURPOSE, aiProvider: "anthropic" });
  assertEquals(g, "flag_off");
});

const day = (date: string, o: Record<string, number | null>) => ({ date, ...o });
const range = { start: new Date("2026-12-19T00:00:00Z"), end: new Date("2026-12-26T00:00:00Z") };

Deno.test("composição determinística: só dados presentes; zero ≠ ausente", () => {
  const days = [
    day("2026-12-20", { sleepScore: 80, bodyBattery: 60, steps: 0 }),
    day("2026-12-21", { sleepScore: 70, bodyBattery: 50, steps: 4000 }),
  ];
  const i = composeGarminInsight(range, days, [])!;
  assertEquals(i.source, "garmin");
  assertEquals(i.computedBy, "bldr_analytics");
  assertEquals(i.items.find((x) => x.key === "garmin_sleep_score")?.average, 75);
  assertEquals(i.items.find((x) => x.key === "garmin_steps")?.min, 0); // zero preservado
  assert(!i.items.some((x) => x.key === "garmin_resting_heart_rate")); // ausente → omitido
  assertEquals(i.activities, null);
  assert(i.items.every((x) => x.key.startsWith("garmin_"))); // nunca chave WHOOP
});

Deno.test("sem dados no período → nada exibido", () => {
  assertEquals(composeGarminInsight(range, [day("2026-11-01", { sleepScore: 80 })], []), null);
});

Deno.test("nota ao modelo não revela provedor nem números", () => {
  assert(!/garmin/i.test(GARMIN_INTERNAL_MODEL_NOTE));
  assert(!/\d/.test(GARMIN_INTERNAL_MODEL_NOTE));
});

Deno.test("isolamento: insight fica fora de content/histórico/resumo", async () => {
  const src = await Deno.readTextFile(new URL("../index.ts", import.meta.url));
  // histórico e resumo só selecionam role/content/garmin_derived
  assert(!/select\([^)]*response_data/.test(src));
  assert(src.includes("content: safe.message,"));
  // card: dados lidos depois da chamada ao modelo; resposta Garmin: o modelo
  // não é chamado (internalRaw substitui askClaude).
  assert(src.lastIndexOf("garminInternalReads.days(") > src.indexOf("await askClaude("));
  assert(src.includes("const rawResponse = internalRaw ?? await askClaude("));
  assert(!src.slice(0, src.indexOf("await askClaude(")).includes("composeGarminInsight("));
  // linhas com response_data não vazam via historyForTurn/rowsForSummary
  const rows = [{ role: "assistant", content: "ok", response_data: { garminInsight: { x: 1 } } }];
  // deno-lint-ignore no-explicit-any
  assertEquals(historyForTurn(rows as any, false), [{ role: "assistant", content: "ok" }]);
  // deno-lint-ignore no-explicit-any
  assertEquals(rowsForSummary(rows as any), [{ role: "assistant", content: "ok" }]);
  // log sem métricas
  assert(src.includes('console.log("havok garmin_internal", JSON.stringify({ requestId, reason: garminInternal, attached: garminInsight != null, answered: garminAnswered }))'));
});
