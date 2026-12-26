// Regras puras do PUSH Garmin (testáveis sem rede).
//
// Fontes: D03 Activity API 2.1 §4 e §6.1; D02 Health API 2.1 §4, §5.1, §6.1
// (dailies), §6.3 (sleeps), §6.5 (stressDetails). Todos os nomes de campo
// abaixo constam desses documentos. A validação com payload REAL continua
// obrigatória antes de ligar a normalização (GARMIN_NORMALIZE_ACTIVITIES /
// GARMIN_NORMALIZE_HEALTH, desligadas).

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

/// Colunas extras propostas na migration 046 (só gravadas depois dela).
export interface ActivityExtras {
  device_name: string | null
  start_offset_seconds: number | null
  average_speed_mps: number | null
  average_pace_min_per_km: number | null
  elevation_gain_m: number | null
  is_manual: boolean | null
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

export function activityExtras(e: Json): ActivityExtras {
  const device = typeof e.deviceName === 'string' && e.deviceName.trim() &&
      e.deviceName.trim().toLowerCase() !== 'unknown'
    ? e.deviceName.trim() : null
  const manual = typeof e.manual === 'boolean' ? e.manual
    : typeof e.Manual === 'boolean' ? e.Manual : null
  return {
    device_name: device,
    start_offset_seconds: num(e.startTimeOffsetInSeconds),
    average_speed_mps: num(e.averageSpeedInMetersPerSecond),
    average_pace_min_per_km: num(e.averagePaceInMinutesPerKilometer),
    elevation_gain_m: num(e.totalElevationGainInMeters),
    is_manual: manual,
  }
}

// ── Escopo, minimização e chaves (Rev 2.1, R2) ─────────────────────────────

/// Tipos cujo conteúdo o BLDR guarda (e só os campos listados).
export const ACTIVITY_TYPES = ['activities', 'manuallyUpdatedActivities'] as const
export const HEALTH_TYPES = ['dailies', 'sleeps', 'stressDetails'] as const
/// Notificações de controle (D01 §7, §9).
export const CONTROL_TYPES = ['deregistrations', 'userPermissionsChange'] as const

export type PushScope = 'activity' | 'health' | 'control' | 'out_of_scope'

export function pushScope(type: string): PushScope {
  if ((ACTIVITY_TYPES as readonly string[]).includes(type)) return 'activity'
  if ((HEALTH_TYPES as readonly string[]).includes(type)) return 'health'
  if ((CONTROL_TYPES as readonly string[]).includes(type)) return 'control'
  return 'out_of_scope' // ex.: Women's Health, activityDetails/GPS, epochs
}

const ACTIVITY_FIELDS = [
  'userId', 'summaryId', 'activityId', 'activityType', 'startTimeInSeconds',
  'startTimeOffsetInSeconds', 'durationInSeconds', 'averageHeartRateInBeatsPerMinute',
  'maxHeartRateInBeatsPerMinute', 'activeKilocalories', 'distanceInMeters',
  'averageSpeedInMetersPerSecond', 'averagePaceInMinutesPerKilometer',
  'totalElevationGainInMeters', 'deviceName', 'manual', 'Manual',
]
const HEALTH_FIELDS: Record<string, string[]> = {
  dailies: ['userId', 'summaryId', 'calendarDate', 'startTimeInSeconds',
    'startTimeOffsetInSeconds', 'durationInSeconds', 'restingHeartRateInBeatsPerMinute',
    'averageStressLevel', 'maxStressLevel', 'steps'],
  sleeps: ['userId', 'summaryId', 'calendarDate', 'startTimeInSeconds',
    'startTimeOffsetInSeconds', 'durationInSeconds', 'overallSleepScore'],
  stressDetails: ['userId', 'summaryId', 'calendarDate', 'startTimeInSeconds',
    'startTimeOffsetInSeconds', 'durationInSeconds', 'timeOffsetBodyBatteryValues'],
}
const CONTROL_FIELDS = ['userId', 'summaryId', 'permissions', 'changeTimeInSeconds']

function pick(e: Json, fields: string[]): Json {
  const out: Json = {}
  for (const f of fields) if (e[f] !== undefined) out[f] = e[f]
  return out
}

/// Conteúdo guardado: só os campos que o BLDR usa; nada fora do escopo.
export function minimizedPayload(type: string, e: Json): Json | null {
  switch (pushScope(type)) {
    case 'activity': return pick(e, ACTIVITY_FIELDS)
    case 'health': return pick(e, HEALTH_FIELDS[type])
    case 'control': return pick(e, CONTROL_FIELDS)
    default: return null
  }
}

/// JSON canônico (chaves ordenadas em todos os níveis) para hash estável.
export function canonicalJson(v: unknown): string {
  if (Array.isArray(v)) return `[${v.map(canonicalJson).join(',')}]`
  if (v && typeof v === 'object') {
    const o = v as Json
    return `{${Object.keys(o).sort().map((k) => `${JSON.stringify(k)}:${canonicalJson(o[k])}`).join(',')}}`
  }
  return JSON.stringify(v ?? null)
}

async function sha256Hex(text: string): Promise<string> {
  const d = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text))
  return Array.from(new Uint8Array(d)).map((b) => b.toString(16).padStart(2, '0')).join('')
}

/// Chave lógica do registro (o que uma versão atualizada compartilha com a
/// anterior). Saúde: D02 §5.1 — mesmo usuário, tipo e início. Atividades:
/// summaryId (D03 §6.1). Controle: usuário + id/momento da mudança.
export function logicalKey(type: string, e: Json): string {
  const user = typeof e.userId === 'string' ? e.userId : ''
  switch (pushScope(type)) {
    case 'health':
      return num(e.startTimeInSeconds) != null
        ? `${user}:${e.startTimeInSeconds}` : `${user}:id:${e.summaryId ?? ''}`
    case 'activity':
      return `${user}:${e.summaryId ?? e.activityId ?? ''}`
    case 'control':
      return `${user}:${e.summaryId ?? e.changeTimeInSeconds ?? 'deregistration'}`
    default:
      return `${user}:${e.summaryId ?? e.activityId ?? ''}`
  }
}

export interface PushRow {
  summary_type: string
  garmin_user_id: string | null
  summary_id: string | null
  logical_key: string
  start_time_s: number | null
  duration_s: number | null
  content_hash: string
  payload: Json | null
}

export async function toPushRow(type: string, e: Json): Promise<PushRow> {
  const payload = minimizedPayload(type, e)
  // Hash sobre o conteúdo ORIGINAL: reenvio idêntico → mesmo hash.
  const hash = await sha256Hex(`${type}|${canonicalJson(e)}`)
  const start = num(e.startTimeInSeconds)
  const dur = num(e.durationInSeconds)
  return {
    summary_type: type,
    garmin_user_id: typeof e.userId === 'string' ? e.userId : null,
    summary_id: e.summaryId != null ? String(e.summaryId) : null,
    logical_key: logicalKey(type, e),
    start_time_s: start == null ? null : Math.trunc(start),
    duration_s: dur == null ? null : Math.trunc(dur),
    content_hash: hash,
    payload,
  }
}

// ── Saúde (D02) ────────────────────────────────────────────────────────────

export interface NormalizedHealth {
  summary_type: 'dailies' | 'sleeps' | 'stressDetails'
  start_time_s: number
  start_offset_s: number | null
  duration_s: number
  calendar_date: string | null
  summary_id: string | null
  metrics: Json
}

const isDate = (v: unknown): v is string => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v)

/// Só campos documentados; ausente continua ausente (nunca zero).
export function normalizeHealthSummary(type: string, e: Json): NormalizedHealth | null {
  if (pushScope(type) !== 'health') return null
  const start = num(e.startTimeInSeconds)
  const duration = num(e.durationInSeconds)
  if (start == null || duration == null || duration < 0) return null
  const metrics: Json = {}
  if (type === 'dailies') {
    const rhr = num(e.restingHeartRateInBeatsPerMinute)
    if (rhr != null && rhr > 0) metrics.restingHeartRateInBeatsPerMinute = Math.round(rhr)
    // Rev 2.5: estresse (escala Garmin 0–100; -1/-2 = dados insuficientes →
    // ausente, nunca 0) e passos. Significado original preservado.
    const avgStress = num(e.averageStressLevel)
    if (avgStress != null && avgStress >= 0 && avgStress <= 100) metrics.averageStressLevel = Math.round(avgStress)
    const maxStress = num(e.maxStressLevel)
    if (maxStress != null && maxStress >= 0 && maxStress <= 100) metrics.maxStressLevel = Math.round(maxStress)
    const steps = num(e.steps)
    if (steps != null && steps >= 0) metrics.steps = Math.round(steps)
  } else if (type === 'sleeps') {
    const score = num(e.overallSleepScore?.value)
    if (score != null) metrics.overallSleepScore = Math.round(score)
    metrics.sleepDurationInSeconds = Math.round(duration)
  } else {
    const bb = latestBodyBattery(e.timeOffsetBodyBatteryValues, start)
    if (bb) metrics.bodyBattery = bb
  }
  return {
    summary_type: type as NormalizedHealth['summary_type'],
    start_time_s: Math.trunc(start),
    start_offset_s: num(e.startTimeOffsetInSeconds),
    duration_s: Math.trunc(duration),
    calendar_date: isDate(e.calendarDate) ? e.calendarDate : null,
    summary_id: e.summaryId != null ? String(e.summaryId).trim() : null,
    metrics,
  }
}

/// Último valor de `timeOffsetBodyBatteryValues` (D02 §6.5): maior offset.
export function latestBodyBattery(
  map: unknown, startTime: number,
): { value: number; atSeconds: number } | null {
  if (!map || typeof map !== 'object' || Array.isArray(map)) return null
  let best: { off: number; value: number } | null = null
  for (const [k, v] of Object.entries(map as Json)) {
    const off = Number(k)
    const value = num(v)
    if (!Number.isFinite(off) || value == null || value < 0 || value > 100) continue
    if (!best || off > best.off) best = { off, value }
  }
  return best ? { value: Math.round(best.value), atSeconds: startTime + best.off } : null
}

/// D02 §5.1: "Updates are summary data records … with the same start time
/// and summary type … and a duration that is either equal to or greater than
/// the previous", e "the latest summary should always take precedence".
/// Logo: duração maior substitui; duração IGUAL substitui só se foi entregue
/// depois (o reenvio atrasado de uma versão antiga não vence a nova); mais
/// curta não é uma atualização pela definição oficial — é a reentrega de uma
/// versão anterior (retry da Garmin) e não substitui. Ela continua guardada
/// em garmin_push_events (outcome `superseded`), nunca perdida em silêncio.
export function healthReplaces(
  existingDuration: number | null, incomingDuration: number,
  existingReceivedAt: string | null = null, incomingReceivedAt: string | null = null,
): boolean {
  if (existingDuration == null) return true
  if (incomingDuration > existingDuration) return true
  if (incomingDuration < existingDuration) return false
  if (!existingReceivedAt || !incomingReceivedAt) return true
  return new Date(incomingReceivedAt).getTime() >= new Date(existingReceivedAt).getTime()
}

/// Atividades (D03): a doc não traz versão nem regra de duração; uma edição
/// (manuallyUpdatedActivities) pode REDUZIR duração/métricas. Vale a entrega
/// mais recente da Garmin (`received_at` do evento), nunca a duração.
export function activityEventIsNewer(appliedAt: string | null, incomingAt: string): boolean {
  if (!appliedAt) return true
  return new Date(incomingAt).getTime() >= new Date(appliedAt).getTime()
}

// ── Validação de origem (D02/D03 §4: faixas de IP da Garmin) ───────────────

export const GARMIN_PUSH_CIDRS = [
  '204.77.162.0/23', '204.77.163.0/24', '98.199.124.0/23', '185.132.79.0/24',
  '208.65.206.0/23', '185.207.94.0/23', '198.233.176.0/24',
]

function ipv4ToInt(ip: string): number | null {
  const m = ip.trim().match(/^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/)
  if (!m) return null
  const parts = m.slice(1).map(Number)
  if (parts.some((p) => p > 255)) return null
  return ((parts[0] << 24) >>> 0) + (parts[1] << 16) + (parts[2] << 8) + parts[3]
}

export function ipInGarminRanges(ip: string | null, cidrs = GARMIN_PUSH_CIDRS): boolean {
  const v = ip ? ipv4ToInt(ip) : null
  if (v == null) return false
  return cidrs.some((c) => {
    const [base, bits] = c.split('/')
    const b = ipv4ToInt(base)
    const n = Number(bits)
    if (b == null || !(n >= 0 && n <= 32)) return false
    const mask = n === 0 ? 0 : (~0 << (32 - n)) >>> 0
    return ((v & mask) >>> 0) === ((b & mask) >>> 0)
  })
}

/// IP de origem confiável. No Supabase a requisição passa pela Cloudflare,
/// que grava `cf-connecting-ip` (o cliente não consegue forjá-lo); depois
/// `x-real-ip`. `x-forwarded-for` NÃO é usado: o cliente pode prefixá-lo.
export function clientIp(headers: Headers): string | null {
  const ip = headers.get('cf-connecting-ip') ?? headers.get('x-real-ip')
  return ip?.trim() || null
}
