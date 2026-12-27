// Garmin → BAE → HAVOK: respostas CONTEXTUAIS compostas internamente.
//
// Quando a pergunta é sobre dados Garmin e o gate interno libera, o HAVOK
// responde sem chamar o modelo externo: o BAE (`garminMetrics` + leitores de
// treino) calcula e este módulo compõe o texto em Markdown, com regras
// determinísticas documentadas. A mensagem é gravada com
// `garmin_derived = true`, então nunca volta ao modelo (histórico/resumo) e
// não gera memória. O texto se identifica como cálculo do BLDR.
import { type GarminActivity, type GarminDay, garminMetrics, pearson, seriesStats } from "./garmin.ts";
import type { Period } from "./contracts.ts";

export type GarminTopic = "recovery" | "sleep" | "body_battery" | "stress" | "heart_rate" | "hrv" | "activities" | "steps" | "training_today" | "stress_vs_training" | "nutrition" | "overview";

const fold = (s: string) => s.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");

export interface GarminQuestion { explicit: boolean; topics: GarminTopic[]; periodDays: number }

/// Detecta pergunta sobre dados de wearable. `explicit` = cita Garmin ou uma
/// métrica exclusiva da Garmin (Body Battery). Sem tópico → null.
export function detectGarminQuestion(message: string): GarminQuestion | null {
  const m = fold(message);
  const explicit = /\bgarmin\b|body ?battery/.test(m);
  const topics: GarminTopic[] = [];
  const add = (t: GarminTopic, re: RegExp) => { if (re.test(m)) topics.push(t); };
  add("body_battery", /body ?battery|bateria/);
  add("sleep", /\bsono\b|dormi|sleep|\bsleep score/);
  add("hrv", /\bhrv\b|variabilidade/);
  add("heart_rate", /frequencia cardiaca|\bfc\b|batimento|heart rate|\bbpm\b/);
  add("steps", /\bpassos\b|\bsteps\b/);
  add("activities", /atividade|corrida|correr|pedal|caminhada|activit/);
  const training = /\btrein|\bworkout|\btraining/.test(m);
  const stress = /estresse|stress/.test(m);
  if (stress && training && /compar|relac|correl|versus|\bvs\b|com minha/.test(m)) topics.push("stress_vs_training");
  else if (stress) topics.push("stress");
  if (/aliment|nutri|dieta|calori|refei/.test(m) && (topics.length || explicit)) topics.push("nutrition");
  if (training && /hoje|organiz|devo|intensidade|planej/.test(m) && /recupera|garmin|battery|sono|cansad|pronto/.test(m)) topics.push("training_today");
  else if (/recupera/.test(m)) topics.push("recovery");
  if (!topics.length && explicit) topics.push("overview");
  if (!topics.length) return null;
  const n = m.match(/(\d{1,3})\s*(dias|days)/);
  const periodDays = n ? Math.min(Math.max(Number(n[1]), 1), 180)
    : /\bano\b|12 meses/.test(m) ? 180
    : /tres meses|3 meses|trimestre/.test(m) ? 90
    : /\bmes\b|month/.test(m) ? 30
    : /semana|week/.test(m) ? 7
    : topics.includes("training_today") || topics.includes("recovery") ? 7 : 30;
  return { explicit, topics, periodDays };
}

const r0 = (v: number) => Math.round(v);
const r1 = (v: number) => Math.round(v * 10) / 10;
const hm = (min: number) => `${Math.floor(min / 60)}h${String(Math.round(min % 60)).padStart(2, "0")}`;
const latest = (days: GarminDay[], pick: (d: GarminDay) => number | null | undefined) => {
  for (let i = days.length - 1; i >= 0; i--) { const v = pick(days[i]); if (typeof v === "number") return { v, date: days[i].date }; }
  return null;
};
const trendWord = (t: number | null, unit = "") => t == null ? "" : Math.abs(t) < 0.5 ? " (estável)" : t > 0 ? ` (subindo ${r1(t)}${unit})` : ` (caindo ${r1(-t)}${unit})`;
const br = (d: string) => `${d.slice(8, 10)}/${d.slice(5, 7)}`;

export interface GarminAnswerInput {
  question: GarminQuestion;
  range: Period;
  days: GarminDay[];
  activities: GarminActivity[];
  /// Datas (YYYY-MM-DD) com treino concluído no BLDR (FREE + Club).
  trainingDates: string[];
  today: { status: string; tipo?: string | null; templateName?: string | null } | null;
}

/// Regra interna de prontidão (documentada em GARMIN_HAVOK_INTERNAL.md §7):
/// usa só Body Battery e Sleep Score do último dia disponível. Não é
/// diagnóstico e não equivale ao Recovery da WHOOP.
export function readiness(bodyBattery: number | null, sleepScore: number | null): "high" | "moderate" | "low" | "unknown" {
  if (bodyBattery == null && sleepScore == null) return "unknown";
  const bb = bodyBattery ?? 100, ss = sleepScore ?? 100;
  if (bb < 40 || ss < 50) return "low";
  if (bb < 70 || ss < 70) return "moderate";
  return "high";
}

export function composeGarminAnswer(i: GarminAnswerInput): { message: string; followUps: string[] } {
  const m = garminMetrics(i.range, i.days, i.activities);
  const inRange = i.days.filter((d) => m.days > 0 && d.date >= i.range.start.toISOString().slice(0, 10) && d.date < i.range.end.toISOString().slice(0, 10)).sort((a, b) => a.date.localeCompare(b.date));
  // deno-lint-ignore no-explicit-any
  const st = (k: string) => (m.metrics[k] as any).stats as { count: number; average: number | null; min: number | null; max: number | null; trend: number | null };
  const P = i.question.periodDays;
  const out: string[] = [];
  const has = (k: string) => st(k).count > 0;
  const noData = m.days === 0 && m.activities.count === 0;
  if (noData) {
    out.push(`Sua Garmin está conectada e as análises no HAVOK estão autorizadas, mas ainda não chegou nenhum dado sincronizado nos últimos ${P} dias. Os dados aparecem depois que o relógio sincronizar com o app Garmin Connect; o histórico anterior à conexão não é enviado pela Garmin. Assim que chegarem sono, Body Battery ou atividades, consigo analisar com números.`);
  }
  const topics = new Set(i.question.topics);
  const section = (title: string, lines: string[]) => { if (lines.length) out.push(`**${title}**\n${lines.join("\n")}`); };
  const bbL = latest(inRange, (d) => d.bodyBattery), ssL = latest(inRange, (d) => d.sleepScore);

  if (!noData && (topics.has("recovery") || topics.has("training_today") || topics.has("overview"))) {
    const lines: string[] = [];
    if (bbL) lines.push(`- Body Battery: ${r0(bbL.v)} em ${br(bbL.date)} (média ${r0(st("garmin_body_battery").average!)} no período)`);
    if (ssL) lines.push(`- Sleep Score: ${r0(ssL.v)} em ${br(ssL.date)} (média ${r0(st("garmin_sleep_score").average!)})`);
    const rhr = latest(inRange, (d) => d.restingHeartRateBpm);
    if (rhr) lines.push(`- FC de repouso: ${r0(rhr.v)} bpm (média ${r0(st("garmin_resting_heart_rate").average!)} bpm)`);
    const sl = latest(inRange, (d) => d.averageStressLevel);
    if (sl) lines.push(`- Estresse médio: ${r0(sl.v)} (média ${r0(st("garmin_average_stress").average!)})`);
    section("Recuperação pelos dados Garmin", lines);
  }
  if (!noData && topics.has("training_today")) {
    const r = readiness(bbL?.v ?? null, ssL?.v ?? null);
    const plan = i.today?.status === "planned" ? `o treino planejado${i.today.templateName ? ` (${i.today.templateName})` : ""}` : i.today?.status === "rest" ? "o dia de descanso do seu plano" : "o treino de hoje";
    const rec = r === "high" ? `Sinais bons: siga ${plan} na intensidade normal.`
      : r === "moderate" ? `Sinais intermediários: mantenha ${plan}, mas segure a intensidade (deixe 2 a 3 repetições na reserva) e corte uma série nos exercícios mais pesados.`
      : r === "low" ? `Sinais baixos: troque ${plan} por algo leve (mobilidade, cardio fácil) ou descanse, e retome a carga quando a Body Battery e o sono voltarem a subir.`
      : "Não há Body Battery nem Sleep Score recentes para orientar a intensidade de hoje.";
    out.push(`**Como organizar hoje**\n${rec}`);
  }
  if (!noData && topics.has("sleep")) {
    const s = st("garmin_sleep_score"), d = st("garmin_sleep_duration");
    const lines: string[] = [];
    if (s.count) lines.push(`- Sleep Score médio: ${r0(s.average!)} (mín. ${s.min}, máx. ${s.max}, ${s.count} noites)${trendWord(s.trend)}`);
    if (d.count) lines.push(`- Duração média: ${hm(d.average!)} (de ${hm(d.min!)} a ${hm(d.max!)})${d.trend != null && Math.abs(d.trend) >= 5 ? trendWord(d.trend, " min") : ""}`);
    if (s.count) {
      const worst = inRange.filter((x) => x.sleepScore != null).sort((a, b) => a.sleepScore! - b.sleepScore!)[0];
      if (worst) lines.push(`- Pior noite: ${br(worst.date)} (${worst.sleepScore})`);
    }
    section(`Sono, últimos ${P} dias`, lines.length ? lines : ["Sem registros de sono da Garmin no período."]);
  }
  if (!noData && topics.has("body_battery")) {
    const b = st("garmin_body_battery");
    section(`Body Battery, últimos ${P} dias`, b.count
      ? [`- Média ${r0(b.average!)}, de ${b.min} a ${b.max} (${b.count} dias)${trendWord(b.trend)}`]
      : ["Sem registros de Body Battery no período."]);
  }
  if (!noData && (topics.has("stress") || topics.has("stress_vs_training"))) {
    const s = st("garmin_average_stress");
    const lines = s.count ? [`- Estresse médio ${r0(s.average!)} (de ${s.min} a ${s.max})${trendWord(s.trend)}`] : ["Sem registros de estresse no período."];
    if (topics.has("stress_vs_training") && s.count) {
      const set = new Set(i.trainingDates);
      const on = inRange.filter((d) => set.has(d.date) && d.averageStressLevel != null).map((d) => d.averageStressLevel!);
      const off = inRange.filter((d) => !set.has(d.date) && d.averageStressLevel != null).map((d) => d.averageStressLevel!);
      if (on.length >= 3 && off.length >= 3) {
        const a = seriesStats(on).average!, b = seriesStats(off).average!;
        lines.push(`- Dias com treino no BLDR: estresse médio ${r0(a)} (${on.length} dias); sem treino: ${r0(b)} (${off.length} dias).`);
        lines.push(Math.abs(a - b) < 3 ? "- Diferença pequena: o treino não aparece associado ao seu estresse no período." : `- O estresse foi ${a > b ? "maior" : "menor"} nos dias de treino. É uma associação no período, não prova de causa.`);
      } else lines.push("- Poucos dias para comparar com e sem treino (preciso de pelo menos 3 de cada).");
    }
    section(topics.has("stress_vs_training") ? `Estresse e treino, últimos ${P} dias` : `Estresse, últimos ${P} dias`, lines);
  }
  if (!noData && topics.has("heart_rate")) {
    const h = st("garmin_resting_heart_rate");
    section("Frequência cardíaca", [
      h.count ? `- FC de repouso média ${r0(h.average!)} bpm (de ${h.min} a ${h.max})${trendWord(h.trend, " bpm")}` : "- Sem FC de repouso no período.",
      ...(m.activities.averageHeartRate != null ? [`- FC média nas atividades: ${r0(m.activities.averageHeartRate)} bpm`] : []),
    ]);
  }
  if (topics.has("hrv")) out.push("**HRV**\nO BLDR não recebe HRV da Garmin (a integração não usa esse dado), então não consigo analisar. Uso FC de repouso, sono e Body Battery no lugar, sem tratá-los como equivalentes.");
  if (!noData && topics.has("steps")) {
    const s = st("garmin_steps");
    section("Passos", [s.count ? `- Média de ${r0(s.average!)} passos/dia (de ${s.min} a ${s.max})${trendWord(s.trend)}` : "- Sem contagem de passos no período."]);
  }
  if (!noData && (topics.has("activities") || topics.has("overview"))) {
    const a = m.activities;
    section(`Atividades Garmin, últimos ${P} dias`, a.count
      ? [`- ${a.count} atividades, ${r0(a.durationMinutes)} min no total${a.distanceKm > 0 ? `, ${r1(a.distanceKm)} km` : ""}`,
        ...(a.averageHeartRate != null ? [`- FC média ${r0(a.averageHeartRate)} bpm`] : []),
        ...(a.types.length ? [`- Tipos: ${a.types.map((t) => t.toLowerCase().replace(/_/g, " ")).join(", ")}`] : [])]
      : ["- Nenhuma atividade Garmin no período."]);
  }
  if (!noData && topics.has("nutrition")) out.push("**Nutrição**\nA nutrição no BLDR é informada no app e o servidor não guarda o histórico diário, então não dá para correlacioná-la com os dados Garmin.");
  if (!noData) {
    const c = pearson(inRange, (d) => d.sleepScore, (d) => d.bodyBattery);
    if (c && Math.abs(c.r) >= 0.5 && (topics.has("sleep") || topics.has("body_battery") || topics.has("recovery"))) {
      out.push(`Sono e Body Battery andaram juntos no período (r = ${c.r}, ${c.pairs} dias). É correlação, não causa.`);
    }
  }
  out.push("_Calculado pelo BLDR Analytics com seus dados Garmin, sem IA externa._");
  const followUps = ["Analise meu sono nos últimos 30 dias", "Como evoluiu minha Body Battery?", "Como devo organizar meu treino de hoje?", "Analise minhas atividades dos últimos 90 dias"]
    .filter((f) => !fold(f).includes(fold(i.question.topics[0] === "sleep" ? "sono" : "@@"))).slice(0, 3);
  return { message: out.join("\n\n"), followUps };
}

/// Estado da integração quando o gate interno NÃO libera a leitura. Só usa o
/// motivo do gate (nenhum dado Garmin), e cada estado tem a sua explicação.
export function composeGarminStatus(reason: string): string | null {
  const where = "Perfil → Wearables → Garmin";
  const text: Record<string, string> = {
    not_connected: `Sua conta Garmin não está conectada ao BLDR. Para eu analisar seus dados, conecte em ${where}.`,
    connection_not_active: `A conexão com a Garmin está inativa (acesso expirado ou revogado no Garmin Connect). Reconecte em ${where}.`,
    permissions_missing: `A Garmin está conectada, mas sem permissão para dados de saúde e atividades. Reconecte em ${where} e autorize esses dados.`,
    consent_missing: `Sua Garmin está conectada, mas você ainda não autorizou as análises no HAVOK. Ative em ${where} → Análises do HAVOK.`,
    consent_revoked: `Você desativou as análises Garmin no HAVOK, então não uso esses dados. Para voltar, ative em ${where} → Análises do HAVOK.`,
    consent_outdated: `O texto da autorização das análises Garmin foi atualizado. Confirme de novo em ${where} → Análises do HAVOK.`,
    read_failure: "Não consegui consultar sua Garmin agora. Tente de novo em alguns instantes.",
    flag_off: "As análises Garmin no HAVOK ainda não estão liberadas para sua conta.",
    bae_off: "As análises Garmin no HAVOK ainda não estão liberadas para sua conta.",
    scope_internal_only: "As análises Garmin no HAVOK ainda não estão liberadas para sua conta.",
    policy_version_missing: "As análises Garmin no HAVOK ainda não estão liberadas para sua conta.",
  };
  const t = text[reason];
  return t ? `${t}\n\n_Resposta do BLDR Analytics, sem IA externa._` : null;
}
