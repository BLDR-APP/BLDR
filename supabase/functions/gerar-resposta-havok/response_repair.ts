// HAVOK — confiabilidade do processamento (F2). Correções SEGURAS antes da
// validação V2: nada inventa conteúdo; só descarta/ajusta campos acessórios
// para que um detalhe (sugestão longa, intent vizinho, ação malformada) não
// derrube uma resposta conversacional válida. A validação V2 continua igual.
import { HAVOK_ACTIONS, HAVOK_INTENTS, type HavokIntent } from "./havok_v2.ts";

/** JSON do modelo: remove cercas e, se preciso, recorta o primeiro objeto. */
export function parseModelJson(text: string): unknown {
  const clean = text.replace(/```json/gi, "").replace(/```/g, "").trim();
  try {
    return JSON.parse(clean);
  } catch {
    const start = clean.indexOf("{");
    const end = clean.lastIndexOf("}");
    if (start >= 0 && end > start) return JSON.parse(clean.slice(start, end + 1));
    throw new Error("model_json_unparseable");
  }
}

export type Repair = "version" | "intent" | "follow_ups" | "actions" | "artifact_dropped";

// deno-lint-ignore no-explicit-any
type Row = Record<string, any>;

export function repairResponseV2(raw: unknown, expected: HavokIntent): { response: unknown; repairs: Repair[] } {
  if (raw == null || typeof raw !== "object" || Array.isArray(raw)) return { response: raw, repairs: [] };
  const row: Row = { ...(raw as Row) };
  const repairs: Repair[] = [];
  if (row.version == null) { row.version = 2; repairs.push("version"); }
  // Intent vizinho válido: o servidor é quem decide o intent (routeIntent).
  if (typeof row.intent === "string" && row.intent !== expected && HAVOK_INTENTS.includes(row.intent as HavokIntent)) {
    row.intent = expected;
    repairs.push("intent");
  } else if (row.intent == null) {
    row.intent = expected;
    repairs.push("intent");
  }
  if (row.followUpSuggestions != null) {
    const list = Array.isArray(row.followUpSuggestions) ? row.followUpSuggestions : [];
    const kept = list.filter((s: unknown) => typeof s === "string" && s.trim() && s.trim().length <= 120)
      .map((s: string) => s.trim()).slice(0, 4);
    if (!Array.isArray(row.followUpSuggestions) || kept.length !== list.length) repairs.push("follow_ups");
    row.followUpSuggestions = kept;
  }
  if (row.actions != null) {
    const list = Array.isArray(row.actions) ? row.actions : [];
    const kept = list.filter((a: Row) =>
      a && typeof a === "object" && typeof a.type === "string" && (HAVOK_ACTIONS as readonly string[]).includes(a.type) &&
      typeof a.label === "string" && a.label.trim() && a.label.trim().length <= 80 &&
      a.payload && typeof a.payload === "object" && !Array.isArray(a.payload)
    ).slice(0, 3);
    if (!Array.isArray(row.actions) || kept.length !== list.length) repairs.push("actions");
    row.actions = kept;
  }
  return { response: row, repairs };
}

/** Primeiro campo que reprova (só o nome — nunca o conteúdo). */
export function v2FailureField(raw: unknown, expected: HavokIntent): string {
  if (raw == null || typeof raw !== "object" || Array.isArray(raw)) return "not_object";
  const r = raw as Row;
  if (r.version !== 2) return "version";
  if (r.intent !== expected) return "intent";
  if (typeof r.message !== "string" || !r.message.trim() || r.message.length > 5000) return "message";
  if (r.artifact != null) return "artifact";
  if (!Array.isArray(r.insights ?? []) || (r.insights ?? []).length > 4) return "insights";
  if (!Array.isArray(r.memoryCandidates ?? [])) return "memoryCandidates";
  return "unknown";
}

/** Erro estruturado para o app (sem detalhes internos) + id do request. */
export function errorBody(code: string, message: string, requestId: string, stage: string) {
  return JSON.stringify({ error: message, code, stage, requestId });
}
