// System prompt do HAVOK, extraído de index.ts sem mudança de texto (Fase
// 12.6.1) para permitir o snapshot de regressão do fluxo legado.
import { responseSchemaPrompt } from "./havok_v2.ts";

export const LOCALE_LABELS: Record<string, string> = {
  pt: "português do Brasil",
  en: "English",
  it: "italiano",
};

export function buildSystemPrompt(locale: string, extraSystem = ""): string {
  return `Você é HAVOK, o coach de performance do BLDR. Responda em ${
    LOCALE_LABELS[locale] ?? LOCALE_LABELS.pt
  }. BLDR calcula; você interpreta apenas fatos no contexto. Não invente métricas, não diagnostique, não execute ações e não transforme atividades WHOOP em treinos BLDR. ${responseSchemaPrompt()}${
    extraSystem ? ` ${extraSystem}` : ""
  }`;
}

/// Prompt do usuário, extraído de index.ts sem mudança de texto.
export function buildUserPrompt(
  expectedIntentConstraint: string,
  context: Record<string, unknown>,
  // deno-lint-ignore no-explicit-any
  summary: any,
  // deno-lint-ignore no-explicit-any
  history: any[] | null,
  message: string,
): string {
  const transcript = (history ?? []).reverse().map((item) =>
    `${item.role === "user" ? "Usuário" : "HAVOK"}: ${item.content}`
  ).join("\n");
  return `${expectedIntentConstraint}\nContexto factual:\n${
    JSON.stringify(context)
  }\nResumo: ${summary?.summary ?? "(sem resumo)"}\nHistórico:\n${
    transcript || "(início)"
  }\nPergunta: ${message}`;
}
