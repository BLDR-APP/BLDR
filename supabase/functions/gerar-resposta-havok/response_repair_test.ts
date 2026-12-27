import { assert, assertEquals, assertThrows } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { errorBody, parseModelJson, repairResponseV2, v2FailureField } from "./response_repair.ts";
import { normalizeOptionalResponseFields, validateResponseV2 } from "./havok_v2.ts";
import { filterMemoryProposals } from "./memory_policy.ts";

const base = { version: 2, intent: "RECOVERY_ANALYSIS", message: "Cansaço recorrente merece atenção.", insights: [], artifact: null, actions: [], followUpSuggestions: [], memoryCandidates: [] };
const ok = (raw: unknown, intent = "RECOVERY_ANALYSIS" as const) => {
  const n = normalizeOptionalResponseFields(raw);
  return validateResponseV2(repairResponseV2(n.response, intent).response, intent);
};

Deno.test("F2: intent vizinho não derruba a resposta (cenário do cansaço)", () => {
  assert(validateResponseV2({ ...base, intent: "GENERAL" }, "RECOVERY_ANALYSIS") === null); // antes: 422
  assertEquals(ok({ ...base, intent: "GENERAL" })?.intent, "RECOVERY_ANALYSIS");
});
Deno.test("F2: sugestão longa, 5 sugestões e ação malformada são descartadas, não a resposta", () => {
  const long = "x".repeat(130);
  const r = ok({ ...base, followUpSuggestions: ["a", long, "b", "c", "d"], actions: [{ type: "nope", label: "x", payload: {} }] });
  assertEquals(r?.followUpSuggestions, ["a", "b", "c", "d"]);
  assertEquals(r?.actions, []);
});
Deno.test("F2: intent inventado e mensagem vazia continuam inválidos", () => {
  assertEquals(ok({ ...base, intent: "HACK" }), null);
  assertEquals(ok({ ...base, message: "" }), null);
  assertEquals(v2FailureField({ ...base, message: "" }, "RECOVERY_ANALYSIS"), "message");
});
Deno.test("F2: JSON com texto em volta é recuperado; lixo falha com código", () => {
  assertEquals((parseModelJson('Aqui está:\n{"version":2}\nfim') as { version: number }).version, 2);
  assertThrows(() => parseModelJson("sem json"));
});
Deno.test("F2: cansaço/indisposição nunca vira memória permanente", () => {
  const m = "ultimamente estou cansado e sem vontade de treinar";
  const r = filterMemoryProposals([{ operation: "create", category: "context", key: "motivacao_baixa", value: "sem vontade de treinar", evidence: "sem vontade de treinar", kind: "temporary" }], m, "2026-12-26");
  assertEquals(r.accepted.length, 0);
});
Deno.test("F2: erro estruturado com requestId, sem conteúdo", () => {
  const b = JSON.parse(errorBody("invalid_model_response", "Resposta HAVOK inválida.", "req-1", "v2_response_validation"));
  assertEquals(b, { error: "Resposta HAVOK inválida.", code: "invalid_model_response", stage: "v2_response_validation", requestId: "req-1" });
});
