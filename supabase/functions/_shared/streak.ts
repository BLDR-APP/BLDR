// Streak atual com as regras oficiais do BLDR (GetCurrentStreak /
// StreakRules no app): dias-calendário consecutivos, no fuso do usuário,
// terminando HOJE, com pelo menos um treino concluído (pessoal + Club).
// Vários treinos no mesmo dia contam 1. Aritmética só de datas (sem horas),
// então horário de verão não quebra a sequência.

/** 'YYYY-MM-DD' do instante [iso] no fuso [timeZone] (inválido → UTC). */
export function dayKey(iso: string | Date, timeZone: string | null | undefined): string {
  const d = typeof iso === 'string' ? new Date(iso) : iso
  const tz = timeZone && timeZone.includes('/') ? timeZone : 'UTC'
  try {
    return new Intl.DateTimeFormat('en-CA', {
      timeZone: tz, year: 'numeric', month: '2-digit', day: '2-digit',
    }).format(d)
  } catch (_) {
    return d.toISOString().slice(0, 10)
  }
}

export function previousDay(key: string): string {
  const [y, m, d] = key.split('-').map(Number)
  return new Date(Date.UTC(y, m - 1, d - 1)).toISOString().slice(0, 10)
}

export function currentStreak(days: Set<string>, today: string): number {
  let n = 0
  let cursor = today
  while (days.has(cursor)) {
    n++
    cursor = previousDay(cursor)
  }
  return n
}
