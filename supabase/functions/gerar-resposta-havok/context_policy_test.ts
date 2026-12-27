import { assert, assertEquals } from "https://deno.land/std@0.168.0/testing/asserts.ts";
import {
  contextGuide,
  HAVOK_CONTEXT_POLICY,
  planSummary,
  profilePreferences,
  systemExtras,
  temporalContext,
  todayPlan,
  workoutCoverage,
} from "./context_policy.ts";

Deno.test("tempo: UTC já é sábado, mas em São Paulo ainda é sexta à noite", () => {
  const t = temporalContext(new Date("2026-12-26T01:30:00Z"), "America/Sao_Paulo");
  assertEquals(t.localDate, "2026-12-25");
  assertEquals(t.weekday, "sexta-feira");
  assertEquals(t.weekdayIndex, 5);
  assertEquals(t.localTime, "22:30");
  assertEquals(t.utcNow, "2026-12-26T01:30:00.000Z");
});
Deno.test("tempo: fuso inválido ou ausente cai no padrão", () => {
  assertEquals(temporalContext(new Date("2026-12-26T15:00:00Z"), "Not/AZone").timezone, "America/Sao_Paulo");
  assertEquals(temporalContext(new Date("2026-12-26T15:00:00Z"), null).weekday, "sábado");
  assertEquals(temporalContext(new Date("2026-12-28T12:00:00Z"), "Europe/Rome").weekdayIndex, 1);
});

const plan = [
  { dia_semana: 1, template_id: "a", template_name: "Push A", tipo: "treino" },
  { dia_semana: 2, template_id: null, template_name: null, tipo: "descanso" },
  { dia_semana: 3, template_id: "b", template_name: "Pull", tipo: "treino" },
  { dia_semana: 5, template_id: "c", template_name: "Legs", tipo: "treino" },
];
Deno.test("plano: hoje planejado, descanso, não agendado, sem plano, indisponível", () => {
  assertEquals(todayPlan(plan, 1), { status: "planned", tipo: "treino", templateName: "Push A" });
  assertEquals(todayPlan(plan, 2).status, "rest");
  assertEquals(todayPlan(plan, 4).status, "not_scheduled");
  assertEquals(todayPlan([], 1).status, "no_plan");
  assertEquals(todayPlan(null, 1).status, "unavailable");
});
Deno.test("plano: terça nunca é treino e descanso ao mesmo tempo", () => {
  const s = planSummary(plan)!;
  assertEquals(s.sessionsPerWeek, 3);
  assert(s.restDays.includes("terça-feira"));
  assert(!s.trainingDays.includes("terça-feira"));
});

Deno.test("treinos: 0 na janela com histórico antigo ≠ nunca treinou", () => {
  assertEquals(workoutCoverage([], "2026-11-19T02:59:20Z", "2026-09-08T17:01:33Z", false).status, "none_in_window_history_exists");
  assertEquals(workoutCoverage(null, null, null, false).status, "query_failed");
  assertEquals(workoutCoverage([], null, null, false).status, "no_records");
  assertEquals(workoutCoverage([{ id: 1 }], null, null, false).status, "ok");
  assertEquals(workoutCoverage([], null, null, true).status, "none_in_window_history_unknown");
});

Deno.test("perfil: preferências do onboarding rotuladas como declaração antiga", () => {
  const p = profilePreferences({ workout_frequency_days: 6, rest_days: ["tuesday"], injuries: ["tornozelo"] })!;
  assertEquals(p.workoutFrequencyDays, 6);
  assertEquals(p.injuries, ["tornozelo"]);
  assert(p.source.includes("onboarding"));
  assertEquals(profilePreferences(null), null);
});

Deno.test("memória: status distingue vazia, indisponível e disponível", () => {
  const t = temporalContext(new Date("2026-12-26T15:00:00Z"), null);
  assertEquals(contextGuide({ temporal: t, plan, goals: null, memories: [] }).memoryStatus, "none_saved_yet");
  assertEquals(contextGuide({ temporal: t, plan, goals: null, memories: undefined }).memoryStatus, "unavailable");
  assertEquals(contextGuide({ temporal: t, plan, goals: null, memories: [{ k: 1 }] }).memoryStatus, "available");
  assertEquals(contextGuide({ temporal: t, plan, goals: null, memories: [] }).today.status, "not_scheduled");
});

Deno.test("política: capacidades reais, precedência e data; anexada à V3", () => {
  for (const s of ["Nunca pergunte que dia é hoje", "Precedência", "Nunca conclua que o usuário nunca treinou", "Não diga que cada sessão começa do zero", "Não se reapresente"]) {
    assert(HAVOK_CONTEXT_POLICY.includes(s), s);
  }
  assert(systemExtras("").startsWith(HAVOK_CONTEXT_POLICY));
  assert(systemExtras("").includes("Memória persistente"));
  assert(systemExtras("V3").endsWith(" V3"));
});

Deno.test("index.ts: guia em todo turno, cobertura de treinos e política no sistema", async () => {
  const src = await Deno.readTextFile(new URL("./index.ts", import.meta.url));
  assert(src.includes("context.contextGuide = contextGuide({"));
  assert(src.includes('coverage: workoutCoverage(sessions, lastFree, lastClub, false)'));
  assert(src.includes("systemExtras(extraSystem)"));
  assert(src.includes('lastCompleted(client, "club_user_workouts", userId)'));
});

Deno.test("F5: estilo do HAVOK no sistema (legado e V3)", () => {
  for (const s of ["Comece pela resposta", "Negrito só no que importa", "sem tabelas, HTML"]) assert(HAVOK_CONTEXT_POLICY.includes(s), s);
  assert(systemExtras("V3").includes("Estilo do HAVOK"));
});
