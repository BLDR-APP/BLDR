// garmin-oauth-callback — redirect_uri HTTPS cadastrado no Garmin Developer
// Portal. Quem chama é o navegador do ASWebAuthenticationSession / Custom Tab
// (sem JWT do BLDR: verify_jwt = false). A autenticação é a própria
// transação OAuth: state aleatório de uso único, ligado ao usuário em
// garmin-auth "start", com validade de 10 min; o code_verifier nunca sai do
// servidor.
//
// Sempre responde 302 para o endereço FIXO bldr://garmin/callback com
// ?result=<connected|denied|expired|conflict|failed|invalid>&state=<state>.
// O FlutterWebAuth2 captura esse redirect e devolve ao app. Nada de code,
// tokens ou erro da Garmin na URL ou no log.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { readGarminConfig } from '../_shared/garmin.ts'
import {
  appReturnUrl, completeConnection, isWellFormedState, supabaseConnectDeps,
} from '../_shared/garmin_connect.ts'

const redirect = (location: string) => new Response(null, {
  status: 302,
  headers: {
    Location: location,
    'Cache-Control': 'no-store',
    'Referrer-Policy': 'no-referrer',
  },
})

Deno.serve(async (req) => {
  if (req.method !== 'GET') return new Response(null, { status: 405 })
  const params = new URL(req.url).searchParams
  const state = params.get('state')
  if (!isWellFormedState(state)) return redirect(appReturnUrl('invalid'))

  const cfg = readGarminConfig()
  if (!cfg) return redirect(appReturnUrl('failed', state))

  const admin = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  )
  try {
    const { outcome } = await completeConnection(supabaseConnectDeps(admin, cfg), {
      state,
      code: params.get('code'),
      oauthError: params.get('error'),
    })
    if (outcome !== 'connected') console.warn('garmin-oauth-callback:', outcome)
    return redirect(appReturnUrl(outcome, state))
  } catch (_) {
    console.error('garmin-oauth-callback: erro inesperado')
    return redirect(appReturnUrl('failed', state))
  }
})
