// garmin-auth — conexão Garmin (OAuth2 PKCE). Chamado pelo app com o JWT do
// usuário (verify_jwt = true). Ações (body.action):
//   start       → gera state + code_verifier (guardados no servidor) e devolve
//                 a URL de autorização para o ASWebAuthenticationSession.
//   exchange    → { code, state }: troca o código, busca user id e permissões.
//   status      → { connected, status, permissions } (sem tokens).
//   disconnect  → DELETE user/registration na Garmin + remove os tokens.
// Sem GARMIN_CLIENT_ID/SECRET/REDIRECT_URI → 503 "não configurada" (estado
// real; o app mostra "Em breve"/indisponível, nunca conexão simulada).
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import {
  buildAuthorizeUrl, deleteRegistration, exchangeCode, GarminAuthError,
  garminGet, newCodeVerifier, newState, parsePermissions, readGarminConfig,
} from '../_shared/garmin.ts'

const JSON_HEADERS = { 'Content-Type': 'application/json' }
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: JSON_HEADERS })

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'Método não suportado' }, 405)
  const authorization = req.headers.get('Authorization') ?? ''
  if (!authorization.startsWith('Bearer ')) return json({ error: 'Não autorizado' }, 401)

  const admin = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  )
  const { data: { user }, error: userError } =
    await admin.auth.getUser(authorization.slice('Bearer '.length))
  if (userError || !user) return json({ error: 'Sessão inválida' }, 401)

  // deno-lint-ignore no-explicit-any
  let body: any = {}
  try { body = await req.json() } catch (_) { /* body vazio */ }
  const action = String(body?.action ?? '')
  const tokens = admin.schema('bldr_club').from('garmin_tokens')

  try {
    if (action === 'status') {
      const { data } = await tokens.select('status, permissions, connected_at')
        .eq('user_id', user.id).maybeSingle()
      return json({
        configured: readGarminConfig() != null,
        connected: data != null,
        status: data?.status ?? null,
        permissions: data?.permissions ?? [],
        connected_at: data?.connected_at ?? null,
      })
    }

    if (action === 'disconnect') {
      const { data } = await tokens.select('access_token').eq('user_id', user.id).maybeSingle()
      let garminRevoked = true
      if (data?.access_token) {
        try { garminRevoked = await deleteRegistration(data.access_token) } catch (_) { garminRevoked = false }
      }
      if (!garminRevoked) {
        // Mantém o token para nova tentativa: não deixar a Garmin enviando
        // dados de alguém que acredita ter desconectado.
        return json({ error: 'Não foi possível revogar o acesso na Garmin. Tente novamente.' }, 502)
      }
      await tokens.delete().eq('user_id', user.id)
      return json({ connected: false })
    }

    const cfg = readGarminConfig()
    if (!cfg) return json({ error: 'Integração Garmin ainda não configurada' }, 503)
    const states = admin.schema('bldr_club').from('garmin_oauth_states')

    if (action === 'start') {
      await states.delete().lt('expires_at', new Date().toISOString())
      const state = newState()
      const verifier = newCodeVerifier()
      const { error } = await states.insert({ state, user_id: user.id, code_verifier: verifier })
      if (error) return json({ error: 'Falha ao iniciar a conexão Garmin' }, 500)
      return json({ authorize_url: await buildAuthorizeUrl(cfg, state, verifier), state })
    }

    if (action === 'exchange') {
      const code = typeof body.code === 'string' ? body.code : ''
      const state = typeof body.state === 'string' ? body.state : ''
      if (!code || !state) return json({ error: 'Código ou state ausente' }, 400)
      const { data: pending } = await states.select('user_id, code_verifier, expires_at')
        .eq('state', state).maybeSingle()
      await states.delete().eq('state', state) // uso único
      if (!pending || pending.user_id !== user.id ||
          new Date(pending.expires_at).getTime() < Date.now()) {
        return json({ error: 'Sessão de conexão expirada. Tente novamente.' }, 400)
      }
      const set = await exchangeCode(cfg, code, pending.code_verifier)
      const idBody = await garminGet('/user/id', set.accessToken)
      const garminUserId = typeof idBody?.userId === 'string' ? idBody.userId : null
      let permissions: string[] = []
      try { permissions = parsePermissions(await garminGet('/user/permissions', set.accessToken)) } catch (_) { /* opcional */ }

      // Uma conta Garmin só pode estar ligada a um usuário BLDR.
      if (garminUserId) {
        const { data: other } = await tokens.select('user_id')
          .eq('garmin_user_id', garminUserId).neq('user_id', user.id).maybeSingle()
        if (other) return json({ error: 'Esta conta Garmin já está conectada a outro usuário BLDR.' }, 409)
      }
      const { error } = await tokens.upsert({
        user_id: user.id,
        access_token: set.accessToken,
        refresh_token: set.refreshToken,
        expires_at: set.expiresAt,
        refresh_expires_at: set.refreshExpiresAt,
        garmin_user_id: garminUserId,
        scopes: set.scopes,
        permissions,
        status: 'connected',
        updated_at: new Date().toISOString(),
      }, { onConflict: 'user_id' })
      if (error) return json({ error: 'Falha ao salvar a conexão Garmin' }, 500)
      return json({ connected: true, permissions })
    }

    return json({ error: 'Ação inválida' }, 400)
  } catch (error) {
    if (error instanceof GarminAuthError) {
      return json({ error: 'A Garmin recusou a autorização. Tente novamente.' }, 502)
    }
    console.error('garmin-auth:', error instanceof Error ? error.message : 'erro')
    return json({ error: 'Erro inesperado na conexão Garmin' }, 500)
  }
})
