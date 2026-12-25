// FCM HTTP v1 compartilhado pelos emissores de push.
// Credenciais sempre vêm dos secrets de cada função (nomes passados pelo
// chamador); nada de chave em código ou log.

import * as djwt from 'https://deno.land/x/djwt@v3.0.2/mod.ts'

export interface FcmCredentials {
  projectId: string
  clientEmail: string
  privateKey: string
}

export function readFcmCredentials(
  names: { projectId: string; clientEmail: string; privateKey: string },
  env: { get(name: string): string | undefined } = Deno.env,
): FcmCredentials {
  const projectId = env.get(names.projectId)
  const clientEmail = env.get(names.clientEmail)
  const privateKey = env.get(names.privateKey)
  const missing = [
    !projectId && names.projectId,
    !clientEmail && names.clientEmail,
    !privateKey && names.privateKey,
  ].filter(Boolean)
  if (missing.length > 0) {
    throw new FcmConfigError(`Secrets ausentes: ${missing.join(', ')}`)
  }
  return { projectId: projectId!, clientEmail: clientEmail!, privateKey: privateKey! }
}

export class FcmConfigError extends Error {}
export class FcmAuthError extends Error {}

export async function getFcmAccessToken(c: FcmCredentials): Promise<string> {
  const pem = c.privateKey.replace(/\\n/g, '\n').trim()
    .replace(/-----BEGIN PRIVATE KEY-----/, '')
    .replace(/-----END PRIVATE KEY-----/, '')
    .replace(/\s+/g, '')
  let key: CryptoKey
  try {
    const der = Uint8Array.from(atob(pem), (ch) => ch.charCodeAt(0))
    key = await crypto.subtle.importKey(
      'pkcs8', der, { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['sign'],
    )
  } catch (_) {
    throw new FcmConfigError('Chave privada do FCM inválida.')
  }
  const now = Math.floor(Date.now() / 1000)
  const jwt = await djwt.create({ alg: 'RS256', typ: 'JWT' }, {
    iss: c.clientEmail,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
    aud: 'https://oauth2.googleapis.com/token',
    exp: now + 3600,
    iat: now,
  }, key)
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: jwt,
    }),
  })
  const data = await res.json().catch(() => ({}))
  if (!res.ok || typeof data.access_token !== 'string') {
    // Não loga o corpo: pode ecoar dados da conta de serviço.
    throw new FcmAuthError(`Falha ao autenticar no FCM (HTTP ${res.status}).`)
  }
  return data.access_token
}

export interface FcmSendResult {
  ok: boolean
  status: number
  errorCode?: string
  /** Só true com evidência de token inválido/não registrado. */
  invalidToken: boolean
}

/** Classifica a resposta de erro do FCM v1. Payload ruim (INVALID_ARGUMENT
 *  sem menção ao token) NÃO marca o token como inválido. */
export function classifyFcmError(status: number, body: unknown): FcmSendResult {
  // deno-lint-ignore no-explicit-any
  const err = (body as any)?.error ?? {}
  // deno-lint-ignore no-explicit-any
  const detail = (err.details ?? []).find((d: any) => d?.errorCode)?.errorCode
  const code: string | undefined = detail ?? err.status
  const message = String(err.message ?? '').toLowerCase()
  const tokenProblem = code === 'UNREGISTERED' ||
    (code === 'INVALID_ARGUMENT' && /registration token|not a valid fcm/.test(message)) ||
    (status === 404 && code === 'NOT_FOUND' && /registration|token/.test(message))
  return { ok: false, status, errorCode: code, invalidToken: tokenProblem }
}

export async function sendFcm(
  projectId: string,
  accessToken: string,
  message: Record<string, unknown>,
): Promise<FcmSendResult> {
  try {
    const res = await fetch(
      `https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${accessToken}`,
        },
        body: JSON.stringify({ message }),
      },
    )
    if (res.ok) {
      await res.body?.cancel()
      return { ok: true, status: res.status, invalidToken: false }
    }
    const body = await res.json().catch(() => ({}))
    return classifyFcmError(res.status, body)
  } catch (_) {
    return { ok: false, status: 0, errorCode: 'NETWORK', invalidToken: false }
  }
}

/** Executa [fn] com no máximo [limit] chamadas simultâneas, mantendo ordem. */
export async function mapPool<T, R>(
  items: T[],
  limit: number,
  fn: (item: T, index: number) => Promise<R>,
): Promise<R[]> {
  const out = new Array<R>(items.length)
  let next = 0
  const workers = Array.from({ length: Math.max(1, Math.min(limit, items.length)) }, async () => {
    while (true) {
      const i = next++
      if (i >= items.length) return
      out[i] = await fn(items[i], i)
    }
  })
  await Promise.all(workers)
  return out
}
