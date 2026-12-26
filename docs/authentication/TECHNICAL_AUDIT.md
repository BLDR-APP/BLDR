# Authentication V2 — Auditoria técnica (A0)

Data: 25/12/2026 · Frente 02 · Figma `Gvw6WpZygS8RrocoqjFMyR` (18:13–18:18)

## 1. Arquitetura encontrada (antes da V2)

| Camada | Arquivo | Papel |
|---|---|---|
| Datasource | `lib/features/auth/data/datasources/supabase_auth_datasource.dart` | Única classe que fala com o Supabase Auth |
| Repository | `lib/features/auth/data/repositories/auth_repository_impl.dart` | Converte `AuthException` em `Failure` pt-BR |
| Domínio | `auth_repository.dart`, `auth_usecases.dart`, `reauthenticate_user.dart` | Contrato + use cases (`SignIn`, `SignUp`, `SignInWithApple`, `SignInWithGoogle`, `ResendConfirmationEmail`, `SendPasswordResetOtp`, `VerifyPasswordResetOtp`, `UpdatePassword`, `DeleteAccount`, `ReauthenticateUser`) |
| Telas | `login_screen`, `sign_up_screen`, `verify_otp_screen`, `create_new_password_screen`, `wait_for_confirmation_screen`, `email_confirmation_screen` | Fase 1 (vídeo de fundo, Material) |
| Rotas | `lib/routes/app_routes.dart` | `/login-screen`, `/sign-up-screen`, `/verify-otp`, `/create-new-password`, `/wait-for-confirmation`, `/email-confirmation-screen` |
| Splash | `shared/presentation/splash_screen` | Sessão válida → app; sem sessão → `LoginScreen` |

### Contratos com o Supabase (preservados)

| Fluxo | Chamada | Observação |
|---|---|---|
| Login | `signInWithPassword` | Sem validação de força no login (contas antigas entram) |
| Cadastro | `signUp(email, password, data: {full_name}, emailRedirectTo: bldr://email-confirmation)` | Perfil criado no fim do onboarding (`upsert`); produção não tem trigger em `auth.users` (corrigido em 25/12/2026) |
| Confirmação (legado) | link do e-mail → deep link `bldr://email-confirmation` → `detectSessionInUri` do SDK | Mantido para builds antigos |
| Reenvio | `resend(type: signup, emailRedirectTo)` | Mantido |
| Recuperação | `signInWithOtp(email, shouldCreateUser: false)` + `verifyOTP(type: email)` + `updateUser(password)` | OTP de login sem criar conta; mantido |
| Apple | `SignInWithApple.getAppleIDCredential` (nonce SHA-256) → `signInWithIdToken` | Nome só no 1º login (`updateUser(full_name)`) |
| Google | `signInWithOAuth(google, redirectTo: bldr://login-callback, externalApplication)` | Sessão chega pelo `onAuthStateChange` |
| Exclusão | `delete-user-account` (JWT + `amr` recente) | Stripe/Garmin limpos no servidor |

### Consumidores da sessão (inalterados)

`RevenueCatLifecycle` (`Purchases.logIn` pelo `authStateChanges`),
`UserTimezoneSyncLifecycle`, `SwrCache.bindAuth` (limpa cache por usuário),
profile DI. Nenhum foi tocado.

## 2. Regras vigentes

- Senha de cadastro (cliente): 8+ caracteres, 1 maiúscula, 1 número.
- Política do servidor (Supabase Auth → Password): **não verificada** —
  leitura da configuração remota bloqueada nesta sessão (ver §4).
- Username: `^[a-z0-9._]{3,30}$`, único no banco (`user_profiles.username`);
  disponibilidade (`CheckUsernameAvailability`) exige sessão.
- Termos: aceite explícito por checkbox no cadastro anterior; **sem
  persistência de versão/data do aceite** (apenas a criação da conta).

## 3. Baseline (antes da frente)

| Item | Valor |
|---|---|
| Testes Flutter (`test/features test/core`) | 886 passando |
| Analyzer | 0 erros · 883 avisos |
| Build iOS / Android | OK (sessão anterior) |
| Working tree | `pubspec.yaml` (2.0.0+12), `project.pbxproj` (objectVersion), `supabase/.temp/*` — do responsável, preservados |

## 4. Não verificado (sem acesso)

- Configuração do Supabase Auth no Dashboard (templates, OTP length/expiry,
  SMTP, rate limits, redirect URLs, política de senha, providers). A leitura
  pela Management API foi bloqueada pelo modo automático. O repositório não
  versiona `[auth]` no `config.toml`. Pendência do responsável:
  `AUTHENTICATION_DEPLOYMENT_GUIDE.md` §1.
