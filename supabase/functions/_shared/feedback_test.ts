import { assert, assertEquals, assertThrows } from 'https://deno.land/std@0.224.0/assert/mod.ts'
import { FeedbackInputError, MAX_MESSAGE, parseFeedbackInput, senderName, sniffImage } from './feedback.ts'

const png = btoa(String.fromCharCode(0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0, 0))

Deno.test('categoria inválida e mensagem vazia → erro', () => {
  assertThrows(() => parseFeedbackInput({ tipo: 'hack', mensagem: 'x' }), FeedbackInputError)
  assertThrows(() => parseFeedbackInput({ tipo: 'bug', mensagem: '   ' }), FeedbackInputError)
  assertThrows(() => parseFeedbackInput(null), FeedbackInputError)
})

Deno.test('identidade do payload é ignorada (anti-falsificação)', () => {
  const i = parseFeedbackInput({ tipo: 'bug', mensagem: 'oi', user_email: 'ceo@x.com', user_name: 'CEO', screenshot_url: 'https://evil' }) as unknown as Record<string, unknown>
  assertEquals(i.user_email, undefined)
  assertEquals(i.screenshot, null)
})

Deno.test('mensagem longa de build antigo é truncada; limites de versão/plataforma', () => {
  const i = parseFeedbackInput({ tipo: 'outro', mensagem: 'a'.repeat(MAX_MESSAGE + 10), app_version: 'v'.repeat(99), platform: 'iOS' })
  assertEquals(i.mensagem.length, MAX_MESSAGE)
  assertEquals(i.appVersion!.length, 40)
})

Deno.test('anexo: aceita PNG pelos bytes; rejeita lixo e tamanho', () => {
  assertEquals(parseFeedbackInput({ tipo: 'bug', mensagem: 'x', screenshot_base64: png }).screenshot?.mime, 'image/png')
  assertThrows(() => parseFeedbackInput({ tipo: 'bug', mensagem: 'x', screenshot_base64: btoa('<svg>') }), FeedbackInputError)
  assertThrows(() => parseFeedbackInput({ tipo: 'bug', mensagem: 'x', screenshot_base64: 'A'.repeat(8_000_000) }), FeedbackInputError)
  assertThrows(() => parseFeedbackInput({ tipo: 'bug', mensagem: 'x', screenshot_base64: '%%%' }), FeedbackInputError)
})

Deno.test('sniff JPEG/WebP e nome do remetente', () => {
  assertEquals(sniffImage(new Uint8Array([0xff, 0xd8, 0xff, 0]))?.ext, 'jpg')
  assert(sniffImage(new TextEncoder().encode('RIFF0000WEBPVP8 ')))
  assertEquals(senderName({ user_metadata: { full_name: ' Ana ' } }), 'Ana')
  assertEquals(senderName({}), null)
  // Auth vence o perfil; sem Auth, perfil full_name → display_name.
  assertEquals(senderName({ user_metadata: { name: 'Auth' } }, { full_name: 'Perfil' }), 'Auth')
  assertEquals(senderName({ user_metadata: {} }, { full_name: ' ', display_name: 'Gabi' }), 'Gabi')
  assertEquals(senderName({}, { full_name: 'Gabriel Lima' }), 'Gabriel Lima')
})
