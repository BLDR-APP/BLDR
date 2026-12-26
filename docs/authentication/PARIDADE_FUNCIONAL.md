# Authentication V2 — Matriz de paridade funcional

Evidência visual: `checkpoints/auth/auto_*.png` (testes automatizados, não
são QA físico). Testes: `test/features/auth/auth_v2_test.dart` (57),
`apple_revocation_test.dart` (4), `_shared/apple_revoke_test.ts` (6).

| Funcionalidade | Frame | Antes | Agora | Widget / rota | Backend | Estado |
|---|---|---|---|---|---|---|
| Login e-mail/senha | 18:13 | `SignIn` | igual, visual v2 | `LoginScreen` `/login-screen` | `signInWithPassword` | Substituída por equivalente funcional · Pendente de QA físico |
| Destino pós-login (onboarding/versão/dashboard) | — | login_screen | `AuthNavigator` (mesma regra) | — | `UserService` | Preservada |
| E-mail lembrado | — | checkbox "Lembrar-me" | salvo após login por e-mail bem-sucedido; atualizado na troca de conta; limpo no logout explícito e na exclusão; só o e-mail (senha = autofill nativo) — C2, sem checkbox | `LoginScreen` + `AuthRepositoryImpl` | `RememberedEmailStore` (chave `rememberMeEmail`) | Mudança de comportamento aprovada (C2) |
| Username opcional | — | não existia no cadastro anterior | `requested_username` no metadado; aplicado na 1ª sessão confirmada (código, link, reinício, outro aparelho) por `PendingUsernameListener`; nunca sobrescreve | `SignUpScreen` + listener | RPC `claim_requested_username` (migration 044, não aplicada) ou fallback RLS + UNIQUE | Implementado (C1) |
| Login Apple | 18:13 | `SignInWithApple` | igual; botão oficial do pacote | `BldrAppleSignInButton` | `signInWithIdToken` | Preservada · Pendente de QA físico |
| Login Google | 18:13 | `SignInWithGoogle` | igual; botão no formato oficial | `BldrGoogleSignInButton` | OAuth `bldr://login-callback` | Preservada · Pendente de QA físico |
| E-mail não confirmado no login | — | tela "aguardando" | verificação por OTP + reenvio | `VerifyEmailScreen` | `resend(signup)` | Nova operacional · Pendente de configuração externa (template) |
| Cadastro | 18:14 | `SignUp` | igual (mesmo `full_name` e redirect) | `SignUpScreen` | `signUp` | Substituída por equivalente funcional · QA físico |
| Username no cadastro | 18:14 | não existia | opcional, salvo após OTP | `SignUpScreen` → `VerifyEmailScreen` | `user_profiles.username` (unique) | Nova operacional |
| Requisitos de senha | 18:14/17 | 8+, maiúscula, número | iguais (Figma: "caractere especial") | `BldrAuthRequirements` | cliente | Preservada · Pendente de decisão (BL-31) |
| Aceite de termos | 18:14 | checkbox | checkbox mantido (frame só tem texto) | `_TermsCheck` | — | Preservada · registro de versão/data pendente de decisão (BL-30) |
| Confirmação por OTP | 18:18 | link | código de 6 dígitos (colar/autofill/reenvio 60 s) | `VerifyEmailScreen` | `verifyOTP(signup)` | Implementada localmente aguardando aplicação (template, OTP length 6) |
| Confirmação por link (legado) | — | deep link | mantida | `/email-confirmation-screen` | `detectSessionInUri` | Preservada |
| Recuperação — e-mail | 18:15 | diálogo | tela | `ForgotPasswordScreen` `/forgot-password` | `signInWithOtp(shouldCreateUser:false)` | Substituída por equivalente funcional |
| Recuperação — código | 18:16 | `VerifyOtpScreen` | visual v2 + reenvio | `/verify-otp` | `verifyOTP(email)` | Substituída por equivalente funcional |
| Nova senha | 18:17 | aberta sem guarda | só com `RecoveryGrant` + sessão | `/create-new-password` | `updateUser(password)` | Substituída (com guarda) · volta ao login como antes |
| Revogação Apple na exclusão | — | inexistente | best-effort antes da exclusão | `AuthRepositoryImpl.deleteAccount` | `apple-revoke-token` | Infraestrutura aplicada aguardando validação · Pendente de configuração externa |
| Sessão, logout, RevenueCat, cache por usuário | — | — | sem alteração de código | — | — | Preservada (não validada fisicamente nesta frente) |

## Divergências do Figma (justificadas)

1. "1 caractere especial" → mantida a regra vigente (maiúscula + número).
2. Checkbox de aceite acrescentado (consentimento explícito exigido).
3. Logos/botões Apple e Google: componentes nas diretrizes oficiais
   (rótulos localizados "Continuar com a Apple"/"Fazer login com o Google").
4. Tamanhos de 9–10 px do frame vão para o degrau mínimo 11 (`BldrTextV2`).
5. Linhas do "ou" = `BldrOfficialDivider` (regra permanente).
