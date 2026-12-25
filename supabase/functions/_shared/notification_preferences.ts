// Profile & Settings V2 (P4): filtro de notificações opcionais por categoria.
//
// Uso nos emissores (service_role):
//   const allowed = await filterByCategory(admin, rows, 'workout')
//
// Regras:
//   * O controle geral (user_profiles.notifications_enabled) continua sendo
//     aplicado por cada emissor na própria query.
//   * Sem linha em notification_preferences = categoria ligada.
//   * Se a tabela ainda não existir (migration não aplicada) ou a consulta
//     falhar, mantém o comportamento anterior (não bloqueia).
//   * Categoria desconhecida/transacional = não filtra.

export type NotificationCategory =
  | 'workout'
  | 'rest'
  | 'progress'
  | 'community'
  | 'hydration'
  | 'havok'

export const NOTIFICATION_CATEGORIES: NotificationCategory[] = [
  'workout', 'rest', 'progress', 'community', 'hydration', 'havok',
]

export function isCategory(value: unknown): value is NotificationCategory {
  return typeof value === 'string' &&
    (NOTIFICATION_CATEGORIES as string[]).includes(value)
}

// deno-lint-ignore no-explicit-any
type Admin = any

export async function filterByCategory<T extends { id: string }>(
  admin: Admin,
  rows: T[],
  category: string | null | undefined,
): Promise<T[]> {
  if (!isCategory(category) || rows.length === 0) return rows
  const ids = rows.map((r) => r.id)
  const muted = new Set<string>()
  // Lotes de 500 para não estourar a URL do PostgREST.
  for (let i = 0; i < ids.length; i += 500) {
    const { data, error } = await admin
      .from('notification_preferences')
      .select('user_id')
      .eq(category, false)
      .in('user_id', ids.slice(i, i + 500))
    if (error) {
      console.warn(`notification_preferences indisponível (${error.code ?? 'erro'}); sem filtro de categoria`)
      return rows
    }
    for (const r of data ?? []) muted.add((r as { user_id: string }).user_id)
  }
  return rows.filter((r) => !muted.has(r.id))
}

// Tipo de bldr_club.notifications → categoria.
export function categoryForClubType(type: string | null | undefined): NotificationCategory {
  const t = (type ?? '').toLowerCase()
  if (/(rank|level|xp|streak|achiev|conquist|badge|pr_|record)/.test(t)) return 'progress'
  if (/(havok|insight)/.test(t)) return 'havok'
  if (/(workout|treino|lembrete)/.test(t)) return 'workout'
  if (/(hidrat|water)/.test(t)) return 'hydration'
  return 'community'
}
