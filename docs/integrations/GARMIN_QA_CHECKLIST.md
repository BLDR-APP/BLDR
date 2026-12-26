> **Rev 2.5:** o checklist único de QA físico (iOS e Android) está em
> `GARMIN_FINAL_RELEASE.md` §9. Este arquivo fica como histórico.

# Garmin — Checklist de homologação física (G7.6)

Executar com conta Garmin real e relógio. Nada aqui foi executado na
auditoria. Marcar ✔/✘ e anotar data/versão do app.

## Antes (portal — responsável)

- [ ] App no Developer Portal: ambiente, client ID igual ao do secret.
- [ ] Redirect URI = `https://vhxwujoymxkxyiognual.supabase.co/functions/v1/garmin-oauth-callback`.
- [ ] API Configuration Tool (`apis.garmin.com/tools/endpoints`): para cada tipo
      usado (`activities`, `deregistrations`, `userPermissionsChange` e, se
      habilitados, Health) — URL `…/garmin-activities?token=<secret>`,
      **Enabled** marcado, **On Hold** desmarcado.
- [ ] Domínio fora de security review (aviso some em 24–48 h).
- [ ] APIs/permissões habilitadas no app = as que o BLDR usa (minimização).
- [ ] Usar o "Data generator" das API tools ou atividade manual no Garmin
      Connect para gerar um PUSH de teste.

## Conexão

- [ ] Configurações > Integrações > Garmin > Conectar → tela da Garmin.
- [ ] Autorizar → volta ao BLDR sem erro.
- [ ] Recusar → mensagem "A Garmin não autorizou…".
- [ ] Fechar a janela → nada muda.
- [ ] Configurações mostra Garmin conectada; reiniciar o app → continua.
- [ ] Home: card Garmin presente **após a correção P1-1** (hoje: ausente — esperado).
- [ ] Conectar com conta Garmin já ligada a outro usuário BLDR → "já está conectada a outro usuário".

## Dados

- [ ] Sincronizar o relógio; em até alguns minutos há evento em
      `wearable_webhook_events` (consulta read-only: contagem por tipo).
- [ ] Sem evento → conferir portal (Enabled, URL, token) antes de qualquer
      mudança de código.
- [ ] Atividade gravada (após ligar a normalização, autorização própria):
      `pending` → confirmar no app → XP uma vez.
- [ ] Mesma atividade gravada também pelo WHOOP/Apple Watch → não duplica.
- [ ] Atividade editada no Garmin Connect → substitui (após correção).
- [ ] Sem dados: card "aguardando primeira sincronização", sem zeros nem horário.

## Token e desconexão (após a correção de refresh)

- [ ] 25 h após conectar: desconectar → Garmin Connect deixa de listar o BLDR.
- [ ] Revogar no Garmin Connect → BLDR mostra desconectado (via `deregistrations`).
- [ ] Desligar compartilhamento no Garmin Connect → permissões atualizadas.
- [ ] Reconectar → funciona; mesmo `garmin_user_id`.
- [ ] Excluir conta BLDR com Garmin conectada → registro removido na Garmin.

## Isolamento e UI

- [ ] Trocar de conta BLDR no mesmo aparelho → nenhum card/estado da conta anterior.
- [ ] Atribuição "Garmin [modelo]" em todo dado Garmin (Home, detalhe, Comunidade, share).
- [ ] Conexão rotulada "Garmin Connect™" com o ícone oficial.
- [ ] Loading: sem spinner de conteúdo; revisita sem skeleton (BL-40).
- [ ] Erros: sem rede ao conectar/desconectar → mensagem pt-BR, estado intacto.
- [ ] 320 e 440 px, `textScaler` 1,3, sem overflow.


## Rev 2.1 — QA após publicação (pendente)

Usar uma **conta de teste** em tudo que desconecta ou revoga; nunca a conta real.

- [ ] `status` devolve `last_data_at` (null antes do 1º PUSH).
- [ ] PUSH real de atividade gera uma linha `processed/stored_raw` em `garmin_push_events`, com payload só com os campos minimizados.
- [ ] Reenvio idêntico gera `duplicates = 1` e nenhuma nova linha.
- [ ] Token inválido na URL → 401. Corpo inválido → 400. Gravação indisponível → 500.
- [ ] Desconexão (conta de teste) com token expirado → renova e devolve `revoked`. A Garmin para de enviar.
- [ ] Desconexão com a Garmin fora do ar → 502 `retry`, tokens mantidos. Com `force_local` → `local_only`.
- [ ] Deregistration feita pelo Garmin Connect → tokens apagados e Configurações mostra "desconectado".
- [ ] Revogar `HEALTH_EXPORT` no Garmin Connect → lista de permissões atualizada.
- [ ] Home sem Garmin habilitado: idêntica à anterior (WHOOP e "Conectar").
- [ ] (Após aprovação e com a flag ligada) Home com Garmin conectado: card entre o WHOOP e "Conectar"; estados `awaitingFirstSync` e `active`; 320/440 px; `textScaler` 1,3.
- [ ] Logs da função sem userId, token ou payload.


## Rev 2.2 — Pre-Deployment Gate (2026-12-26)

Itens adicionais, todos pendentes:
- [ ] Dreno: `POST garmin-activities?mode=drain` sem `x-cron-secret` → 401; com o secret → contagens.
- [ ] Nenhuma linha `processing` com mais de 5 min, nem `error` vencida, depois do dreno.
- [ ] Duas aberturas simultâneas de Configurações com o token vencido (conta de teste) → uma renovação, sem `reauth_required`.
- [ ] Data Generator: Activities e Dailies geram `processed/stored_raw`; reenvio dá `duplicates`.
- [ ] Portal: Women's Health, Training e Courses sem URL.
 Detalhes, parecer GO/HOLD por etapa e sequência de publicação: [GARMIN_REMEDIATION_LOG.md](GARMIN_REMEDIATION_LOG.md) §Rev 2.2.
