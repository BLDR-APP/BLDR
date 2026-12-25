import { assert, assertEquals } from 'https://deno.land/std@0.224.0/assert/mod.ts'
import { jwtPayload, lastAuthAt, recentlyAuthenticated } from './account_deletion.ts'

const tok = (p: unknown) => `h.${btoa(JSON.stringify(p)).replace(/=+$/, '')}.s`

Deno.test('lê o amr mais recente', () => {
  const p = jwtPayload(tok({ amr: [{ method: 'password', timestamp: 100 }, { method: 'otp', timestamp: 300 }] }))
  assertEquals(lastAuthAt(p), 300)
})

Deno.test('reauth: dentro de 10 min ok; antigo ou ausente recusa', () => {
  const p = { amr: [{ method: 'oauth', timestamp: 1000 }] }
  assert(recentlyAuthenticated(p, 1000 + 599))
  assert(!recentlyAuthenticated(p, 1000 + 601))
  assert(!recentlyAuthenticated({}, 1000))
  assert(!recentlyAuthenticated(null, 1000))
})

Deno.test('token malformado → null', () => {
  assertEquals(jwtPayload('x'), null)
  assertEquals(jwtPayload('a.@@@.b'), null)
})
