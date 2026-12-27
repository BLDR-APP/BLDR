// Espelho de AiToolRouter + ai_analytics_tools.dart. Identidade SEMPRE do
// contexto autenticado do servidor; argumentos nunca carregam userId.
import {
  failureResult, inDays, LIMITS, type Period, periodJson, TOOL_IDS, type ToolArguments, type ToolResult,
  validation,
} from "./contracts.ts";
import { type CanonicalSession, lastSessionFact, readUntil, summarizeWorkouts, workoutHistory, type WorkoutPageReader } from "./workout.ts";
import { type Measurement, summarizeProgress } from "./progress.ts";
import { aggregateHealth, type HealthProvider, type ProviderResult } from "./health.ts";

export interface ExecutionContext { userId: string } // vem de auth.getUser, nunca do modelo/payload

export interface AnalyticsSources {
  workoutPages: WorkoutPageReader;
  /// Medidas no período, mais recentes primeiro, no máximo `limit` linhas.
  measurements(range: Period, limit: number): Promise<Measurement[]>;
  healthProviders: HealthProvider[];
  /// Última sessão concluída nos últimos 366 dias (fora do período pedido).
  latestSession?: () => Promise<CanonicalSession | null>;
}

const ALLOWED: Record<string, Set<string>> = {
  [TOOL_IDS.workout]: new Set(["start", "end", "comparePreviousPeriod", "pageSize", "maxPages"]),
  [TOOL_IDS.progress]: new Set(["start", "end", "limit"]),
  [TOOL_IDS.healthRecovery]: new Set(["start", "end", "pageSize", "maxPages"]),
  [TOOL_IDS.nutrition]: new Set(["start", "end"]),
};

const bounded = (v: unknown, max: number): number | null | -1 => {
  if (v == null) return null;
  if (typeof v !== "number" || !Number.isInteger(v) || v <= 0 || v > max) return -1;
  return v;
};

/// AiToolRouter._parseArguments.
export function parseArguments(toolId: string, raw: Record<string, unknown>): ToolArguments {
  const allowed = ALLOWED[toolId] ?? new Set<string>();
  if (Object.keys(raw).some((k) => !allowed.has(k))) throw validation("Argumentos de ferramenta inválidos.");
  const d = (v: unknown) => typeof v === "string" && !Number.isNaN(Date.parse(v)) ? new Date(v) : null;
  const start = d(raw.start), end = d(raw.end);
  if (!start || !end || end.getTime() <= start.getTime()) throw validation("Período de consulta inválido.");
  if (inDays(start, end) > LIMITS.maxIntervalDays) throw validation("Período de consulta excede o limite.");
  const pageSize = bounded(raw.pageSize, LIMITS.maxPageSize);
  const maxPages = bounded(raw.maxPages, LIMITS.maxPages);
  const limit = bounded(raw.limit, LIMITS.maxLimit);
  if (pageSize === -1 || maxPages === -1 || limit === -1) throw validation("Limite de consulta inválido.");
  if (raw.comparePreviousPeriod != null && typeof raw.comparePreviousPeriod !== "boolean") {
    throw validation("Argumentos de ferramenta inválidos.");
  }
  return {
    period: { start, end },
    comparePreviousPeriod: (raw.comparePreviousPeriod as boolean | undefined) ?? true,
    ...(pageSize ? { pageSize } : {}), ...(maxPages ? { maxPages } : {}), ...(limit ? { limit } : {}),
  };
}

async function workoutTool(src: AnalyticsSources, a: ToolArguments): Promise<ToolResult> {
  const id = TOOL_IDS.workout;
  try {
    const dur = a.period.end.getTime() - a.period.start.getTime();
    const from = new Date(a.period.start.getTime() - (a.comparePreviousPeriod ? dur : 0));
    const sessions = await readUntil(src.workoutPages, from, a.pageSize ?? 50, a.maxPages ?? 50);
    const s = summarizeWorkouts(a.period, sessions, a.comparePreviousPeriod);
    const history: Record<string, unknown> = workoutHistory(a.period, sessions);
    const limitations: string[] = [];
    // Período sem treinos ≠ sem histórico: busca a última sessão (até 366 dias).
    if (s.completedSessions === 0 && src.latestSession) {
      try {
        const last = await src.latestSession();
        history.lastCompletedSessionOverall = last ? lastSessionFact(last) : null;
      } catch (_) {
        limitations.push("Não foi possível consultar a última sessão fora do período.");
      }
    }
    return {
      toolId: id, status: s.completedSessions > 0 ? "success" : "empty", period: periodJson(a.period),
      sources: ["canonical_workout"], limitations,
      metrics: { ...s }, history,
    };
  } catch (e) { return failureResult(id, e, a.period); }
}

async function progressTool(src: AnalyticsSources, a: ToolArguments): Promise<ToolResult> {
  const id = TOOL_IDS.progress;
  try {
    const limit = a.limit ?? 50;
    // Mesma regra do BAE: atingir o limite indica possível truncamento, sem afirmá-lo.
    const rows = await src.measurements(a.period, limit);
    const possiblyTruncated = rows.length >= limit;
    const measurements = summarizeProgress(a.period, rows);
    return {
      toolId: id, status: Object.keys(measurements).length === 0 ? "empty" : "success",
      period: periodJson(a.period), sources: ["user_measurements"],
      limitations: possiblyTruncated ? [progressPossiblyTruncatedLimitation(limit)] : [],
      metrics: { completeness: possiblyTruncated ? "possibly_truncated" : "complete", measurements },
    };
  } catch (e) { return failureResult(id, e, a.period); }
}

/// Espelho de `progressPossiblyTruncatedLimitation` (ai_analytics_tools.dart).
export const progressPossiblyTruncatedLimitation = (limit: number) =>
  `Leitura atingiu o limite de ${limit} medições do período; pode haver registros mais antigos não incluídos.`;

async function healthTool(src: AnalyticsSources, a: ToolArguments): Promise<ToolResult> {
  const id = TOOL_IDS.healthRecovery;
  const results: Record<string, ProviderResult> = {};
  for (const p of src.healthProviders) results[p.id] = await p.read(a.period, a.pageSize ?? 30, a.maxPages ?? 50);
  const status = aggregateHealth(results);
  const limitations = Object.entries(results).filter(([, r]) => r.state === "unavailable")
    .map(([pid]) => `${pid}: indisponível nesta fase (não consultado).`);
  const failed = Object.entries(results).find(([, r]) => r.state === "failure");
  return {
    toolId: id, status, period: periodJson(a.period),
    sources: src.healthProviders.filter((p) => results[p.id].state !== "unavailable").map((p) => p.source),
    limitations,
    metrics: Object.fromEntries(Object.entries(results).map(([pid, r]) => [pid, { state: r.state, ...r.metrics }])),
    ...(Object.values(results).some((r) => r.history)
      ? { history: Object.fromEntries(Object.entries(results).filter(([, r]) => r.history).map(([pid, r]) => [pid, r.history!])) }
      : {}),
    ...(failed ? { failure: { code: "ValidationFailure", message: failed[1].failure ?? "Falha do provedor." } } : {}),
  };
}

/// Texto ao usuário (sem termos técnicos): só o resumo de hoje existe.
export const NUTRITION_HISTORY_UNAVAILABLE =
  "O BLDR ainda não guarda o histórico diário de nutrição no servidor; só o resumo de hoje, informado pelo app, está disponível.";

function nutritionTool(a: ToolArguments): ToolResult {
  return {
    toolId: TOOL_IDS.nutrition, status: "unavailable", period: periodJson(a.period), metrics: {},
    sources: ["nutrition_history_firestore"],
    limitations: [NUTRITION_HISTORY_UNAVAILABLE],
    failure: { code: "ValidationFailure", message: NUTRITION_HISTORY_UNAVAILABLE },
  };
}

/// AiToolRouter.execute.
export function executeTool(
  toolId: string, raw: Record<string, unknown>, ctx: ExecutionContext, src: AnalyticsSources, executionIndex: number,
): Promise<ToolResult> {
  const done = (r: ToolResult) => Promise.resolve(r);
  if (!ctx.userId?.trim()) return done(failureResult(toolId, Object.assign(validation("Usuário não autenticado."), { code: "AuthFailure" })));
  if (executionIndex < 0 || executionIndex >= LIMITS.maxExecutions) {
    return done(failureResult(toolId, validation("Limite de execuções de ferramentas atingido.")));
  }
  if (!ALLOWED[toolId]) return done(failureResult(toolId, validation("Ferramenta analítica desconhecida.")));
  let a: ToolArguments;
  try { a = parseArguments(toolId, raw); } catch (e) { return done(failureResult(toolId, e)); }
  switch (toolId) {
    case TOOL_IDS.workout: return workoutTool(src, a);
    case TOOL_IDS.progress: return progressTool(src, a);
    case TOOL_IDS.healthRecovery: return healthTool(src, a);
    default: return done(nutritionTool(a));
  }
}
