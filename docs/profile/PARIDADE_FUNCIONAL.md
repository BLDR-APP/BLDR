# Profile & Settings V2: matriz de paridade funcional (Rodada 1 + estabilização)

Legenda:
- **P** Preservada
- **S** Substituída por equivalente
- **N** Nova e operacional
- **L** Implementada localmente — aguardando aplicação manual
- **E** Pendente de infraestrutura externa
- **D** Pendente de decisão

## Perfil (HUB) e Editar Perfil

| Funcionalidade legada | Estado | Onde agora | Observação |
|---|---|---|---|
| Aba Perfil (dashboard, aba 5) | S | `ProfileHubScreen` | `profile_screen.dart` mantido no repo, sem uso |
| Nome, username, avatar | P | HUB / Editar Perfil | |
| Editar nome e username | S | `EditProfileScreen` | Agora com checagem de disponibilidade |
| Editar e-mail/telefone no diálogo antigo | S | — | O diálogo antigo nunca persistia esses campos (`onSave` gravava só nome e username) |
| Trocar/remover foto | P | Editar Perfil | Bucket `Images`, `{uid}/profile.ext` |
| Bio (160) | P | Editar Perfil | Colunas e constraint já existem em produção (035 não precisa ser reaplicada); validar leitura/gravação no aparelho |
| Contadores seguidores/seguindo | P | HUB | `follow_counts` |
| Listas de seguidores/seguindo | L | `FollowListScreen` | RPC `follow_list` (migration 040) |
| Streak atual | P | HUB | Mesmo critério de `GetCurrentStreak` |
| Melhor streak | N | HUB | Mesmo critério; histórico limitado a 1000 sessões (marca "≥") |
| XP, nível, ranking | P | HUB | |
| Conquistas | P | HUB + sheet | |
| Peso e tendência | P | HUB | `GetMeasurements` / `GetMeasurementProgress` |
| Compartilhar perfil (texto) | P | Sheet de compartilhamento | |
| Profile Card (imagem) | N | Sheet de compartilhamento | Respeita Privacidade |
| Profile Link | E | — | Exige Associated Domains (entitlement não autorizado) + AASA hospedado |
| Diálogo de medidas do perfil antigo | S | — | Código morto, sem ponto de entrada |

## Configurações

| Funcionalidade legada | Estado | Onde agora | Observação |
|---|---|---|---|
| Tela de Configurações | S | `SettingsV2Screen` (rota `settingsScreen`) | `settings_screen.dart` mantido, sem rota |
| Editar perfil / Compartilhar (nas configs) | S | HUB | Conforme o handoff |
| Plano atual + upgrade | P | Sheet "Plano e assinatura" | Mesma regra de rótulo (CORE/CLUB/Premium/Gratuito) e `ClubPaywallSheet` |
| Info de cancelamento | P | Sheet de plano | Mesmo texto e contato |
| Toggle de notificações | S | Sheet de Notificações, controle geral | Mesmo fluxo: permissão FCM + `syncTokenToProfile` |
| Categorias de notificação (6) | L | Sheet de Notificações | Migration 041 + deploy das Edge Functions |
| Descanso local respeita preferência | N | `NotificationService` | Espelho local, funciona sem servidor |
| Idioma | S | `LanguageSheet` | Italiano continua "Em breve" como no legado: **D** (liberar quando a revisão do it estiver pronta) |
| Privacidade | P | `PrivacyScreen` (mesma tela) | Restyle completo fica para a Rodada 2 |
| Onboarding | P | Rota `onboardingFlow` | |
| Metas | S | `GoalsScreen` v2 | Regras preservadas (ver abaixo) |
| WHOOP conectar/desconectar | S | `IntegrationsScreen` | Mesma lógica |
| Apple Health permissão | S | `IntegrationsScreen` | Mesma lógica; a violação (`HealthKitService` em presentation) continua: dívida registrada no P0 |
| Outros relógios "em breve" | P | `IntegrationsScreen` | Redesenho = P5 (Rodada 2) |
| Relatar problema / Sugerir / Feedback | S | `feedbackScreen` com `tipoInicial` bug / sugestao / outro | Mesma infra (`send-feedback`), com screenshots |
| "Reclamação" como entrada própria | S | Coberta por "Enviar feedback" (`outro`) | O tipo `reclamacao` continua aceito pelo backend |
| Central de ajuda (mailto) | P | Sheet | E-mail de suporte; toast se não houver app de e-mail |
| Termos / Política | P | Links externos | Mesmas URLs |
| Versão do app | P | Rodapé | |
| Sair | S | `SignOut` (use case) + `BldrV2ConfirmDialog` | Antes: `AuthService` direto |
| Excluir conta | S | `DeleteAccount` (use case) + diálogo destrutivo | Mesmo fluxo (`delete-user-account`). Lacunas do P0 (reautenticação, Apple revoke, RevenueCat, Storage) = P7, Rodada 2 |
| Frames ocultos 55:110 e 83:141 | — | Não implementados | Conforme o handoff |

## Metas

| Regra | Estado |
|---|---|
| Peso atual (só leitura, vem de Progresso) | P |
| Peso alvo | P (agora por sheet; aceita vírgula) |
| Ritmo Leve/Moderado/Agressivo | P (valor salvo em pt, como antes; rótulo traduzido) |
| Calorias calculadas vs. personalizadas (`customCalories`) | P ("Usar recomendação do HAVOK" = antigo "Usar calculado") |
| Macros 4/4/9 kcal por grama, % das calorias | P |
| Tolerância de 50 kcal ao salvar | P (`GoalsMath`) |
| `GetUserGoals` / `SaveUserGoals` e integração Nutrição/HAVOK | P (sem alteração) |
| Saída com alterações não salvas | N (confirmação de descarte) |


## Estabilização (rev. 2.0)

| Funcionalidade | Estado | Observação |
|---|---|---|
| Listas de seguidores/seguindo com bloqueios, apelido, foto pública e paginação | L | Migration 040 rev. 2 |
| Preferências de notificação (6 categorias + geral) | L | Migration 041 rev. 2 + deploy das funções |
| Filtro por categoria nos emissores | L | Deploy das 4 funções |
| Autenticação dos Crons | L | `CRON_SECRET` + atualização dos jobs (guia §6) |
| Descanso isolado por usuário | N | Local, sem servidor |
| Notificações HAVOK | E | Não há emissor; preferência salva |
| Privacidade — tela V2 | S | `PrivacyV2Screen`; legada mantida |
| Privacidade — ranking público | P | Operacional |
| Privacidade — apelido / foto / feed | D | Parcial: Comunidade ainda não aplica (STABILIZATION_R1 §2) |
| Privacidade — reações | P | Sem UI no frame; valor preservado ao salvar |
| Profile Link | E | Especificado (STABILIZATION_R1 §4); depende de site, entitlements e manifest |
| `min_streak` do Admin | L | Regra oficial; muda o tamanho dos segmentos (guia §8) |
| Divider oficial | N | `BldrOfficialDivider`; legado em backlog |

## Ajustes finais (rev. 1.2)

| Preferência | Antes | Agora |
|---|---|---|
| Usar apelido | ranking e listas de seguidores | todos os consumidores de Comunidade e CLUB (servidor) |
| Foto visível | só listas de seguidores | todos; `squad` operacional |
| Aparecer no feed | histórico e estatísticas do perfil | também feed público/Seguindo/busca (policy) |
| Ranking público | operacional | inalterado |

Efetivo em produção só após aplicar a 042 (até lá, fallback no cliente).

## Rodada 2 (25/12/2026)

| Funcionalidade | Legado | V2 | Estado |
|---|---|---|---|
| Integrações | WHOOP, Apple Health, "outros" | + Garmin (estado real), Polar/COROS/Fitbit Em breve | Garmin aguarda portal |
| Excluir conta | confirmação → função | + aviso por canal + reautenticação + revogação Garmin | reauth obrigatória após release (BL-18) |
| Logout | igual | igual | ok |
| Privacidade | parcial | 042 implantada | QA físico |

## Cobertura de frames — P5/P7 rev. 1.1 (25/12/2026)

Critério: tela Flutter + navegação + paridade + estados + evidência.
Evidência automatizada em `docs/profile/checkpoints/` (screenshots de teste,
não aparelho). QA físico pendente em todos (BL-14).

| Node | Interface | Flutter | Entrada | Visual | Funcional | Dependência externa | Parecer |
|---|---|---|---|---|---|---|---|
| 158:123 | Profile HUB | `hub_v2/profile_hub_screen.dart` | aba Perfil | ok | ok | — | GO CONDICIONAL (QA físico) |
| 158:124 | Editar perfil | `hub_v2/edit_profile_screen.dart` | HUB › Editar | ok | ok | — | GO CONDICIONAL (QA físico) |
| 158:125 | Configurações | `settings_v2/settings_v2_screen.dart` | HUB › engrenagem | ok | ok | — | GO CONDICIONAL (QA físico) |
| 158:126 | Idioma | `settings_v2/language_sheet.dart` | Config › Idioma | ok | ok (IT "Em breve") | — | GO CONDICIONAL |
| 158:127 | Notificações | `settings_v2/notifications_sheet.dart` | Config › Notificações | ok | ok | — | GO CONDICIONAL |
| 158:128 | Relatar problema (sheet) | **não implementado** — abre a tela legada de feedback | Config › Suporte | divergente | legado | integração de Feedback (fora do escopo por decisão) | **HOLD** (BL-24) |
| 158:129 | Integrações | `settings_v2/integrations_screen.dart` (**reescrita**) | Config › Integrações | ok | ok | — | GO CONDICIONAL |
| 158:130 | Wearables disponíveis | `integrations/presentation/wearables/wearables_available_screen.dart` (**nova**) | Integrações › Wearables | ok | ok (Polar/COROS/Fitbit Em breve) | — | GO CONDICIONAL |
| 158:131 | Universal Connected Wearable Screen | `integrations/presentation/wearables/wearable_management_screen.dart` (**nova**) | Integrações › provedor | ok | WHOOP ok; Garmin aguarda portal; Apple Health aguarda QA | portal Garmin (BL-09); textos nativos HealthKit (BL-10) | GO CONDICIONAL |
| 158:132 | Metas | `profile/presentation/goals_screen.dart` | Config › Metas | ok | ok | — | GO CONDICIONAL |
| 158:133 | Sheet de metas — peso alvo | `goals_screen.dart` (`_GoalValueSheet`) | Metas › Peso alvo | ok | ok | — | GO CONDICIONAL |
| 158:134 | Sheet de metas — meta calórica | `goals_screen.dart` (`_GoalValueSheet` + "Usar recomendação do HAVOK") | Metas › Meta calórica | ok | ok | — | GO CONDICIONAL |
| 158:135 | Plano e assinatura | `settings_v2/plan_subscription_screen.dart` (**nova**; antes era bottom sheet) | Config › Plano e assinatura | ok | ok com dados reais | lojas/RevenueCat (BL-11) | GO CONDICIONAL |
| 158:136 | Sair | `settings_v2_screen.dart` (`BldrV2ConfirmDialog`) | Config › Sair | ok | ok | — | GO CONDICIONAL |
| 158:137 | Excluir conta | `settings_v2_screen.dart` (`_delete` + reauth) | Config › Excluir conta | ok | ok (reauth obrigatória após release) | BL-18 | GO CONDICIONAL |
| 183:121 | Privacidade | `privacy_v2/privacy_v2_screen.dart` | Config › Privacidade | ok | ok (042) | — | GO CONDICIONAL |

**Correção de classificação anterior:** a Rodada 2 tratou "Plano e assinatura"
e "Integrações" como entregues. Não estavam: Plano abria um sheet simplificado
e Integrações era uma lista única sem 158:130/158:131. Corrigido nesta revisão.


## Rev. 1.1 — Assinaturas e Apple Health

| Item | Estado |
|---|---|
| Plano e assinatura — proteção contra compra duplicada | GO CONDICIONAL (QA sandbox) |
| Stripe — aquisição no app | GO (inalcançável com RevenueCat) |
| Stripe — corte no servidor | HOLD (BL-28) |
| Apple Health — leitura ampliada | GO CONDICIONAL (Info.plist + QA físico) |


## Native Completion (25/12/2026)

| Item | Antes | Agora |
|---|---|---|
| Apple Health — textos e localização | Pendente (arquivos protegidos) | ✅ pt-BR/EN/IT |
| Build iOS completo | Dado como bloqueado (AppIcon do Watch) | ✅ (causa no comando) |
| Apple Health — leitura ampliada | GO CONDICIONAL | GO CONDICIONAL (só QA físico) |

## Suporte — Feedback no Admin novo (25/12/2026)

Sheet v2 Relatar problema (158:128) nas três opções de Suporte; `send-feedback`
v17 grava em `public.feedback` do Admin novo com secrets próprios
(`ADMIN_FEEDBACK_*`), sessão validada no servidor e anexo no bucket privado
do Admin. Detalhes: `docs/integrations/FEEDBACK_ADMIN_INTEGRATION.md`.
Pendente: teste ponta a ponta autenticado e exibição na Central (BL-02).

Decisões (26/12/2026): anexo no sheet Relatar problema aprovado; opção Ajuda mantida em Suporte (fora do frame 158:125).
