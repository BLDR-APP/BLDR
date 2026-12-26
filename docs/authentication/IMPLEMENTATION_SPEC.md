# Authentication V2 — Especificação de implementação

## Decisões oficiais

1. **Cadastro confirmado por OTP de 6 dígitos** (Supabase nativo,
   `verifyOTP(type: signup)`), dentro do app. Nenhum código é gerado,
   guardado ou registrado pelo BLDR.
2. **Autenticação operacional preservada**: mesmos métodos do SDK, mesmo
   payload de cadastro (`full_name`), mesmos redirects, mesmo destino
   pós-login (onboarding/versão/dashboard), mesmo listener social.
3. **Compatibilidade com builds antigos**: o e-mail de confirmação passa a
   conter código **e** link (`{{ .Token }}` + `{{ .ConfirmationURL }}`);
   o deep link `bldr://email-confirmation` e as telas legadas continuam
   registrados.
4. **Contas e UID preservados**: nenhuma migração, fusão ou vínculo automático.
5. **RevenueCat preservado**: identidade continua vindo do
   `authStateChanges` (nenhuma mudança no SDK/lifecycle).
6. **Revogação Apple (BL-19)** via `authorization_code` da reautenticação,
   sem guardar tokens da Apple (`APPLE_TOKEN_REVOCATION_GUIDE.md`).
7. **Senha**: mantida a regra vigente (8+, maiúscula, número). O Figma
   mostra "1 caractere especial" — não aplicado (não endurecer sem decisão).

## Componentes (A1) — `lib/design_system/bldr_auth_v2_components.dart`

`BldrAuthScaffold`, `BldrAuthBackButton`, `BldrAuthLogo` (wordmark do Figma,
`assets/images/v2/bldr_wordmark.svg`), `BldrAuthHeader`, `BldrAuthField`
(camada única), `BldrAuthCta`, `BldrAuthLinkRow`, `BldrAuthOrDivider`
(`BldrOfficialDivider`), `BldrAuthRequirements`, `BldrAuthOtpField` (Pinput,
autofill `oneTimeCode`, colar), `BldrAuthResend` (60 s), `BldrAppleSignInButton`
(botão oficial do pacote), `BldrGoogleSignInButton` (formato oficial),
`BldrAuthLegalText`. Tokens: `BldrAuthColorsV2`, `BldrAuthV2`, `BldrAuthTextV2`.

## Telas e rotas

| Frame | Widget | Rota |
|---|---|---|
| 18:13 Login | `LoginScreen` | `/login-screen` |
| 18:14 Cadastro | `SignUpScreen` | `/sign-up-screen` |
| 18:15 Recuperação — e-mail | `ForgotPasswordScreen` (novo) | `/forgot-password` (nova) |
| 18:16 Recuperação — código | `VerifyOtpScreen` | `/verify-otp` |
| 18:17 Nova senha | `CreateNewPasswordScreen` (+ `RecoveryGrant`) | `/create-new-password` |
| 18:18 Verificação de e-mail | `VerifyEmailScreen` (novo) | push direto (recebe e-mail/nome/username) |

Legado mantido registrado: `/wait-for-confirmation`, `/email-confirmation-screen`.

## Domínio

- `AuthValidators` (regras vigentes + máscara de e-mail).
- `AuthRepository.verifySignupOtp` + use case `VerifySignupOtp` (DI).
- `AuthNavigator` (presentation): mesma regra de destino; `checkVersion` só
  no e-mail/senha e OTP, como antes (social sem checagem de versão).

## Username (A3.1)

Opcional no cadastro (contrato inalterado). Depois do OTP (sessão aberta):
`CheckUsernameAvailability` + `UpdateProfileIdentity`. Em uso → aviso e a
conta segue (unicidade final = constraint do banco). Sem mudanças no banco.

## Termos (A3.3)

Checkbox explícito mantido (o frame só mostra o texto). Persistência de
versão/data do aceite **não existe** — proposta em BL-30, sem inventar
registros.
