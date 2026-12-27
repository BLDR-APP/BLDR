// HAVOK v2 — limite diário do plano grátis (3 mensagens/dia; BLDR CLUB
// ilimitado). Aplicado no SERVIDOR antes de gravar a mensagem; o app só
// reflete. Chat e foto de refeição (Nutrição) contam no mesmo total, porque
// ambos gravam uma mensagem role=user em bldr_club.havok_messages.

export const FREE_DAILY_LIMIT = 3;

/** Status do user_subscriptions que mantêm acesso (Stripe legado e espelho
 * RevenueCat usam a mesma tabela). past_due = problema de cobrança: o acesso
 * continua, como no app (PlanState.billingIssue). */
const ACCESS_STATUSES = new Set(["active", "trialing", "past_due"]);

export type SubscriptionRow = {
  status?: string | null;
  current_period_end?: string | null;
  trial_end?: string | null;
};

/** Assinatura com acesso agora (Stripe ou espelho RevenueCat). */
export function rowGrantsAccess(row: SubscriptionRow, now: Date): boolean {
  if (!row.status || !ACCESS_STATUSES.has(row.status)) return false;
  const ends = [row.current_period_end, row.trial_end]
    .filter((v): v is string => typeof v === "string" && v.length > 0)
    .map((v) => new Date(v).getTime())
    .filter((t) => Number.isFinite(t));
  // Sem data de fim registrada: o status é a fonte (não bloquear pagante).
  if (!ends.length) return true;
  return Math.max(...ends) > now.getTime();
}

/** Início do dia local do usuário em UTC. offsetMinutes = minutos a somar ao
 * UTC para obter o horário local (ex.: Brasília = -180). */
export function localDayStartUtc(now: Date, offsetMinutes: number): Date {
  const local = new Date(now.getTime() + offsetMinutes * 60000);
  const startLocal = Date.UTC(
    local.getUTCFullYear(),
    local.getUTCMonth(),
    local.getUTCDate(),
  );
  return new Date(startLocal - offsetMinutes * 60000);
}

/** Fuso enviado pelo app (minutos). Fora de [-14h, +14h] → Brasília. */
export function sanitizeOffset(raw: unknown): number {
  const n = typeof raw === "number" ? raw : Number(raw);
  if (!Number.isFinite(n) || Math.abs(n) > 14 * 60) return -180;
  return Math.round(n);
}

export type RevenueCatCheck =
  | "active"
  | "inactive"
  | "unavailable";

export type QuotaDeps = {
  /** Linhas de user_subscriptions do usuário (cliente de serviço). */
  subscriptions: () => Promise<SubscriptionRow[] | null>;
  /** Mensagens role=user do usuário desde [since]. */
  countSince: (since: Date) => Promise<number | null>;
  /** Verificação direta no RevenueCat (só quando o banco não confirma). */
  revenueCat: () => Promise<RevenueCatCheck>;
  now?: () => Date;
};

export type QuotaDecision = {
  allowed: boolean;
  unlimited: boolean;
  limit: number;
  /** Mensagens já usadas hoje, ANTES desta. */
  used: number;
  reason:
    | "club_db"
    | "club_revenuecat"
    | "revenuecat_unavailable"
    | "count_unavailable"
    | "under_limit"
    | "limit_reached";
};

/** Decide se a mensagem pode seguir. Nunca bloqueia um assinante: qualquer
 * falha de leitura do lado "é assinante?" libera (fail-open para pagante);
 * falha de contagem também libera (o limite é comercial, não de segurança). */
export async function decideQuota(
  deps: QuotaDeps,
  offsetMinutes: number,
): Promise<QuotaDecision> {
  const now = deps.now?.() ?? new Date();
  const base = { limit: FREE_DAILY_LIMIT };
  const rows = await deps.subscriptions().catch(() => null);
  if (rows?.some((r) => rowGrantsAccess(r, now))) {
    return { ...base, allowed: true, unlimited: true, used: 0, reason: "club_db" };
  }
  const used = await deps.countSince(localDayStartUtc(now, offsetMinutes))
    .catch(() => null);
  if (used == null) {
    return { ...base, allowed: true, unlimited: false, used: 0, reason: "count_unavailable" };
  }
  if (used < FREE_DAILY_LIMIT) {
    return { ...base, allowed: true, unlimited: false, used, reason: "under_limit" };
  }
  // No limite: confirma no RevenueCat antes de bloquear (espelho pode atrasar).
  const rc = await deps.revenueCat().catch(() => "unavailable" as const);
  if (rc === "active") {
    return { ...base, allowed: true, unlimited: true, used, reason: "club_revenuecat" };
  }
  if (rc === "unavailable") {
    // RevenueCat fora: não dá para afirmar que é grátis (o espelho no banco
    // pode estar atrasado). Libera em vez de arriscar bloquear um pagante.
    return { ...base, allowed: true, unlimited: false, used, reason: "revenuecat_unavailable" };
  }
  return { ...base, allowed: false, unlimited: false, used, reason: "limit_reached" };
}
