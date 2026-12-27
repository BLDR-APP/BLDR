# Garmin — Segurança, privacidade e exclusão (G6)

Read-only, 2026-12-26. Nenhuma exploração em produção. Valores de tokens e
secrets não foram lidos (só presença/validade; nomes dos secrets).

## Segurança

| Item | Achado | Gravidade |
|---|---|---|
| Tokens no cliente | nunca saem do servidor; app só recebe `connected/status/permissions` | OK |
| Tabelas | `garmin_tokens` e `garmin_oauth_states`: RLS ligada, 0 policies, `authenticated`/`anon` sem SELECT (verificado em produção) | OK |
| `garmin_connection_status()` | `security definer`, filtra `auth.uid()`, sem tokens | OK |
| Client secret | só em secret do Supabase; client ID/secret/redirect/webhook token presentes | OK |
| Logs | sem corpo de resposta da Garmin, sem code, sem tokens | OK |
| Callback | state 256 bits, uso único, 10 min; retorno fixo (sem open redirect); `no-store`, `no-referrer` | OK |
| Troca de identidade | conflito por `garmin_user_id` único | OK |
| Webhook | token ≥ 32 chars em tempo constante; **na query string** → pode aparecer em logs de requisição da plataforma; sem allowlist de IP | P2 |
| Webhook sem limite | sem rate limit/limite de tamanho do corpo | P2 |
| Tokens em texto puro no banco | protegido por RLS/grants; sem criptografia de coluna | P2 |
| Desconexão silenciosa (401 = sucesso, sem refresh) | usuário acredita ter revogado; Garmin mantém o registro; os PUSH seguintes caem em `unknown_user` (não são gravados com dados) | **P1** (conformidade + privacidade) |

Nenhuma vulnerabilidade P0 encontrada.

## Privacidade / LGPD

- Política (`bldrapp.com.br/privacidade`, consultada em 26/12/2026) cita
  "WHOOP e Garmin (integrações autorizadas)", dados de saúde/dispositivos como
  sensíveis, e afirma que "a existência de uma integração não autoriza
  automaticamente seu envio à IA". Compatível com o estado atual.
- Dados Garmin hoje: tokens + `garmin_user_id` + permissões; nenhum dado de
  saúde/atividade armazenado. Nada é enviado ao HAVOK/Anthropic nem ao BLDR
  Analytics Engine.
- **Restrições contratuais (API License Agreement):** o contrato **não foi
  fornecido** → NOT VERIFIED (IA, retenção, uso secundário, sublicença). O D06
  diz que credenciais e documentação são confidenciais e que a Garmin revisa
  o app Starter (site público e política publicada exigidos). O D09 exige
  atribuição em qualquer uso por IA/analytics. **Não usar dados Garmin no
  HAVOK/BAE antes de ler o contrato.**
- Minimização: o usuário concede `HEALTH_EXPORT`, `WORKOUT_IMPORT`,
  `COURSE_IMPORT` sem que o BLDR use esses dados. Recomendação: desabilitar no
  portal o que não for usado ou declarar a finalidade na tela de conexão.
- Women's Health: não habilitado (sem `MCT_EXPORT`). Manter.

## Exclusão e revogação (G6.3)

| Evento | Hoje | Lacuna |
|---|---|---|
| Desconectar no BLDR | DELETE registration + apaga tokens | falha silenciosa após 24 h (sem refresh) |
| Revogar no Garmin Connect | `deregistrations` apaga tokens | só se o tipo estiver habilitado no portal (NOT VERIFIED) |
| Excluir conta BLDR | DELETE registration (melhor esforço) + cascata de `auth.users` | mesma falha silenciosa; `wearable_webhook_events` não tem `user_id` (só metadados) |
| Solicitar exclusão de dados | não há dados Garmin além do vínculo | quando houver: `wearable_activities` cascata por usuário (verificar retenção do bruto proposto) |
| Reconectar | upsert por `user_id`; mesmo `garmin_user_id` permitido | OK |

Authentication V2, `delete-user-account`, BL-18/19/38 não foram alterados.


## HAVOK interno (2026-12-26)

Os dados Garmin não vão a fornecedores de IA: o resumo é calculado no servidor do BLDR e enviado só ao app do próprio usuário (RLS + filtro `user_id`). Consentimento específico e revogável. Detalhes em `GARMIN_HAVOK_INTERNAL.md`.
