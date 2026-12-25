// supabase/functions/enviar-hidratacao/index.ts
// Cron de lembrete de hidratação. Autenticação: header x-cron-secret
// (CRON_SECRET). Categoria: hydration.

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { runReminderCron } from '../_shared/reminder_cron.ts'

serve((req) =>
  runReminderCron(req, {
    name: 'enviar-hidratacao',
    category: 'hydration',
    title: 'Lembrete de Hidratação',
    body: '💦Hora de beber água! Mantenha-se hidratado💦',
    apnsBody: 'Hora de beber água! Mantenha-se hidratado.',
    successMessage: 'Notificações enviadas',
  })
)
