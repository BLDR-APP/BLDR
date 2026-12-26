// delete-user-account — exclusão de conta (P7).
// 1. Usuário validado por auth.getUser (verify_jwt = false em produção; a
//    validação é feita aqui).
// 2. Reautenticação recente (claim amr ≤ ACCOUNT_DELETE_MAX_AUTH_AGE s,
//    padrão 600). Com ACCOUNT_DELETE_REQUIRE_REAUTH=true → senão 401
//    { code: 'reauth_required' }. O app novo sempre reautentica antes.
// 3. Garmin (Rev 2.4): disconnectGarmin com forceLocal — renova o token se
//    preciso, DELETE user/registration e apaga os tokens ANTES de excluir o
//    usuário (PUSH posterior vira unknown_user, sem conteúdo). Dados brutos,
//    normalizados e derivados (garmin_push_events, garmin_health_summaries,
//    wearable_activities) somem na cascata de auth.users.
// 4. Stripe legado: cancela a assinatura ativa e remove o customer (mantido
//    do comportamento anterior — a conta deixa de existir, a cobrança também).
//    App Store / Google Play não podem ser cancelados pelo servidor: o app
//    avisa o usuário antes.
// 5. auth.admin.deleteUser → cascatas do banco.
// Erros: mensagem pt-BR genérica; detalhes só no log, sem dados sensíveis.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import Stripe from 'https://esm.sh/stripe@11.1.0?target=deno'
import { jwtPayload, recentlyAuthenticated } from '../_shared/account_deletion.ts'
import { deregisterUser, readGarminConfig, refreshTokens } from '../_shared/garmin.ts'
import { disconnectGarmin, supabaseTokenDeps } from '../_shared/garmin_tokens.ts'

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'Método não suportado' }, 405)
  const authorization = req.headers.get('Authorization') ?? ''
  if (!authorization.startsWith('Bearer ')) return json({ error: 'Não autorizado' }, 401)
  const token = authorization.slice('Bearer '.length)

  const admin = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  )
  const { data: { user }, error: userError } = await admin.auth.getUser(token)
  if (userError || !user) return json({ error: 'Sessão inválida. Entre novamente.' }, 401)

  const maxAge = Number(Deno.env.get('ACCOUNT_DELETE_MAX_AUTH_AGE') ?? '600') || 600
  const recent = recentlyAuthenticated(jwtPayload(token), Math.floor(Date.now() / 1000), maxAge)
  // Builds publicados antes da P7 não reautenticam: exigir só depois que a
  // versão nova estiver nas lojas (ACCOUNT_DELETE_REQUIRE_REAUTH=true), para
  // não impedir a exclusão (requisito da App Store) nos apps antigos.
  if (!recent) {
    if (Deno.env.get('ACCOUNT_DELETE_REQUIRE_REAUTH') === 'true') {
      return json({ code: 'reauth_required', error: 'Confirme sua identidade para excluir a conta.' }, 401)
    }
    console.log('delete-user-account: sem reautenticação recente (app antigo), permitido pela transição')
  }

  const steps: Record<string, string> = {}
  try {
    // Garmin: revoga e apaga tokens antes da exclusão (nunca bloqueia a exclusão).
    const tokens = () => admin.schema('bldr_club').from('garmin_tokens')
    const { data: garmin } = await tokens().select('user_id').eq('user_id', user.id).maybeSingle()
    if (garmin) {
      const cfg = readGarminConfig()
      const deleteTokens = async (uid: string) => {
        const { error } = await tokens().delete().eq('user_id', uid)
        if (error) throw new Error('garmin_tokens delete')
      }
      try {
        steps.garmin = cfg
          ? await disconnectGarmin({
            ...supabaseTokenDeps(admin, (rt) => refreshTokens(cfg, rt)),
            deregister: (at) => deregisterUser(at),
            deleteTokens,
          }, user.id, { forceLocal: true })
          : (await deleteTokens(user.id), 'local_only')
      } catch (_) {
        steps.garmin = 'failed'
        await deleteTokens(user.id).catch(() => {})
      }
    }

    // Stripe legado.
    const { data: sub } = await admin.from('user_subscriptions')
      .select('stripe_subscription_id, stripe_customer_id')
      .eq('user_id', user.id).in('status', ['active', 'trialing'])
      .not('stripe_subscription_id', 'is', null).maybeSingle()
    if (sub?.stripe_subscription_id) {
      const key = Deno.env.get('STRIPE_SECRET_KEY')
      if (!key) {
        console.error('delete-user-account: STRIPE_SECRET_KEY ausente; exclusão interrompida')
        return json({ error: 'Não foi possível excluir a conta agora. Tente de novo mais tarde.' }, 503)
      }
      const stripe = new Stripe(key, { apiVersion: '2022-11-15', httpClient: Stripe.createFetchHttpClient() })
      try { await stripe.subscriptions.cancel(sub.stripe_subscription_id); steps.stripe = 'canceled' } catch (_) { steps.stripe = 'cancel_failed_or_already' }
      if (sub.stripe_customer_id) {
        try { await stripe.customers.del(sub.stripe_customer_id) } catch (_) { /* já removido */ }
      }
    }

    const { error: deleteError } = await admin.auth.admin.deleteUser(user.id)
    if (deleteError) throw deleteError
    console.log('delete-user-account: ok', JSON.stringify(steps))
    return json({ deleted: true })
  } catch (error) {
    console.error('delete-user-account: falha', error instanceof Error ? error.name : 'erro', JSON.stringify(steps))
    return json({ error: 'Não foi possível excluir a conta. Tente de novo.' }, 500)
  }
})
