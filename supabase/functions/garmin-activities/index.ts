// garmin-activities — receptor de PUSH do Garmin Connect Developer Program.
// O plano Starter é "Push only" (Overview do programa, 25/12/2026): a Garmin
// chama esta URL; o app não consulta a Garmin diretamente.
//
// Autenticação: a Garmin não envia JWT do Supabase (verify_jwt = false). A URL
// cadastrada no portal leva ?token=<GARMIN_WEBHOOK_TOKEN>, comparado em tempo
// constante. Sem o secret → 503.
//
// Formato do PUSH: os nomes dos tipos de resumo e dos campos NÃO estão na
// documentação pública lida. Por isso:
//   * todo evento é registrado em public.wearable_webhook_events
//     (provider 'garmin', deduplicado por trace_id) — nada se perde;
//   * a normalização para public.wearable_activities só roda com
//     GARMIN_NORMALIZE_ACTIVITIES=true, depois de confirmar os campos com uma
//     conta real (docs/integrations/GARMIN_SETUP_GUIDE.md §7);
//   * a atividade entra como 'pending' e só conta após a confirmação do
//     usuário (fluxo existente confirm_wearable_activity), igual WHOOP.
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { timingSafeEqual } from '../_shared/cron_auth.ts'
import {
  eventTraceId, findOverlap, normalizeGarminActivity, pushEntries,
} from '../_shared/garmin_push.ts'

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json({ error: 'Método não suportado' }, 405)
  const expected = Deno.env.get('GARMIN_WEBHOOK_TOKEN') ?? ''
  if (expected.length < 32) return json({ error: 'Webhook Garmin não configurado' }, 503)
  const given = new URL(req.url).searchParams.get('token') ?? ''
  if (!timingSafeEqual(given, expected)) return json({ error: 'Não autorizado' }, 401)

  // deno-lint-ignore no-explicit-any
  let payload: any
  try { payload = await req.json() } catch (_) { return json({ error: 'JSON inválido' }, 400) }

  const admin = createClient(
    Deno.env.get('SUPABASE_URL') ?? '',
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '',
  )
  const normalize = Deno.env.get('GARMIN_NORMALIZE_ACTIVITIES') === 'true'
  const result = { received: 0, duplicates: 0, normalized: 0, skipped_overlap: 0, unknown_user: 0, deregistered: 0 }

  for (const { type, entry } of pushEntries(payload)) {
    result.received++
    const traceId = await eventTraceId(type, entry)
    const externalId = String(entry.summaryId ?? entry.activityId ?? traceId)
    const { error: dupError } = await admin.from('wearable_webhook_events').insert({
      trace_id: traceId, provider: 'garmin', event_type: type,
      external_activity_id: externalId, status: 'processing',
    })
    if (dupError) { result.duplicates++; continue } // PK: já recebido

    const finish = (status: 'completed' | 'error', message?: string) =>
      admin.from('wearable_webhook_events').update({
        status, error_message: message ?? null, processed_at: new Date().toISOString(),
      }).eq('trace_id', traceId)

    const garminUserId = typeof entry.userId === 'string' ? entry.userId : null
    const { data: link } = garminUserId
      ? await admin.schema('bldr_club').from('garmin_tokens').select('user_id')
          .eq('garmin_user_id', garminUserId).maybeSingle()
      : { data: null }
    if (!link) { result.unknown_user++; await finish('completed', 'unknown_user'); continue }

    // Revogação feita pelo usuário no Garmin Connect (nome do tipo a confirmar).
    if (type === 'deregistrations') {
      await admin.schema('bldr_club').from('garmin_tokens').delete().eq('user_id', link.user_id)
      result.deregistered++
      await finish('completed', 'deregistered')
      continue
    }
    if (type === 'userPermissionsChange' && Array.isArray(entry.permissions)) {
      await admin.schema('bldr_club').from('garmin_tokens')
        .update({ permissions: entry.permissions, updated_at: new Date().toISOString() })
        .eq('user_id', link.user_id)
      await finish('completed', 'permissions')
      continue
    }

    const activity = normalize && type === 'activities' ? normalizeGarminActivity(entry) : null
    if (!activity) { await finish('completed', normalize ? 'not_activity' : 'stored_raw'); continue }

    // Deduplicação entre provedores: mesma janela de outro wearable.
    const { data: nearby } = await admin.from('wearable_activities')
      .select('id, provider, started_at, ended_at')
      .eq('user_id', link.user_id).neq('provider', 'garmin')
      .lt('started_at', activity.ended_at).gt('ended_at', activity.started_at)
    const overlap = findOverlap(activity, nearby ?? [])
    if (overlap) {
      result.skipped_overlap++
      await finish('completed', `duplicate_of:${overlap.provider}:${overlap.id}`)
      continue
    }
    const { error } = await admin.from('wearable_activities').upsert(
      { ...activity, user_id: link.user_id, provider: 'garmin', status: 'pending' },
      { onConflict: 'provider,external_activity_id', ignoreDuplicates: true },
    )
    if (error) { await finish('error', 'insert_failed'); continue }
    result.normalized++
    await finish('completed')
  }
  // 200 sempre que autenticado: a Garmin reenvia em erro; falhas ficam no log.
  return json(result)
})
