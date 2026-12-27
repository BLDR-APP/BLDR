# BLDR — Backlog Funcional

Última auditoria: 2026-08-09 (Code verificou código real). Atualizado 2026-08-09 (Watch App UI + compilação).
Atualizado 2026-12-25 (Profile & Settings V2, Garmin, assinaturas, Apple Health — ver §Atualização 2026-12-25).
Atualizado 2026-12-26 (Authentication V2 — Final Remediation e Closure: BL-33/35/37 concluídos; BL-18/19/29/30/31/32/38 pendentes; ver `docs/authentication/FINAL_REMEDIATION.md`).
Atualizado 2026-12-26 (Garmin Full Remediation Rev 2.1: correções locais de token, desconexão, recepção durável e carrossel; publicação em HOLD; ver `docs/integrations/GARMIN_REMEDIATION_LOG.md`).
Atualizado 2026-12-26 (Rev 2.1: BL-39 P2 GO / P3 GO condicional; BL-40 GO implementação).
Atualizado 2026-12-26 (BL-41 HAVOK Analytics V3: 12.1–12.6 GO, flag OFF, sem deploy).
Atualizado 2026-12-26 (BL-39 GO condicional; BL-40 Redacted global em andamento).
Atualizado 2026-12-26 (Today's Workout Consistency Audit: BL-39 em HOLD; ver `docs/workouts/TODAYS_WORKOUT_CONSISTENCY_AUDIT.md`).

> **Este é o backlog oficial do BLDR.** Toda pendência nova entra aqui.
> As pendências ativas estão na seção **Pendências ativas (BL-xx)** logo
> abaixo; os itens B/F/P seguem como histórico e detalhe da fase 2.
Itens marcados ✅ foram confirmados no código, não apenas declarados.


---

## Pendências ativas (BL-xx)

Movidas de `docs/BACKLOG.md` em 25/12/2026 (aquele arquivo foi removido).
Detalhe de itens da fase 2 continua nas seções B/F/P abaixo;
dividers legados em `docs/redesign/DESIGN_SYSTEM.md` §12; credenciais em
`docs/profile/B13_DEPENDENCY_REGISTER.md`.

**Status:** Não iniciado · Em andamento · Implementado localmente ·
Infraestrutura implantada · Aguardando configuração externa · Aguardando
validação operacional · Aguardando QA físico · Aguardando decisão do
responsável · Bloqueado · Concluído e validado.

Regra: um item só vira "Concluído e validado" com validação real (não basta
código local ou deploy).

| ID | Descrição | Área | Prio | Status | Dependências | Próxima ação (quem) | Referência | Critério de conclusão |
|---|---|---|---|---|---|---|---|---|
| BL-01 | B13 — rotação da service_role comprometida e credenciais ligadas | Segurança | Alta | Aguardando decisão do responsável (fim do rebranding) | Fim do rebranding | Executar o plano do registro (responsável) | `docs/profile/B13_DEPENDENCY_REGISTER.md` | Chave rotacionada, usos migrados, nenhum 401 inesperado |
| BL-02 | Feedback — `send-feedback` para o Supabase novo do BLDR Admin | Admin | Média | **Concluído** (26/12/2026) — FB-000001/000002 na Central, com nome e anexo | — | — | `docs/integrations/FEEDBACK_ADMIN_INTEGRATION.md` | Validado ponta a ponta pelo responsável |
| BL-03 | Divider oficial — 15 arquivos legados | Design System | Baixa | Aguardando decisão do responsável | — | Revisão individual (responsável) | `DESIGN_SYSTEM.md` §12 | Cada arquivo revisado/decidido |
| BL-04 | Workout Library — QA físico da Frente 1 e ajustes | Treinos | Média | Aguardando QA físico | iPhone | QA (responsável) | `docs/redesign/TREINOS_V2.md` | Checklist físico aprovado |
| BL-05 | Workout Library — aprovação da matriz oficial de treinos | Treinos | Média | Aguardando decisão do responsável | — | Revisar a matriz (responsável) | `docs/redesign/TREINOS_V2.md` | Matriz aprovada |
| BL-06 | Workout Library — Frente 2 (catálogo, IDs, GIFs reais, busca, gating, importação persistente) | Treinos | Média | Não iniciado | BL-05 | Autorização da Frente 2 (responsável) | `TREINOS_V2.md` | Frente 2 entregue e validada |
| BL-07 | Redacted Loading — QA físico e coexistência skeleton × loading circle | Design System | Média | Aguardando QA físico | iPhone | QA independente (responsável) | `docs/redesign/REDACTED_LOADING_V1.md` | Sem spinner de leitura; QA aprovado |
| BL-08 | Profile Link — infraestrutura externa e URL pública | Profile | Média | Aguardando decisão do responsável | Site, DNS, AASA, App Links, Associated Domains (protegidos) | Definir URL e autorizar arquivos nativos (responsável) | `STABILIZATION_R1.md` (spec Profile Link) | Link abre o perfil no app e no site |
| BL-09 | Garmin — conexão, PUSH, refresh, Home, conformidade oficial | Integrações | Alta | **Rev 2.5 (2026-12-26): simulação desligada e normalização ATIVA em produção (048 aplicada, garmin-activities publicada); card Garmin com dados reais e 8 estados (dart-define `GARMIN_HOME_CARD`); `GarminAnalyticsEngine` (BAE, Dart≡TS); provider Garmin no HAVOK atrás do AI Compliance Gate fail-closed + consentimento de IA (`wearable_ai_consents`, UI na tela universal) — inferência DESLIGADA. Pendências externas: publicar Política/AI Statement (`GARMIN_LEGAL_UPDATES.md`), enviar aviso §6.6 e pedido de autorização de IA (`GARMIN_PARTNER_COMMUNICATIONS.md`), DPA Anthropic, QA físico (§9). Ajuste Pontual 01 (QA físico): card ausente = build sem `GARMIN_HOME_CARD`; lógica confirmada por teste, CTA multi-provedor; ativação definitiva: card ligado em todo build de desenvolvimento (`kDebugMode`), release só com `GARMIN_HOME_CARD`; preview removido. Rev 2.5.1: histórico resolvido (049 `garmin_derived`, fora do contexto após revogação e fora do resumo; HAVOK v58). Recomendado: ZDR com a Anthropic antes de liberar o provedor.** **Rev 2.4 (2026-12-26): isolamento de simulados, cron drain/stuck/purge (047) e revogação na exclusão de conta implementados e testados; publicado em produção (047, simulação ligada, cron ativo, delete-user-account v60); normalização/card/HAVOK dependem do contrato. Ver `GARMIN_FINAL_RELEASE.md`.** **Rev 2.3 (2026-12-26): a Garmin não repassa `?token=` (401 nas entregas reais); autenticação por IP (`cf-connecting-ip`) + `garmin-client-id` implementada e testada, sem credencial na URL; v6 publicada e token exposto trocado (26/12); URL sem query no portal e primeiro PUSH real aceito (6 activities stored_raw, client-id confere); pendente e `GARMIN_REQUIRE_CLIENT_ID`.** **Rev 2.2 (2026-12-26): migration 046 aplicada e garmin-auth v6 / garmin-oauth-callback v4 / garmin-activities v5 publicadas (smoke ok). Pendente: portal (endpoints), Data Generator, cron do dreno/purge, normalização, card, `delete-user-account`, contrato.** Rev 2.2: lease de renovação (concorrência real), claim atômico/backoff/dead-letter, modo dreno, precedência por entrega, rollback da 046 sem perda, teste SQL isolado, tabela do portal e sequência de publicação com critérios de parada; HOLD novos: cron do dreno/purge, `delete-user-account` (S6), exclusão de dados na desconexão. Rev 2.1: Feito (local, testado): refresh com concorrência otimista e `reauth_required`; desconexão classificada (401 nunca é revogação); endpoints `partner-gateway`; recepção durável (grava → 200 → processa em `waitUntil`), idempotência por hash, precedência oficial dos resumos, minimização, allowlist IP opcional; normalizadores de saúde/atividade (desligados); carrossel da Home independente de fornecedor (goldens idênticos) com card Garmin desligado. HOLD: migration 046 (proposta), deploy de garmin-auth/oauth-callback/activities, portal (endpoints), `delete-user-account` (R1.4), aprovação visual do card/branding ("Garmin Connect™", "Garmin [modelo]"), contrato (IA/retenção) | Autorização de migration/deploy, portal Garmin, Figma, jurídico | `docs/integrations/GARMIN_REMEDIATION_LOG.md` §Plano de publicação | `GARMIN_REMEDIATION_LOG.md`, `WEARABLE_INTEGRATION_CAROUSEL.md`, `GARMIN_METRICS_MAPPING.md`, `GARMIN_HOME_VISUAL_SPEC.md`, `GARMIN_QA_CHECKLIST.md` | 046 aplicada; funções publicadas; PUSH real `processed`; desconexão validada em conta de teste; card aprovado e ligado; contrato lido |
| BL-10 | Apple Health — leitura ampliada (40 tipos, 37 novos), textos de permissão pt-BR/EN/IT e build iOS completo concluídos; falta validação física | Integrações | Alta | Implementado · Aguardando QA físico | iPhone + Apple Watch | Rodar o checklist do guia (responsável) | `APPLE_HEALTH_GUIDE.md`, `APPLE_HEALTH_DATA_CATALOG.md` | Checklist físico assinado |
| BL-11 | RevenueCat — validações nas lojas e Dashboard (iOS e Android) | Assinaturas | Alta | Código preservado (auditoria Rev. 1.1) · Aguardando configuração externa | App Store Connect, Play Console, RC Dashboard | Checklist do guia (responsável) | `REVENUECAT_STRIPE_TRANSITION.md` §1 | Compra sandbox, restauração e webhook OK nas duas lojas |
| BL-12 | Stripe legado — aquisição nova já inalcançável no app com RevenueCat; servidor mantido para builds antigos | Assinaturas | Alta | Implementado no app · Corte de servidor em HOLD (BL-28) | BL-11 | Política oficial registrada | `REVENUECAT_STRIPE_TRANSITION.md` §2 | Assinantes legados intactos |
| BL-13 | HAVOK — emissor de push respeitando preferências | HAVOK | Baixa | Não iniciado | 041 (implantada) | Especificar quando houver push do HAVOK (Claude) | `INFRASTRUCTURE_DEPLOYMENT_GUIDE.md` | Emissor usa `notification_allowed(uid,'havok')` |
| BL-14 | Profile V2 — QA físico final (inclui Plano 158:135, Integrações 158:129–131) | Profile | Alta | Aguardando QA físico | Build no iPhone | Rodar `docs/profile/QA_CHECKLIST_PROFILE_V2.md` (responsável) | idem | Checklist aprovado |
| BL-15 | Login/Cadastro — próxima frente | Auth | Alta | Não iniciado | Fim do Profile V2 | Autorização (responsável) | — | — |
| BL-16 | Esportes — frente posterior | Esportes | Média | Não iniciado | BL-15 | — | — | — |
| BL-18 | Exclusão de conta — ligar `ACCOUNT_DELETE_REQUIRE_REAUTH=true` | Auth/P7 | Alta | Aguardando validação operacional | Build com P7 publicado nas lojas | `supabase secrets set` após o release (responsável/Claude) | `REVENUECAT_STRIPE_GUIDE.md` §Exclusão | Exclusão sem reauth recente → 401 |
| BL-19 | Sign in with Apple — revogação de token na exclusão | Auth/P7 | Alta | Função corrigida **publicada (26/12/2026)** · aguardando secrets e homologação (responsável renova o Apple Developer em jan/2027) | Chave .p8 válida + secrets `APPLE_SIWA_*` | Configurar secrets e testar com conta Apple de teste (responsável) | `APPLE_TOKEN_REVOCATION_GUIDE.md` | Log `revoked` e BLDR some de "Iniciar sessão com a Apple" |
| BL-20 | Privacidade — fechar leitura direta de `full_name`/`avatar_url` em `user_profiles` | Segurança | Média | Aguardando decisão do responsável | Policy protegida "Permitir Leitura CRM", Admin/CRM | Decidir revogação por coluna (responsável) | `STABILIZATION_R1.md` §9.1 | Terceiros só leem via `public_identity` |
| BL-21 | `follow_counts` descontar bloqueios de quem consulta | Profile | Baixa | Aguardando decisão do responsável | — | Decidir (responsável) | `INFRASTRUCTURE_DEPLOYMENT_GUIDE.md` | Contador = lista |
| BL-22 | Supabase CLI 3.2 → 3.8 (`timeout_seconds` ignorado; `send-push` 120 s) | Infra | Baixa | Aguardando decisão do responsável | — | `brew upgrade supabase` + redeploy de `send-push` (responsável) | `INFRASTRUCTURE_DEPLOYMENT_GUIDE.md` §9.1 | Timeout 120 s aplicado |
| BL-24 | Relatar problema (158:128) — sheet do Figma no lugar da tela legada de feedback | Profile/Suporte | Média | **Concluído** (26/12/2026) — QA físico aprovado pelo responsável | — | — | `docs/integrations/FEEDBACK_ADMIN_INTEGRATION.md` | Sheet do frame enviando com protocolo |
| BL-25 | Prevenção de assinatura duplicada (qualquer canal) antes de comprar | Assinaturas | Alta | Implementado · Aguardando QA físico (sandbox) | BL-11 | — | `REVENUECAT_STRIPE_TRANSITION.md` §3 | Usuário Stripe ativo não consegue comprar pela loja; restaurar segue livre |
| BL-26 | Campos de entrada — moldura de foco nos campos v2 corrigidos além de Metas (o anel de foco antigo era o vazamento do tema) | Design System | Baixa | Aguardando QA físico | — | Conferir cada frame; acrescentar foco na moldura onde o Figma pedir (Claude) | `DESIGN_SYSTEM.md` §14 | Foco visível conforme o frame, sem segunda borda |
| BL-27 | Apple Health — usos futuros dos dados ampliados (recuperação sem WHOOP, composição corporal, nutrição/água, métricas esportivas, VO₂) e necessidades de sincronização, normalização e deduplicação entre provedores | Integrações | Média | Aguardando decisão do responsável | BL-10 | Autorizar cada uso; avaliar privacidade de SpO₂ e temperatura. 25/12/2026: "Ampliar acesso" (só autorização) liberado para Sono e recuperação, Composição corporal e Atividade — testar no usuário de dev; leitura e uso ainda pendentes; frame no Figma pendente | `APPLE_HEALTH_DATA_CATALOG.md` | — |
| BL-28 | Stripe — corte server-side de novas assinaturas (`create-subscription` → 410) para builds antigos + checagem de entitlement RC | Assinaturas | Média | HOLD | BL-11; `minimum_version` | Medir builds antigos, subir versão mínima, autorizar deploy | `REVENUECAT_STRIPE_TRANSITION.md` §2 | Sem aquisição Stripe; legados intactos; rollback testado |
| BL-29 | Auth V2 — template "Confirm signup" com código + link e OTP length 6 | Auth | Alta | Pendente de configuração externa | Dashboard Supabase (responsável) | Aplicar §1–§2 do guia; compatível com builds antigos | `docs/authentication/AUTHENTICATION_DEPLOYMENT_GUIDE.md` | E-mail traz código e link; app novo confirma por código, antigo por link |
| BL-30 | Termos — registrar versão e data do aceite no cadastro (tarefa dedicada) | Auth/Legal | Média | Aguardando decisão do responsável | Migration (coluna em `user_profiles` ou tabela de consentimentos) | Aprovar modelo; **sem** consentimentos retroativos; sem migration até aprovação | `docs/authentication/FINAL_TECHNICAL_REVIEW.md` §R7 | Aceite novo gravado com versão/data |
| BL-31 | Senha — Figma pede "1 caractere especial" | Auth | Baixa | **Decidido (25/12/2026)**: manter 8+, maiúscula, número; especial não obrigatório | — | — | `FINAL_TECHNICAL_REVIEW.md` §R7 | — |
| BL-32 | Auth V2 — QA físico (Login, Cadastro, OTP, Recuperação, Apple, Google, C1–C5) | Auth | Alta | Pendente de QA físico (checklist atualizado 25/12/2026) | BL-29 | Executar checklist (responsável) | `docs/authentication/QA_CHECKLIST.md` §Final Remediation | Checklist aprovado |
| BL-33 | Username opcional aplicado em todos os fluxos de confirmação (C1) | Auth | Média | **Concluído no código e no banco** (RPC 044 aplicada 26/12/2026) · QA físico em BL-32 | — | QA BL-32 | `FINAL_REMEDIATION.md` §2, §8 | Username aplicado por código, link, reinício e outro aparelho |
| BL-34 | Lembrar-me — salvar no login, limpar no logout (C2) | Auth | Baixa | **Implementado (25/12/2026)** · QA físico pendente | — | QA BL-32 | `FINAL_REMEDIATION.md` §2 | E-mail salvo/limpo conforme política |
| BL-35 | Revogação Apple — identidade do código = Apple ID da conta; código ligado ao UID; Apple vinculado | Auth | Alta | **Concluído** (código + deploy 26/12/2026) · homologação real em BL-19 | — | — | `FINAL_REMEDIATION.md` §2, §8 | Divergência nunca revoga (Deno 8/8) |
| BL-36 | `verifyOTP` com `OtpType.email` (C5) | Auth | Média | **Implementado (25/12/2026)** · QA físico pendente | — | QA BL-32 | `FINAL_REMEDIATION.md` §2 | Cadastro confirma por código com tipo recomendado |
| BL-37 | `user_profiles.role` gravável pelo próprio usuário | Segurança/Banco | Alta | **Concluído (26/12/2026)**: migration 045 aplicada (trigger `user_profiles_lock_role`) | — | Nunca reaplicar migrations 20250816004909/20250817033341 | `FINAL_REMEDIATION.md` §5, §8 | Cliente não altera `role` (PGlite 3/3) |
| BL-38 | Exclusão — revogar a Apple DEPOIS da exclusão, na própria `delete-user-account` (C3.4) | Auth/P7 | Média | **Adiado** — avaliar com BL-19 em jan/2027; `delete-user-account` preservado | BL-19 | Implementar conforme `FINAL_REMEDIATION.md` §7 | idem | Nunca "revogou e não excluiu" |
| BL-39 | Treino do dia — linhas órfãs em `weekly_plan_days` (template excluído → `template_id` NULL por FK `ON DELETE SET NULL`) | Treinos | Alta | **P2 GO (técnico) · P3 GO condicional (2026-12-26 Rev 2.1)** — aviso de vínculos (pessoal e Club), exclusão atômica (1 DELETE + CASCADE); prevenção NÃO integral (opção A mantida, recomendada). HOLD localizado: `club_template_id` sem FK (proposta `docs/workouts/proposals/BL39_club_template_fk.sql`, testada em PGlite, não aplicada). 7 registros intocados | — | QA físico; decidir proposta FK Club e saneamento (opcionais) | `today_workout_consistency_test.dart`, `home_today_card_test.dart`, `bl39_workout_integrity_test.ts` | As 3 superfícies concordam |
| BL-40 | Redacted Loading global | Design/UX | Média | **GO implementação (2026-12-26 Rev 2.1)** — 121 indicadores: 70 convertidos, 51 exceções justificadas, 0 pendentes; `minVisible` 0, cross-fade 150 ms; delay de 800 ms do HAVOK removido. Pendente: QA físico | — | QA físico (`REDACTED_LOADING_V1.md` Rev 2.1) | `bldr_redacted_test.dart`, `bldr_redacted_placeholders_test.dart` | Nenhum spinner de conteúdo sem justificativa |
| BL-42 | HAVOK QA 01 (**HOMOLOGADO 10/10, 2026-12-26**) — memória/capacidades, cobertura de treinos, precedência, data, overflow das sugestões | HAVOK | Alta | **Servidor publicado (v59, 2026-12-26; código = `7cff1b8`; auth 401/401/200; flags V3 ausentes).** HAVOK-01 parcial (ver BL-43). Pendente: build Flutter, repetir QA 01 no iPhone. Dívidas: memória persistente vazia (modelo não emite candidatos); 3 testes de streak dependentes do relógio | Autorização de deploy | Deploy + build + QA físico | `context_policy_test.ts`, `havok_suggestions_layout_test.dart` | QA 01 aprovado no iPhone |
| BL-43 | **PRIORITÁRIO** — HAVOK: formação de memórias persistentes | HAVOK | Alta | **QA físico v61: QA 01 8/8 HOMOLOGADO.** QA físico 1 (v60): formação, persistência e fidelidade APROVADAS; recuperação entre conversas e informação transitória INCONCLUSIVAS; chaves técnicas e Markdown = defeitos confirmados.** Refinamento final: "Nova conversa", F2 (422 silencioso → correções seguras + logs com requestId), rótulos localizados, Markdown seguro, estilo. Não homologado integralmente | Build novo + v61 | Reteste `HAVOK_MEMORY.md` §8 | `memory_policy_test.ts`, `response_repair_test.ts`, `havok_markdown_labels_test.dart` | Reteste §8 aprovado |
| BL-44 | Garmin → BAE → HAVOK interno (sem IA externa) | HAVOK/Garmin | Alta | **ATIVO em INTERNAL (2026-12-26).** Migration 050 aplicada, flags configuradas, v65. Respostas contextuais pelo BAE + card. Testes sintéticos; dados Garmin reais ainda não sincronizados | GLOBAL e IA externa: só pendências contratuais (`GARMIN_HAVOK_INTERNAL.md` §8) | Checklist §6/§7 | `garmin_answer_test.ts`, `garmin_internal_test.ts`, `havok_garmin_insight_card_test.dart` | Respostas com dados Garmin reais no iPhone |
| BL-45 | Esportes V2 (E1–E9) | Esportes | Alta | **Implementado (2026-12-27).** Migrations 051/052 aplicadas; hub, trackers, Share Engine, RUN, evolução, rotas, agenda, favoritas | Mapbox (token), escala 32 vs. mostradores do mockup | QA físico (`ESPORTES_V2.md`) | `test/features/sports/` | Paridade visual no iPhone |
| BL-46 | Splash & Loading V2 (Encaixe + Reflexo) | App | Média | **Implementado (2026-12-27).** Splash nativa + animada + skeleton da Home | Remover `video_player` sem uso | QA físico (`SPLASH_V2.md`) | `test/features/splash/` | Abertura no iPhone sem flash/pulo |
| BL-47 | HAVOK v2 — receita no chat, limite 3/dia, foto/voz, ExerciseDB | App + Edge | Alta | **Implementado (2026-12-27).** Migration 053 aplicada; 3 funções implantadas; na `main`. Polimento pós-QA (Memória 53:274, Pensando 56:22, Digitando 56:131) e resposta finalizada (69:44/69:114) em 27/12 | Persistir "Registrado em"; Manrope | QA físico (`HAVOK_V2.md` §Pendências) | `test/features/club/havok_v2*_test.dart`, Deno `quota_artifacts_test.ts` | 429 em 3/3 para grátis, CLUB ilimitado, receita no diário |
| BL-48 | Onboarding V2 (11 etapas + Paywall → Home) | App | Alta | **Implementado na branch `feat/onboarding-v2` (2026-12-27).** Unidades kg/lb, peso alvo condicional, conclusão antes do Paywall, retry na geração | Período preferido de treino (fora do mockup e do contrato do `gerar-plano-havok`); Paywall V2 quando chegar à `main` | QA físico (`ONBOARDING_V2.md`) | `test/features/onboarding/` | Fluxo completo no iPhone; "Peso alvo" na Home |
| BL-41 | HAVOK Analytics V3 (Fase 12) — **QA v66: 12 aprovados; correções pontuais (Garmin gate, nomes de exercícios, "kcal registradas") publicadas; reteste reduzido em `HAVOK_MEMORY.md` §10; GLOBAL NO-GO** | HAVOK/Analytics | Alta | **Rollout 2026-12-26: modos OFF/INTERNAL/GLOBAL; v61 publicada; V3 ATIVA em modo INTERNAL (allowlist = conta interna); GLOBAL pendente do smoke test autenticado (`HAVOK_MEMORY.md` §8); ativação interna → global após checklist `HAVOK_MEMORY.md` §6.** **12.1–12.6.1 GO (2026-12-26), não commitado** — espelho TS do BAE atrás de `HAVOK_ANALYTICS_V3` (OFF) + allowlist server-side (vazia); completude de Progress equivalente; nulo em medição descartado em `ProgressRepositoryImpl.measurements()` (aprovado), sem divergência Dart/TS; FREE+CLUB; status por capacidade; Apple Health/Garmin `unavailable`; resumo nutricional `client_reported`. Pendente: 12.7 (deploy + ativação), autorização separada | — | 12.7 | `analytics_equivalence_test.dart`, `analytics/equivalence_test.ts`, `analytics/analytics_test.ts` | Flag ON em produção com regressão HAVOK verde e latência medida |

### Concluído e validado (25/12/2026)

| ID | Item | Evidência |
|---|---|---|
| OK-01 | Migrations 040, 041, 042, 043 aplicadas individualmente | consulta somente leitura de objetos e grants (`IMPLEMENTATION_LOG.md`) |
| OK-02 | `enviar-lembrete`, `enviar-hidratacao`, `bldr-club-notifier`, `send-push`, `garmin-auth`, `garmin-activities`, `delete-user-account` publicadas pela CLI | `supabase functions list`; testes de recusa (401) |
| OK-03 | Webhook `send-bldr-push` com `BLDR_CLUB_WEBHOOK_SECRET` | 400 com secret correto e payload vazio (autenticou, nada enviado) |
| OK-04 | Crons com `x-cron-secret`; `CRON_AUTH_TRANSITION` removida (25/12/2026) | Log 06:00 BRT: 200 sem aviso `cron_auth`; após remoção, chamada sem header → 401 nas duas funções |
| OK-05 | Campos de entrada com camada única (21 campos; causa no tema global) | `input_single_layer_test.dart`; screenshots antes/depois em `docs/profile/checkpoints/INPUTS_before` e `INPUTS_after` |
| OK-07 | Textos do HealthKit (Info.plist + InfoPlist.strings pt-BR/EN/IT no target) e build iOS completo com `HealthKitService.swift`/`AppDelegate.swift` compilados | `xcodebuild` BUILD SUCCEEDED (arm64/x86_64); bundle com `pt-BR/en/it.lproj` |
| OK-06 | Auditoria RevenueCat pré/pós-rebranding (sem regressão); BL-25 no paywall; leitura ampliada do HealthKit sem consumidores | `purchase_eligibility_test.dart`, `apple_health_reader_test.dart` |

---

## Prioridade 1 — Bugs ativos

### B1. Duração média calculando 0 [PT3]

**✅ Corrigido (2026-08-05).**
`progress_service.dart`: query agora filtra `.gt('total_duration_seconds', 0)` (era apenas `not null`).
Denominador mudou de `completedWorkouts` para `workoutsWithDuration` (count dos retornos da query).
Retorna `null` em vez de `0` quando nenhum treino qualifica.
5 testes unitários adicionados em `test/features/progress/progress_test.dart` (grupo B1).

### B2. Conquistas inconsistentes [PG5]

**✅ Corrigido (2026-08-05).**

1. `active_workout_screen._finishWorkout()` agora dispara `CheckAndUnlockAchievements('workout')` via `unawaited`.
2. `club_active_workout_screen._finishWorkout()` dispara `CheckAndUnlockAchievements('bldr_club')` via `unawaited`.
3. `firebase_add_food_modal_widget` dispara `CheckAndUnlockAchievements('nutrition')` após `LogMeal` bem-sucedido.
4. Backfill incremental: removida a chave `bldr_ach_backfill_v2` — roda a cada início de sessão, mas `checkAndUnlock` já filtra conquistas já obtidas.
5. `_isChecking` já tinha `try/finally` — não trava.
6. Realtime já estava habilitado em `user_achievements` — confirmado via Dashboard (erro 42710). Migration `20260805000002` é no-op idempotente, não precisa ser aplicada.
7. Race condition corrigida: `_subscribeRealtime()` agora awaited com `Completer` + timeout de 5s.
8. Status do canal logado: `[ACH-REALTIME] status: ...` visível no console.
9. Toast redesenhado: glass card com barra de progresso, XP badge, suporte a épicas e dots para fila. Textos com `TextDecoration.none` explícito para evitar herança de sublinhado do DefaultTextStyle.
10. `_isRelevantForTrigger('nutrition')` expandido para incluir `calorie_goal_reached`, `calorie_goal_reached_consecutive_days`, `macro_goal_reached`.
11. `_fetchNutritionContext` reescrito para ler do **Firestore** (`user_meals` collection) — a versão anterior consultava o Supabase, que está vazio para nutrição. Cada doc tem `date`, `calories`, `protein`, `carbs`, `fat` inline. Metas lidas de `user_profiles.onboarding_data` no Supabase.
12. `_fetchWorkoutContext` agora popula `max_bench_press` via lookup em `exercise_templates` + `workout_exercise_sets`.
13. `_fetchBldrClubContext` agora calcula `bldr_streak_days` real (era hardcoded 0); `club_user_workouts` inclui `completed_at`.
14. `_evaluateCondition` ganhou 3 novos casos: `calorie_goal_reached`, `calorie_goal_reached_consecutive_days`, `macro_goal_reached`.
15. Helper `_computeStreak()` extraído para reutilização entre workout e club streak.

### B3. Treino com 0min salvo [histórico]

**✅ Corrigido (2026-08-05).**
Guard de 60s adicionado em `workout_service.dart:completeWorkout()` e
`club_workouts_service.dart:completeClubWorkout()`. Ambos já calculavam
duration via `now.difference(startedAt).inSeconds` (DB-side, nunca 0 por
falha de timer). Guard: se `rawDuration < 60`, salva 60s.
Nota: o "0min" visível em histórico vem de B1 (denominador errado em
`progress_service.dart`) — não de falha de cálculo aqui.

### B4. ✅ RESOLVIDO — Metas nutricionais divergentes

Dashboard e tela de Nutrição usam GetNutritionGoals da mesma fonte.
Confirmado no código.

### B5. ✅ RESOLVIDO — Treino HAVOK não podia ser executado

free_name em TemplateExercise, agrupamento corrigido.

### B6. ✅ RESOLVIDO — Artefato não persistia entre sessões

artifact.data salvo em havok_messages.

### B7. ✅ Corrigido (2026-08-05) — Streak divergente entre telas

`GetCurrentStreak` agora usado em todas as telas:

- `havok_sheet.dart` e `widget_data_service.dart` — já usavam
- `progress_overview_widget.dart` — algoritmo inline com limit:30 substituído por `getIt<GetCurrentStreak>()()`
- `profile_screen.dart` — cálculo inline com limit:1000 substituído por `getIt<GetCurrentStreak>()()`

Todas as telas e o widget iOS leem o mesmo valor de streak.

### B8. Plano semanal sem domínio real [pós L4]

**✅ Implementado e corrigido (2026-08-05).**
Tabela `weekly_plan_days` criada e já populada com dados reais do onboarding.
Use cases `SaveWeeklyPlan` / `GetWeeklyPlan` registrados no DI.
`onboarding_completion_screen.dart` persiste no Supabase após o onboarding.
`active_workout_card_widget.dart` e `widget_data_service.dart` leem de `GetWeeklyPlan()`.

**Bug corrigido:** `WeeklyPlanRepositoryImpl.getWeeklyPlan()` só criava `WorkoutTemplate`
quando `template_id != null`, descartando o nome mesmo quando `template_name` estava presente.
Todos os registros têm `template_id = NULL` (onboarding não vincula UUID de template).
Fix: criar `WorkoutTemplate` quando `template_name` não-vazio, mesmo sem `template_id`.
Efeito: widget iOS grande agora exibe o treino do dia corretamente.
Limitação: botão "Iniciar" no widget não aparece enquanto `template_id` for null — requer
que o onboarding salve o `template_id` real do treino gerado (decisão de produto pendente).

### B9. Carrossel de conquistas na tela de perfil

**✅ Implementado (2026-08-05).**
Grid hardcoded de 10 badges substituído por carrossel dinâmico com todas as 34 conquistas do catálogo.

- Catálogo e conquistas desbloqueadas carregados em paralelo no `_loadProfileData` via Supabase.
- `PageView` com 2 linhas × 5 colunas por página (10/página → 4 páginas para 34 badges).
- Altura calculada dinamicamente via `LayoutBuilder` (evita corte em qualquer tamanho de tela).
- Contador `X/34` no cabeçalho ao lado do título "Conquistas".
- Indicadores de página animados (pill dourado = atual, cinza = demais).
- Usa `AchievementBadge` com `icon_name` real do banco — elimina ícones hardcoded.

---

### B13. 🚨 URGENTE (segurança) — chave service_role exposta

A chave `service_role` está em texto aberto no trigger `tribunal-notification`
e vazou. Plano:
1. O trigger passa a ler a chave do Supabase Vault (nada de chave no SQL).
2. Criar uma chave secreta nova (`sb_secret_...`), enviada no header `apikey`.
3. Migrar o app para a chave publicável.
4. Desativar as chaves legadas e revogar o JWT secret legado.

**Decisão (17/11/2026):** B13 executar junto com o build de lançamento do
rebranding, antes de desativar as chaves legadas. A migration
`docs/redesign/pendente/20261117000032_b13_tribunal_notification_vault.sql` fica como proposta, sem
aplicar. Até lá, nada na Comunidade cria notificações novas nem altera o chat
do squad ou o trigger `tribunal-notification` (eventos de squad, "subiu no
ranking", anexo no chat).

### B14. Segurança — `add_xp_to_user` aceita qualquer usuário

`add_xp_to_user` é `SECURITY DEFINER` e aceita qualquer `p_user_id`: qualquer
usuário logado pode somar XP a qualquer conta. Corrigir junto com a B10
(XP só para `auth.uid()`, ou concessão só pelo servidor).

### B15. `check_weekly_goal` conta qualquer evento como treino

O trigger conta qualquer linha de `bldr_club.xp_events` (foto de progresso,
atividade extra) como treino da meta semanal. Deve contar só treinos.

### B16. Regra CLUB dos ajustes da semana também no banco

Hoje a regra CLUB de `weekly_plan_overrides` fica só no app
(`ResolveClubAccess`). O banco tem `bldr_club.is_club_member` (espelho do
RevenueCat, escrito só pelo webhook), mas ele trata usuários Apple legados em
reconciliação como Free, enquanto o app os trata como CLUB — usar a função na
RLS recusaria gravações que o app libera. Quando a reconciliação Apple →
RevenueCat terminar (ou houver uma função de banco equivalente ao
`ResolveClubAccess`), adicionar nas policies de insert/update:
`with check (auth.uid() = user_id and bldr_club.is_club_member(auth.uid()))`
— exige `grant execute` da função para `authenticated`.

### B17. Limpeza dos duelos (descontinuados — D7 do COMUNIDADE_V2)

Os duelos saíram da interface na Comunidade v2 (sem pontos de entrada no
ranking, perfil, hub do Club ou notificações de convite). Tabelas e dados
foram mantidos. Limpeza futura: remover `myDuels`, `respondDuel`,
`pendingDuelInvite`, `checkActiveDuel` e `sendDuelInvite` do
`ChallengeRepository`, datasource e use cases; entidades `Duel`,
`DuelInvite` e `ActiveDuelStatus`; textos nos `.arb`; e, depois de exportar
os dados, as tabelas, RPCs, triggers e crons de duelo no schema `bldr_club`.

### B18. Comunidade — itens adiados (COMUNIDADE_V2 §12)

- Atividade manual com modalidades no criar post (D3; junto da B12).
- Múltiplas fotos por post (D5; S10).
- Mensagem direta / posts privados recebidos e enviados (D12; S6). Depende da B13.

### B20. Testes de streak falham à noite no fuso de Brasília

Três testes de `GetCurrentStreak` em
`test/features/club/consolidated_workout_history_test.dart` falham no fuso de
Brasília à noite (a partir das 21h, quando em UTC já é o dia seguinte) e passam
com `TZ=UTC`. Investigar se o cálculo usa UTC: se usar, a sequência pode aparecer
zerada para o usuário nesse horário.

### B10. Unificar concessão de XP — adiado (depois de B13/B14)

Diagnóstico (2026-11-17): treinos e nutrição só somam no total
(`add_xp_to_user`); atividade extra e foto de progresso só gravam em
`xp_events`; corrida, conquistas (app e edge function
`backfill-achievements`) e os triggers da Arena gravam nos dois.

Plano:
- Função única `grant_xp` gravando total (`club_ranking`) e histórico
  (`bldr_club.xp_events`), com `reason` em código fixo e o texto exibido no
  `metadata`.
- Fim da gravação dupla (corrida, conquistas, backfill-achievements,
  triggers da Arena) e das escritas diretas em `xp_events` (extra, foto).
- Filtro do feed da comunidade por origem (hoje `xp_events` é também o feed).
- Rever os triggers de `xp_events` (`check_weekly_goal`,
  `collective_xp_total_progress`) para não contar em dobro.
- Avaliar backfill do histórico (treinos, extras; refeições estão no
  Firestore).

Até lá o XP funciona como hoje: métrica XP do hub e "XP esta semana" leem
`xp_events` (incompletos), e o "+50 XP" do extra aparece.

### B11. Limpeza pós-rebranding

Remover enum e templates antigos de compartilhamento (Performance/Muscle
Map/Minimal: `WorkoutShareStyle`, `workout_share_templates.dart` e os testes
que os cobrem) e outros componentes v1 sem uso (ex.: `_quickLog` do
dashboard).

### B12. Modalidades de treino (fase futura)

Modalidades de treino pendentes: HIIT, Indoor Cardio, Yoga, Pilates e Hyrox (frames no Figma `guqp4TpJiiCKjhSgzqxSjg`: `249:18336`, `249:17229`, `241:16153`, `241:15031`, `241:13922`). Quase nada existe no app: cada modalidade precisa de estrutura própria (blocos/rounds, posturas, segmentos), treino em andamento com timer próprio e integração com histórico, resumo e XP. Fazer uma por vez, começando pela HIIT, com especificação funcional antes da implementação. Até lá, os chips dessas modalidades em Criar treino ficam desabilitados com "Em breve".

## Prioridade 2 — Habilitam o redesign

### F1. Ícone por tipo de atividade [CT1, CP2]

**✅ Implementado (2026-08-05).**
`ActivityType` enum em `lib/features/workouts/domain/entities/activity_type.dart`:
9 tipos (musculacao, corrida, hiit, yoga, pilates, natacao, ciclismo, esporte, outro).
`fromString()` mapeia valores legados do banco (`strength`→musculacao, `run`→corrida).
`PlanDay` ganhou campo `activityType: ActivityType?`.
Mapeamento:

- Treino pessoal: `ActivityType.fromString(workoutType)`
- Treino Club: `ActivityType.fromString(notes)` (dívida técnica abaixo)
- Descanso/extra: derivado da ExtraActivity

⚠️ **Dívida técnica:** `club_user_workouts` usa a coluna `notes` como
veículo de activityType (gravado em `club_workouts_service.dart:720`).
Criar coluna `activity_type TEXT` em `club_user_workouts` e migrar dados
quando conveniente — evitaria conflito se notes for usado para anotações reais.

### F2. XP e métrica por dia na timeline [CP3]

**✅ Implementado (2026-08-05).**

- XP do dia via `bldr_club.xp_events` com range `[dayStart, dayEnd)` para cada um dos 7 dias (7 queries em paralelo com `Future.wait`).
- Exibido como "XP do dia" (não por treino — sem source_id mapeado); honesto quanto à fonte agregada.
- Card de dia concluído: ícone ActivityType + métrica (`45 min` ou `5.2 km`) + `+XP XP` dourado (9px w600).
- Bloco de resumo semanal: XP total da semana substitui placeholder "Em breve".

### F3. Atividades extras na timeline [CP4, CP5]

**✅ Implementado (2026-08-05).**

- Migration: `supabase/migrations/20260805100000_add_extra_activities.sql` — tabela `extra_activities` com RLS user_id=auth.uid().
- Entidade `ExtraActivity`, repositório `ExtraActivityRepository`, impl `ExtraActivityRepositoryImpl`.
- Use cases: `LogExtraActivity`, `GetExtraActivities` — registrados em `injection.dart`.
- `LogExtraActivity` insere em `extra_activities` + `bldr_club.xp_events` (delta=50, reason='extra_activity').
- Botão "Registrar extra" ativado (era opacity:0.5, sem lógica): abre bottom sheet com chips de ActivityType, slider de duração (15–120 min, step 15) e campo de notas.
- Timeline: dia com atividade extra mostra card com ícone + badge "Extra" + "+50 XP" dourado.
- Dias de descanso, perdidos, hoje e futuros recebem `extraActivity` do carregamento paralelo.

### F4. Gráfico dos últimos 7 dias no Dashboard [D7]

**✅ Implementado (2026-08-05).**
`ConsistencyHeatmapWidget` atualizado: barras agora proporcionais à duração em
minutos por dia (era contagem de sessões). Nenhuma query nova — o loop existente
no `_load()` já itera sobre `total_duration_seconds`, adicionou-se `_dayDurationMinutes`
como mapa paralelo ao `_dayCount`. Melhorias visuais:

- Barra vazia: altura 4px + opacidade reduzida (surface)
- Barra com treino: altura proporcional à duração, goldBright
- Labels de dia embaixo (S/T/Q/Q/S/S/D), dia atual em dourado bold
- Formato do total no header: `XXm` ou `XhYY`

### F5. ✅ RESOLVIDO — Resumo de alimentos na refeição [N8]

meal_timeline_widget.dart implementa _mealSummary() com nomes + calorias.
Confirmado no código.

### F6. Feed com descrição real da atividade [CC4]

**✅ Implementado (2026-08-05).**
`_formatAction()` em `comunidade_screen.dart` expandido com mapeamento explícito
de `reason` para texto descritivo. Matches exatos por valor de reason:
`workout_completed`→"concluiu um treino de musculação", `club_workout_completed`→
"concluiu um treino no BLDR Club", `extra_activity`→"registrou uma atividade extra",
`achievement_unlocked`→"desbloqueou uma conquista", etc.
**Limitação:** `xp_events.reason` não carrega o nome do treino específico (sem
`source_id` no schema). Nome do treino requereria JOIN em `user_workouts` — decisão
de produto se vale o custo.

### F7. Reação com estado persistido [CC5]

**✅ Implementado (2026-08-05).**

- `myReactions(userId, eventIds)` adicionado ao datasource — lê `xp_reactions` filtrado pelo usuário atual → retorna `Set<String>` de event_ids.
- `removeReaction(userId, eventId)` adicionado ao datasource (delete por user_id + event_id).
- Use cases: `GetMyReactions`, `RemoveReactionFromXpEvent` — registrados no DI.
- `_fetchCommunityFeed()`: após carregar o feed, busca reações do usuário e inicializa `_reacted` com estado persistido (sobrescreve o volátil).
- `_sendMotivation()`: toggle completo — insere se não reagiu, remove se já reagiu; estado otimista com reversão em caso de falha de rede.

### F8. Checklist de exercício no protocolo [CX3, CX4]

**✅ Implementado (sessão anterior).**
`plano_performance_detail_screen.dart`: protocolo estruturado (`exercicios` list com `nome/series/reps/descanso/observacoes`).
Checkbox local por exercício (`_checked` map + `_checkKey`), progresso `_doneCount / total`, barra de progresso no header, footer com botão "Dia concluído" ativado só quando 100%. GestureDetector + AnimatedOpacity nos cards.

### F9. Ranking interno do squad [CQ3] + CQ1, CQ2, CQ4, CQ5

**✅ Implementado (2026-08-05).**
`_ParticipantTile` em `arena_details_screen.dart` refatorado:

- `maxScore` calculado do `active` list antes do `SliverList` (`.clamp(1.0, …)` evita divisão por zero)
- `LinearProgressIndicator` proporcional a `score / maxScore`, oculto no modo `survivor`
- Cor da barra por modo: cyanAccent (roadrunner), orangeAccent (hustle), dourado (outros)
- Destaque do usuário: borda verde + `#rank` em verde quando `isMe`
- Ordenação: já vinha de `participantsCombined(orderBy: 'current_score')` — mantido sem alteração

**CQ1–CQ5 — competition_hub_screen + create_arena_screen (2026-08-05):**
- CQ1: card "ALISTAR-SE AGORA" migrado para glass neutro com gold border (sem cyanAccent)
- CQ2: card "CRIAR OPERAÇÃO" mantém gold tint (já estava correto)
- CQ3: squad list usa ícone por modo (Icons.dangerous/emoji_events/directions_run/bolt) em vez de barra colorida
- CQ4: nova seção "MODOS DE JOGO" em competition_hub_screen — 4 linhas ícone + nome + desc, paleta neutra
- CQ5: modo padrão em create_arena_screen mudou para `'hustle'`; `_getModeColor()` removida; `_ModeCard` usa gold para estado selecionado — ícone distingue o modo (DESIGN_SYSTEM §11)

### F10. Próxima conquista com critério [PF6]

**✅ Implementado (2026-08-05).**
`_buildNextAchievement()` em `profile_screen.dart`: card abaixo do carrossel de badges.
Lógica: filtra conquistas não obtidas, calcula % de progresso com dados já na tela
(`_totalWorkouts` → workout_count/consecutive_days, `_currentStreak` → bldr_streak_days).
Exibe a conquista com maior % de progresso (mais próxima), com:

- Nome da conquista + critério em linguagem natural (pt-BR)
- Barra de progresso LinearProgressIndicator + "XX%" em dourado
- Critérios mapeados: workout_count, consecutive_days, bldr_streak_days, calorie_goal, meal_logged, total_xp, club_level, bldr_workout_total
**Limitação:** conquistas com critério não mapeável (ex: max_weight_bench_press, ranking_position) não aparecem como candidato — o contexto completo exigiria chamar achievement_service.

---

## Prioridade 3 — Telas e seções novas

### F11. Configurações — Metas [S5]

**✅ Implementado (2026-08-05).**
`lib/features/profile/presentation/goals_screen.dart` — tela completa.

- Seção PESO: peso atual (read-only de user_measurements), peso alvo editável, chips Leve/Moderado/Agressivo
- Seção NUTRIÇÃO: meta calórica calculada ou personalizada, macros (g) com % em tempo real, validação de soma
- Camada domain: `UserGoals` entity, `GetUserGoals`/`SaveUserGoals` use cases, `getFullGoals`/`saveFullGoals` no `NutritionGoalsRepository`
- Camada data: `SupabaseNutritionGoalsDatasource` estendido — lê `onboarding_data` + `target_weight_kg` + peso atual de `user_measurements`; salva mergendo no mesmo JSON + coluna `target_weight_kg`
- Rodapé: "Alterações afetam Dashboard, Nutrição e o contexto do HAVOK."
- Linha em settings_screen.dart ativada (sem disabled / badge)

### F12. Configurações — Integrações [S6]

**✅ Implementado (2026-08-05). Atualizado (2026-08-09).**
Seção "Integrações" separada em `settings_screen.dart` (antes estava misturada em "Aplicativo").

- Whoop conectado: linha "Whoop" com badge dourado "Conectado" + subtítulo "Recovery, Strain e Sleep sincronizados" + botão "Desconectar" inline
- Whoop desconectado: subtítulo "Conecte seu Whoop" → abre WhoopConnectScreen
- **Apple Health** (antes "Apple Saúde"): card agora ativo e dinâmico (iOS only):
  - Não autorizado → subtítulo "Conecte para sincronizar FC e calorias" + `onTap` abre diálogo de permissão do sistema via `HealthKitService.requestPermission()`
  - Autorizado → badge "Conectado" dourado + subtítulo "FC, calorias e treinos sincronizados"
  - Status verificado no `initState` via `HealthKitService.isAuthorized()` → `checkPermission` no método Swift
  - `HealthKitService.swift` ganhou `checkPermission()` que lê `authorizationStatus(for: caloriesType)`; `AppDelegate.swift` roteia o método channel
- Relógios e wearables: placeholder disabled + badge "Em breve" [F]

**Substituído (2026-12-25) pelas telas v2:** Integrações (Figma 158:129),
Wearables disponíveis (158:130) e a tela universal de wearable (158:131 —
`WearableManagementScreen`, única para WHOOP, Garmin e Apple Health; Polar,
COROS e Fitbit "Em breve"). Garmin implementado (OAuth2 PKCE, PUSH,
migration 043), aguardando configuração no portal (BL-09). Apple Health:
leitura ampliada para 40 tipos sob demanda, sem consumidores (BL-10, BL-27;
`docs/profile/APPLE_HEALTH_DATA_CATALOG.md`).

### F13. Configurações — Privacidade [S7]

**✅ Implementado (2026-08-05).** ⚠️ Bloqueador de loja resolvido.
`lib/features/profile/presentation/privacy_screen.dart` — tela completa.

- Identidade: toggle Nome real / Apelido (campo com máx. 20 chars); toggle foto pública / só squad
- Feed: toggle aparecer no feed; toggle permitir reações (oculto quando feed desligado)
- Ranking: toggle participar do ranking público
- Nota legal com link para política de privacidade (url_launcher)
- Camada domain: `PrivacySettings` entity, `GetPrivacySettings`/`SavePrivacySettings` use cases
- Camada data: `SupabasePrivacyDatasource` lê/grava em `user_profiles`; ao salvar display_name, propaga para `club_profiles.display_name` (try/catch — squad opcional)
- Feed agora usa `display_name ?? full_name` (`challenge_repository_impl` + datasource `profilesByIds` atualizado)
- **Migration necessária**: `supabase/migrations/20260805120000_add_privacy_columns.sql` — adiciona `display_name`, `photo_visibility`, `feed_visible`, `reactions_enabled`, `ranking_visible` em `user_profiles`
- Linha em settings_screen.dart ativada (sem disabled / badge)

**Substituído (2026-12-25)** pela Privacidade V2 (Figma 183:121,
`privacy_v2_screen.dart`). Pendência de segurança: BL-20.

### F14. Central de ajuda e Termos [S8]

**✅ Implementado (2026-08-05).** ⚠️ Bloqueador de loja resolvido.
Seção "Suporte" + seção "Sobre" em `settings_screen.dart`:

- Central de ajuda → `mailto:suporte@bldrapp.com.br` (fallback email; url_launcher)
- Termos de uso → `https://www.bldrapp.com.br/termos` (LaunchMode.externalApplication)
- Política de privacidade → `https://www.bldrapp.com.br/privacidade` (LaunchMode.externalApplication)
- Versão → lida dinamicamente via PackageInfo (`_appVersion`, já existia na tela)
- BLDR → linha estática com copyright
- URL corrigida em `privacy_screen.dart`: `bldrapp.com` → `www.bldrapp.com.br` (alinhado com sign_up_form e checkout_screen)

### F15. Progresso → Corpo completo [PC4–PC7]

**✅ Implementado (2026-08-05).**
- PC4: `lineTouchData` com tooltip (data + valor + unidade) em `measurements_chart_widget.dart`.
- PC6: `_showPhotoComparison()` refatorado — novo `_PhotoComparisonDialog` com seleção livre de foto em cada lado (bottom sheet com miniaturas e datas).
- PC7: `_buildRecentMeasurements()` reescrito com `Dismissible` (swipe-to-delete via `DeleteMeasurement` use case) e delta vs medição anterior (↑/↓ + valor).
- Domain: `deleteMeasurement(String id)` adicionado ao `ProgressRepository`, `ProgressRepositoryImpl`, `DeleteMeasurement` use case, registrado no DI, e implementado no `FakeProgressRepository` de teste.

### F16. Progresso → Nutrição completo [PN3–PN7]

**✅ Implementado (2026-08-05).**
- PN3: já estava pronto (gráfico de calorias com linha de meta tracejada).
- PN4: `_buildMacroBar()` agora exibe `Xg · Y% da meta` usando metas reais de proteína/carbs/gordura carregadas de `GetNutritionGoals`; `BldrProgressBar` normalizado por meta.
- PN5: já estava pronto (evolução do IQD em `LineChart`).
- PN6: `_buildRecentMeals()` reescrito — busca 7 dias em paralelo (`Future.wait`), mostra section headers com data + total kcal do dia, cada dia agrupa por tipo de refeição via `ExpansionTile` expansível, cada alimento lista nome e calorias.

### F17. IQD em tempo real no formulário manual [N22]

**✅ Implementado (2026-08-05).**
`firebase_add_food_modal_widget.dart`: `_loadCurrentDayIqd()` carrega totais de hoje via `GetDailySummary` no `initState`. `_updateHypotheticalIqd()` agora calcula IQD projetado somando totais do dia + campos do formulário. `_buildIqdImpactPreview()` exibe "atual X → projetado Y" com seta direcional (gold) quando carregado, ou fallback para score isolado enquanto carrega.

### F18. Histórico de sets e partidas no Match Tracker [CM4, CM5]

**✅ Implementado (2026-08-07).**
- Entidade `MatchSession` adicionada a `club_community.dart`.
- Datasource: `insertMatchSession` + `matchSessions` em `supabase_club_datasource.dart` (schema `bldr_club`, tabela `match_sessions`).
- Repositório: `saveMatchSession` + `matchSessions` em `ClubWorkoutRepository` (abstract) e `ClubWorkoutRepositoryImpl`.
- Use cases `SaveMatchSession` + `GetMatchHistory` em `club_usecases.dart`, registrados no DI.
- `match_tracker_screen.dart`: `onSave` chama `SaveMatchSession` via `unawaited` (SharedPreferences mantido como cache local); seção "HISTÓRICO" ao fim da tela com lista paginada (máx 20), chips de filtro por modalidade e empty state.

### F19. BLDR Run — stats inline [CE1]

**✅ Implementado (2026-08-07).**
- `run_card_widget.dart`: novo `_buildStatsRow()` exibe "Última: título · distância · data relativa" e "Pace médio: M:SS/km · N corridas este mês".
- Pace médio calculado cliente-side parseando `pace_text` ("M:SS" → segundos → média → formato).
- Count mensal: filtra `_lastActivities` por `year == now.year && month == now.month`.
- `club_repositories_impl.dart`: `saveRun` agora salva `pace_sec` = `duration_seconds / (distance_m / 1000)` para corridas futuras.

### F20. Esportes — resumo semanal [CE5]

**✅ Implementado (2026-08-07).**
- Widget `_WeeklySummaryCard` adicionado ao final de `esportes_screen.dart`, inserido entre RunCardWidget e protocolos.
- Carrega corridas da semana via `GetRunActivities` (Supabase) e sessões locais via `TrackerStorage.getHistory` (match, round).
- Exibe: tempo ativo total, chips de sessão por tipo (corrida/partida/round), recorde da semana (maior distância).
- Rodapé em `textMuted` 9pt: "Corridas sincronizadas · outros só neste dispositivo".
- Card é suprimido (`SizedBox.shrink`) quando não há nenhuma atividade na semana.

### F21. Operação da semana no hub do Club [C5]

**✅ Implementado (2026-08-07) — Opção A (global, definida por admin).**

**Schema:** `bldr_club.weekly_operations` (id, title, description, goal_type, goal_value, xp_reward, week_start, week_end) + `bldr_club.operation_progress` (user_id, operation_id, current_value, completed, completed_at) com RLS `user_id = auth.uid()` e unique `(user_id, operation_id)`.

**Domínio:**
- `WeeklyOperation` + `OperationProgress` em `club_community.dart`
- `ClubWorkoutRepository`: `getCurrentOperation`, `getOperationProgress`, `tryIncrementOperation`
- Use cases: `GetCurrentOperation`, `GetOperationProgress`, `TryIncrementOperation` — registrados no DI

**Card (`bldr_club_screen.dart`):**
- `_WeeklyOperationCard` stateful entre o grid e o squad row
- Oculto quando não há operação ativa (`SizedBox.shrink()`)
- Com operação ativa: `BldrGlassCard` com borda dourada, badge "OPERAÇÃO DA SEMANA", título, descrição, `BldrProgressBar`, "{current} de {goal} {unidade}", "+{xp} XP ao completar"
- Badge "CONCLUÍDA ✓" quando `completed=true`

**Progresso automático:**
- `workout_count` → `unawaited(TryIncrementOperation('workout_count', 1))` em `club_active_workout_screen._finishWorkout()`
- `run_distance` → `unawaited(TryIncrementOperation('run_distance', km))` em `run_tracker_screen` após `SaveRunActivity`
- `calorie_goal` → verificação async após `LogMeal`: se `GetDailySummary.total_calories >= GetNutritionGoals.calories`, chama `TryIncrementOperation('calorie_goal', 1)`
- `TryIncrementOperation` é idempotente: no-op se já concluída ou se goal_type não coincide

### F25. Tela de Feedback (chat BLDR → Supabase de gestão)

**✅ Implementado (2026-08-09).**

**⏸ 2026-12-25:** migração do `send-feedback` para o Supabase novo do BLDR
Admin adiada (BL-02). O sheet "Relatar problema" (Figma 158:128) depende
disso e está bloqueado (BL-24); o botão ainda abre esta tela.

**Arquitetura:** App Flutter → Edge Function `send-feedback` → Supabase de Gestão (projeto separado). Credenciais de gestão ficam APENAS na edge function como secrets — nunca no código Dart.

- `lib/features/profile/domain/entities/feedback_entity.dart` — `FeedbackType` enum + `FeedbackResult`
- `lib/features/profile/domain/repositories/feedback_repository.dart` — contrato abstrato
- `lib/features/profile/domain/usecases/feedback_usecases.dart` — `SendFeedback` use case
- `lib/features/profile/data/repositories/feedback_repository_impl.dart` — chama `_client.functions.invoke('send-feedback')`; usa `PackageInfo` para versão, `Platform` para plataforma, `FunctionException` para erro da edge function
- `lib/features/profile/presentation/feedback_screen.dart` — UI de chat com `_Step` enum (selectType / message / screenshot / sending / done / error); bolhas BLDR (avatar "B" 24px dourado, border-radius topLeft:4) e usuário (right-aligned, chips dourados); screenshot via `ImagePicker` + `FlutterImageCompress` (≤800px, q70) + upload para `feedback-screenshots/{userId}/{timestamp}.jpg`; metadata footer `v{ver} · {plat} · {nome}`
- `supabase/functions/send-feedback/index.ts` — cria registro em `feedbacks` do Supabase de gestão via service role; retorna `{ protocolo }`
- 38 chaves de i18n adicionadas a `app_pt.arb`, `app_en.arb`, `app_it.arb`
- Navegação: Settings → SUPORTE → "Reportar bug" e "Enviar sugestão" (linhas separadas) com `tipoInicial` pré-selecionando chip e pulando step de seleção
- DI: `FeedbackRepository` + `SendFeedback` registrados em `injection.dart`
- Rota `AppRoutes.feedbackScreen` em `app_routes.dart`

**Secrets a configurar manualmente no Supabase BLDR** (Code não tem acesso):
- `GESTAO_SUPABASE_URL` — URL do projeto de gestão
- `GESTAO_SUPABASE_SERVICE_KEY` — service role key do projeto de gestão

**Schema** a executar no SQL Editor do projeto de gestão: `docs/gestao/feedback_schema.sql`

### F26. Infraestrutura de Push Notifications — Edge Function `send-push`

**✅ Implementado (2026-08-09).**

- `supabase/functions/send-push/index.ts` — FCM v1 API via OAuth2 JWT (RS256 com service account); segmentação `all | user | segment`; batch de 500; tokens inválidos (`UNREGISTERED/INVALID_ARGUMENT`) coletados e NULLados no banco; loga em `push_notifications_log`
- `supabase/config.toml` — entrada `send-push` com `verify_jwt = false`, `timeout_seconds = 120`
- `supabase/migrations/20260809000001_push_notifications_infrastructure.sql` — tabela `push_notifications_log` com RLS habilitado (sem policy pública — só service role); coluna `platform_type TEXT CHECK ('ios','android','web')` em `user_profiles`
- `docs/gestao/push_notifications_api.md` — documentação completa (endpoint, auth, payload examples, segmentação, tipos e navegação, resposta)

**Secrets a configurar manualmente no Supabase BLDR:**
- `FIREBASE_PROJECT_ID`, `FIREBASE_CLIENT_EMAIL`, `FIREBASE_PRIVATE_KEY` — do JSON de service account do Firebase
- `GESTAO_WEBHOOK_SECRET` — `openssl rand -hex 32`, compartilhado com o painel de gestão (Lovable)

**Deploy:** `supabase functions deploy send-push`
**Migration:** aplicar `20260809000001_push_notifications_infrastructure.sql` no projeto BLDR

### F27. Auditoria de notificações — 6 correções

**✅ Implementado (2026-08-09).**

1. **Push exibido ao usuário** — `notification_service.dart`: removido `requestPermission` duplicado (Correção 5); novo método `showPushNotification()` via `FlutterLocalNotificationsPlugin`. `push_notification_service.dart` reescrito: `FirebaseMessaging.onMessage` → `showPushNotification()`; handler de background (`firebaseMessagingBackgroundHandler`) auto-inicializa Firebase + plugin sem usar getIt (isolate separado); `onMessageOpenedApp` + `getInitialMessage` → `NotificationRouter.navigate()`

2. **Rest timer notificação** — `active_workout_screen.dart` e `club_active_workout_screen.dart`: `_startRestTimer()` chama `scheduleRestNotification(seconds)`; skip/finish/resume chamam `cancelRestNotification()`

3. **Token sync centralizado** — `syncTokenToProfile({required bool enabled})` extrado para `PushNotificationService`; `settings_screen.dart`, `profile_screen.dart` e `notification_permission_modal.dart` delegam para `getIt<PushNotificationService>().syncTokenToProfile()`; `platform_type` (`ios`/`android`) gravado junto com o token

4. **Deep-link em notificações** — `notifications_screen.dart` usa `NotificationRouter.navigate(type, data, navigatorKey: appNavigatorKey)` (roteamento por `type` field: duel_invite→Comunidade, ranking→Ranking, streak→Dashboard, level_up→Perfil, outros→Central)

5. **`requestPermission` duplicado removido** — `notification_service.dart` não chama mais `FirebaseMessaging.instance.requestPermission()` (FCM já faz isso em `PushNotificationService.initialize()`)

6. **`getIt<PushNotificationService>()` consistente** — todas as telas usam DI, não singleton manual

### F29. Integração Apple Watch — ponte Flutter/iPhone + UI redesenhada

**✅ Implementado (2026-08-09). UI redesenhada (2026-08-09).**

**Contexto:** Watch App SwiftUI já existia e funcionava (`WatchApp.swift`, `WatchViewModel.swift`, `ContentView.swift`). Faltava somente a ponte do lado Flutter.

**Ponte Flutter/iPhone:**

- **`WatchService`** — `lib/features/integrations/data/watch_service.dart`: singleton que encapsula `WatchConnectivity`. Métodos: `initialize()`, `sendWorkoutState(...)`, `sendWorkoutFinished()`, `sendRunState(...)`, `watchActions` stream.
- Sincronização de corridas autônomas via `messageStream` (Watch envia `{ type: run_synced, key }`) + App Group lido via `MethodChannel("com.bldr.fitness/appgroup")`. `AppDelegate.swift` expõe `getAppGroupValue` e `removeAppGroupValue`.
- **DI** — registrado como `lazySingleton<WatchService>` em `injection.dart`.
- **`main.dart`** — `getIt<WatchService>().initialize()` chamado após `LiveActivityService.init()`.
- **`active_workout_screen.dart`** e **`club_active_workout_screen.dart`**: `_sendToWatch()` na carga e a cada série; `sendWorkoutFinished()` no fim; `_watchSub` escuta `watchActions`.

**UI Watch — redesign (2026-08-09):**

- **`ContentView.swift`** — `TabView` com `.tabViewStyle(.page)` + `.indexViewStyle(.page(backgroundDisplayMode: .automatic))`. Duas tabs: Treino e Corrida. `WorkoutIdleView` (sem treino) e `WorkoutActiveView` (com exercício + timer nativo `Text(.timer)` + botões com SF Symbols + háptico `WKInterfaceDevice.play()`).
- **`RunView.swift`** — `ConnectedRunView` (badge verde, distância 32pt, pace/FC, botões play/stop com SF Symbols) e `AutonomousRunView` (badge laranja, tela de início com `figure.run`, cronômetro nativo, métricas em colunas, botões SF Symbols). Sem `ScrollView` em views sem conteúdo longo.
- **`AutonomousRunManager.swift`** — `startDate` promovido de `private var` para `@Published var` para alimentar `Text(start, style: .timer)` sem Timer adicional na UI.
- **`WatchViewModel.swift`** — adicionados `workoutStartDate: Date?`, `exerciseName`, `seriesLabel`, `currentBpm` (`@Published`); populados em `processarDados`; limpos em `limparTela`.
- **`project.pbxproj`** — `INFOPLIST_KEY_NSHealthShareUsageDescription`, `INFOPLIST_KEY_NSHealthUpdateUsageDescription`, `INFOPLIST_KEY_NSLocationWhenInUseUsageDescription` adicionados nas 3 configurações (Debug/Release/Profile) do target Watch Watch App (target usa `GENERATE_INFOPLIST_FILE = YES`).

**Paleta Watch:** dourado `Color(red: 0.831, green: 0.686, blue: 0.216)` + preto `Color.black` + branco com opacidades. SF Symbols: `dumbbell.fill`, `figure.run`, `pause.fill`, `play.fill`, `stop.fill`, `checkmark`, `heart.fill`, `antenna.radiowaves.left.and.right`.

**Correção cronômetro pausado (2026-08-09):**
- **Problema:** `Text(startDate, style: .timer)` continua contando mesmo quando pausado.
- **Fix em `AutonomousRunManager.swift`:** ao pausar, salva `pauseBegin = Date()`; ao retomar, calcula `pauseDuration` e avança `startDate` por esse intervalo — o timer nativo exibe sempre tempo efetivo de corrida.
- **Fix em `RunView.swift`:** quando `isPaused`, exibe `Text(runManager.formattedElapsed())` estático (derivado de `elapsedSeconds` cujo Timer já parou); quando ativo, exibe `Text(startDate, style: .timer)` com `startDate` já compensado.

### F28. Correções visuais pós-redesign

**✅ Implementado (2026-08-09).**

- **EditProfileDialog → glassmorphism** — `edit_profile_dialog_widget.dart`: `Dialog(backgroundColor: Colors.transparent)` + inner Container com `BldrColors.sheetBg` + `Border.all(BldrColors.border)` + `BorderRadius.circular(16)`. Glass audit confirmou que outros containers sólidos encontrados (`programs_page`, `collective_challenge_detail_screen`) são fundos de tela, não superfícies — corretos.

- **Ícone de atividade só no Club** — `weekly_plan_screen.dart` `_buildDoneCard()`: modo livre exibe `check_circle_rounded` à esquerda; modo Club exibe `actType.icon`. Nenhuma lógica de dados alterada.

- **Nome propagado para `club_profiles.display_name`** — `user_service.dart` `updateUserProfile()`: após gravar `user_profiles`, propaga `full_name` → `club_profiles.display_name` apenas quando `display_name IS NULL` (preserva apelido personalizado definido em Privacidade). Try/catch — squad opcional.

- **Dia marcado após deletar treino** — diagnosticado como já funcionando: `_load()` é chamado após delete em `weekly_plan_screen`, e `_weekCardKey.currentState?.reload()` é chamado no retorno a `workouts_screen`. Nenhuma alteração necessária.

### F22. Internacionalização — pt-BR, en-US, it-IT

**Decisões tomadas:**

- 3 idiomas completos: Português (Brasil), English (US), Italiano
- Toggle em Configurações → bottom sheet com bandeiras
- Aplica imediatamente sem reiniciar o app
- HAVOK responde no idioma selecionado
- Lançamento somente com os 3 idiomas 100% traduzidos
- Italiano: tradução profissional (não automática)

**Fase 1 — Estrutura** ✅ Implementado (2026-08-07)

- `generate: true` em pubspec.yaml; `l10n.yaml` na raiz
- `lib/l10n/app_pt.arb`, `app_en.arb`, `app_it.arb` (só `@@locale`)
- `LocaleProvider` (ChangeNotifier + SharedPreferences) em `lib/core/providers/`
- Registrado em DI como `registerLazySingleton`; `load()` chamado no `main()`
- `MultiProvider` em `main()` inclui `ChangeNotifierProvider.value(value: localeProvider)`
- `MaterialApp` usa `localeProvider.locale`, `AppLocalizations.delegate`, 3 `supportedLocales`
- Linha "Idioma" em Configurações → `LanguageSelectorSheet` (3 cards 🇧🇷/🇺🇸/🇮🇹)
- `havok_sheet.dart` injeta `ctx['locale']` via `context.read<LocaleProvider>()`
- Edge functions `gerar-resposta-havok`, `gerar-treino-havok`, `gerar-plano-havok` usam `buildSystemPrompt(locale)` com `"Responda SEMPRE em ${lang}"`
- App continua em português — nenhuma string extraída ainda

**Fase 2 — Extração** ✅ Implementado (2026-08-09)

- 1.092 chaves extraídas em app_pt.arb, app_en.arb, app_it.arb
- Blocos cobertos: Dashboard, Treinos, Execução de treino, Nutrição,
  Hidratação, Progresso, Perfil, Configurações, BLDR Club, HAVOK,
  Paywall, Checkout, Splash
- `dart analyze lib` 0 erros; `flutter test` 85 testes passando

**Fase 3 — Toggle + Tradução** ✅ Implementado (2026-08-09)

- Toggle em Configurações já funciona (muda imediatamente, persiste via SharedPreferences)
- `app_en.arb`: 1.092 chaves traduzidas para inglês americano
- `app_it.arb`: 1.092 chaves com placeholder em inglês — **aguarda tradução profissional**
- HAVOK responde no idioma selecionado (locale injetado via `ctx['locale']`)
- Pontos para revisão manual: "IQD" vs "DQI" no en, abreviação "F" (Fat), "ALPHA" vs "ALFA"

**Pendente — Italiano profissional** 🔴
- `app_it.arb` está preenchido com inglês como placeholder temporário
- Contratar tradução profissional pt-BR → it-IT (1.092 strings)
- Prioridade: antes do lançamento no mercado italiano

### F32. Mini-player global de treino pausado

**✅ Implementado (2026-08-20).**

Pill persistente acima da navbar em todas as telas que usam `BldrScreen`.

- `WorkoutSessionProvider` (ChangeNotifier) registrado no `MultiProvider` do `main.dart`.
- `BldrMiniPlayer` (`Consumer<WorkoutSessionProvider>`) injetado no Stack de `BldrScreen` em `lib/design_system/bldr_components.dart` (`Positioned bottom: 140`).
- `active_workout_card_widget.dart` chama `sessionProvider.setPausedWorkout(firstPaused)` após carregar treinos pausados.
- `active_workout_screen.dart` e `club_active_workout_screen.dart` chamam `sessionProvider.setPausedWorkout(null)` ao finalizar o treino.
- Retomar: `provider.hide()` → push rota → `.then((_) => provider.show())`.
- Novos arquivos: `lib/shared/providers/workout_session_provider.dart`, `lib/shared/presentation/widgets/bldr_mini_player.dart`.

### F33. Sync do widget iOS ao alterar Meu Plano

**✅ Implementado (2026-08-20).**

`WidgetDataService.updateAll()` agora é chamado (via `unawaited`) em todos os pontos onde `UpdatePlanDay` é executado com sucesso:

- `lib/features/workouts/presentation/workouts_screen/weekly_plan_screen.dart` — `_applyTemplateToDay()`
- `lib/features/club/presentation/bldr_club/havok/workout_detail_screen.dart` — `_openAddToPlanSheet()`

### F34. Excluir protocolos de performance em EsportesScreen

**✅ Implementado (2026-08-20).**

- Ícone `delete_outline` (vermelho) no card de cada protocolo; substitui o `chevron_right`.
- `_confirmDelete()` — AlertDialog com nome do plano antes de excluir.
- `_deletePlan()` — remove otimisticamente do estado local; chama `updatePerformancePlans` + `TrackerStorage.clearProtocolState` em paralelo.
- `TrackerStorage.clearProtocolState(planId)` — novo método que remove todas as chaves de SharedPreferences que contêm o `planId`.

### F35. Seção de protocolos HAVOK temporariamente desabilitada

**⚠️ Desabilitado em EsportesScreen (2026-08-20) — bugs conhecidos documentados:**

1. Estado do checklist não persiste entre sessões (SharedPreferences sem data-awareness).
2. Checklist reseta ao trocar de dia ou reabrir — `_checked` é volátil, sem persistência.
3. Sem tabela de DB dedicada — protocolos ficam em `user_profiles.performance_plans` (JSONB).
4. `PlanoPerformanceDetailScreen` com lógica de "Dia concluído" não integrada ao plano semanal.

Quando resolver: descomentar `slivers.add(_buildProtocolosSectionSliver())` em `_buildContentSlivers`, restaurar import de `plano_performance_detail_screen.dart` e reativar `onTap` no `_buildPerformanceCard`.

### F23. ✅ IMPLEMENTADO — Widgets iOS

BLDRWidgets.swift completo: Small Streak, Small Calorias, Medium Resumo,
Large Dashboard, Lock Screen (inline, circular ×2, rectangular).
App Group: group.com.bldr.fitness. Pacote: home_widget.

### F24. ✅ IMPLEMENTADO — LiveActivity iOS

BLDRWorkoutActivity.swift com Dynamic Island compacta/expandida,
Lock Screen, AppIntents (+15s e Pular), integrado ao active_workout_screen.
**LiveActivity de corrida adicionado em F30 (2026-08-09).**

**Pendências verificadas no código (2026-08-09):**

- ~~Vídeo/GIF não aparece na tela Club~~ — `legacy_ui_maps.dart` foi removido. **Resolvido.**
- ~~LiveActivity não funciona na tela Club~~ — verificado: `club_active_workout_screen.dart` já tinha import, `init`, `_startLiveActivity()`, `_updateLiveActivity()` e `LiveActivityService.end()`. O bug havia sido corrigido em sessão anterior. Adicionado `LiveActivityService.end()` no `dispose()` como fallback (paridade com `active_workout_screen`). **Resolvido.**
- ~~Deep link `bldr://workout/confirm` ignorado no Club~~ — `main.dart:155` já usa Stream broadcast. **Resolvido.**

### F30. LiveActivity — Corrida (BLDR Run)

**✅ Implementado (2026-08-09).**

Reutiliza a infraestrutura do `live_activities` plugin (mesma `LiveActivitiesAppAttributes`) com discriminador `activityType: 'run'` em UserDefaults para rotear para os layouts de corrida.

- **`ios/BLDRWidgets/BLDRRunActivity.swift`** (novo) — `RunState` struct lê `startTimestamp`, `distanceM`, `paceSec`, `hr`, `isActive` do App Group UserDefaults; views: `BLDRRunLockScreenView`, `BLDRRunCompactLeading/Trailing`, `BLDRRunMinimal`, `BLDRRunExpandedBottom` (3 colunas: distância · timer/pausado · FC)
- **`ios/BLDRWidgets/BLDRWorkoutActivity.swift`** — `ActivityConfiguration` estendida: lê `activityType` para decidir entre layouts de treino e corrida; `return` explícito em `Group { }` e `DynamicIsland { }` (obrigatório quando `let isRun = ...` torna o closure multi-statement)
- **`lib/features/integrations/data/run_live_activity_service.dart`** (novo) — singleton; `start()` cria a activity com `activityType: 'run'` + `startTimestamp`; `update()` usa o UUID retornado pelo ActivityKit (não o alias); `pause()`/`resume()` reutilizam cache de última distância/pace/FC; `end()` encerra e limpa estado
- **DI** — `RunLiveActivityService` registrado como `lazySingleton` em `injection.dart`
- **`run_tracker_screen.dart`** — `start()`/`pause()`/`resume()`/`end()` integrados via `unawaited`; LiveActivity atualizado a cada ponto GPS (geolocator já filtra `distanceFilter: 5m`)

### F31. What's New — bottom sheet de novidades

**✅ Implementado (2026-08-09).**

Sheet de carrossel exibido uma vez por usuário por registro de novidade. Fonte de verdade no Supabase de Gestão; marcação via SharedPreferences (imediato) + Supabase BLDR (background).

**Arquitetura:**
- **Supabase Gestão** — tabela `whats_new` (id, title, subtitle, slides JSONB, active, trigger_mode, target_version). Executar manualmente: `docs/gestao/whats_new_schema.sql`
- **Supabase BLDR** — tabela `public.whats_new_seen` (user_id, whats_new_id, UNIQUE). Migration: `supabase/migrations/20260809160000_add_whats_new_seen.sql`. RLS: SELECT + INSERT apenas do próprio usuário.
- **Edge Function `get-whats-new`** — autentica via JWT manual (verify_jwt=false), busca itens ativos no Gestão, cruza com `whats_new_seen` do BLDR, retorna primeiro item não visto que satisfaz `trigger_mode` (flag / version / both)
- **`WhatsNewDatasource`** — chama edge function, double-check local via SharedPreferences (`whats_new_seen_{id}`), persiste visto no Supabase em background
- **`GetWhatsNew` / `MarkWhatsNewSeen`** — use cases simples, registrados no DI
- **`whats_new_sheet.dart`** — sheet com handle, badge "NOVIDADES", header (título + subtítulo), `PageView` com 3 slides/página, dots animados (pill dourado = ativo), botão "Entendido". Tokens do Design System: `#050505` bg, glass surfaces, dourado `#E0B830`.
- **`dashboard.dart`** — `_checkWhatsNew()` chamado via `addPostFrameCallback` no `initState`; exibe sheet e chama `MarkWhatsNewSeen` ao dispensar.

**Para deploy:** `supabase functions deploy get-whats-new` + secret `GESTAO_SUPABASE_SERVICE_KEY` no painel BLDR.

---

## Prioridade 4 — Decisões de produto

### P1. Mapa da corrida em tema escuro

Única tela branca do app. Alta prioridade visual, baixa complexidade.
Mapbox e Google Maps permitem estilo customizado.

### P2. Convenção de nomenclatura dos treinos

"LEGS A | QUADS, GLUTE, PANTURRILHA" força truncamento.
Sugestão: separar em nome (curto) e grupos_musculares (lista).

### P3. ✅ Modo padrão do formulário de squad

Mudado para "Hustle" (CQ5, 2026-08-05).

### P4. Identidade visual de parceiros

Card do parceiro com identidade própria quebra a paleta.
Definir se parceiro adapta ao tema ou tem espaço delimitado.

### P5. Mascote (pantera)

Aparecia cortado na borda do hub do Club.
Definir: marca d'água no fundo, elemento do card, ou remoção.

### P6. Recordes pessoais e zonas de esforço

PRs e tempo em zonas de FC. Depende de F12 (integrações).

### P7. Histórico de rotas

Corridas já têm GPS. Mapa com rotas usa dado existente.

### P8. Protocolo sugerido pelo HAVOK

"3 corridas essa semana — quer um protocolo de resistência?"

---

## HAVOK — status


| Item                                    | Status                              |
| --------------------------------------- | ----------------------------------- |
| L1 — Promessas falsas + BldrInsightCard | ✅                                   |
| L2 — Cadeia de execução (B5)            | ✅                                   |
| L3 — Hub de conversa (HavokSheet)       | ✅                                   |
| L4 — Onboarding com geração real        | ✅                                   |
| B6 — Artefato persistido                | ✅                                   |
| B7 — Streak no contexto                 | ✅ parcial                           |
| B8 — Plano semanal sem domínio real     | ✅ (migration pendente no Dashboard) |
| Tom do HAVOK                            | ✅ Implementado (2026-08-09) — system prompt em `gerar-plano-havok` com tom técnico/direto e limites de segurança. `gerar-resposta-havok` e `gerar-treino-havok` já tinham tom adequado. |
| Nome/gênero padronizado                 | ✅ Implementado (2026-08-09) — 8 correções em `app_pt.arb`: "a HAVOK"→"o HAVOK", "Havok"→"HAVOK". `flutter gen-l10n` re-gerado. |
| Rate limit por plano                    | ✅ Implementado (2026-08-09) — view `bldr_club.havok_daily_usage` (security_invoker), use case `GetHavokDailyCount`, integrado em `havok_sheet.dart` (10 msg/dia free, ilimitado Club). Deploy: `supabase db push` para migration `20260809170000_add_havok_rate_limit.sql`. |
| TDEE ignorado na geração do plano       | ✅ Corrigido (2026-08-09) — `gerar-plano-havok/index.ts` agora usa `target_calories`/`target_protein`/`calculated_tdee` do Flutter; safety net post-parse corrige divergências e loga `console.warn`. Deploy: `supabase functions deploy gerar-plano-havok`. |
| Paywall real (isPremiumUser hardcoded)  | ⏳ `panther_fab.dart:17` — FAB mostra HAVOK a todos. `havok_sheet.dart` já usa subscrição real (rate limit correto); só o ícone de cadeado do FAB está errado. |
| UserService.instance em havok_hub.dart  | ⏳ confirmado em `havok_hub.dart:44` (+ 8 outros lugares no codebase — dívida mais ampla) |

### send-push — status (2026-08-09)

| Item                                           | Status |
| ---------------------------------------------- | ------ |
| Edge function FCM v1 (OAuth2 JWT)              | ✅      |
| Bug: tokens.filter(Boolean) antes da checagem  | ✅ Corrigido |
| Bug: log salvo mesmo quando sent=0             | ✅ Corrigido — INSERT no branch early-return |
| Coluna `notes TEXT` em push_notifications_log  | ✅ Migration `20260809180000_add_notes_to_push_log.sql` |
| Campo `warning` na resposta JSON               | ✅ — `null` na rota normal, mensagem na rota 0-tokens |
| Deploy pendente                                | ⏳ `supabase functions deploy send-push` |
| Migration pendente                             | ⏳ aplicar `20260809180000_add_notes_to_push_log.sql` no projeto BLDR |


## Integração Whoop — status


| Item                                  | Status |
| ------------------------------------- | ------ |
| OAuth 2.0                             | ✅      |
| Tokens em Supabase (whoop_tokens)     | ✅      |
| Polling + whoop_daily_data            | ✅      |
| BldrWhoopCard no Dashboard            | ✅      |
| Contexto no HAVOK                     | ✅      |
| read:body_measurement                 | ✅      |
| Cores da Whoop mantidas nos anéis     | ✅      |
| Aprovação da Whoop (Request Approval) | ⏳      |
| Troca de endpoints (produção)         | ⏳      |


## Correções de infraestrutura (2026-08-21)

| Item | Status |
|---|---|
| B3 — `completed_at` salvo sem `.toUtc()` → timestamp 3h errado no banco (BRT) | ✅ corrigido em 8 arquivos |
| B3 migration — registros históricos com `completed_at < started_at` corrigidos via `+3h` | ✅ |
| Watch — WatchKit removido (deprecado watchOS 26), hápticos migrados para `.sensoryFeedback()` | ✅ |
| Watch — `WATCHOS_DEPLOYMENT_TARGET = 26.0`, HKWorkoutSession + HKLiveWorkoutBuilder restaurados (wake lock + FC em tempo real) | ✅ |
| Watch — `WCSessionDelegate @preconcurrency` (Swift 6 + MainActor isolation) | ✅ |
| iOS mínimo — `IPHONEOS_DEPLOYMENT_TARGET` atualizado para 17.0 (RunnerTests + Widget Extension) | ✅ |
| LaunchScreen — `flutter_native_splash` gera assets nativos; SplashScreen sem tagline, sem tela preta | ✅ |
| Navbar — logo BLDR_CLUB.png substituiu monograma "B" | ✅ |

## Bloqueadores de publicação nas lojas

| Item                                                         | Criticidade        |
| ------------------------------------------------------------ | ------------------ |
| F13 — Privacidade (controle de visibilidade no feed/ranking) | ✅ (Privacidade V2) |
| F14 — Central de ajuda e Termos de uso                       | ✅                  |
| B2 — Conquistas nunca desbloqueiam                           | ✅                  |
| Whoop: aprovação para produção                               | 🟡 Limita usuários |

## Rebranding v2 — pendências funcionais

| Item | Status |
|---|---|
| HAVOK insight: edge function `gerar-insight-havok` devolver headline curto (até 40 caracteres) + use case repassar o campo. Hoje o banner e o título do card expandido da Home (Figma 57:390 / 57:389) usam o título fixo do .arb como fallback. | ⏳ |
| Garmin: integração (conexão, sync de Body Battery / FC repouso / sono). O card `BldrGarminCard` (57:383) já existe e só entra na pilha da Home quando houver conexão. | ✅ Conexão e atividades implementadas (`13aa288`); ⏳ configuração no portal e validação real (BL-09). Body Battery/sono dependem de permissões ainda não confirmadas. |
| Configurações: abrir já rolada até a seção Integrações a partir do card "Conecte seu wearable" (hoje abre no topo, por decisão). | ⏳ |
| Treino de hoje: mostrar/acessar os demais treinos pausados na Home (o card v2 mostra só o mais recente; os outros ficam na aba Treinos). | ⏳ |
| XP semanal: `add_xp_to_user` passar a gravar também em `bldr_club.xp_events`, para viabilizar XP semanal (hoje só atualiza `club_ranking.xp_total`; a métrica "XP da semana" do hub de Treinos fica oculta até isso). | ⏳ |
| Mockup e visual v2 do Tribunal, Histórico e sheet de check-in de squad. Esses fluxos não têm mockup no Figma e ficam no visual antigo, funcionando, até os frames serem criados. | Pendente (aguarda frames no Figma) |

## Atualização 2026-12-25

Entregas desde a última revisão deste arquivo (19/11/2026). Pendências
em §Pendências ativas (BL-xx).

| Frente | Estado |
|---|---|
| Redacted Loading F0–F3 (skeleton + SWR em Home, Nutrição, Treinos, Esportes, Progresso, Comunidade, Perfil) | ✅ · QA físico (BL-07) |
| Workout Library B1/B2 (domínio, tela principal) | ✅ · QA físico e matriz oficial (BL-04/05); Frente 2 não iniciada (BL-06) |
| Profile V2 P1/P2 (HUB, streak, seguidores, Profile Card, Editar Perfil com bio) | ✅ · QA físico (BL-14) |
| Configurações v2, Notificações, Idioma, Metas (sheets 158:133/134) | ✅ · QA físico (BL-14) |
| Plano e assinatura (158:135) como tela completa | ✅ · QA físico (BL-14) |
| Integrações v2 + tela universal de wearable (158:129–131) | ✅ · QA físico (BL-14) |
| Privacidade V2 (183:121) | ✅ · BL-20 |
| Exclusão de conta (P7) com reautenticação e aviso de assinatura por canal | ✅ · flag de reauth (BL-18); revogação SIWA bloqueada (BL-19) |
| Garmin (OAuth2 PKCE, PUSH, migration 043) | ✅ implantado · portal (BL-09) |
| Crons com segredo próprio; transição `CRON_AUTH_TRANSITION` encerrada | ✅ |
| Divider oficial (`BldrOfficialDivider`) como regra permanente | ✅ · 15 arquivos legados (BL-03) |
| Campos de entrada com camada única (`BldrInputDecoration.bare`, 21 campos) | ✅ · foco nos demais campos v2 (BL-26) |
| RevenueCat: auditoria pré/pós-rebranding sem regressão | ✅ · validação nas lojas (BL-11) |
| Política de pagamentos: RevenueCat oficial, Stripe só legado; aquisição Stripe inalcançável no app | ✅ · corte no servidor em HOLD (BL-12/BL-28) |
| Proteção contra assinatura duplicada (BL-25) | ✅ · QA sandbox |
| Apple Health: 37 tipos novos de leitura sob demanda, sem consumidores; textos de permissão pt-BR/EN/IT | ✅ · QA físico (BL-10); usos futuros (BL-27) |
| Build iOS completo (Runner + Watch) | ✅ — o "erro do AppIcon" era o `-sdk iphonesimulator` no comando |
| Relatar problema (158:128) | ⏸ bloqueado por BL-02 (BL-24) |
| B13 (service_role exposta) | ⏳ decisão: junto do build de lançamento (BL-01) |

