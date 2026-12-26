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

## Complemento — Final Technical Review (25/12/2026)

Classe: **[A]** automatizado (já coberto em `test/`), **[S]** simulado
(fake/fixture, sem provedor real), **[F]** físico (aparelho + conta de teste).

### Sessão
- [ ] [F] Cold start com sessão existente → app direto, sem flash de login
- [ ] [F] Voltar do background após mais de 1 h → sessão renovada (refresh) sem logout
- [ ] [F] Logout → login; nenhum dado da conta anterior visível
- [ ] [F] Troca de conta A → B: perfil, treinos, CLUB e cache são da conta B (isolamento do `SwrCache`)
- [ ] [F] Cache de outro usuário não aparece após trocar de conta

### Confirmação de cadastro
- [x] [A] OTP correto/incorreto/incompleto, reenvio após 60 s (`auth_v2_test.dart`)
- [ ] [F] Link do e-mail no **build novo** → confirma e abre o app
- [ ] [F] Link do e-mail no **build antigo** → confirma
- [ ] [F] Fechar o app antes de confirmar → reabrir → login → verificação → OTP confirma
- [ ] [F] Usar o código depois de clicar no link (e vice-versa) → segundo uso recusado, sem conta ou perfil duplicado
- [ ] [F] Reenviar → o código antigo ainda vale? (registrar o resultado)

### Username
- [x] [A] Salvo após OTP; ocupado → aviso e conta segue
- [ ] [F] Confirmado por link / após reinício / outro aparelho → **username não é aplicado (P1, conhecido até C1)**
- [ ] [F] Perfil mostra o username escolhido no fluxo OTP

### RecoveryGrant
- [x] [A] Sem grant ou sem sessão → tela bloqueada
- [ ] [F] Recuperação interrompida (fechar no passo da nova senha) → registrar que o app abre logado (pré-existente)

### Social
- [x] [S] Apple cancelado → aviso, sem navegar (fake)
- [ ] [F] Apple cancelado na sheet do sistema e Google fechado no navegador → tela volta utilizável

### Revogação Apple
- [x] [A] Falha na revogação não bloqueia a exclusão (fake)
- [x] [S] Troca de código e revogação com fetch fake (Deno)
- [ ] [F] Sem secrets: excluir conta Apple **de teste** → exclusão concluída, log `not_configured`
- [ ] [F] (após C3 + secrets) log `revoked` e BLDR removido de "Iniciar sessão com a Apple"

### RevenueCat e integrações
- [ ] [F] Assinante de teste (sandbox): login → acesso CLUB; logout → login em outra conta → sem acesso herdado
- [ ] [F] RevenueCat App User ID = UID do Supabase após login social e OTP
- [ ] [F] Sem regressão: WHOOP, Apple Health, notificações, HAVOK e comunidade abrem normalmente após novo login

## Complemento — Final Remediation (25/12/2026)

Classe: **[A]** automatizado · **[S]** simulado (fake) · **[F]** físico.

### C1 — Username
- [x] [A] Cadastro envia `requested_username` (normalizado) no metadado
- [x] [A] Listener: cold start, login após link/outro aparelho, recheck pós-onboarding
- [x] [A] Ocupado e inválido → aviso; sem perfil → pendente sem aviso
- [ ] [F] Cadastro com username → confirmar por **código** → concluir onboarding → perfil mostra o username
- [ ] [F] Cadastro com username → confirmar pelo **link** (build novo) → login → onboarding → username aplicado
- [ ] [F] Fechar o app antes de confirmar → reabrir → login → OTP → onboarding → username aplicado
- [ ] [F] Confirmar em **outro aparelho** → logar no primeiro → username aplicado
- [ ] [F] Username ocupado por outra conta de teste → aviso; conta segue sem username
- [ ] [F] Usuário que já tem username → não é sobrescrito

### C2 — Lembrar-me
- [x] [A] Login OK salva e-mail; falha não altera; logout/exclusão limpam
- [ ] [F] Login A → logout → campo vazio
- [ ] [F] Login A → (sem logout) reabrir → e-mail de A preenchido
- [ ] [F] Login B após logout de A → reabrir → e-mail de B
- [ ] [F] Autofill do iOS/Android sugere a senha salva normalmente

### C3 — Apple
- [x] [A] Servidor: sub divergente/não verificável não revoga (Deno)
- [x] [A] App: código só da mesma conta; logout/troca descartam
- [x] [A] Settings: conta e-mail com Apple vinculado → autorização opcional → orientação manual
- [ ] [F] (após deploy autorizado + secrets) conta Apple de teste: excluir → log `revoked`
- [ ] [F] Conta e-mail de teste com Apple vinculado → excluir → "Continuar com a Apple" → `revoked`
- [ ] [F] Mesmo fluxo tocando "Pular" → exclusão concluída + orientação manual
- [ ] [F] Reautenticar com Apple ID diferente → exclusão bloqueada pela checagem de UID (já existente)

### C5 — OTP `email`
- [ ] [F] Cadastro novo → código confirma (tipo `email`)
- [ ] [F] Código expirado (após o tempo configurado) → "inválido ou expirado"
- [ ] [F] Reenviar → novo código confirma
- [ ] [F] Recuperação de senha continua funcionando
- [ ] [F] Build antigo: link confirma
