// Profile & Settings V2: regras de envio de notificações OPCIONAIS.
// Fonte única para as Edge Functions; espelha public.notification_allowed.
//
// Estados (docs/profile/INFRASTRUCTURE_DEPLOYMENT_GUIDE.md §Notificações):
//   * Controle geral desligado (notifications_enabled = false) → não envia.
//   * Sem linha em notification_preferences → categoria ligada (padrão).
//   * Categoria desligada → não envia.
//   * Categoria inválida/desconhecida → erro explícito (não envia).
//   * Tabela ainda não implantada (42P01 / PGRST205):
//       - NOTIFICATION_PREFS_COMPAT=true → envia só pelo controle geral
//         (compatibilidade temporária, logada);
//       - sem a flag → suspende o envio opcional.
//   * Falha de consulta com a tabela implantada → suspende o envio dos
//     usuários do lote afetado (nunca "libera todos").
//   * Comunicações essenciais/transacionais não passam por aqui.

export type NotificationCategory =
  | 'workout'
  | 'rest'
  | 'progress'
  | 'community'
  | 'hydration'
  | 'havok'

export const NOTIFICATION_CATEGORIES: readonly NotificationCategory[] = [
  'workout', 'rest', 'progress', 'community', 'hydration', 'havok',
]

export function isCategory(value: unknown): value is NotificationCategory {
  return typeof value === 'string' &&
    (NOTIFICATION_CATEGORIES as readonly string[]).includes(value)
}

export class InvalidCategoryError extends Error {}

// deno-lint-ignore no-explicit-any
type Admin = any
type Env = { get(name: string): string | undefined }

export interface Recipient {
  id: string
  notifications_enabled?: boolean | null
}

export interface FilterOutcome<T> {
  allowed: T[]
  /** Usuários não enviados por preferência (geral ou categoria). */
  muted: number
  /** Usuários suspensos por falha/ausência de infraestrutura. */
  suspended: number
  /** 'enforced' | 'compat' (tabela ausente com flag) | 'suspended'. */
  mode: 'enforced' | 'compat' | 'suspended'
}

export const PREFS_BATCH = 500

function isMissingTable(error: { code?: string } | null | undefined): boolean {
  return error?.code === '42P01' || error?.code === 'PGRST205'
}

export async function filterByCategory<T extends Recipient>(
  admin: Admin,
  rows: T[],
  category: string,
  env: Env = Deno.env,
): Promise<FilterOutcome<T>> {
  if (!isCategory(category)) {
    throw new InvalidCategoryError(`Categoria de notificação inválida: ${category}`)
  }
  const master = rows.filter((r) => r.notifications_enabled !== false)
  let muted = rows.length - master.length
  if (master.length === 0) return { allowed: [], muted, suspended: 0, mode: 'enforced' }

  const allowed: T[] = []
  let suspended = 0
  let mode: FilterOutcome<T>['mode'] = 'enforced'

  for (let i = 0; i < master.length; i += PREFS_BATCH) {
    const batch = master.slice(i, i + PREFS_BATCH)
    const { data, error } = await admin
      .from('notification_preferences')
      .select(`user_id, ${category}`)
      .in('user_id', batch.map((r) => r.id))

    if (error) {
      if (isMissingTable(error) && env.get('NOTIFICATION_PREFS_COMPAT') === 'true') {
        mode = 'compat'
        allowed.push(...batch)
        continue
      }
      console.warn(
        `notification_preferences: lote suspenso (${error.code ?? 'erro'}; ${batch.length} usuários)`,
      )
      suspended += batch.length
      if (mode === 'enforced') mode = 'suspended'
      continue
    }

    const off = new Set<string>()
    for (const r of (data ?? []) as Record<string, unknown>[]) {
      if (r[category] === false) off.add(r.user_id as string)
    }
    for (const r of batch) {
      if (off.has(r.id)) muted++
      else allowed.push(r)
    }
  }
  if (mode === 'compat') {
    console.warn('notification_preferences ausente; NOTIFICATION_PREFS_COMPAT=true (temporário)')
  }
  return { allowed, muted, suspended, mode }
}

// ─── Classificação dos eventos do BLDR CLUB (bldr_club.notifications) ─────────
// Usa os tipos reais emitidos hoje (migrations 20260505000000, 20260829000011,
// 20260829000018, whoop-webhook) e os destinos do NotificationRouter do app.
// action_type tem prioridade; type é o fallback.

const ACTION_CATEGORY: Record<string, NotificationCategory> = {
  community_post: 'community',
  community_profile: 'community',
  community_feed: 'community',
  duel_invite: 'community',
  challenge: 'community',
  ranking: 'progress',
  streak: 'progress',
  level_up: 'progress',
  achievement: 'progress',
  run_synced: 'workout',
  wearable_workout_detected: 'workout',
  wearable_activity: 'workout',
}

const TYPE_CATEGORY: Record<string, NotificationCategory> = {
  community: 'community',
  wearable: 'workout',
  // Avisos de operação/squad (arena_deadline_cron) = Comunidade/Club.
  info: 'community',
  club: 'community',
}

export interface ClubClassification {
  category: NotificationCategory
  /** false = evento sem mapeamento explícito (caiu no padrão documentado). */
  known: boolean
}

export function classifyClubEvent(
  actionType: string | null | undefined,
  type: string | null | undefined,
): ClubClassification {
  const a = (actionType ?? '').trim().toLowerCase()
  const t = (type ?? '').trim().toLowerCase()
  if (a && ACTION_CATEGORY[a]) return { category: ACTION_CATEGORY[a], known: true }
  if (t && TYPE_CATEGORY[t]) return { category: TYPE_CATEGORY[t], known: true }
  // Padrão explícito para eventos novos do Club: Comunidade (opcional),
  // nunca essencial. O log ajuda a mapear o tipo novo.
  console.warn(`classifyClubEvent: tipo sem mapeamento (action_type=${a || '-'}, type=${t || '-'})`)
  return { category: 'community', known: false }
}

// ─── Leitura paginada de destinatários ───────────────────────────────────────

export const PROFILE_PAGE = 1000

/** Lê todas as páginas de uma query de user_profiles ordenada por id.
 *  [build] recebe o intervalo e devolve a query já filtrada. */
export async function fetchAllPages<T>(
  build: (from: number, to: number) => PromiseLike<{ data: T[] | null; error: unknown }>,
  pageSize = PROFILE_PAGE,
): Promise<T[]> {
  const out: T[] = []
  for (let from = 0; ; from += pageSize) {
    const { data, error } = await build(from, from + pageSize - 1)
    if (error) throw error
    const page = data ?? []
    out.push(...page)
    if (page.length < pageSize) return out
  }
}

/** Remove tokens com evidência de invalidez (ver fcm.classifyFcmError). */
export async function clearInvalidTokens(admin: Admin, tokens: string[]): Promise<number> {
  const unique = [...new Set(tokens)]
  let cleared = 0
  for (let i = 0; i < unique.length; i += PREFS_BATCH) {
    const slice = unique.slice(i, i + PREFS_BATCH)
    const { error } = await admin.from('user_profiles')
      .update({ fcm_token: null }).in('fcm_token', slice)
    if (error) console.warn(`clearInvalidTokens: falha (${error.code ?? 'erro'})`)
    else cleared += slice.length
  }
  return cleared
}
