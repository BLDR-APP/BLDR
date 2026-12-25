# Profile & Settings V2 — Estabilização da Rodada 1 (handoff rev. 2.0)

Data: 25/12/2026. Baseline de entrada: `da4eb8f`, 752 testes, 883 issues, 0
erros. Infraestrutura aplicável manualmente: ver
`INFRASTRUCTURE_DEPLOYMENT_GUIDE.md` (rev. 2).

## 1. Revalidação — problemas e classificação

| # | Problema | Classificação | Correção |
|---|---|---|---|
| 1 | Guia citava `follows`/`user_blocks` | Regressão introduzida (doc R1) | Guia rev. 2 |
| 2 | `follow_list` expunha `full_name` e foto ignorando apelido/visibilidade | Regressão introduzida | 040 rev. 2 |
| 3 | `follow_list` não escondia quem tem bloqueio com quem consulta | Regressão introduzida | 040 rev. 2 |
| 4 | `follow_list` sem paginação (teto 200) | Regressão introduzida | Cursor keyset + carga incremental |
| 5 | `follow_counts` não desconta bloqueio com quem consulta | Preexistente | Proposta documentada, não aplicada |
| 6 | 041 sem revoke de `authenticated` antes do grant; categoria inválida = true; sem trigger de `updated_at`; rollback com `drop table` | Regressão introduzida | 041 rev. 2 |
| 7 | Helper liberava todos ao falhar (fail-open permanente) | Regressão introduzida | Compat só com flag; falha suspende o lote |
| 8 | Crons sem autenticação do chamador | Preexistente | `CRON_SECRET` + transição controlada |
| 9 | Crons e `send-push` limitados a 1.000 perfis (limite do PostgREST) | Preexistente | Paginação |
| 10 | `send-push` removia tokens em qualquer `INVALID_ARGUMENT` | Preexistente | Remoção só com evidência |
| 11 | `send-push` sem validação de JSON/env; `!` em env | Preexistente | Validações e 400/500/502 |
| 12 | `min_streak` contava registros, não dias consecutivos | Preexistente (`61ecfe6~1`) | Regra oficial (`_shared/streak.ts`) |
| 13 | `bldr-club-notifier` retornava sucesso com FCM falhando | Preexistente | `success:false` + 502 |
| 14 | Classificação do Club por regex genérica | Regressão introduzida | Tabela com tipos reais |
| 15 | 5 erros TS18046 (`err.message` em `unknown`) | Preexistente | Resolvidos; `deno check` limpo |
| 16 | Descanso em `SharedPreferences` global (vazava entre contas) | Regressão introduzida | Chave por usuário + sync no login |
| 17 | Repositório de notificações (singleton) guardava estado da conta anterior | Regressão introduzida | `reset()` na troca de conta |
| 18 | Dividers da Rodada 1 fora do componente oficial | Regressão introduzida | `BldrOfficialDivider` |
| 19 | Desligar apelido não limpava `club_profiles.display_name` | Preexistente | Propaga `null` |
| 20 | Tela legada de Privacidade deixava "salvando" preso sem sessão | Preexistente | Não corrigido na legada; V2 trata |
| 21 | `send-feedback` com DNS do Admin antigo | Dependência externa | Adiado (decisão do responsável) |

## 2. Privacidade — auditoria e regra de exposição pública

| Preferência | Coluna | Consumidores hoje | Status |
|---|---|---|---|
| Usar apelido | `display_name` | Ranking/Club (`club_profiles.display_name`), listas de seguidores (040 rev. 2) | **Parcial:** feed, perfil social e comentários da Comunidade usam `full_name` |
| Foto visível | `photo_visibility` (`public`/`squad`) | Listas de seguidores (040 rev. 2) | **Parcial:** Comunidade/ranking ainda mostram `avatar_url` |
| Aparecer no feed | `feed_visible` | `public_pr_history`, `public_profile_stats` (migrations 036/039) | **Parcial:** posts do feed não filtram |
| Ranking público | `ranking_visible` | Trigger + `club_ranking` + filtros Flutter | Operacional |
| Reações | `reactions_enabled` | Nenhum | Fora do frame; preservada sem UI |

**Regra proposta (não implementada nesta etapa — exige mudança na
Comunidade):** a identidade pública de qualquer superfície social (feed,
comentários, perfil social, ranking, listas, Profile Link) é `coalesce(apelido,
nome)` e a foto só aparece com `photo_visibility = 'public'` ou para membros do
mesmo squad. `feed_visible = false` remove as atividades do usuário do feed
público e do Profile Link, mas **não** torna o perfil privado (seguir e listas
continuam). `ranking_visible` afeta só o ranking geral. Implementação sugerida:
uma view/RPC `public_identity(user_id)` usada por todos os consumidores, em vez
de cada tela ler `user_profiles`.

**Estado mostrado ao usuário:** a tela V2 segue o texto do mockup. Como os
consumidores da Comunidade ainda não aplicam apelido/foto/feed, essas três
preferências estão **parcialmente operacionais** — decisão pendente: (a)
implementar a regra acima na Comunidade (Rodada 2), ou (b) ajustar os textos
para refletir o alcance atual.

## 3. Melhor streak

- `StreakRules.summarize` usa aritmética de calendário
  (`DateTime(y, m, d - 1)`); `GetCurrentStreak` usa `subtract(Duration(days:
  1))` sobre `DateTime` local. Em fusos com horário de verão, no dia de 23 h
  ou 25 h, `meia-noite − 24 h` não cai na meia-noite do dia anterior e o
  `GetCurrentStreak` **quebra a sequência** (o Brasil não tem DST desde 2019;
  afeta usuários em outros fusos).
- Limites: `GetCurrentStreak` lê 200 treinos por fonte; `GetStreakSummary`,
  1.000 (acima disso o melhor vira "pelo menos", sinalizado). Com mais de 200
  treinos na sequência atual, os dois podem divergir.
- Proteção: `best = max(best, current)` já existe e está coberta por teste.
- Testes novos em `test/features/profile/streak_rules_dst_test.dart`,
  executados em `TZ=UTC` e `TZ=America/New_York`.
- **`GetCurrentStreak` não foi alterado** (requer autorização). Correção
  proposta: trocar `subtract(Duration(days: 1))` por `DateTime(d.year,
  d.month, d.day - 1)` e reaproveitar `StreakRules`.

## 4. Profile Link — especificação (não operacional)

**URL:** `https://bldrapp.com.br/u/<username>` (sujeita a aprovação).

| Área | Requisito | Dependência |
|---|---|---|
| iOS | Universal Links: entitlement `com.apple.developer.associated-domains` com `applinks:bldrapp.com.br` (e `www.`) | Alterar entitlements/`project.pbxproj` — **não autorizado** |
| iOS | AASA em `https://bldrapp.com.br/.well-known/apple-app-site-association` (JSON, sem redirect, `application/json`), `appIDs: ["<TEAMID>.<bundle>"]`, `components: [{"/": "/u/*"}]` | Site institucional |
| Android | App Links: `intent-filter` com `android:autoVerify="true"`, `https`, host `bldrapp.com.br`, `pathPrefix="/u/"` | `AndroidManifest.xml` — não autorizado |
| Android | `/.well-known/assetlinks.json` com `package_name` e SHA-256 do certificado de **assinatura do Play** (Play Console → Integridade do app) e do upload, se aplicável | Play Console + site |
| Website | Página `/u/<username>`: resolve username via RPC pública mínima (só `username`, nome público, foto pública), CTA de download (App Store/Play), 404 amigável para inexistente/indisponível | Site institucional, nova RPC |
| App | Roteamento: link → resolve `username` → `user_id` → **perfil social existente** (`CommunitySocialProfileScreen`); não criar segunda tela | Código Flutter |
| App | Não logado: guardar destino, autenticar, abrir o perfil depois | Código Flutter (Auth) |
| App | Username alterado: links antigos quebram → manter histórico (`username_history`) ou aceitar 404 | Decisão de produto |
| Privacidade | Bloqueio (qualquer direção) → "perfil indisponível"; aplicar a regra pública do §2; sem e-mail/telefone | RPC |

**Plano:** (1) aprovar URL e regra de username alterado; (2) site publica
AASA + assetlinks + página fallback; (3) autorizar entitlement/manifest; (4)
RPC `resolve_public_profile(username)` com o mesmo padrão de segurança da 040;
(5) roteamento no app; (6) QA em aparelho (app instalado/não instalado,
logado/deslogado). Até lá, o Profile Card continua compartilhando imagem e o
link não é apresentado como operacional.

## 5. Apple Health — matriz complementar (preparação da P5)

Estado atual: lê frequência cardíaca, energia ativa e treinos; escreve energia
ativa (`ios/Runner/HealthKitService.swift`). Observer de FC com
`enableBackgroundDelivery(.immediate)` durante o treino (entitlement
`healthkit.background-delivery` presente). Textos de permissão só em PT no
`Info.plist` (sem `InfoPlist.strings` para EN/IT).

| Dado | Disponibilidade | Permissão atual | Proposta | L/E | Finalidade / consumidor | Persistência | Duplicação | Classe |
|---|---|---|---|---|---|---|---|---|
| Treinos (HKWorkout) | iPhone/Watch, iOS 8+ | Leitura | Manter | L | Importar treino (Comunidade/wearable import), Treinos | `wearable_activities` | WHOOP/Garmin/Watch: dedupe por janela de tempo + origem | REQUIRED |
| Frequência cardíaca | Watch | Leitura | Manter | L | FC ao vivo no treino ativo | Não persiste | WHOOP | REQUIRED |
| Energia ativa | iPhone/Watch | L/E | Manter | L/E | Calorias (widget nutrição, treino) | Escrita no Saúde | WHOOP kcal; não escrever se o treino veio do próprio Saúde | REQUIRED |
| Energia basal | iPhone/Watch | — | Avaliar | L | Gasto diário total (Nutrição/metas) | — | WHOOP | RELEVANT |
| Passos / distância | iPhone/Watch | — | Avaliar | L | Atividade diária (Home/Evolução) | — | Garmin | RELEVANT |
| FC de repouso / HRV (SDNN) | Watch | — | Avaliar | L | Recuperação (`health_recovery_analytics_engine`, HAVOK) | canonical health | WHOOP (HRV RMSSD ≠ SDNN: não misturar) | RELEVANT |
| Sono e estágios | Watch, iOS 16+ p/ estágios | — | Avaliar | L | Recuperação/HAVOK | canonical health | WHOOP | RELEVANT |
| VO₂ máx | Watch | — | Futuro | L | Esportes/Evolução | — | Garmin | FUTURE |
| Freq. respiratória / SpO₂ | Watch | — | Futuro | L | Recuperação | — | WHOOP | FUTURE |
| Temperatura do pulso | Watch S8+, iOS 16+ | — | Futuro | L | Recuperação | — | WHOOP | FUTURE |
| Peso / composição corporal | Balança/manual | — | Avaliar | L(/E) | Evolução (medidas) | `body_measurements` | Entrada manual no app | RELEVANT |
| Nutrição / água | Manual/apps | — | Fora | — | Nutrição tem fonte própria | — | Risco alto de duplicar | OUT OF SCOPE |
| Dados esportivos específicos (corrida/natação) | Watch | via HKWorkout | Futuro | L | Esportes | — | Garmin/Strava | FUTURE |
| ECG / ciclo menstrual | — | — | Não solicitar | — | Sem finalidade | — | — | OUT OF SCOPE |

Regras: não pedir permissão sem consumidor concreto; background delivery só
para FC durante treino ativo (manter) — ampliar só com consumidor que precise
de atualização em segundo plano; criar `InfoPlist.strings` EN/IT com os textos
de permissão (exige alteração de projeto nativo — autorização).

## 6. RevenueCat e Stripe — auditoria complementar (preparação da P7)

Decisão preservada: RevenueCat gerencia novas assinaturas após validação;
Stripe só legado. Nada foi migrado, cancelado ou alterado.

| Tema | Estado no código | Pendência / quem valida |
|---|---|---|
| Identidade | `Purchases.configure(appUserID = supabase uid)` e `logIn(uid)` em troca de sessão (`revenue_cat_service_impl.dart`) | OK |
| Logout | Deliberadamente **sem** `Purchases.logOut()` (evita usuário anônimo); o próximo `logIn` troca a identidade | Confirmar que não há compra feita entre logout e novo login (anônima) |
| Restaurar compras | `restorePurchases()` disponível | QA em aparelho |
| Offerings/packages | `getOfferings()` | Conferir produtos App Store/Play e entitlement no Dashboard — **responsável** |
| Webhooks | `revenuecat-webhook`, `stripe-webhook`, `apple-notifications`, `verify-apple-receipt` | Conferir eventos ativos no Dashboard RC — responsável |
| Migração Apple→RC | `apple-revenuecat-migration` (com testes) | Já existente; não executada aqui |
| Stripe importado no RC | Não verificável pelo código | Dashboard RC (Integrations → Stripe) — responsável. Importar **não** transfere a cobrança: Stripe continua cobrando |
| Duplicidade | `ResolveClubAccess` resolve acesso; risco: usuário com Stripe ativo comprar no RC | Regra proposta: com legado Stripe ativo, esconder compra RC e mostrar "gerencie no portal Stripe" |
| Play Console | Produtos/assinaturas Android | Responsável |

## 7. Exclusão de conta (P7, só especificação)

Preservar o frame `158:137` e o botão "Confirmar exclusão". Fluxo: confirmar
→ reautenticar pelo método do usuário (senha; Apple; Google) → backend
(`delete-user-account`) verifica JWT recente (`auth_time`) → revoga token
Apple (`POST https://appleid.apple.com/auth/revoke`, exigido pela Apple para
contas Sign in with Apple) → limpa Storage → exclui. Aviso de assinatura
adaptado ao canal real (App Store, Google Play ou Stripe legado), sem prometer
cancelamento; assinatura ativa não bloqueia a exclusão. Nenhuma exclusão real
em testes.

## 8. Componentes compartilhados

- `BldrV2Sheet` (alteração da R1: subtítulo sem eyebrow): consumidores da
  Comunidade e Nutrição revisados por busca — nenhum usa subtítulo sem
  eyebrow, então o layout deles não muda. Validação visual no iPhone pendente.
- `BldrSwitchV2`: novo estilo `soft` (Privacidade); `solid` (padrão) inalterado.
- `BldrSettingsGroupV2` e `BldrProfileDivider`: passam a usar o Divider
  oficial.
- Telas legadas mantidas: `profile_screen.dart`, `settings_screen.dart`,
  `privacy_screen.dart`.

## 9. Ajustes finais (rev. 1.2) — privacidade operacional e streak

### 9.1 Privacidade — identidade pública centralizada

Migration nova `20261225000042_public_identity.sql` (040/041 inalteradas):

| Preferência | Regra no servidor | Consumidores ligados |
|---|---|---|
| Usar apelido | `public_display_name`: apelido quando definido; com apelido, `full_name` não sai nem é pesquisável | feed, comentários, autor do comentário, perfil social, busca, ranking (3 RPCs), ranking do Club, feed de XP, duelos, perfil público do Club, participantes de arena/squad |
| Foto visível | `can_view_profile_photo`: `public`; `squad` só para quem divide arena ativa; `private` nunca; o próprio usuário sempre | os mesmos |
| Aparecer no feed | policy RESTRICTIVE `feed_respects_feed_visible`: posts `public` do autor somem para terceiros; nada é apagado; `squad`/`private` e o próprio autor não mudam | feed público, Seguindo, busca de posts, posts no perfil (já valia em `public_pr_history`/`public_profile_stats`) |

- App: `PublicIdentityDatasource` (`lib/features/profile/data/datasources/`)
  é a única porta; devolve as chaves legadas, então entidades e telas não
  mudaram (design intacto). Fallback com as mesmas regras enquanto a 042 não
  estiver aplicada (foto `squad` não sai no fallback).
- `ranking_visible` intacto (filtro de `club_ranking` e triggers sem mudança).
- **Limite conhecido / bloqueio específico:** a policy protegida
  "Permitir Leitura CRM" (`user_profiles`, SELECT, `authenticated`,
  `USING (true)`) continua permitindo ler `full_name`/`avatar_url` direto da
  tabela por quem montar a query à mão. Fechar isso exige revogar essas colunas
  de `authenticated` (ou trocar a policy), o que afeta o Admin/CRM e é
  proibido sem autorização. O app não faz mais essas leituras para terceiros.

### 9.2 Streak

`GetCurrentStreak`: `day.subtract(Duration(days: 1))` →
`DateTime(day.year, day.month, day.day - 1)`. Regras, limites (200 + 200),
timezone do usuário, XP e conquistas inalterados. Testes de regressão (400
dias e lacuna após a virada) falham no código antigo em `America/New_York` e
`Europe/Rome` e passam no novo em UTC, New York, Roma e São Paulo.

Pré-existente, fora do escopo: em `TZ=Europe/Rome` três testes antigos do
grupo falham porque os fixtures montam meia-noite local com timezone UTC na
regra (o baseline oficial roda com `TZ=UTC`).

## 10. Implantação (25/12/2026)

040–043 aplicadas; funções publicadas; Crons com `x-cron-secret`. Itens
abertos rastreados em `docs/redesign/BACKLOG_FUNCIONAL.md` (BL-17 flag de transição, BL-18
reauth obrigatória, BL-19 revogação Apple, BL-20 leitura direta de perfis).
