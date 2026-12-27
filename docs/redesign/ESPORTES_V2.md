# Esportes V2 — BLDR 2.0 (E1–E9)

Figma: arquivo `TA8zZWuvvFvKonTxhB47me` (HUB `27:1970`). Implementação:
`lib/features/sports/` + trackers em `lib/features/club/presentation/bldr_club/trackers/`.

## Entrada única e gating

- Única entrada: NavBar → Treino → Workout HUB → aba **Esportes**
  (`SportsHubV2`, só com `_isPro`; sem CLUB o `_onHubTab(1)` mantém o paywall).
- A rota legada `esportesScreen` (push `run_synced`, linha do BldrClubScreen)
  agora constrói `SportsEntryRedirect`: pede a aba via `SportsEntry` e volta ao
  dashboard. O gating continua no WorkoutsScreen — rota/deep link não fura o
  premium.
- Removidos (obsoletos, sem referências): `esportes_screen.dart`,
  `plano_performance_detail_screen.dart`, `corrida/*` (tracker, card,
  share, detalhe), `wod_timer`, `yoga_tracker`, `pool_tracker`,
  `tracker_share_screen`. `_openBldrLibrary`, RevenueCat e paywall intactos.
- Blocos HAVOK do hub antigo não foram levados ao V2 (fora do mockup).

## Fases

| Fase | Entrega | Arquivos principais |
|---|---|---|
| E1 | Hub conforme 27:1970 | `sports_hub_screen.dart` |
| E2 | Round Timer (27:1977–1981) e Match Tracker (27:1984–1987) V2; nuvem sem duplicar | `round_timer_screen.dart`, `match_tracker_screen.dart`, `round_timer_engine.dart`, `match_score.dart`, `bldr_sports_tracker_components.dart` |
| E3 | Share Engine (overlay/card, 1080 px, galeria, share do SO) | `share/sports_share_screen.dart` |
| E4 | BLDR RUN: mapa escuro, rota dourada | `sports_run_screen.dart`, `bldr_sports_map.dart`, `sports_gps_summary_view.dart` |
| E5 | Evolução e Suas atividades | `sports_evolution_screen.dart`, `sports_activities_screen.dart` |
| E6 | Rotas (Todas/Recentes/Favoritas) | `sports_routes_screen.dart` |
| E7 | Agenda (CRUD, RLS, validação, fuso local) | `sports_agenda_screen.dart`, `sport_schedule.dart` |
| E8 | Corrida/caminhada/pedal: pace × velocidade; GPS em 1º/2º plano | `run_tracking.dart`, `sports_run_screen.dart` |
| E9 | Favoritas | `route_favorites`, `sports_activity_detail_screen.dart` |

## Dados

- Migrations aplicadas em produção (SQL individual, sem `db push`):
  `20261227000051_sports_v2.sql` (`activity_type`, `match_sessions`,
  `round_sessions` único por `user_id+client_id`, `sport_schedule`,
  `route_favorites`, RLS "own") e `20261227000052_sport_schedule_goal.sql`
  (`goal_meters`, 100–500000). Rollback em comentário em cada arquivo.
- Round Timer: `client_id` UUID v4 por sessão → salvar duas vezes não duplica.
  Match: salvar aguardado, travado por `saving/saved`.
- SWR: chaves `sports/…`; `SportsCacheKeys.invalidate()` após toda escrita.
- Métrica ausente nunca vira zero (mostra "—").

## Permissões

- iOS: `NSLocationWhenInUse`/`AlwaysAndWhenInUse` (textos revistos),
  `NSPhotoLibraryAddUsageDescription` (salvar na galeria), pt-BR/en/it.
  GPS em segundo plano via `allowBackgroundLocationUpdates` +
  indicador azul (sem pedir "Sempre").
- Android: `FOREGROUND_SERVICE_LOCATION` + `POST_NOTIFICATIONS` (serviço em
  primeiro plano com notificação). **Sem** `ACCESS_BACKGROUND_LOCATION`.
- Lojas: declarar uso de localização em primeiro plano durante atividade
  (Play Console: tipo de serviço "location").

## Desvios e bloqueios

- **Mapbox:** não há token/SDK no projeto → `flutter_map` + tiles CARTO
  `dark_all` com atribuição. Trocar exige token e aprovação.
- **Escala tipográfica:** mostradores do mockup (69 px Round Timer, 48 px
  Match, 39 px placar, 41 px share) foram para o degrau máximo 32 da
  `BldrTextV2`. Decisão do produto pendente.
- **Pílulas de modalidade:** larguras proporcionais ao texto (Expanded) em vez
  de 110/150 px fixos, para não estourar em 320 px.
- Paridade visual só será declarada após QA físico no iPhone.
