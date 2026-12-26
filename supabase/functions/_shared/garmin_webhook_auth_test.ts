import { assert, assertEquals } from 'https://deno.land/std@0.224.0/assert/mod.ts'
import { authorizeGarminPush } from './garmin_webhook_auth.ts'

const TOKEN = 'a'.repeat(64)
const CID = 'client-id-123'
const env = (extra: Record<string, string> = {}) => {
  const m: Record<string, string> = { GARMIN_WEBHOOK_TOKEN: TOKEN, GARMIN_CLIENT_ID: CID, ...extra }
  return { get: (k: string) => m[k] }
}
const GARMIN_IP = '204.77.163.244'

Deno.test('Garmin: IP das faixas sem client-id passa na fase de diagnóstico', () => {
  const r = authorizeGarminPush(new Headers({ 'cf-connecting-ip': GARMIN_IP }), env())
  assert(r.ok && r.via === 'garmin' && !r.clientIdPresent && !r.clientIdMatches)
})

Deno.test('Garmin: diagnóstico registra client-id que confere', () => {
  const r = authorizeGarminPush(new Headers({ 'cf-connecting-ip': GARMIN_IP, 'garmin-client-id': CID }), env())
  assert(r.ok && r.clientIdPresent && r.clientIdMatches)
})

Deno.test('IP fora das faixas → 403, mesmo com client-id correto', () => {
  const r = authorizeGarminPush(new Headers({ 'cf-connecting-ip': '8.8.8.8', 'garmin-client-id': CID }), env())
  assert(!r.ok && r.status === 403)
})

Deno.test('x-forwarded-for forjado não vale como IP da Garmin', () => {
  const r = authorizeGarminPush(new Headers({ 'x-forwarded-for': GARMIN_IP, 'cf-connecting-ip': '8.8.8.8' }), env())
  assert(!r.ok && r.status === 403)
  const r2 = authorizeGarminPush(new Headers({ 'x-forwarded-for': GARMIN_IP }), env())
  assert(!r2.ok && r2.status === 403)
})

Deno.test('modo obrigatório: client-id ausente/errado → 401; correto → ok', () => {
  const e = env({ GARMIN_REQUIRE_CLIENT_ID: 'true' })
  const miss = authorizeGarminPush(new Headers({ 'cf-connecting-ip': GARMIN_IP }), e)
  assert(!miss.ok && miss.status === 401 && miss.reason === 'client_id_missing')
  const bad = authorizeGarminPush(new Headers({ 'cf-connecting-ip': GARMIN_IP, 'garmin-client-id': 'x' }), e)
  assert(!bad.ok && bad.status === 401 && bad.reason === 'client_id_mismatch')
  assert(authorizeGarminPush(new Headers({ 'cf-connecting-ip': GARMIN_IP, 'garmin-client-id': CID }), e).ok)
})

Deno.test('modo obrigatório sem GARMIN_CLIENT_ID → 503', () => {
  const r = authorizeGarminPush(new Headers({ 'cf-connecting-ip': GARMIN_IP, 'garmin-client-id': CID }),
    { get: (k) => k === 'GARMIN_REQUIRE_CLIENT_ID' ? 'true' : undefined })
  assert(!r.ok && r.status === 503)
})

Deno.test('teste manual: header correto passa de qualquer IP; errado → 401', () => {
  const ok = authorizeGarminPush(new Headers({ 'x-bldr-webhook-token': TOKEN, 'cf-connecting-ip': '8.8.8.8' }), env())
  assert(ok.ok && ok.via === 'manual')
  const bad = authorizeGarminPush(new Headers({ 'x-bldr-webhook-token': 'b'.repeat(64), 'cf-connecting-ip': GARMIN_IP }), env())
  assert(!bad.ok && bad.status === 401)
})

Deno.test('teste manual com secret curto/ausente → 503', () => {
  const r = authorizeGarminPush(new Headers({ 'x-bldr-webhook-token': 'x' }), { get: () => undefined })
  assertEquals(r.ok ? 0 : r.status, 503)
})
