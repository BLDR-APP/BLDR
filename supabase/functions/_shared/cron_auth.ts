// Autenticação dos Crons (enviar-lembrete, enviar-hidratacao).
//
// Estado definitivo: o Cron envia o header `x-cron-secret` com o valor do
// secret CRON_SECRET. Sem secret configurado, ou com valor errado, a função
// recusa (401/503) e não envia nada.
//
// Transição controlada: enquanto os Crons ainda não mandam o header, o
// responsável pode definir CRON_AUTH_TRANSITION=true. Nesse modo, uma chamada
// SEM header é aceita com aviso no log; uma chamada com header ERRADO continua
// recusada. Remover CRON_AUTH_TRANSITION assim que os Crons forem atualizados.

export type CronAuthResult =
  | { ok: true; transition: boolean }
  | { ok: false; status: number; error: string }

type Env = { get(name: string): string | undefined }

export function timingSafeEqual(a: string, b: string): boolean {
  const ea = new TextEncoder().encode(a)
  const eb = new TextEncoder().encode(b)
  let diff = ea.length ^ eb.length
  const len = Math.max(ea.length, eb.length)
  for (let i = 0; i < len; i++) diff |= (ea[i] ?? 0) ^ (eb[i] ?? 0)
  return diff === 0
}

export function authorizeCron(req: Request, env: Env = Deno.env): CronAuthResult {
  const secret = env.get('CRON_SECRET') ?? ''
  const transition = env.get('CRON_AUTH_TRANSITION') === 'true'
  const provided = req.headers.get('x-cron-secret')

  if (provided != null) {
    if (secret.length < 16) {
      return { ok: false, status: 503, error: 'Cron sem secret configurado.' }
    }
    return timingSafeEqual(provided, secret)
      ? { ok: true, transition: false }
      : { ok: false, status: 401, error: 'Não autorizado.' }
  }

  if (transition) {
    console.warn('cron_auth: chamada sem x-cron-secret aceita (CRON_AUTH_TRANSITION=true)')
    return { ok: true, transition: true }
  }
  if (secret.length < 16) {
    return { ok: false, status: 503, error: 'Cron sem secret configurado.' }
  }
  return { ok: false, status: 401, error: 'Não autorizado.' }
}
