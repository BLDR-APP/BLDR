import { assert, assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import { composeGarminAnswer, detectGarminQuestion, readiness } from "./garmin_answer.ts";
import { historyForTurn, rowsForSummary } from "./garmin.ts";
import { garminInternalEnvGate } from "./garmin_internal.ts";

// Fixtures SINTÉTICAS (só teste).
const end = new Date("2026-12-27T00:00:00Z");
const range = (n: number) => ({ start: new Date(end.getTime() - n * 86400000), end });
const days = Array.from({ length: 30 }, (_, i) => {
  const d = new Date(end.getTime() - (30 - i) * 86400000).toISOString().slice(0, 10);
  return { date: d, sleepScore: 60 + (i % 10) * 3, sleepDurationMinutes: 400 + i, bodyBattery: 40 + (i % 10) * 5, averageStressLevel: 30 + (i % 4) * 5, restingHeartRateBpm: 52, steps: i === 0 ? 0 : 8000 };
});
const acts = [{ startedAt: "2026-12-20T10:00:00Z", durationSeconds: 3600, distanceKm: 10, averageHeartRate: 150, activityType: "RUNNING" }];

Deno.test("perguntas do prompt são detectadas com tópico e período", () => {
  const q = (s: string) => detectGarminQuestion(s)!;
  assertEquals(q("Como está minha recuperação segundo a Garmin?").topics, ["recovery"]);
  assert(q("Como está minha recuperação segundo a Garmin?").explicit);
  assertEquals(q("Analise meu sono nos últimos 30 dias").periodDays, 30);
  assertEquals(q("Como evoluiu minha Body Battery?").topics, ["body_battery"]);
  assertEquals(q("Compare meu estresse com minha frequência de treinamento").topics, ["stress_vs_training"]);
  assertEquals(q("Analise minhas atividades dos últimos 90 dias").periodDays, 90);
  assert(q("Com base na minha recuperação, como devo organizar meu treino de hoje?").topics.includes("training_today"));
  assertEquals(detectGarminQuestion("monte um treino de peito"), null);
});

Deno.test("respostas usam o BAE: números reais do período, zero ≠ ausente, sem HRV inventado", () => {
  const q = detectGarminQuestion("Analise meu sono nos últimos 30 dias e minha HRV")!;
  const a = composeGarminAnswer({ question: q, range: range(30), days, activities: acts, trainingDates: [], today: null });
  assert(a.message.includes("Sleep Score médio"));
  assert(a.message.includes("não recebe HRV da Garmin"));
  assert(a.message.includes("sem IA externa"));
  const steps = composeGarminAnswer({ question: detectGarminQuestion("meus passos garmin")!, range: range(30), days, activities: [], trainingDates: [], today: null });
  assert(steps.message.includes("de 0 a 8000"));
});

Deno.test("estresse × treino é associação descritiva", () => {
  const train = days.filter((_, i) => i % 2 === 0).map((d) => d.date);
  const a = composeGarminAnswer({ question: detectGarminQuestion("Compare meu estresse com minha frequência de treinamento")!, range: range(30), days, activities: [], trainingDates: train, today: null });
  assert(a.message.includes("Dias com treino no BLDR"));
});

Deno.test("treino de hoje: regra interna por faixas, usa o plano", () => {
  assertEquals(readiness(80, 85), "high");
  assertEquals(readiness(55, 80), "moderate");
  assertEquals(readiness(30, 80), "low");
  assertEquals(readiness(null, null), "unknown");
  const a = composeGarminAnswer({ question: detectGarminQuestion("Com base na minha recuperação garmin, como devo organizar meu treino de hoje?")!, range: range(7), days, activities: [], trainingDates: [], today: { status: "planned", templateName: "Push A" } });
  assert(a.message.includes("Push A"));
});

Deno.test("sem dados Garmin: diz que não há dados, não inventa", () => {
  const a = composeGarminAnswer({ question: detectGarminQuestion("Como evoluiu minha Body Battery?")!, range: range(30), days: [], activities: [], trainingDates: [], today: null });
  // QA v66: reconhece a integração conectada/autorizada e explica a ausência.
  assert(a.message.startsWith("Sua Garmin está conectada e as análises no HAVOK estão autorizadas"));
  assert(!/\d{2,}/.test(a.message.replace(/30 dias/, "")));
});

Deno.test("pergunta Garmin libera o gate em qualquer intent; sem ela, só intents de análise", () => {
  const env = { get: (k: string) => ({ HAVOK_GARMIN_INTERNAL: "true", GARMIN_INTERNAL_POLICY_VERSION: "2026-12-26" } as Record<string, string>)[k], baeEnabled: true, internalUser: true };
  assertEquals(garminInternalEnvGate({ ...env, intent: "GENERAL", garminQuestion: true }), null);
  assertEquals(garminInternalEnvGate({ ...env, intent: "GENERAL" }), "intent_not_supported");
});

Deno.test("isolamento: resposta Garmin não chama o modelo, não volta ao histórico/resumo nem forma memória", async () => {
  const src = await Deno.readTextFile(new URL("../index.ts", import.meta.url));
  assert(src.includes("const rawResponse = internalRaw ?? await askClaude("));
  assert(src.includes("garmin_derived: garminUsed || garminAnswered,"));
  assert(src.includes("garminUsed || garminAnswered || !memoryFormationEnabled"));
  const rows = [{ role: "user", content: "Analise meu sono" }, { role: "assistant", content: "Sleep Score médio 72", garmin_derived: true }];
  assertEquals(historyForTurn(rows, false), [{ role: "user", content: "Analise meu sono" }]);
  assertEquals(rowsForSummary(rows), [{ role: "user", content: "Analise meu sono" }]);
});
