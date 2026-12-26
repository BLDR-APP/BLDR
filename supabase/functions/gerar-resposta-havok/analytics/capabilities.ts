// Seleção de capacidades (12.4): determinística, a partir do intent já
// roteado pelo havok_v2.routeIntent + sinais adicionais da mensagem. Nunca
// usa LLM; perguntas sem dado analítico retornam [] e seguem o fluxo antigo.
import { TOOL_IDS } from "./contracts.ts";
import type { HavokIntent } from "../havok_v2.ts";

const BY_INTENT: Partial<Record<HavokIntent, string[]>> = {
  WORKOUT_ANALYSIS: [TOOL_IDS.workout],
  WORKOUT_RECOMMENDATION: [TOOL_IDS.workout, TOOL_IDS.healthRecovery],
  WORKOUT_GENERATION: [TOOL_IDS.workout, TOOL_IDS.healthRecovery],
  PROGRESS_ANALYSIS: [TOOL_IDS.progress, TOOL_IDS.workout],
  RECOVERY_ANALYSIS: [TOOL_IDS.healthRecovery, TOOL_IDS.workout],
  NUTRITION_ANALYSIS: [TOOL_IDS.nutrition],
  NUTRITION_RECOMMENDATION: [TOOL_IDS.nutrition],
  PLAN_ADJUSTMENT: [TOOL_IDS.workout, TOOL_IDS.healthRecovery],
};

const SIGNALS: [RegExp, string][] = [
  [/(treino|exercicio|supino|agachamento|volume|serie|frequencia)/, TOOL_IDS.workout],
  [/(evolucao|progresso|peso corporal|medida|cintura|gordura)/, TOOL_IDS.progress],
  [/(recuper|sono|dorm|hrv|strain|whoop|fadiga|garmin|estresse|stress|body battery)/, TOOL_IDS.healthRecovery],
  [/(historico (alimentar|nutricional)|ultimas semanas.*(dieta|calorias))/, TOOL_IDS.nutrition],
];

export function capabilitiesFor(intent: HavokIntent, message: string): string[] {
  const text = message.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
  const base = BY_INTENT[intent];
  if (!base) return []; // RECIPE_GENERATION, NUTRITION_PLAN_GENERATION, GENERAL… → fluxo antigo
  const out = new Set(base);
  for (const [re, cap] of SIGNALS) if (re.test(text)) out.add(cap);
  return [...out].slice(0, 4);
}

/// Período por intenção (um único período por pedido, como no BAE).
export function periodFor(intent: HavokIntent, now: Date) {
  const days = intent === "PROGRESS_ANALYSIS" ? 90 : 28;
  return { start: new Date(now.getTime() - days * 86400000), end: now };
}
