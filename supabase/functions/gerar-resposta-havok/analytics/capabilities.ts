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
  [/(treino|exercicio|supino|agachamento|volume|serie|frequencia|sessao|sessoes|historico|\bclub\b|\bfree\b|carga)/, TOOL_IDS.workout],
  [/(evolucao|progresso|peso corporal|medida|cintura|gordura)/, TOOL_IDS.progress],
  [/(recuper|sono|dorm|hrv|strain|whoop|fadiga|garmin|estresse|stress|body battery)/, TOOL_IDS.healthRecovery],
  [/(historico (alimentar|nutricional)|ultimas semanas.*(dieta|calorias))/, TOOL_IDS.nutrition],
];

export function capabilitiesFor(intent: HavokIntent, message: string): string[] {
  const text = message.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
  const base = BY_INTENT[intent];
  // GENERAL com sinal analítico explícito (ex.: "histórico do Club") usa o BAE;
  // geração de receita/plano alimentar segue o fluxo antigo.
  if (!base && intent !== "GENERAL") return [];
  const out = new Set(base ?? []);
  for (const [re, cap] of SIGNALS) if (re.test(text)) out.add(cap);
  return [...out].slice(0, 4);
}

/// Período pedido na mensagem ("últimos 90 dias", "6 meses", "este ano",
/// "último treino"), limitado a 366 dias (LIMITS.maxIntervalDays). null =
/// não especificado.
export function requestedDays(message: string): number | null {
  const t = message.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
  const clamp = (n: number) => Math.min(Math.max(Math.round(n), 1), 366);
  const m = t.match(/(\d{1,3})\s*(dias?|semanas?|mes(es)?|anos?)\b/);
  if (m) {
    const n = Number(m[1]), u = m[2];
    return clamp(u.startsWith("dia") ? n : u.startsWith("semana") ? n * 7 : u.startsWith("mes") ? n * 30 : n * 366);
  }
  if (/\b(um|ultimo|este|esse) ano\b|12 meses|desde sempre|todo (o )?historico|ultima sessao|ultimo treino|quando (foi|treinei)/.test(t)) return 366;
  if (/semestre|seis meses/.test(t)) return 180;
  if (/trimestre|tres meses/.test(t)) return 90;
  if (/(ultimo|este|esse) mes\b|\bum mes\b/.test(t)) return 30;
  if (/(ultima|esta|essa) semana|\buma semana\b/.test(t)) return 7;
  if (/\bontem\b/.test(t)) return 2;
  return null;
}

/// Período por pedido: o que o usuário pediu; senão o padrão por intenção.
export function periodFor(intent: HavokIntent, now: Date, message = "") {
  const days = requestedDays(message) ?? (intent === "PROGRESS_ANALYSIS" ? 90 : 28);
  return { start: new Date(now.getTime() - days * 86400000), end: now };
}
