# Authentication V2 — Checklist de QA físico

Usar e-mails de teste próprios. Não excluir contas reais nem comprar.

## Login (18:13)
- [ ] Conta existente com onboarding concluído → Dashboard
- [ ] Conta com onboarding incompleto → Onboarding
- [ ] Senha errada → toast "E-mail ou senha incorretos."
- [ ] Autofill/Chaves do iCloud/Google Password Manager preenchem e-mail e senha
- [ ] Apple (iOS) → entra; cancelar → aviso, sem travar
- [ ] Google → navegador → volta ao app logado
- [ ] Assinante ativo continua com acesso ao CLUB (identidade RevenueCat)

## Cadastro (18:14) + Verificação (18:18)
- [ ] Requisitos de senha marcam em tempo real
- [ ] Sem aceite → bloqueia
- [ ] Criar conta → e-mail com código **e** link (após §2 do guia)
- [ ] Código correto → onboarding; username salvo no perfil
- [ ] Código errado/expirado → erro; reenviar só após 60 s
- [ ] Colar o código e autofill do código do e-mail (iOS)
- [ ] Build antigo: link do mesmo template confirma a conta

## Recuperação (18:15–18:17)
- [ ] Código chega; código errado bloqueia
- [ ] Nova senha → volta ao login → entra com a nova senha
- [ ] E-mail inexistente não cria conta

## Responsividade
- [ ] iPhone SE (320 pt), Pro Max (440 pt), texto grande, teclado aberto

## Exclusão (após secrets Apple)
- [ ] Conta Apple de teste: reautenticar → excluir → log `revoked`
