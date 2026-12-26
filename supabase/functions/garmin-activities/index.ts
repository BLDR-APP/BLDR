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
//      inclusive pendências de entregas anteriores (claim atômico, lease,
//      backoff, dead-letter — Rev 2.2);
//   4. ?mode=drain com x-cron-secret: reprocessa pendências sem novo PUSH
//      (agendamento em HOLD).
// Normalização: GARMIN_NORMALIZE_ACTIVITIES / GARMIN_NORMALIZE_HEALTH
// (desligadas). Atividade entra 'pending' e só conta após a confirmação do
// usuário (fluxo existente), igual WHOOP.
// Logs: só contagens e códigos — nunca payload, userId ou token.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { authorizeCron, timingSafeEqual } from '../_shared/cron_auth.ts'
import { readGarminConfig, refreshTokens } from '../_shared/garmin.ts'
import {
  processPending, receivePush, supabaseIngestDeps, supabaseProcessDeps,
} from '../_shared/garmin_ingest.ts'
import { clientIp, ipInGarminRanges } from '../_shared/garmin_push.ts'
import { ensureFreshToken, refreshTokenAging, supabaseTokenDeps } from '../_shared/garmin_tokens.ts'

/// Corpo máximo aceito (activityDetails não está no escopo).
const MAX_BODY_BYTES = 10 * 1024 * 1024

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })

// deno-lint-ignore no-explicit-any
declare const EdgeRuntime: { waitUntil(p: Promise<any>): void } | undefined

const adminClient = () => createClient(
  Deno.env.get('SUPABASE_URL') ?? '',
  Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
)

// deno-lint-ignore no-explicit-any
function processor(admin: any) {
  const cfg = readGarminConfig()
  const tokenDeps = cfg ? supabaseTokenDeps(admin, (rt) => refreshTokens(cfg, rt)) : null
  return supabaseProcessDeps(admin, {
    normalizeActivities: Deno.env.get('GARMIN_NORMALIZE_ACTIVITIES') === 'true',
    normalizeHealth: Deno.env.get('GARMIN_NORMALIZE_HEALTH') === 'true',
    // Mantém a capacidade de desregistrar (D01 §3: refresh vence em 3 meses)
    // sem cron: só para quem está enviando dados.
    maybeRefreshToken: tokenDeps
      ? async (userId) => {
        if (!refreshTokenAging(await tokenDeps.read(userId))) return
        await ensureFreshToken(tokenDeps, userId, { force: true })
      }
      : undefined,
  })
}

const logResult = (r: { processed: number; errors: number; byOutcome: Record<string, number> }) =>
  console.log('garmin-activities: processado', JSON.stringify(r))

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'Método não suportado' }, 405)

  // Modo dreno: só com x-cron-secret (CRON_SECRET), sem modo de transição.
  if (new URL(req.url).searchParams.get('mode') === 'drain') {
    const auth = authorizeCron(req, {
      get: (k) => k === 'CRON_AUTH_TRANSITION' ? undefined : Deno.env.get(k),
    })
    if (!auth.ok) return json({ error: auth.error }, auth.status)
    try {
      const r = await processPending(processor(adminClient()), 200)
      logResult(r)
      return json(r)
    } catch (_) {
      return json({ error: 'Falha no dreno' }, 500)
    }
  }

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

  const admin = adminClient()
  const received = await receivePush(payload, supabaseIngestDeps(admin))
  if (!received.ok) {
    console.error('garmin-activities: falha ao gravar o PUSH (Garmin vai reenviar)')
    return json({ error: 'Falha ao registrar' }, 500)
  }

  // Depois do 200: processamento em segundo plano. Se falhar ou a instância
  // morrer, as linhas ficam no banco (lease/backoff) e o próximo PUSH ou o
  // dreno as retoma.
  const work = processPending(processor(admin)).then(logResult)
    .catch(() => console.error('garmin-activities: processamento adiado (fica pendente)'))
  if (typeof EdgeRuntime !== 'undefined' && EdgeRuntime?.waitUntil) EdgeRuntime.waitUntil(work)
  else await work

  const { ok: _ok, ...counts } = received
  return json(counts)
})
