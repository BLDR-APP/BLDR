// send-feedback — envia o feedback do app para a Central de Feedbacks do
// novo BLDR Admin (public.feedback em weaqnuktoyhvfcwzgnav).
//
// Causa da falha anterior (log de 25/12/2026): GESTAO_SUPABASE_URL ainda
// aponta para o Admin antigo (rfrfrpvswiczabioaofz), que não resolve mais.
// GESTAO_* também é usado por get-whats-new, então o feedback passa a usar
// secrets próprios (ADMIN_FEEDBACK_SUPABASE_URL / _SERVICE_KEY), sem mexer
// nos compartilhados.
//
// Segurança: sessão validada no Supabase do app (getUser); e-mail e nome vêm
// do usuário autenticado, nunca do payload. Limite de envios por usuário,
// reenvio idêntico devolve o mesmo protocolo, imagem validada pelos bytes e
// guardada no bucket PRIVADO "feedback" do Admin (URL assinada).
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import {
  DUPLICATE_WINDOW_MINUTES, FeedbackInputError, parseFeedbackInput, RATE_LIMIT, senderName,
} from '../_shared/feedback.ts'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status, headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  })

/// Validade da URL assinada do anexo gravada no feedback (1 ano).
const SIGNED_URL_SECONDS = 365 * 24 * 60 * 60

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders })
  if (req.method !== 'POST') return json({ error: 'Método não suportado' }, 405)

  const authorization = req.headers.get('Authorization') ?? ''
  if (!authorization.startsWith('Bearer ')) return json({ error: 'Não autorizado' }, 401)
  const app = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  )
  const { data: { user }, error: userError } =
    await app.auth.getUser(authorization.slice('Bearer '.length))
  if (userError || !user || user.is_anonymous) return json({ error: 'Sessão inválida' }, 401)

  // deno-lint-ignore no-explicit-any
  let body: any
  try { body = await req.json() } catch (_) { return json({ error: 'Corpo inválido' }, 400) }
  let input
  try { input = parseFeedbackInput(body) } catch (e) {
    if (e instanceof FeedbackInputError) return json({ error: e.message }, 400)
    throw e
  }

  const adminUrl = Deno.env.get('ADMIN_FEEDBACK_SUPABASE_URL') ?? ''
  const adminKey = Deno.env.get('ADMIN_FEEDBACK_SERVICE_KEY') ?? ''
  if (!adminUrl || !adminKey) {
    console.error('send-feedback: secrets ADMIN_FEEDBACK_* ausentes')
    return json({ error: 'Envio de feedback indisponível no momento' }, 503)
  }
  const admin = createClient(adminUrl, adminKey)
  const email = user.email ?? null

  try {
    // Reenvio (toque duplo / nova tentativa após timeout): mesmo protocolo.
    if (email) {
      const dupSince = new Date(Date.now() - DUPLICATE_WINDOW_MINUTES * 60_000).toISOString()
      const { data: dup } = await admin.from('feedback').select('protocolo')
        .eq('user_email', email).eq('tipo', input.tipo).eq('mensagem', input.mensagem)
        .gte('created_at', dupSince).limit(1).maybeSingle()
      if (dup?.protocolo) return json({ protocolo: dup.protocolo, duplicate: true })

      const since = new Date(Date.now() - RATE_LIMIT.windowMinutes * 60_000).toISOString()
      const { count } = await admin.from('feedback').select('id', { count: 'exact', head: true })
        .eq('user_email', email).gte('created_at', since)
      if ((count ?? 0) >= RATE_LIMIT.max) {
        return json({ error: 'Muitos envios em pouco tempo. Tente novamente em alguns minutos.' }, 429)
      }
    }

    let screenshotUrl: string | null = null
    if (input.screenshot) {
      const path = `app/${user.id}/${crypto.randomUUID()}.${input.screenshot.ext}`
      const { error: upError } = await admin.storage.from('feedback')
        .upload(path, input.screenshot.bytes, { contentType: input.screenshot.mime, upsert: false })
      if (upError) {
        console.error('send-feedback: falha no upload do anexo')
        return json({ error: 'Não foi possível enviar a imagem. Tente novamente.' }, 502)
      }
      const { data: signed } = await admin.storage.from('feedback')
        .createSignedUrl(path, SIGNED_URL_SECONDS)
      screenshotUrl = signed?.signedUrl && signed.signedUrl.length <= 1000 ? signed.signedUrl : null
    }

    let profile = null
    if (!senderName(user)) {
      const { data: p } = await app.from('user_profiles')
        .select('full_name, display_name').eq('id', user.id).maybeSingle()
      profile = p
    }

    const { data, error } = await admin.from('feedback').insert({
      tipo: input.tipo,
      mensagem: input.mensagem,
      screenshot_url: screenshotUrl,
      user_email: email,
      user_name: senderName(user, profile),
      app_version: input.appVersion,
      platform: input.platform,
    }).select('protocolo').single()
    if (error || !data?.protocolo) {
      console.error('send-feedback: falha ao inserir', error?.code ?? '')
      return json({ error: 'Não foi possível registrar seu feedback. Tente novamente.' }, 502)
    }
    return json({ protocolo: data.protocolo })
  } catch (_) {
    console.error('send-feedback: Admin indisponível')
    return json({ error: 'Não foi possível registrar seu feedback. Tente novamente.' }, 502)
  }
})
