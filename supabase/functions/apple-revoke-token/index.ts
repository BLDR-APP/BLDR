// apple-revoke-token — revoga o Sign in with Apple do usuário logado antes da
// exclusão da conta (BL-19). Chamado pelo app logo depois da reautenticação
// com a Apple, com o authorization_code dessa reautenticação.
//
// verify_jwt = true. O usuário vem SEMPRE da sessão (auth.getUser); só
// revoga se a conta tiver identidade Apple E o `sub` do id_token devolvido
// pela Apple for o Apple ID vinculado a ela (BL-35). Secrets: APPLE_SIWA_TEAM_ID,
// APPLE_SIWA_KEY_ID, APPLE_SIWA_CLIENT_ID, APPLE_SIWA_PRIVATE_KEY — sem eles
// responde 503 not_configured e o app segue com a exclusão (best-effort,
// nunca bloqueia a exclusão exigida pela App Store). Não loga código/token.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import {
  appleSubjects, hasAppleIdentity, isPlausibleCode, readAppleConfig, revokeWithAuthorizationCode,
} from '../_shared/apple_revoke.ts'

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'method_not_allowed' }, 405)
  const authorization = req.headers.get('Authorization') ?? ''
  if (!authorization.startsWith('Bearer ')) return json({ error: 'unauthorized' }, 401)

  const admin = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  )
  const { data: { user }, error } = await admin.auth.getUser(authorization.slice(7))
  if (error || !user) return json({ error: 'unauthorized' }, 401)
  if (!hasAppleIdentity(user)) return json({ revoked: false, reason: 'not_apple' })

  const cfg = readAppleConfig(Deno.env)
  if (!cfg) return json({ revoked: false, reason: 'not_configured' }, 503)

  let code: unknown
  try { code = (await req.json())?.authorization_code } catch (_) { code = null }
  if (!isPlausibleCode(code)) return json({ revoked: false, reason: 'invalid_code' }, 400)

  const subjects = appleSubjects(user)
  if (subjects.length === 0) return json({ revoked: false, reason: 'identity_unverified' }, 409)

  const outcome = await revokeWithAuthorizationCode(cfg, code, subjects)
  // Só o resultado: nunca código, token, sub ou e-mail.
  console.log(`apple-revoke-token: ${outcome}`)
  if (outcome === 'revoked') return json({ revoked: true })
  const status = outcome === 'invalid_code' ? 400
    : (outcome === 'identity_mismatch' || outcome === 'identity_unverified') ? 409
    : 502
  return json({ revoked: false, reason: outcome }, status)
})
