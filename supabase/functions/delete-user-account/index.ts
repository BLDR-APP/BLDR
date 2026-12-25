// delete-user-account — exclusão de conta (P7).
// 1. Usuário validado por auth.getUser (verify_jwt = false em produção; a
//    validação é feita aqui).
// 2. Reautenticação recente (claim amr ≤ ACCOUNT_DELETE_MAX_AUTH_AGE s,
//    padrão 600). Com ACCOUNT_DELETE_REQUIRE_REAUTH=true → senão 401
//    { code: 'reauth_required' }. O app novo sempre reautentica antes.
// 3. Garmin: DELETE user/registration (exigido pela Garmin), melhor esforço.
// 4. Stripe legado: cancela a assinatura ativa e remove o customer (mantido
//    do comportamento anterior — a conta deixa de existir, a cobrança também).
//    App Store / Google Play não podem ser cancelados pelo servidor: o app
//    avisa o usuário antes.
// 5. auth.admin.deleteUser → cascatas do banco.
// Erros: mensagem pt-BR genérica; detalhes só no log, sem dados sensíveis.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import Stripe from 'https://esm.sh/stripe@11.1.0?target=deno'
import { jwtPayload, recentlyAuthenticated } from '../_shared/account_deletion.ts'
import { deleteRegistration } from '../_shared/garmin.ts'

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
    // Garmin (melhor esforço; a linha some na cascata de auth.users).
    const { data: garmin } = await admin.schema('bldr_club').from('garmin_tokens')
      .select('access_token').eq('user_id', user.id).maybeSingle()
    if (garmin?.access_token) {
      try { steps.garmin = (await deleteRegistration(garmin.access_token)) ? 'revoked' : 'failed' } catch (_) { steps.garmin = 'failed' }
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
