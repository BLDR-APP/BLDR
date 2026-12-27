// Garmin → BAE → HAVOK, processamento INTERNO (sem IA externa).
//
// Separado do AI Compliance Gate (`garminAiGate`, inferência por modelo
// externo, que continua bloqueado). Aqui o BAE calcula (`garminMetrics`, o
// mesmo motor com equivalência Dart/TS) e o servidor monta um resumo
// determinístico que vai ao app em `response_data.garminInsight`. Nada deste
// módulo entra em prompt, histórico, resumo, memória, sugestões ou logs:
// - o modelo só recebe uma nota genérica, sem nome de provedor nem números;
// - `content` (o que volta ao modelo como histórico) é só o texto do modelo;
// - histórico/resumo leem `role, content` (nunca `response_data`).
// Fail-closed: qualquer dúvida → nada é lido nem exibido.
import type { HavokIntent } from "../havok_v2.ts";
import { type GarminActivity, type GarminConnection, type GarminDay, garminMetrics } from "./garmin.ts";
import type { Period } from "./contracts.ts";

/// Finalidade própria (migration 050). Não autoriza envio a terceiros.
export const GARMIN_INTERNAL_PURPOSE = "havok_internal_analytics";

export type GarminInternalReason =
  | "allowed" | "flag_off" | "bae_off" | "scope_internal_only" | "policy_version_missing"
  | "intent_not_supported" | "not_connected" | "connection_not_active" | "permissions_missing"
  | "consent_missing" | "consent_revoked" | "consent_outdated" | "read_failure";

/// Intents em que o resumo Garmin é pertinente.
export const GARMIN_INTERNAL_INTENTS: readonly HavokIntent[] = ["RECOVERY_ANALYSIS", "PROGRESS_ANALYSIS", "WORKOUT_ANALYSIS"];

export interface GarminInternalEnv {
  get: (k: string) => string | undefined;
  /// Modo efetivo do BAE para o usuário (analyticsV3EnabledFor).
  baeEnabled: boolean;
  /// Usuário na allowlist interna do BAE.
  internalUser: boolean;
  intent: HavokIntent;
  /// Pergunta sobre dados de wearable (detectGarminQuestion): vale para qualquer intent.
  garminQuestion?: boolean;
}

/// Flags (todas obrigatórias):
/// - HAVOK_GARMIN_INTERNAL=true            kill switch próprio
/// - HAVOK_GARMIN_INTERNAL_SCOPE=GLOBAL    senão só a allowlist interna
///   (padrão INTERNAL até o aviso de 30 dias da Garmin, FRM-0952 §6.6)
/// - GARMIN_INTERNAL_POLICY_VERSION        versão do texto de consentimento
export function garminInternalEnvGate(e: GarminInternalEnv): GarminInternalReason | null {
  if (e.get("HAVOK_GARMIN_INTERNAL") !== "true") return "flag_off";
  if (!e.baeEnabled) return "bae_off";
  if (e.get("HAVOK_GARMIN_INTERNAL_SCOPE") !== "GLOBAL" && !e.internalUser) return "scope_internal_only";
  if (!(e.get("GARMIN_INTERNAL_POLICY_VERSION") ?? "").trim()) return "policy_version_missing";
  if (!e.garminQuestion && !GARMIN_INTERNAL_INTENTS.includes(e.intent)) return "intent_not_supported";
  return null;
}

export function garminInternalGate(
  e: GarminInternalEnv,
  connection: GarminConnection | null,
  consent: { policy_version: string; revoked_at: string | null } | null,
): GarminInternalReason {
  const env = garminInternalEnvGate(e);
  if (env) return env;
  if (!connection) return "not_connected";
  if (connection.status !== "connected") return "connection_not_active";
  if (!connection.permissions.some((p) => p === "HEALTH_EXPORT" || p === "ACTIVITY_EXPORT")) return "permissions_missing";
  if (!consent) return "consent_missing";
  if (consent.revoked_at != null) return "consent_revoked";
  if (consent.policy_version !== (e.get("GARMIN_INTERNAL_POLICY_VERSION") ?? "").trim()) return "consent_outdated";
  return "allowed";
}

/// Nota ao modelo quando o resumo interno será exibido: sem provedor, sem números.
export const GARMIN_INTERNAL_MODEL_NOTE =
  "O app exibirá separadamente, abaixo da sua resposta, um resumo calculado internamente a partir de um dispositivo conectado. Você não tem acesso a esses dados: não cite números de dispositivo, não diga que o usuário não tem wearable e não comente o resumo.";

export interface GarminInsightItem { key: string; unit: string; average: number; min: number; max: number; days: number; trend: number | null }
export interface GarminInsight {
  version: 1;
  source: "garmin";
  attribution: "Garmin";
  computedBy: "bldr_analytics";
  periodDays: number;
  /// Dias com algum dado no período (0 = sem dados; ≠ valor zero).
  daysWithData: number;
  items: GarminInsightItem[];
  activities: { count: number; durationMinutes: number; distanceKm: number; averageHeartRate: number | null } | null;
  /// Correlações descritivas (|r| ≥ 0,5, ≥ 5 pares). Nunca causalidade.
  correlations: { key: string; r: number; pairs: number }[];
}

const ORDER = ["garmin_sleep_score", "garmin_sleep_duration", "garmin_body_battery", "garmin_resting_heart_rate", "garmin_average_stress", "garmin_steps"];

/// Composição determinística a partir do resultado do BAE. Sem texto livre:
/// o app localiza rótulos pelas chaves.
export function composeGarminInsight(range: Period, days: GarminDay[], activities: GarminActivity[]): GarminInsight | null {
  const m = garminMetrics(range, days, activities);
  const periodDays = Math.round((range.end.getTime() - range.start.getTime()) / 86400000);
  const items: GarminInsightItem[] = [];
  for (const key of ORDER) {
    // deno-lint-ignore no-explicit-any
    const s = (m.metrics[key] as any)?.stats;
    if (!s || s.count === 0) continue;
    items.push({ key, unit: (m.metrics[key] as { unit: string }).unit, average: s.average, min: s.min, max: s.max, days: s.count, trend: s.trend });
  }
  const correlations = Object.entries(m.correlations)
    .filter(([, c]) => c != null && Math.abs((c as { r: number }).r) >= 0.5)
    .map(([key, c]) => ({ key, r: (c as { r: number }).r, pairs: (c as { pairs: number }).pairs }));
  const acts = m.activities.count > 0
    ? { count: m.activities.count, durationMinutes: m.activities.durationMinutes, distanceKm: m.activities.distanceKm, averageHeartRate: m.activities.averageHeartRate }
    : null;
  if (!items.length && !acts) return null; // sem dados → nada exibido
  return { version: 1, source: "garmin", attribution: "Garmin", computedBy: "bldr_analytics", periodDays, daysWithData: m.days, items, activities: acts, correlations };
}
