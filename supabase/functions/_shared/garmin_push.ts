// Regras puras do PUSH Garmin (testáveis sem rede).
//
// ATENÇÃO — campos A CONFIRMAR com payload real (a documentação da Activity
// API fica no portal autenticado): summaryId, activityId, userId,
// activityType, startTimeInSeconds, durationInSeconds,
// averageHeartRateInBeatsPerMinute, maxHeartRateInBeatsPerMinute,
// activeKilocalories, distanceInMeters. A normalização só roda com
// GARMIN_NORMALIZE_ACTIVITIES=true.

// deno-lint-ignore no-explicit-any
type Json = Record<string, any>

/// Todas as entradas do corpo: { <tipo>: [ {…}, … ], … }.
export function pushEntries(payload: unknown): { type: string; entry: Json }[] {
  if (!payload || typeof payload !== 'object' || Array.isArray(payload)) return []
  const out: { type: string; entry: Json }[] = []
  for (const [type, list] of Object.entries(payload as Json)) {
    if (!Array.isArray(list)) continue
    for (const entry of list) {
      if (entry && typeof entry === 'object' && !Array.isArray(entry)) out.push({ type, entry })
    }
  }
  return out
}

/// trace_id estável: mesmo evento reenviado → mesmo id (deduplicação).
export async function eventTraceId(type: string, entry: Json): Promise<string> {
  const key = entry.summaryId ?? entry.activityId
  const material = key != null
    ? `garmin:${type}:${entry.userId ?? ''}:${key}`
    : `garmin:${type}:${JSON.stringify(entry, Object.keys(entry).sort())}`
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(material))
  return 'garmin_' + Array.from(new Uint8Array(digest)).map((b) => b.toString(16).padStart(2, '0')).join('')
}

export interface NormalizedActivity {
  external_activity_id: string
  activity_type: string
  started_at: string
  ended_at: string
  duration_seconds: number
  average_heart_rate: number | null
  max_heart_rate: number | null
  calories: number | null
  distance_km: number | null
}

const num = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) ? v : null)

export function normalizeGarminActivity(e: Json): NormalizedActivity | null {
  const id = e.summaryId ?? e.activityId
  const start = num(e.startTimeInSeconds)
  const duration = num(e.durationInSeconds)
  if (id == null || start == null || duration == null || duration < 0) return null
  const hr = num(e.averageHeartRateInBeatsPerMinute)
  const maxHr = num(e.maxHeartRateInBeatsPerMinute)
  const kcal = num(e.activeKilocalories)
  const meters = num(e.distanceInMeters)
  return {
    external_activity_id: String(id),
    activity_type: typeof e.activityType === 'string' && e.activityType ? e.activityType : 'Atividade',
    started_at: new Date(start * 1000).toISOString(),
    ended_at: new Date((start + duration) * 1000).toISOString(),
    duration_seconds: Math.round(duration),
    average_heart_rate: hr == null ? null : Math.round(hr),
    max_heart_rate: maxHr == null ? null : Math.round(maxHr),
    calories: kcal == null ? null : Math.round(kcal),
    distance_km: meters == null ? null : Math.round(meters) / 1000,
  }
}

/// Mesma sessão registrada por outro provedor (WHOOP, Apple Health/Watch):
/// sobreposição ≥ 50% da menor duração.
export function findOverlap<T extends { started_at: string; ended_at: string }>(
  a: { started_at: string; ended_at: string }, others: T[],
): T | null {
  const as = Date.parse(a.started_at), ae = Date.parse(a.ended_at)
  for (const o of others) {
    const os = Date.parse(o.started_at), oe = Date.parse(o.ended_at)
    const inter = Math.min(ae, oe) - Math.max(as, os)
    const shorter = Math.min(ae - as, oe - os)
    if (shorter > 0 && inter >= shorter * 0.5) return o
  }
  return null
}
