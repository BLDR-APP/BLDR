// Garmin Rev 2.5 — Garmin Provider do BAE (espelho de
// lib/features/analytics/domain/services/garmin_analytics_engine.dart) +
// AI Compliance Gate. Dentro da arquitetura existente: é um HealthProvider
// registrado em readers.ts; o AiToolRouter (tools.ts) e o agregador não mudam.
//
// Métricas Garmin ficam com nomes e significado Garmin (prefixo `garmin_`):
// nunca somadas nem equiparadas a WHOOP (Recovery ≠ Body Battery, Strain ≠
// estresse). Sem dado → ausente (nunca 0).
import { contains, type Period } from "./contracts.ts";
import type { HealthProvider, ProviderResult } from "./health.ts";

/// Um dia Garmin já normalizado (garmin_health_summaries agrupado por
/// calendar_date). Campos ausentes = sem dado.
export interface GarminDay {
  date: string; // YYYY-MM-DD (calendarDate da Garmin)
  restingHeartRateBpm?: number | null;
  sleepScore?: number | null;
  sleepDurationMinutes?: number | null;
  bodyBattery?: number | null;
  averageStressLevel?: number | null;
  maxStressLevel?: number | null;
  steps?: number | null;
}

export interface GarminActivity {
  startedAt: string; durationSeconds: number | null; distanceKm: number | null;
  averageHeartRate: number | null; activityType: string | null;
}

export const GARMIN_SERIES: [string, string, (d: GarminDay) => number | null | undefined][] = [
  ["garmin_resting_heart_rate", "bpm", (d) => d.restingHeartRateBpm],
  ["garmin_sleep_score", "score_0_100", (d) => d.sleepScore],
  ["garmin_sleep_duration", "minutes", (d) => d.sleepDurationMinutes],
  ["garmin_body_battery", "level_0_100", (d) => d.bodyBattery],
  ["garmin_average_stress", "level_0_100", (d) => d.averageStressLevel],
  ["garmin_max_stress", "level_0_100", (d) => d.maxStressLevel],
  ["garmin_steps", "steps", (d) => d.steps],
];

const r2 = (v: number) => Math.round(v * 100) / 100;

/// Estatística determinística de uma série cronológica. `trend` = média da
/// 2ª metade − média da 1ª metade (null com menos de 4 valores).
export function seriesStats(values: number[]) {
  if (values.length === 0) return { count: 0, average: null, min: null, max: null, trend: null };
  const avg = (xs: number[]) => xs.reduce((a, b) => a + b, 0) / xs.length;
  const half = Math.floor(values.length / 2);
  const trend = values.length >= 4 ? r2(avg(values.slice(values.length - half)) - avg(values.slice(0, half))) : null;
  return { count: values.length, average: r2(avg(values)), min: Math.min(...values), max: Math.max(...values), trend };
}

/// Correlação de Pearson entre duas métricas no mesmo dia (null com < 5 pares
/// ou variância zero). Determinística; sem interpretação clínica.
export function pearson(days: GarminDay[], a: (d: GarminDay) => number | null | undefined, b: (d: GarminDay) => number | null | undefined) {
  const pairs = days.map((d) => [a(d), b(d)]).filter((p): p is [number, number] => p[0] != null && p[1] != null);
  if (pairs.length < 5) return null;
  const mx = pairs.reduce((s, p) => s + p[0], 0) / pairs.length;
  const my = pairs.reduce((s, p) => s + p[1], 0) / pairs.length;
  let sxy = 0, sxx = 0, syy = 0;
  for (const [x, y] of pairs) { sxy += (x - mx) * (y - my); sxx += (x - mx) ** 2; syy += (y - my) ** 2; }
  if (sxx === 0 || syy === 0) return null;
  return { pairs: pairs.length, r: r2(sxy / Math.sqrt(sxx * syy)) };
}

const dayDate = (d: string) => new Date(`${d}T00:00:00Z`);

export function garminMetrics(range: Period, days: GarminDay[], activities: GarminActivity[]) {
  const inRange = days.filter((d) => contains(range, dayDate(d.date))).sort((x, y) => x.date.localeCompare(y.date));
  const metrics: Record<string, unknown> = {};
  for (const [key, unit, pick] of GARMIN_SERIES) {
    const values = inRange.map(pick).filter((v): v is number => typeof v === "number");
    metrics[key] = { unit, values, stats: seriesStats(values) };
  }
  const acts = activities.filter((a) => contains(range, new Date(a.startedAt)));
  const hr = acts.map((a) => a.averageHeartRate).filter((v): v is number => v != null);
  return {
    days: inRange.length,
    metrics,
    correlations: {
      sleep_score_vs_body_battery: pearson(inRange, (d) => d.sleepScore, (d) => d.bodyBattery),
      average_stress_vs_sleep_score: pearson(inRange, (d) => d.averageStressLevel, (d) => d.sleepScore),
    },
    activities: {
      count: acts.length,
      durationMinutes: r2(acts.reduce((s, a) => s + (a.durationSeconds ?? 0), 0) / 60),
      distanceKm: r2(acts.reduce((s, a) => s + (a.distanceKm ?? 0), 0)),
      averageHeartRate: hr.length ? r2(hr.reduce((a, b) => a + b, 0) / hr.length) : null,
      types: [...new Set(acts.map((a) => a.activityType).filter((t): t is string => !!t))].sort().slice(0, 8),
    },
  };
}

// ---------------------------------------------------------------------------
// AI Compliance Gate (fail-closed). Único ponto que decide se dados Garmin
// podem ir a um modelo de IA. Reutiliza o rollout gate do BAE (flag V3 +
// allowlist) — este gate é um requisito ADICIONAL, só para dados Garmin.
// ---------------------------------------------------------------------------

export const GARMIN_AI_PURPOSE = "havok_personalized_inference";
/// Provedor de IA efetivamente usado pelo HAVOK (askClaude → api.anthropic.com).
export const HAVOK_AI_PROVIDER = "anthropic";

export interface GarminConnection { status: string | null; permissions: string[] }
export interface GarminAiConsent { policy_version: string; revoked_at: string | null }

export type GarminGateReason =
  | "allowed" | "flag_off" | "contract_not_authorized" | "ai_provider_not_authorized"
  | "policy_version_missing" | "purpose_not_allowed" | "not_connected" | "connection_not_active"
  | "permissions_missing" | "consent_missing" | "consent_revoked" | "consent_outdated" | "read_failure";

export interface GarminGateInput {
  get: (k: string) => string | undefined;
  userId: string | null;
  purpose: string;
  aiProvider: string;
  connection: GarminConnection | null;
  consent: GarminAiConsent | null;
}

/// Ordem fixa; qualquer ausência → bloqueado. Flags:
/// - HAVOK_GARMIN_AI=true                (inferência Garmin no HAVOK)
/// - GARMIN_AI_CONTRACT_AUTHORIZED=true  (só após confirmação escrita da Garmin)
/// - GARMIN_AI_ALLOWED_PROVIDERS=anthropic (provedores avaliados; vazio = nenhum)
/// - GARMIN_AI_POLICY_VERSION=<versão publicada do AI Transparency Statement>
export function garminEnvGate(i: Omit<GarminGateInput, "connection" | "consent">): GarminGateReason | null {
  if (!i.userId) return "not_connected";
  if (i.get("HAVOK_GARMIN_AI") !== "true") return "flag_off";
  if (i.get("GARMIN_AI_CONTRACT_AUTHORIZED") !== "true") return "contract_not_authorized";
  const providers = (i.get("GARMIN_AI_ALLOWED_PROVIDERS") ?? "").split(",").map((s) => s.trim().toLowerCase()).filter(Boolean);
  if (!providers.includes(i.aiProvider)) return "ai_provider_not_authorized";
  if (!(i.get("GARMIN_AI_POLICY_VERSION") ?? "").trim()) return "policy_version_missing";
  if (i.purpose !== GARMIN_AI_PURPOSE) return "purpose_not_allowed";
  return null;
}

export function garminAiGate(i: GarminGateInput): GarminGateReason {
  const env = garminEnvGate(i);
  if (env) return env;
  const policy = (i.get("GARMIN_AI_POLICY_VERSION") ?? "").trim();
  if (!i.connection) return "not_connected";
  if (i.connection.status !== "connected") return "connection_not_active";
  if (!i.connection.permissions.some((p) => p === "HEALTH_EXPORT" || p === "ACTIVITY_EXPORT")) return "permissions_missing";
  if (!i.consent) return "consent_missing";
  if (i.consent.revoked_at != null) return "consent_revoked";
  if (i.consent.policy_version !== policy) return "consent_outdated";
  return "allowed";
}

export interface GarminReads {
  connection(): Promise<GarminConnection | null>;
  consent(): Promise<GarminAiConsent | null>;
  days(range: Period): Promise<GarminDay[]>;
  activities(range: Period): Promise<GarminActivity[]>;
}

/// Resultado observável do gate por requisição (telemetria sem dados).
export interface GarminGateTrace { reason: GarminGateReason | null }

/// Provider Garmin. Bloqueado pelo gate → `unavailable` (política, igual a
/// Apple Health): nenhum dado Garmin é lido nem enviado.
export function garminProvider(
  reads: GarminReads,
  gate: Omit<GarminGateInput, "connection" | "consent">,
  trace: GarminGateTrace = { reason: null },
): HealthProvider {
  return {
    id: "garmin", source: "garmin_health_summaries",
    async read(range): Promise<ProviderResult> {
      let reason: GarminGateReason;
      try {
        // Flags antes de qualquer leitura: com a flag desligada nada é lido.
        const pre = garminEnvGate(gate);
        if (pre) { trace.reason = pre; return { state: "unavailable", metrics: {} }; }
        const [connection, consent] = await Promise.all([reads.connection(), reads.consent()]);
        reason = garminAiGate({ ...gate, connection, consent });
      } catch (_) {
        reason = "read_failure";
      }
      trace.reason = reason;
      if (reason !== "allowed") return { state: "unavailable", metrics: {} };
      try {
        const [days, acts] = await Promise.all([reads.days(range), reads.activities(range)]);
        const m = garminMetrics(range, days, acts);
        const state = m.days === 0 && m.activities.count === 0 ? "empty" : "data";
        return { state, metrics: { attribution: "Garmin", ...m } };
      } catch (_) {
        return { state: "failure", metrics: { days: null, metrics: {} }, failure: "Não foi possível ler os dados Garmin." };
      }
    },
  };
}

/// Agrupa linhas de garmin_health_summaries por calendar_date.
// deno-lint-ignore no-explicit-any
export function garminDaysFromRows(rows: Record<string, any>[]): GarminDay[] {
  const byDate = new Map<string, GarminDay>();
  const n = (v: unknown) => typeof v === "number" && Number.isFinite(v) ? v : null;
  for (const row of rows) {
    const date = typeof row.calendar_date === "string" ? row.calendar_date : null;
    if (!date) continue;
    const d = byDate.get(date) ?? { date };
    const m = row.metrics ?? {};
    if (row.summary_type === "dailies") {
      d.restingHeartRateBpm = n(m.restingHeartRateInBeatsPerMinute);
      d.averageStressLevel = n(m.averageStressLevel);
      d.maxStressLevel = n(m.maxStressLevel);
      d.steps = n(m.steps);
    } else if (row.summary_type === "sleeps") {
      d.sleepScore = n(m.overallSleepScore);
      const s = n(m.sleepDurationInSeconds);
      d.sleepDurationMinutes = s == null ? null : Math.round(s / 60);
    } else if (row.summary_type === "stressDetails") {
      d.bodyBattery = n(m.bodyBattery?.value);
    }
    byDate.set(date, d);
  }
  return [...byDate.values()];
}

// ---------------------------------------------------------------------------
// Histórico após revogação (Rev 2.5.1). Respostas geradas com dados Garmin são
// gravadas com `garmin_derived = true` (migration 049). Elas continuam
// visíveis ao usuário (é a conversa dele), mas:
// - só voltam ao modelo quando o gate liberou Garmin NESTE turno;
// - nunca entram no resumo persistente da thread (que é reenviado sempre);
// - nunca geram memória (index.ts).
// ---------------------------------------------------------------------------
export interface HistoryRow { role?: unknown; content?: unknown; garmin_derived?: unknown }

/// Histórico que pode ir ao modelo neste turno, só com role/content.
export function historyForTurn(rows: HistoryRow[] | null, garminAllowed: boolean) {
  if (!rows) return rows;
  return rows
    .filter((r) => garminAllowed || r.garmin_derived !== true)
    .map((r) => ({ role: r.role, content: r.content }));
}

/// Linhas que podem compor o resumo persistente: nunca as derivadas de Garmin.
export function rowsForSummary(rows: HistoryRow[]) {
  return rows.filter((r) => r.garmin_derived !== true).map((r) => ({ role: r.role, content: r.content }));
}
