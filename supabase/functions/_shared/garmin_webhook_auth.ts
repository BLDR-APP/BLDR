// Autenticação do PUSH da Garmin (Rev 2.3).
//
// A Garmin não documenta segredo compartilhado para o PUSH, e as entregas
// reais chegaram SEM a query string cadastrada (logs de 26/12/2026). Por isso
// nenhuma credencial vai na URL. Sinais documentados (Health/Activity API
// 2.1, §4 e §8.3): faixas de IP publicadas e o header `garmin-client-id`.
//
// Caminhos aceitos:
//   1. Garmin: IP de origem (cf-connecting-ip) dentro das faixas publicadas
//      E, com GARMIN_REQUIRE_CLIENT_ID=true, `garmin-client-id` igual a
//      GARMIN_CLIENT_ID (tempo constante). Sem a flag (fase de diagnóstico)
//      o header só é observado: registra presente/confere, nunca o valor.
//   2. Teste manual: header `x-bldr-webhook-token` igual a
//      GARMIN_WEBHOOK_TOKEN (≥ 32 caracteres). Header não aparece nos logs.
// `?token=` é ignorado.
import { timingSafeEqual } from './cron_auth.ts'
import { clientIp, ipInGarminRanges } from './garmin_push.ts'

export type PushAuth =
  | { ok: true; via: 'garmin' | 'manual'; clientIdPresent: boolean; clientIdMatches: boolean }
  | { ok: false; status: 401 | 403 | 503; error: string; reason: string }

export function authorizeGarminPush(
  headers: Headers,
  env: { get(k: string): string | undefined },
): PushAuth {
  const manual = headers.get('x-bldr-webhook-token')
  if (manual != null) {
    const expected = env.get('GARMIN_WEBHOOK_TOKEN') ?? ''
    if (expected.length < 32) return { ok: false, status: 503, error: 'Webhook Garmin não configurado', reason: 'manual_token_unset' }
    if (!timingSafeEqual(manual, expected)) return { ok: false, status: 401, error: 'Não autorizado', reason: 'manual_token_invalid' }
    return { ok: true, via: 'manual', clientIdPresent: false, clientIdMatches: false }
  }

  if (!ipInGarminRanges(clientIp(headers))) {
    return { ok: false, status: 403, error: 'Origem não permitida', reason: 'ip_outside_garmin' }
  }

  const expectedId = env.get('GARMIN_CLIENT_ID') ?? ''
  const givenId = headers.get('garmin-client-id')
  const clientIdPresent = givenId != null && givenId !== ''
  const clientIdMatches = clientIdPresent && expectedId !== '' && timingSafeEqual(givenId!, expectedId)

  if (env.get('GARMIN_REQUIRE_CLIENT_ID') === 'true') {
    if (expectedId === '') return { ok: false, status: 503, error: 'Webhook Garmin não configurado', reason: 'client_id_unset' }
    if (!clientIdMatches) return { ok: false, status: 401, error: 'Não autorizado', reason: clientIdPresent ? 'client_id_mismatch' : 'client_id_missing' }
  }
  return { ok: true, via: 'garmin', clientIdPresent, clientIdMatches }
}
