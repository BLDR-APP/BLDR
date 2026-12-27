// Espelho de HavokContextPlanner/Provider/Policies/Builder + saneamento de
// texto não confiável (nomes, grupos musculares) antes de chegar ao prompt.
import { inDays, LIMITS, type Period, periodJson, TOOL_IDS, type ToolResult, type ToolStatus } from "./contracts.ts";
import { type AnalyticsSources, type ExecutionContext, executeTool } from "./tools.ts";

const SENSITIVE = new Set(["token", "credential", "password", "authorization", "userid", "user_id"]);
const KNOWN = new Set<string>(Object.values(TOOL_IDS));
const MAX_TEXT = 80;

/// Texto vindo do banco é DADO: sem quebras/controle, sem marcadores de
/// instrução, tamanho limitado. (A instrução do prompt reforça isso; a
/// delimitação JSON sozinha não é tratada como proteção suficiente.)
export function sanitizeText(s: string): string {
  return s.normalize("NFKC")
    // deno-lint-ignore no-control-regex
    .replace(/[\u0000-\u001f\u007f-\u009f\u200b-\u200f\u2028\u2029]/g, " ")
    .replace(/[<>`{}]/g, "")
    .replace(/\s+/g, " ").trim().slice(0, MAX_TEXT);
}

function sanitize(v: unknown): unknown {
  if (typeof v === "string") return sanitizeText(v);
  if (Array.isArray(v)) return v.map(sanitize);
  if (v && typeof v === "object") {
    return Object.fromEntries(Object.entries(v as Record<string, unknown>)
      .filter(([k]) => !SENSITIVE.has(k.toLowerCase()))
      .map(([k, x]) => [sanitizeText(k), sanitize(x)]));
  }
  if (typeof v === "number" && !Number.isFinite(v)) return null;
  return v;
}

export interface ContextRequest {
  capabilityIds: string[]; period: Period; comparePreviousPeriod?: boolean;
  pageSize?: number; maxPages?: number; limit?: number;
}

export interface ContextEntry {
  capabilityId: string; status: ToolStatus; metrics: Record<string, unknown>;
  sources: string[]; limitations: string[]; failure?: { code: string; message: string };
  history?: Record<string, unknown>;
}
export interface ContextResult {
  status: ToolStatus; period: { start: string; end: string }; entries: ContextEntry[]; limitations: string[];
}

export function plan(req: ContextRequest): string[] {
  const caps = [...new Set(req.capabilityIds)].sort();
  if (caps.length === 0 || caps.length > LIMITS.maxCapabilities) throw new Error("Capacidades inválidas.");
  if (caps.some((c) => !KNOWN.has(c))) throw new Error("Capacidade analítica desconhecida.");
  return caps;
}

export function validateRequest(req: ContextRequest, ctx: ExecutionContext) {
  if (!ctx.userId?.trim()) throw new Error("Usuário não autenticado.");
  if (req.period.end.getTime() <= req.period.start.getTime()) throw new Error("Período de consulta inválido.");
  if (inDays(req.period.start, req.period.end) > LIMITS.maxIntervalDays) throw new Error("Período de consulta excede o limite.");
}

function argumentsFor(id: string, req: ContextRequest): Record<string, unknown> {
  const base: Record<string, unknown> = { start: req.period.start.toISOString(), end: req.period.end.toISOString() };
  if (id === TOOL_IDS.workout) {
    base.comparePreviousPeriod = req.comparePreviousPeriod ?? true;
    if (req.pageSize != null) base.pageSize = req.pageSize;
    if (req.maxPages != null) base.maxPages = req.maxPages;
  }
  if (id === TOOL_IDS.progress && req.limit != null) base.limit = req.limit;
  if (id === TOOL_IDS.healthRecovery) {
    if (req.pageSize != null) base.pageSize = req.pageSize;
    if (req.maxPages != null) base.maxPages = req.maxPages;
  }
  return base;
}

/// HavokContextBuilder._aggregate.
export function aggregate(statuses: ToolStatus[]): ToolStatus {
  if (statuses.every((s) => s === "failure")) return "failure";
  if (statuses.some((s) => s === "partial" || s === "failure")) return "partial";
  if (statuses.every((s) => s === "unavailable")) return "unavailable";
  if (statuses.some((s) => s === "unavailable")) return "partial";
  if (statuses.some((s) => s === "success")) return "success";
  return "empty";
}

export function buildFrom(period: Period, results: ToolResult[]): ContextResult {
  const entries = [...results].sort((a, b) => a.toolId.localeCompare(b.toolId)).map((r) => ({
    capabilityId: r.toolId, status: r.status,
    metrics: sanitize(r.metrics) as Record<string, unknown>,
    sources: r.sources, limitations: r.limitations.map(sanitizeText),
    ...(r.history ? { history: sanitize(r.history) as Record<string, unknown> } : {}),
    ...(r.failure ? { failure: { code: r.failure.code, message: sanitizeText(r.failure.message) } } : {}),
  }));
  const out: ContextResult = { status: aggregate(entries.map((e) => e.status)), period: periodJson(period), entries, limitations: [] };
  if (new TextEncoder().encode(JSON.stringify(out)).length > LIMITS.maxSerializedBytes) {
    throw new Error("Contexto analítico excede o limite.");
  }
  return out;
}

/// HavokContextEngine.build — execução sequencial, sempre via executeTool.
export async function buildContext(req: ContextRequest, ctx: ExecutionContext, src: AnalyticsSources): Promise<ContextResult> {
  validateRequest(req, ctx);
  const caps = plan(req);
  const results: ToolResult[] = [];
  for (let i = 0; i < caps.length; i++) results.push(await executeTool(caps[i], argumentsFor(caps[i], req), ctx, src, i));
  return buildFrom(req.period, results);
}
