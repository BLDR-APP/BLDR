// garmin-activities — receptor de PUSH do Garmin Connect Developer Program
// (Health API 2.1 e Activity API 2.1, §4; Starter = só PUSH).
//
// Autenticação compatível com a Garmin (que não envia header próprio nem
// assinatura): a URL cadastrada no API Configuration Tool leva
// ?token=<GARMIN_WEBHOOK_TOKEN>, comparado em tempo constante. Opcional:
// GARMIN_ENFORCE_IP_ALLOWLIST=true recusa IPs fora das faixas publicadas
// pela Garmin (D02/D03 §4). verify_jwt = false.
//
// Rev 2.1 — recepção durável (garmin_ingest.ts):
//   1. grava as entradas (minimizadas) em bldr_club.garmin_push_events;
//   2. só então responde 200 (exigência: 200 antes de processar, 30 s);
//      falha ao gravar → 500 e a Garmin reenvia de hora em hora por 7 dias;
//   3. processa em segundo plano a partir do banco (EdgeRuntime.waitUntil),
//      inclusive pendências de entregas anteriores.
// Normalização: GARMIN_NORMALIZE_ACTIVITIES / GARMIN_NORMALIZE_HEALTH
// (desligadas). Atividade entra 'pending' e só conta após a confirmação do
// usuário (fluxo existente), igual WHOOP.
// Logs: só contagens e códigos — nunca payload, userId ou token.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { timingSafeEqual } from '../_shared/cron_auth.ts'
import { readGarminConfig, refreshTokens } from '../_shared/garmin.ts'
import {
  processPending, receivePush, supabaseIngestDeps, supabaseProcessDeps,
} from '../_shared/garmin_ingest.ts'
import { clientIp, ipInGarminRanges } from '../_shared/garmin_push.ts'
import { ensureFreshToken, supabaseTokenDeps } from '../_shared/garmin_tokens.ts'

/// Corpo máximo aceito (activityDetails não está no escopo).
const MAX_BODY_BYTES = 10 * 1024 * 1024
/// Refresh token com menos que isto de vida → renovação oportunista.
const REFRESH_AGING_MS = 14 * 24 * 3600 * 1000

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })

// deno-lint-ignore no-explicit-any
declare const EdgeRuntime: { waitUntil(p: Promise<any>): void } | undefined

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'Método não suportado' }, 405)
  const expected = Deno.env.get('GARMIN_WEBHOOK_TOKEN') ?? ''
  if (expected.length < 32) return json({ error: 'Webhook Garmin não configurado' }, 503)
  const given = new URL(req.url).searchParams.get('token') ?? ''
  if (!timingSafeEqual(given, expected)) {
    console.warn('garmin-activities: token inválido') // sem valores
    return json({ error: 'Não autorizado' }, 401)
  }
  if (Deno.env.get('GARMIN_ENFORCE_IP_ALLOWLIST') === 'true' && !ipInGarminRanges(clientIp(req.headers))) {
    console.warn('garmin-activities: origem fora das faixas da Garmin')
    return json({ error: 'Origem não permitida' }, 403)
  }
  const length = Number(req.headers.get('content-length') ?? '0')
  if (length > MAX_BODY_BYTES) return json({ error: 'Corpo muito grande' }, 413)

  // deno-lint-ignore no-explicit-any
  let payload: any
  try { payload = await req.json() } catch (_) { return json({ error: 'JSON inválido' }, 400) }

  const admin = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  )

  const received = await receivePush(payload, supabaseIngestDeps(admin))
  if (!received.ok) {
    console.error('garmin-activities: falha ao gravar o PUSH (Garmin vai reenviar)')
    return json({ error: 'Falha ao registrar' }, 500)
  }

  const cfg = readGarminConfig()
  const tokenDeps = cfg ? supabaseTokenDeps(admin, (rt) => refreshTokens(cfg, rt)) : null
  const work = processPending(supabaseProcessDeps(admin, {
    normalizeActivities: Deno.env.get('GARMIN_NORMALIZE_ACTIVITIES') === 'true',
    normalizeHealth: Deno.env.get('GARMIN_NORMALIZE_HEALTH') === 'true',
    // Mantém a capacidade de desregistrar (D01 §3: refresh vence em 3 meses)
    // sem cron: só para quem está enviando dados.
    maybeRefreshToken: tokenDeps
      ? async (userId) => {
        const row = await tokenDeps.read(userId)
        if (!row?.refreshExpiresAt) return
        if (new Date(row.refreshExpiresAt).getTime() - Date.now() > REFRESH_AGING_MS) return
        await ensureFreshToken(tokenDeps, userId, { force: true })
      }
      : undefined,
  })).then((r) => {
    console.log('garmin-activities: processado', JSON.stringify({ processed: r.processed, errors: r.errors, byOutcome: r.byOutcome }))
  }).catch(() => console.error('garmin-activities: processamento adiado (fica pendente)'))

  if (typeof EdgeRuntime !== 'undefined' && EdgeRuntime?.waitUntil) EdgeRuntime.waitUntil(work)
  else await work

  const { ok: _ok, ...counts } = received
  return json(counts)
})
