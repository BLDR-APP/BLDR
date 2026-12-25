// supabase/functions/enviar-lembrete/index.ts
// Cron de lembrete de treino. Autenticação: header x-cron-secret (CRON_SECRET).
// Categoria: workout. Ver docs/profile/INFRASTRUCTURE_DEPLOYMENT_GUIDE.md.

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { runReminderCron } from '../_shared/reminder_cron.ts'

serve((req) =>
  runReminderCron(req, {
    name: 'enviar-lembrete',
    category: 'workout',
    title: 'Hora de Treinar!',
    body: 'Seu treino de hoje já está disponível. Vamos nessa!',
    apnsBody: 'Seu treino de hoje já está disponível. Vamos nessa!',
    successMessage: 'Notificações de lembrete enviadas',
  })
)
