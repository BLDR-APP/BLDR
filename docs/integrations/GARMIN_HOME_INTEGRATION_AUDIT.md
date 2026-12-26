# Garmin — Home × Configurações (G1)

Auditoria read-only, 2026-12-26, baseline `c2529e2`. Parte de
[GARMIN_TECHNICAL_AUDIT.md](GARMIN_TECHNICAL_AUDIT.md).

## Causa raiz comprovada

**O carrossel da Home nunca consulta a Garmin.** O widget da pilha de
wearables é exclusivo do WHOOP:

- `lib/shared/presentation/dashboard/widgets/whoop_dashboard_widget.dart`
  - `_load()` (l. 51–98) chama só `GetWhoopConnection`, `GetTodayWhoopData` e
    `SyncWhoopData`.
  - `build()` (l. 116–127): a lista `cards` tem apenas `BldrWhoopCard` (se o
    WHOOP estiver conectado) e `BldrConnectWearableCard`. O comentário da
    l. 116 confirma: *"hoje só o WHOOP; o Garmin entra aqui quando existir
    integração"*.
- `BldrGarminCard` (`lib/features/integrations/presentation/widgets/bldr_garmin_card.dart`)
  só é usado no `bldr_showcase_screen.dart`. **Não está registrado na Home.**
- Snapshot SWR `home/whoop` guarda só `{connected, data}` do WHOOP.

Não há feature flag, filtro, falha de consulta, cache ou normalização
ocultando o card: ele simplesmente não foi ligado à Home. A Redacted (BL-40)
não participa (o card do wearable nunca vira skeleton). Cold start e resume
dão o mesmo resultado porque o código não tem caminho Garmin.

## Por que Configurações mostra "conectada"

`WearableManagementScreen` → `GetWearableIntegrations`
(`wearable_integration_usecases.dart` l. 94–135) → `GarminRepository.status()`
→ Edge Function `garmin-auth` `action: status` → existe linha em
`bldr_club.garmin_tokens` para o usuário (`connected: data != null`).
`garminIntegration()` (l. 41–58): `connected` + `ACTIVITY_EXPORT` presente ⇒
`WearableConnectionState.connected`.

| Evidência | Situação real (produção, read-only) |
|---|---|
| Autorização concluída | Sim |
| Credenciais persistidas | Sim (access + refresh presentes; valores não lidos) |
| Token válido | Sim no momento da consulta (~21 h restantes; refresh ~90 d) |
| `garmin_user_id` salvo | Sim |
| Permissões | `ACTIVITY_EXPORT`, `HEALTH_EXPORT`, `WORKOUT_IMPORT`, `COURSE_IMPORT` |
| Primeira sincronização | **Nenhum PUSH recebido** (0 eventos Garmin em `wearable_webhook_events`) |
| Métricas / atividades | **0** em `wearable_activities` (provider `garmin`) |

"Conectada" em Configurações = **linha de token existe**. Não significa que
dados chegaram.

## Fontes de verdade

| Superfície | Fonte | Garmin? |
|---|---|---|
| Configurações | `GetWearableIntegrations` (WHOOP + Apple Health + Garmin) | Sim |
| Home | `GetWhoopConnection` direto | **Não** |

Dois modelos para a mesma pergunta ("quais wearables estão conectados?").
Isolamento por usuário: correto nos dois (JWT → `user.id`; tabela sem leitura
pelo cliente). Troca de conta: `garmin-auth status` usa o JWT da sessão nova;
o snapshot `home/whoop` não guarda Garmin, então não há vazamento.

## Fluxo atual × esperado

```
Atual   Home ─▶ GetWhoopConnection ─▶ [WHOOP?] + [Conectar]
        Config ─▶ GetWearableIntegrations ─▶ WHOOP · Apple Health · Garmin
Proposto Home ─▶ GetWearableIntegrations (mesma fonte) ─▶
         [WHOOP?] + [Garmin se connected/partialPermissions/reauth] + [Conectar]
```

## Proposta mínima (não implementada)

1. Home lê o estado Garmin pela mesma fonte de Configurações (use case
   existente `GetGarminStatus` ou `GetWearableIntegrations`), em paralelo ao
   WHOOP, com snapshot próprio (`home/garmin`) e `markStalePrefix('home/')`
   já existente.
2. Card Garmin entra quando conectado **mesmo sem métricas** (estado
   "aguardando primeira sincronização"), sem valores fictícios.
3. `BldrConnectWearableCard(hasConnectedDevice: whoop || garmin)`.
4. Invalidar `home/` após `connect`/`disconnect` em Configurações
   (hoje `_invalidate()` só limpa `wearablesSwrKey`).
5. Corrigir o conteúdo do card antes de ligar (ver
   [GARMIN_BRANDING_AUDIT.md](GARMIN_BRANDING_AUDIT.md)): o card atual mostra
   Body Battery / FC repouso / sono, que o BLDR **não recebe**, e o rodapé
   "atualizados hoje" seria um timestamp fictício.

Testes necessários: widget test da pilha (WHOOP só, Garmin só, os dois,
nenhum, Garmin sem dados, Garmin reauth), revisita sem skeleton, 320/440 px
com `textScaler` 1,3. Dependência: aprovação do conteúdo do card
(mockup 57:383 contém dados de Health API).


## Rev 2.1 — correção (2026-12-26, local)

- Causa raiz resolvida na arquitetura: o `WhoopDashboardWidget` deu lugar ao `HomeWearableSection`, que compõe o WHOOP com os fornecedores de um registro e mantém "Conectar" por último.
- O card Garmin aparece **por conexão** (`GarminHomeProvider` → `GetGarminStatus`, mesma fonte de Configurações), mesmo sem métricas.
- Em produção ele está **desligado** (`garminHomeCardEnabled = false`) até a aprovação dos estados em [GARMIN_HOME_VISUAL_SPEC.md](GARMIN_HOME_VISUAL_SPEC.md). Para ligar é preciso um build novo.
- Evidência: os 8 goldens da baseline (`8b77ec8`) continuam idênticos, e `home_wearable_section_test.dart` cobre os cenários A–J.
- O rodapé fixo "atualizados hoje" continua no `BldrGarminCard`, que está fora da Home. A remoção depende de aprovação visual.
