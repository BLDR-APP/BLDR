// Contrato do send-feedback (validado contra public.feedback do novo BLDR
// Admin weaqnuktoyhvfcwzgnav em 25/12/2026, leitura read-only):
//   tipo ∈ bug|sugestao|reclamacao|outro · mensagem 1–5000 (trim) ·
//   user_email ≤320 · user_name ≤200 · app_version ≤40 · platform ≤40 ·
//   screenshot_url ≤1000 · protocolo gerado pelo banco (FB-000001).
// Identidade do remetente: SEMPRE do usuário autenticado (servidor), nunca
// do payload.

export const FEEDBACK_TYPES = ['bug', 'sugestao', 'reclamacao', 'outro'] as const
export type FeedbackType = typeof FEEDBACK_TYPES[number]

export const MAX_MESSAGE = 5000
export const MAX_SCREENSHOT_BYTES = 5 * 1024 * 1024
/// Envios por usuário numa janela (proteção contra abuso).
export const RATE_LIMIT = { max: 5, windowMinutes: 10 }
/// Mesmo texto do mesmo usuário nesta janela = reenvio (devolve o protocolo).
export const DUPLICATE_WINDOW_MINUTES = 2

export class FeedbackInputError extends Error {}

export interface FeedbackInput {
  tipo: FeedbackType
  mensagem: string
  appVersion: string | null
  platform: string | null
  screenshot: { bytes: Uint8Array; mime: string; ext: string } | null
}

const clip = (v: unknown, max: number): string | null =>
  typeof v === 'string' && v.trim() ? v.trim().slice(0, max) : null

/// Assinatura binária → tipo real (não confiar no mime declarado).
export function sniffImage(b: Uint8Array): { mime: string; ext: string } | null {
  if (b.length >= 8 && b[0] === 0x89 && b[1] === 0x50 && b[2] === 0x4e && b[3] === 0x47) {
    return { mime: 'image/png', ext: 'png' }
  }
  if (b.length >= 3 && b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff) {
    return { mime: 'image/jpeg', ext: 'jpg' }
  }
  if (b.length >= 12 && String.fromCharCode(...b.slice(0, 4)) === 'RIFF' &&
      String.fromCharCode(...b.slice(8, 12)) === 'WEBP') {
    return { mime: 'image/webp', ext: 'webp' }
  }
  return null
}

function decodeBase64(s: string): Uint8Array {
  const bin = atob(s.replace(/^data:[^,]*,/, ''))
  const out = new Uint8Array(bin.length)
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i)
  return out
}

/// Valida o corpo. Campos de identidade (user_email/user_name) e o legado
/// screenshot_url (builds antigos apontavam para um bucket inexistente) são
/// ignorados de propósito.
// deno-lint-ignore no-explicit-any
export function parseFeedbackInput(body: any): FeedbackInput {
  if (!body || typeof body !== 'object') throw new FeedbackInputError('Corpo inválido')
  const tipo = body.tipo
  if (!FEEDBACK_TYPES.includes(tipo)) throw new FeedbackInputError('Tipo inválido')
  if (typeof body.mensagem !== 'string' || !body.mensagem.trim()) {
    throw new FeedbackInputError('Descreva sua solicitação')
  }
  // Builds antigos juntavam a conversa inteira: truncar em vez de rejeitar.
  const mensagem = body.mensagem.trim().slice(0, MAX_MESSAGE)

  let screenshot: FeedbackInput['screenshot'] = null
  if (body.screenshot_base64 != null) {
    if (typeof body.screenshot_base64 !== 'string' ||
        body.screenshot_base64.length > Math.ceil(MAX_SCREENSHOT_BYTES * 4 / 3) + 64) {
      throw new FeedbackInputError('Imagem muito grande (máx. 5 MB)')
    }
    let bytes: Uint8Array
    try { bytes = decodeBase64(body.screenshot_base64) } catch (_) {
      throw new FeedbackInputError('Imagem inválida')
    }
    if (bytes.length === 0 || bytes.length > MAX_SCREENSHOT_BYTES) {
      throw new FeedbackInputError('Imagem muito grande (máx. 5 MB)')
    }
    const kind = sniffImage(bytes)
    if (!kind) throw new FeedbackInputError('Formato de imagem não suportado (PNG, JPEG ou WebP)')
    screenshot = { bytes, ...kind }
  }
  return {
    tipo,
    mensagem,
    appVersion: clip(body.app_version, 40),
    platform: clip(body.platform, 40),
    screenshot,
  }
}

/// Nome exibido na Central: metadados do Auth e, se vazios, o perfil do app
/// (public.user_profiles: full_name → display_name). Tudo do servidor.
// deno-lint-ignore no-explicit-any
export function senderName(user: any, profile?: any): string | null {
  const m = user?.user_metadata ?? {}
  return clip(m.full_name, 200) ?? clip(m.name, 200) ??
    clip(profile?.full_name, 200) ?? clip(profile?.display_name, 200)
}
