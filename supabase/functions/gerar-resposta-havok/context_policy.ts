import { MEMORY_PROMPT } from "./memory_policy.ts";

// HAVOK QA 01 — contexto temporal, cobertura de treinos, precedência e
// capacidades reais. Vale para o fluxo legado e para a V3 (é aplicado ao
// contexto legado ANTES de prepareHavokContext). Não calcula métricas novas:
// só rotula fatos que o backend já lê, para o modelo não tirar conclusões
// erradas (ex.: "nunca treinou" a partir de uma janela de 28 dias).

const WEEKDAYS_PT = [
  "segunda-feira",
  "terça-feira",
  "quarta-feira",
  "quinta-feira",
  "sexta-feira",
  "sábado",
  "domingo",
];
const SHORT = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

export const DEFAULT_TIMEZONE = "America/Sao_Paulo";

export type TemporalContext = {
  localDate: string; // YYYY-MM-DD no fuso do usuário
  localTime: string; // HH:MM no fuso do usuário
  weekday: string; // nome em pt-BR
  weekdayIndex: number; // 1 = segunda … 7 = domingo (mesmo dia_semana do plano)
  timezone: string;
  utcNow: string;
};

/** Data/dia da semana LOCAIS do usuário; fuso inválido cai no padrão. */
export function temporalContext(now: Date, timeZone: string | null | undefined): TemporalContext {
  const tz = typeof timeZone === "string" && timeZone ? timeZone : DEFAULT_TIMEZONE;
  let parts: Record<string, string>;
  try {
    parts = Object.fromEntries(
      new Intl.DateTimeFormat("en-CA", {
        timeZone: tz,
        year: "numeric",
        month: "2-digit",
        day: "2-digit",
        weekday: "short",
        hour: "2-digit",
        minute: "2-digit",
        hourCycle: "h23",
      }).formatToParts(now).map((p) => [p.type, p.value]),
    );
  } catch {
    return temporalContext(now, DEFAULT_TIMEZONE);
  }
  const index = SHORT.indexOf(parts.weekday);
  return {
    localDate: `${parts.year}-${parts.month}-${parts.day}`,
    localTime: `${parts.hour}:${parts.minute}`,
    weekday: WEEKDAYS_PT[index],
    weekdayIndex: index + 1,
    timezone: tz,
    utcNow: now.toISOString(),
  };
}

// deno-lint-ignore no-explicit-any
type Row = Record<string, any>;

/** Estado de hoje no plano semanal ativo (recorrente + ajuste da semana). */
export function todayPlan(plan: Row[] | null, weekdayIndex: number) {
  if (plan == null) return { status: "unavailable" as const };
  if (plan.length === 0) return { status: "no_plan" as const };
  const row = plan.find((r) => Number(r.dia_semana) === weekdayIndex);
  if (!row) return { status: "not_scheduled" as const };
  const tipo = String(row.tipo ?? "").toLowerCase();
  const rest = /descanso|rest|off/.test(tipo) || (!row.template_id && !row.template_name);
  return rest
    ? { status: "rest" as const, tipo: row.tipo ?? null }
    : { status: "planned" as const, tipo: row.tipo ?? null, templateName: row.template_name ?? null };
}

/** Resumo do plano ativo: dias de treino e de descanso pelo próprio plano. */
export function planSummary(plan: Row[] | null) {
  if (!plan) return null;
  const training: string[] = [];
  const rest: string[] = [];
  for (const r of plan) {
    const day = WEEKDAYS_PT[Number(r.dia_semana) - 1];
    if (!day) continue;
    todayPlan([r], Number(r.dia_semana)).status === "planned" ? training.push(day) : rest.push(day);
  }
  return { trainingDays: training, restDays: rest, sessionsPerWeek: training.length };
}

/**
 * Cobertura dos treinos lidos: diferencia "sem registro na janela", "falha
 * de leitura" e "histórico existe fora da janela". O legado só lê treinos
 * FREE (`user_workouts`); os do Club (`club_user_workouts`) entram aqui só
 * como data do último concluído, para o modelo não afirmar ausência.
 */
export function workoutCoverage(
  sessions: Row[] | null,
  lastFree: string | null | undefined,
  lastClub: string | null | undefined,
  lookupFailed: boolean,
) {
  const status = sessions == null
    ? "query_failed"
    : sessions.length > 0
    ? "ok"
    : lastFree || lastClub
    ? "none_in_window_history_exists"
    : lookupFailed
    ? "none_in_window_history_unknown"
    : "no_records";
  return {
    windowDays: 28,
    status,
    sessionsInWindow: sessions?.length ?? null,
    sourcesInWindow: ["user_workouts (treinos livres/FREE)"],
    clubWorkoutsInWindow: "não incluídos nesta janela",
    lastCompletedFreeAt: lastFree ?? null,
    lastCompletedClubAt: lastClub ?? null,
  };
}

/** Preferências declaradas no onboarding, rotuladas como tal. */
export function profilePreferences(goals: Row | null | undefined) {
  if (!goals || typeof goals !== "object") return null;
  const pick = (k: string) => goals[k] ?? null;
  return {
    source: "onboarding (preferência declarada; pode estar desatualizada)",
    workoutFrequencyDays: pick("workout_frequency_days") ?? pick("workout_frequency"),
    restDays: pick("rest_days"),
    injuries: pick("injuries"),
    injuryOptions: pick("injury_options"),
    injuryOtherText: pick("injury_other_text"),
  };
}

/** Bloco adicionado ao contexto factual em TODO turno. */
export function contextGuide(opts: {
  temporal: TemporalContext;
  plan: Row[] | null;
  goals: Row | null | undefined;
  memories: unknown;
}) {
  const memories = Array.isArray(opts.memories) ? opts.memories : null;
  return {
    now: opts.temporal,
    today: todayPlan(opts.plan, opts.temporal.weekdayIndex),
    activeWeeklyPlan: planSummary(opts.plan),
    profilePreferences: profilePreferences(opts.goals),
    memoryStatus: memories == null
      ? "unavailable"
      : memories.length === 0
      ? "none_saved_yet"
      : "available",
  };
}

/** Instruções de sistema (fluxo legado e V3). */
export const HAVOK_CONTEXT_POLICY = `Contexto temporal: use contextGuide.now (data, dia da semana e hora LOCAIS do usuário, no fuso indicado). Nunca pergunte que dia é hoje e nunca use sua data de treinamento como referência. "Hoje" no plano = contextGuide.today.
Precedência (quando fontes divergirem, siga esta ordem e diga qual fonte usou, sem apresentar as duas como verdade): 1) o que o usuário disse nesta conversa; 2) plano semanal ativo (contextGuide.activeWeeklyPlan/today) para dias de treino e descanso desta semana; 3) memórias persistentes (memories); 4) preferências do onboarding (contextGuide.profilePreferences), que são declarações antigas e podem estar desatualizadas; histórico de execução (workout/workoutAnalytics) é o que aconteceu, não o que está planejado. Se o plano e o onboarding divergirem, use o plano e, se útil, aponte a diferença uma vez.
Treinos: workoutAnalytics cobre só os últimos 28 dias de treinos livres; veja workout.coverage. Nunca conclua que o usuário nunca treinou: se coverage.status for none_in_window_history_exists, diga que não há treinos nos últimos 28 dias e cite o último registro; query_failed = dado indisponível agora, não ausência; treinos do Club podem não estar na janela.
Suas capacidades reais: você vê o histórico desta conversa e um resumo dela; memórias persistentes salvas pelo BLDR (memories; contextGuide.memoryStatus none_saved_yet = ainda nenhuma salva); dados do perfil e do onboarding (objetivos, limitações/lesões declaradas); plano, treinos e dados de wearables quando presentes no contexto. Não diga que cada sessão começa do zero nem que não tem acesso a nada; se a memória estiver vazia ou indisponível, diga isso com precisão e não afirme lembrar do que não está no contexto. Ao citar uma limitação (ex.: lesão), diga que veio do perfil/onboarding.
Não se reapresente a cada resposta e não repita perguntas já respondidas no histórico.
Estilo do HAVOK: coach de performance premium, natural, direto e profissional. Comece pela resposta, sem introduções genéricas ("Ótima pergunta", "Claro!"). Prefira parágrafos curtos conversacionais; use lista só quando houver passos ou itens realmente paralelos. Negrito só no que importa. Ajuste o tamanho à pergunta: pergunta simples, resposta curta. Evite travessões como recurso de estilo e encerramentos motivacionais genéricos. Não repita dados do perfil sem necessidade. Formatação: Markdown simples (negrito, itálico, listas, títulos curtos); sem tabelas, HTML, imagens ou links externos.
Cards de insight: title curto em português (até 3 palavras, sem termos técnicos ou em inglês); value só o número com a unidade (ex.: "45 sessões", "72%", "7h12"); period curto (ex.: "180 dias"); explicações ficam na mensagem, nunca no card. Cite cada limitação uma vez só.
Nutrição sem refeições registradas: diga "0 kcal registradas" (nunca "consumidas"); ausência de registro não prova que a pessoa não comeu.`;

/** Junta a política fixa ao prompt extra da V3 (vazio no legado). */
export function systemExtras(extraSystem: string): string {
  const base = `${HAVOK_CONTEXT_POLICY}\n${MEMORY_PROMPT}`;
  return extraSystem ? `${base} ${extraSystem}` : base;
}
