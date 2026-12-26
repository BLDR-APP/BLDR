// garmin-auth — conexão Garmin (OAuth2 PKCE). Chamado pelo app com o JWT do
// usuário (verify_jwt = true). Ações (body.action):
//   start       → gera state + code_verifier (guardados no servidor) e devolve
//                 a URL de autorização para o ASWebAuthenticationSession.
//   exchange    → { code, state }: compatibilidade; o fluxo atual conclui em
//                 garmin-oauth-callback (redirect_uri HTTPS).
//   status      → { connected, status, permissions, last_data_at } (sem tokens).
//   disconnect  → { force_local? }: renova o token se preciso, DELETE
//                 user/registration e remove os tokens. Resposta
//                 { connected:false, outcome } com outcome revoked |
//                 already_removed | local_only (revogação não confirmada) |
//                 not_connected; falha temporária → 502 { outcome: 'retry' }.
//                 Nunca trata 401 como revogação (Garmin Rev 2.1, R1.3).
// Sem GARMIN_CLIENT_ID/SECRET/REDIRECT_URI → 503 "não configurada" (estado
// real; o app mostra "Em breve"/indisponível, nunca conexão simulada).
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import {
  buildAuthorizeUrl, deregisterUser, GarminAuthError, newCodeVerifier, newState,
  readGarminConfig, refreshTokens,
} from '../_shared/garmin.ts'
import {
  disconnectGarmin, ensureFreshToken, refreshTokenAging, supabaseTokenDeps,
} from '../_shared/garmin_tokens.ts'
import {
  completeConnection, isWellFormedState, supabaseConnectDeps,
} from '../_shared/garmin_connect.ts'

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
      // Último PUSH real deste usuário (recepção durável, migration 046).
      // Sem a tabela ainda (antes da migration): null, sem erro para o app.
      let lastDataAt: string | null = null
      if (data) {
        const { data: last, error: lastError } = await admin.schema('bldr_club')
          .from('garmin_push_events').select('received_at')
          .eq('user_id', user.id).not('payload', 'is', null)
          .order('received_at', { ascending: false }).limit(1).maybeSingle()
        if (!lastError) lastDataAt = last?.received_at ?? null
      }
      // Rev 2.2: refresh token perto de vencer (3 meses, D01 §3) e conta sem
      // PUSH → renovação oportunista aqui (condicional e rara; com lease).
      // Sem isso, conexões inativas perderiam a capacidade de desregistrar.
      const cfgStatus = readGarminConfig()
      if (data && cfgStatus) {
        const deps = supabaseTokenDeps(admin, (rt) => refreshTokens(cfgStatus, rt))
        const work = deps.read(user.id).then(async (row) => {
          if (refreshTokenAging(row)) await ensureFreshToken(deps, user.id, { force: true })
        }).catch(() => {})
        // deno-lint-ignore no-explicit-any
        const rt = (globalThis as any).EdgeRuntime
        if (rt?.waitUntil) rt.waitUntil(work)
      }
      return json({
        configured: readGarminConfig() != null,
        connected: data != null,
        status: data?.status ?? null,
        permissions: data?.permissions ?? [],
        connected_at: data?.connected_at ?? null,
        last_data_at: lastDataAt,
      })
    }

    const cfg = readGarminConfig()

    if (action === 'disconnect') {
      if (!cfg) {
        // Sem credenciais do app não há como renovar nem revogar: só apagar.
        await tokens.delete().eq('user_id', user.id)
        return json({ connected: false, outcome: 'local_only' })
      }
      const outcome = await disconnectGarmin({
        ...supabaseTokenDeps(admin, (rt) => refreshTokens(cfg, rt)),
        deregister: (at) => deregisterUser(at),
        async deleteTokens(userId) {
          const { error } = await tokens.delete().eq('user_id', userId)
          if (error) throw new Error('garmin_tokens delete')
        },
      }, user.id, { forceLocal: body?.force_local === true })
      if (outcome === 'retry') {
        // Tokens mantidos para nova tentativa: não deixar a Garmin enviando
        // dados de alguém que acredita ter desconectado.
        return json({ error: 'Não foi possível revogar o acesso na Garmin. Tente novamente.', outcome }, 502)
      }
      return json({ connected: false, outcome })
    }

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

    // Compatibilidade: o caminho principal é garmin-oauth-callback (HTTPS).
    if (action === 'exchange') {
      const code = typeof body.code === 'string' ? body.code : ''
      const state = typeof body.state === 'string' ? body.state : ''
      if (!code || !isWellFormedState(state)) return json({ error: 'Código ou state ausente' }, 400)
      const r = await completeConnection(supabaseConnectDeps(admin, cfg),
        { state, code, expectedUserId: user.id })
      switch (r.outcome) {
        case 'connected': return json({ connected: true, permissions: r.permissions ?? [] })
        case 'expired': return json({ error: 'Sessão de conexão expirada. Tente novamente.' }, 400)
        case 'conflict': return json({ error: 'Esta conta Garmin já está conectada a outro usuário BLDR.' }, 409)
        case 'denied': return json({ error: 'A Garmin recusou a autorização. Tente novamente.' }, 502)
        default: return json({ error: 'Falha ao salvar a conexão Garmin' }, 500)
      }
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
