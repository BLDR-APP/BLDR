# B13: dependências da chave `service_role` (Profile V2, Rodada 1)

A rotação da chave comprometida fica para o fim do rebranding. Este registro
lista o que a Rodada 1 adicionou ou tocou que depende dela, para a rotação não
quebrar nada.

| Item | Usa service_role? | Como | Ação na rotação |
|---|---|---|---|
| `enviar-lembrete` (alterada) | Sim | `SUPABASE_SERVICE_ROLE_KEY` (env) | Atualizar o secret; o código não muda |
| `enviar-hidratacao` (alterada) | Sim | idem | idem |
| `bldr-club-notifier` (alterada) | Sim | idem | idem |
| `send-push` (alterada) | Sim | idem | idem |
| `_shared/notification_preferences.ts`, `fcm.ts`, `cron_auth.ts`, `reminder_cron.ts`, `streak.ts` | Indireto (`reminder_cron` cria o client a partir do env) | env | Nenhuma |
| `CRON_SECRET` (novo, estabilização) | Não | Secret próprio, independente da service_role | Rotacionável à parte: Secrets + Vault `cron_secret` |
| `notification_allowed()` (SQL) | Executável só por service_role | Grant | Nenhuma |
| `follow_list()` (SQL) | Não | `authenticated` | Nenhuma |
| `notification_preferences` (tabela) | Não (cliente via RLS) | — | Nenhuma |
| App Flutter | Não | anon key + sessão | Nenhuma |

Nenhum arquivo novo contém chave. A chave comprometida não aparece em código,
SQL, documentação ou screenshots desta rodada.

Riscos específicos relacionados à chave, levantados individualmente:
- ~~`enviar-lembrete` e `enviar-hidratacao` sem autenticação do chamador~~ —
  corrigido na estabilização (`x-cron-secret`; guia §6). Pendente só a
  aplicação manual.
- Os jobs de Cron atuais (configurados no Dashboard, fora do repositório)
  podem ter a chave de serviço escrita no comando `net.http_post`. Ao
  atualizar o job (guia §6), lê-la do Vault em vez de texto fixo; isso também
  facilita a rotação da B13.

## Atualização (rev. 1.2 — 25/12/2026)

- Os Crons de produção não enviam chave alguma (nem `Authorization`): não há
  chave comprometida nos comandos dos jobs. A autenticação nova é
  `CRON_SECRET` (secret novo, não derivado da B13).
- O webhook `send-bldr-push` envia um `Authorization: Bearer` estático
  configurado no Dashboard. O valor não foi lido. Ele será trocado por
  `BLDR_CLUB_WEBHOOK_SECRET` (novo) na implantação; se o valor antigo for a
  chave comprometida, essa troca remove um uso da B13.
- Nenhum código novo usa a chave comprometida. Resolução definitiva continua
  no fim do rebranding.

## Implantação (25/12/2026)

- O Bearer antigo do webhook `send-bldr-push` foi substituído por
  `BLDR_CLUB_WEBHOOK_SECRET` (novo). Se era a chave comprometida, esse uso da
  B13 saiu de produção.
- Nenhum secret existente foi rotacionado; nenhum código novo usa a chave.
