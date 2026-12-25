// Regras puras da exclusão de conta (P7).

/// Payload de um JWT já VALIDADO por auth.getUser (aqui só lemos claims).
// deno-lint-ignore no-explicit-any
export function jwtPayload(token: string): Record<string, any> | null {
  const part = token.split('.')[1]
  if (!part) return null
  try {
    const b64 = part.replace(/-/g, '+').replace(/_/g, '/').padEnd(Math.ceil(part.length / 4) * 4, '=')
    return JSON.parse(atob(b64))
  } catch (_) {
    return null
  }
}

/// Último login (claim `amr` do Supabase Auth: [{method, timestamp}]).
// deno-lint-ignore no-explicit-any
export function lastAuthAt(payload: Record<string, any> | null): number | null {
  const amr = Array.isArray(payload?.amr) ? payload!.amr : []
  const ts = amr
    .map((e: { timestamp?: unknown }) => (typeof e?.timestamp === 'number' ? e.timestamp : null))
    .filter((t: number | null): t is number => t != null)
  return ts.length ? Math.max(...ts) : null
}

/// Reautenticação recente: login nos últimos [maxAgeSeconds].
export function recentlyAuthenticated(
  // deno-lint-ignore no-explicit-any
  payload: Record<string, any> | null, nowSeconds: number, maxAgeSeconds = 600,
): boolean {
  const at = lastAuthAt(payload)
  return at != null && nowSeconds - at <= maxAgeSeconds && at <= nowSeconds + 60
}
