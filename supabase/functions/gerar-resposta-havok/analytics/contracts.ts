// Contratos analíticos do HAVOK (Fase 12, Opção C).
//
// ESPELHO de lib/features/analytics/domain/entities/ai_tool_contracts.dart,
// havok_context.dart e dos limites de ai_tool_router.dart / havok_context_engine.dart.
// O BAE em Dart é a REFERÊNCIA. Qualquer mudança de regra deve ser feita nos
// dois lados e coberta pelas fixtures em test/fixtures/analytics_equivalence/
// (ver docs/redesign/ADR_HAVOK_ANALYTICS_V3.md §Sincronização).

export type ToolStatus = "success" | "empty" | "partial" | "unavailable" | "failure";

export const TOOL_IDS = {
  workout: "getWorkoutAnalytics",
  progress: "getProgressAnalytics",
  healthRecovery: "getHealthRecoveryAnalytics",
  nutrition: "getNutritionAnalytics",
} as const;
export type ToolId = typeof TOOL_IDS[keyof typeof TOOL_IDS];

/// Limites de AiToolRouter / HavokContextPlanner / HavokContextPolicies.
export const LIMITS = {
  maxIntervalDays: 366,
  maxPageSize: 100,
  maxPages: 50,
  maxLimit: 100,
  maxExecutions: 8,
  maxCapabilities: 4,
  maxSerializedBytes: 24000,
} as const;

export interface Period { start: Date; end: Date }

export interface ToolArguments {
  period: Period;
  comparePreviousPeriod: boolean;
  pageSize?: number;
  maxPages?: number;
  limit?: number;
}

export interface ToolFailure { code: string; message: string }

export interface ToolResult {
  toolId: string;
  status: ToolStatus;
  period?: { start: string; end: string };
  metrics: Record<string, unknown>;
  sources: string[];
  limitations: string[];
  failure?: ToolFailure;
  /// Fatos adicionais (datas, origem, última sessão). Fora de `metrics`, que
  /// segue equivalente ao BAE Dart.
  history?: Record<string, unknown>;
}

export const periodJson = (p: Period) => ({
  start: p.start.toISOString(),
  end: p.end.toISOString(),
});

export class AnalyticsFailure extends Error {
  constructor(readonly code: string, message: string) { super(message); }
}
export const validation = (m: string) => new AnalyticsFailure("ValidationFailure", m);
export const server = (m: string) => new AnalyticsFailure("ServerFailure", m);

export function failureResult(toolId: string, e: unknown, period?: Period): ToolResult {
  const f = e instanceof AnalyticsFailure
    ? { code: e.code, message: e.message }
    : { code: "UnexpectedFailure", message: "Falha inesperada na consulta analítica." };
  return {
    toolId, status: "failure", metrics: {}, sources: [], limitations: [],
    ...(period ? { period: periodJson(period) } : {}), failure: f,
  };
}

const MS_DAY = 86400000;
/// Dart Duration.inDays: dias inteiros (trunca).
export const inDays = (start: Date, end: Date) => Math.trunc((end.getTime() - start.getTime()) / MS_DAY);
export const contains = (p: Period, at: Date) => at.getTime() >= p.start.getTime() && at.getTime() < p.end.getTime();
