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
| `_shared/notification_preferences.ts` (nova) | Indireto | Recebe o client já criado | Nenhuma |
| `notification_allowed()` (SQL) | Executável só por service_role | Grant | Nenhuma |
| `follow_list()` (SQL) | Não | `authenticated` | Nenhuma |
| `notification_preferences` (tabela) | Não (cliente via RLS) | — | Nenhuma |
| App Flutter | Não | anon key + sessão | Nenhuma |

Nenhum arquivo novo contém chave. A chave comprometida não aparece em código,
SQL, documentação ou screenshots desta rodada.

Riscos específicos relacionados à chave, levantados individualmente:
- `enviar-lembrete` e `enviar-hidratacao` não exigem autenticação do chamador e
  rodam com service_role (detalhe no INFRASTRUCTURE_DEPLOYMENT_GUIDE §4).
