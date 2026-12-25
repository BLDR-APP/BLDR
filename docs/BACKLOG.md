# BLDR — Backlog canônico

Documento único de pendências (criado em 25/12/2026; registrado no
`CLAUDE.md`). Backlogs por fase continuam como **detalhe** e são
referenciados daqui, não duplicados:
`docs/redesign/BACKLOG_FUNCIONAL.md` (fase 2 do redesign),
`docs/redesign/DESIGN_SYSTEM.md` §12 (dividers legados),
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
| BL-02 | Feedback — `send-feedback` para o Supabase novo do BLDR Admin | Admin | Média | Não iniciado (adiado) | Profile V2, Login/Cadastro, Esportes | Retomar após Esportes (Claude) | handoff rev. 1.2 §11 | Feedback chega ao Admin novo |
| BL-03 | Divider oficial — 15 arquivos legados | Design System | Baixa | Aguardando decisão do responsável | — | Revisão individual (responsável) | `DESIGN_SYSTEM.md` §12 | Cada arquivo revisado/decidido |
| BL-04 | Workout Library — QA físico da Frente 1 e ajustes | Treinos | Média | Aguardando QA físico | iPhone | QA (responsável) | `docs/redesign/TREINOS_V2.md` | Checklist físico aprovado |
| BL-05 | Workout Library — aprovação da matriz oficial de treinos | Treinos | Média | Aguardando decisão do responsável | — | Revisar a matriz (responsável) | `docs/redesign/TREINOS_V2.md` | Matriz aprovada |
| BL-06 | Workout Library — Frente 2 (catálogo, IDs, GIFs reais, busca, gating, importação persistente) | Treinos | Média | Não iniciado | BL-05 | Autorização da Frente 2 (responsável) | `TREINOS_V2.md` | Frente 2 entregue e validada |
| BL-07 | Redacted Loading — QA físico e coexistência skeleton × loading circle | Design System | Média | Aguardando QA físico | iPhone | QA independente (responsável) | `docs/redesign/REDACTED_LOADING_V1.md` | Sem spinner de leitura; QA aprovado |
| BL-08 | Profile Link — infraestrutura externa e URL pública | Profile | Média | Aguardando decisão do responsável | Site, DNS, AASA, App Links, Associated Domains (protegidos) | Definir URL e autorizar arquivos nativos (responsável) | `STABILIZATION_R1.md` (spec Profile Link) | Link abre o perfil no app e no site |
| BL-09 | Garmin — configuração no portal, permissões, validação real | Integrações | Alta | Infraestrutura implantada · Aguardando configuração externa | Portal Garmin, conta real | Seguir o guia §2–§7 (responsável) | `docs/integrations/GARMIN_SETUP_GUIDE.md` | Conexão, PUSH, normalização e desconexão validadas com conta real |
| BL-10 | Apple Health — validação física; permissões EN/IT; mudanças nativas | Integrações | Alta | Aguardando QA físico · Aguardando decisão do responsável (arquivos nativos) | iPhone, `InfoPlist.strings`/`project.pbxproj` | Autorizar localização das permissões e rodar checklist (responsável) | `docs/integrations/APPLE_HEALTH_GUIDE.md` | Checklist físico aprovado nos 3 idiomas |
| BL-11 | RevenueCat — validações nas lojas e Dashboard | Assinaturas | Alta | Aguardando configuração externa | App Store Connect, Play Console, RC Dashboard | Checklist do guia (responsável) | `docs/integrations/REVENUECAT_STRIPE_GUIDE.md` | Compra, restauração e webhook validados em ambas as lojas (sandbox) |
| BL-12 | Stripe legado — preservar; desativar aquisição nova só com autorização | Assinaturas | Alta | Aguardando decisão do responsável | BL-11 | Decisão comercial (responsável) | `REVENUECAT_STRIPE_GUIDE.md` | Checkout Stripe desligado para novos, legados intactos |
| BL-13 | HAVOK — emissor de push respeitando preferências | HAVOK | Baixa | Não iniciado | 041 (implantada) | Especificar quando houver push do HAVOK (Claude) | `INFRASTRUCTURE_DEPLOYMENT_GUIDE.md` | Emissor usa `notification_allowed(uid,'havok')` |
| BL-14 | Profile V2 — QA físico final (inclui Plano 158:135, Integrações 158:129–131) | Profile | Alta | Aguardando QA físico | Build no iPhone | Rodar `docs/profile/QA_CHECKLIST_PROFILE_V2.md` (responsável) | idem | Checklist aprovado |
| BL-15 | Login/Cadastro — próxima frente | Auth | Alta | Não iniciado | Fim do Profile V2 | Autorização (responsável) | — | — |
| BL-16 | Esportes — frente posterior | Esportes | Média | Não iniciado | BL-15 | — | — | — |
| BL-18 | Exclusão de conta — ligar `ACCOUNT_DELETE_REQUIRE_REAUTH=true` | Auth/P7 | Alta | Aguardando validação operacional | Build com P7 publicado nas lojas | `supabase secrets set` após o release (responsável/Claude) | `REVENUECAT_STRIPE_GUIDE.md` §Exclusão | Exclusão sem reauth recente → 401 |
| BL-19 | Sign in with Apple — revogação de token na exclusão | Auth/P7 | Alta | Bloqueado | Chave SIWA (.p8) + captura do refresh token no login (frente Login/Cadastro) | Planejar na BL-15 (Claude) | `REVENUECAT_STRIPE_GUIDE.md` §Exclusão | `appleid.apple.com/auth/revoke` chamado na exclusão |
| BL-20 | Privacidade — fechar leitura direta de `full_name`/`avatar_url` em `user_profiles` | Segurança | Média | Aguardando decisão do responsável | Policy protegida "Permitir Leitura CRM", Admin/CRM | Decidir revogação por coluna (responsável) | `STABILIZATION_R1.md` §9.1 | Terceiros só leem via `public_identity` |
| BL-21 | `follow_counts` descontar bloqueios de quem consulta | Profile | Baixa | Aguardando decisão do responsável | — | Decidir (responsável) | `INFRASTRUCTURE_DEPLOYMENT_GUIDE.md` | Contador = lista |
| BL-22 | Supabase CLI 3.2 → 3.8 (`timeout_seconds` ignorado; `send-push` 120 s) | Infra | Baixa | Aguardando decisão do responsável | — | `brew upgrade supabase` + redeploy de `send-push` (responsável) | `INFRASTRUCTURE_DEPLOYMENT_GUIDE.md` §9.1 | Timeout 120 s aplicado |
| BL-24 | Relatar problema (158:128) — sheet do Figma no lugar da tela legada de feedback | Profile/Suporte | Média | Bloqueado | BL-02 (integração de Feedback, fora do escopo por decisão) | Implementar junto com BL-02 (Claude) | `PARIDADE_FUNCIONAL.md` §Cobertura | Sheet do frame enviando ao Admin novo |
| BL-25 | Plano — esconder a compra RevenueCat de quem tem Stripe ativo (evitar dupla cobrança) | Assinaturas | Alta | Aguardando decisão do responsável | BL-11 | Decidir junto com BL-12 (responsável) | `REVENUECAT_STRIPE_GUIDE.md` | Usuário Stripe não vê compra RC |
| BL-26 | Campos de entrada — moldura de foco nos campos v2 corrigidos além de Metas (o anel de foco antigo era o vazamento do tema) | Design System | Baixa | Aguardando QA físico | — | Conferir cada frame; acrescentar foco na moldura onde o Figma pedir (Claude) | `DESIGN_SYSTEM.md` §14 | Foco visível conforme o frame, sem segunda borda |
| BL-23 | Demais pendências da fase 2 | vários | — | ver fonte | — | — | `docs/redesign/BACKLOG_FUNCIONAL.md` | conforme cada item |

## Concluído e validado nesta execução (25/12/2026)

<!-- Campos de entrada: ver OK-05 -->

| ID | Item | Evidência |
|---|---|---|
| OK-01 | Migrations 040, 041, 042, 043 aplicadas individualmente | consulta somente leitura de objetos e grants (`IMPLEMENTATION_LOG.md`) |
| OK-02 | `enviar-lembrete`, `enviar-hidratacao`, `bldr-club-notifier`, `send-push`, `garmin-auth`, `garmin-activities`, `delete-user-account` publicadas pela CLI | `supabase functions list`; testes de recusa (401) |
| OK-03 | Webhook `send-bldr-push` com `BLDR_CLUB_WEBHOOK_SECRET` | 400 com secret correto e payload vazio (autenticou, nada enviado) |
| OK-04 | Crons com `x-cron-secret`; `CRON_AUTH_TRANSITION` removida (25/12/2026) | Log 06:00 BRT: 200 sem aviso `cron_auth`; após remoção, chamada sem header → 401 nas duas funções |
| OK-05 | Campos de entrada com camada única (21 campos; causa no tema global) | `input_single_layer_test.dart`; screenshots antes/depois em `docs/profile/checkpoints/INPUTS_before` e `INPUTS_after` |
