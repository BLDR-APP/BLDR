# Garmin — Final Release (Rev 2.5, 26/12/2026)

Relatório definitivo da integração Garmin. Sem valores de credenciais.
Histórico das revisões anteriores: `GARMIN_REMEDIATION_LOG.md` e o Git
(Rev 2.4 `a9cb8cd`, publicação `775f7f0`).

> **Implementação ≠ ativação.** Todo o código desta entrega está pronto e
> testado. A integração **não está integralmente operacional para o
> público**: o card e a inferência no HAVOK dependem de condições externas
> (§3), e a validação física de OAuth/sincronização é manual (§9).

## 1. Status por frente

| Frente | Status | Implementação | Ativação em produção |
|---|---|---|---|
| Autenticação (OAuth PKCE, refresh, webhooks, client-id) | **GO** | Rev 2.2–2.3 | Ativa |
| Endpoints Activities, Dailies, Sleeps, Stress Details | **GO** | Data Generator 26/12 | Ativos |
| Manually Updated Activities, Deregistrations, User Permissions Change | **CONDITIONAL GO** | Código e testes (`garmin_ingest_test.ts`) | Cadastrados no portal; validação real na conta de teste (§9 itens 13–15) |
| Encerramento da simulação | **GO** | Rev 2.4 | `GARMIN_SIMULATION_MODE=false` (26/12); 12 simulados preservados e nunca normalizados |
| Normalização (`GARMIN_NORMALIZE_*`) | **GO** | Rev 2.1 + estresse/passos (Rev 2.5) | `GARMIN_NORMALIZE_ACTIVITIES=true`, `GARMIN_NORMALIZE_HEALTH=true` (26/12) |
| Card Garmin na Home | **CONDITIONAL GO** | Dados reais, 8 estados, Redacted, sem overflow 320/440/1,3× | Build de QA: `--dart-define=GARMIN_HOME_CARD=true`. Público: após o aviso de 30 dias (§3.2) |
| Garmin Connected Experience | **CONDITIONAL GO** | Tela universal + consentimento IA; backend ↔ Flutter pelo mesmo status | Falta QA físico (§9) |
| Garmin Provider no BAE (determinístico) | **GO (código) / CONDITIONAL GO (uso)** | `GarminAnalyticsEngine` (Dart) ≡ `garminMetrics` (TS), fixture compartilhada | Motor sem IA, disponível no domínio; nenhuma tela o consome ainda |
| Garmin × HAVOK (inferência) | **CONDITIONAL GO** | Provider no registro existente, Compliance Gate, memória bloqueada | **Desligado** (`HAVOK_GARMIN_AI` e `GARMIN_AI_CONTRACT_AUTHORIZED` ausentes) |
| AI Compliance Gate | **GO** | `garminAiGate` fail-closed, 12 motivos testados | Ativo (bloqueia tudo enquanto as flags estiverem ausentes) |
| Consentimento para IA | **CONDITIONAL GO** | Tabela 048 + UI na tela universal | Migration aplicada; UI oferecida com `--dart-define=GARMIN_AI_CONSENT=true` |
| Exclusão de conta | **GO (código e deploy)** | v60 + cascata das tabelas novas | Validação real na conta de teste (§9 item 18) |
| Documentos legais | **CONDITIONAL GO** | Texto definitivo em `GARMIN_LEGAL_UPDATES.md` | Publicação no site (repositório institucional) |
| Partner Verification | **NO-GO (externo)** | Pacote pronto | Só existe no onboarding Enterprise (§8) |

## 2. Developer Agreement (FRM-0952 Rev.H)

Documento lido em 26/12/2026 (PDF oficial do portal, metadado de 30/09/2026).
**Não há no repositório o instrumento assinado nem suplementos da conta**:
confirmar no portal que Rev.H é a versão aceita (ação do responsável).

| Uso | Cláusula | Conclusão |
|---|---|---|
| 1. Normalizar e exibir no app | §4.1(b): usar os dados "para formatar, exibir e usar" no app, conforme a lei e o consentimento | Permitido → normalização e card |
| 2. Cálculo determinístico (médias, tendências, correlações) | §4.1(b) "use"; §15.6 não modificar dados além da formatação | Permitido; o BAE não altera os dados guardados, só calcula sobre eles |
| 3. Inferência personalizada por IA | §15.10: Privacy Policy com **AI Transparency Statement**, **consentimento explícito antes** do processamento e **revogação fácil** | Não é proibida. Exige: Statement publicado, consentimento por usuário (implementado) e atenção a §4.1 (ver abaixo) |
| 4. Treinar/avaliar/melhorar modelos | §15.11(a)–(c),(e): proibido sem autorização escrita, mesmo anonimizado/agregado; prompts, respostas e logs com dados Garmin também contam | Bloqueado por desenho (§5) |
| Branding / novas interfaces | §6.6: aviso de **30 dias** a `connect-support@developer.garmin.com`, com mockups | Card e consentimento → aviso (§3.2) |
| Terceiros | §4.1 (suspensão se "redirecionar" dados a endpoint de terceiro), §5.2(o) | Envio ao provedor de IA (Anthropic) é interpretável como terceiro → pedir confirmação escrita (§3.3) |

## 3. Condições externas

1. **Política de Privacidade + AI Transparency Statement** (§15.4, §15.10):
   publicar o texto de `GARMIN_LEGAL_UPDATES.md`. Responsável: BLDR.
2. **Aviso de 30 dias** (§6.6) do card na Home, da tela de consentimento e
   das métricas Garmin no app: e-mail pronto em
   `GARMIN_PARTNER_COMMUNICATIONS.md` §A. Envio: responsável pelo BLDR
   (não enviado). O card só pode ser ligado para todos 30 dias após o envio,
   salvo resposta da Garmin.
3. **Confirmação escrita sobre IA** (§4.1, §15.11): e-mail pronto em
   `GARMIN_PARTNER_COMMUNICATIONS.md` §B. Só com resposta positiva:
   `GARMIN_AI_CONTRACT_AUTHORIZED=true`.
4. **Provedor de IA — Anthropic, API comercial** (`api.anthropic.com/v1/messages`
   com chave de API; verificado nas páginas oficiais em 26/12/2026):
   - Treinamento: Commercial Terms §B (vigência 17/06/2025): a Anthropic não
     pode treinar modelos com o conteúdo do cliente. Exceção: feedback
     enviado ou opt-in (o BLDR não envia feedback à Anthropic).
   - Retenção padrão: entradas e saídas apagadas em até 30 dias. Se um
     classificador de segurança marcar a conversa: até 2 anos (conteúdo) e
     7 anos (pontuações). Sem exclusão sob demanda para clientes da API.
   - DPA incorporado por referência aos Commercial Terms (SCCs UE módulos 2/3,
     adendos UK/Suíça; subprocessadores em trust.anthropic.com/subprocessors,
     infraestrutura "worldwide"). Transferência internacional (LGPD art. 33).
   - Retenção zero (ZDR): só por acordo aprovado via Vendas, por organização;
     conferir no Console (Settings → Privacy Controls).
   - Leitura para §15.11(e): retenção de 30 dias / segurança não é para
     treinamento, mas a de até 2 anos é conteúdo Garmin guardado por
     terceiro. **Recomendação:** pedir ZDR antes de
     `GARMIN_AI_ALLOWED_PROVIDERS=anthropic` e citar a retenção no e-mail B.
   - Outras funções do app também usam a Anthropic (treino, receita, plano,
     insight, foto); nenhuma lê dados Garmin.
   `GOOGLE_AI_KEY` existe nos secrets, mas o HAVOK (`gerar-resposta-havok`)
   usa só a Anthropic; o gate rejeita qualquer outro provedor.

## 4. Feature flags e estados (26/12/2026)

| Finalidade | Flag | Onde | Estado |
|---|---|---|---|
| 1. Normalização | `GARMIN_NORMALIZE_ACTIVITIES`, `GARMIN_NORMALIZE_HEALTH` | secrets | **true** |
| Simulação | `GARMIN_SIMULATION_MODE` | secret | **false** |
| 2. Card na Home | `GARMIN_HOME_CARD` | `--dart-define` | false (QA: true) |
| 3. BAE determinístico | — (motor puro de domínio; sem IA) | código | disponível |
| 4. Inferência no HAVOK | `HAVOK_GARMIN_AI` | secret | ausente (off) |
| Autorização contratual | `GARMIN_AI_CONTRACT_AUTHORIZED` | secret | ausente (off) |
| Provedores avaliados | `GARMIN_AI_ALLOWED_PROVIDERS` | secret | ausente (nenhum) |
| Versão do texto aceito | `GARMIN_AI_POLICY_VERSION` (= `garminAiPolicyVersion` = `2026-12-26`) | secret + Dart | ausente |
| UI de consentimento | `GARMIN_AI_CONSENT` | `--dart-define` | false (QA: true) |
| Pré-requisito HAVOK V3 | `HAVOK_ANALYTICS_V3` + allowlist | secrets | ausente (Fase 12.7) |

Revogar consentimento nunca fica bloqueado pela flag de UI.

## 5. HAVOK × BAE — arquitetura

- **Sem segundo BAE/router:** `garminProvider` é um `HealthProvider` do
  registro existente (`analytics/readers.ts`); `AiToolRouter` (`tools.ts`),
  `aggregateHealth` e o Context Builder não mudaram.
- **AI Compliance Gate** (`analytics/garmin.ts#garminAiGate`), fail-closed,
  na ordem: usuário autenticado → `HAVOK_GARMIN_AI` → autorização contratual
  → provedor de IA permitido → versão do texto → finalidade
  (`havok_personalized_inference`) → conexão `connected` → permissão
  HEALTH/ACTIVITY_EXPORT → consentimento presente, não revogado, na versão
  atual. Erro de leitura = bloqueado. Flags são checadas **antes** de qualquer
  leitura.
- Requisito adicional ao rollout V3 (flag + allowlist): sem V3 nada roda.
- **Minimização:** só agregados (valores diários, estatísticas, correlações
  com ≥ 5 pares, contagem/duração/distância/FC média e até 8 tipos de
  atividade). Sem payload bruto, sem GPS, sem ids.
- **Origem:** chaves `garmin_*`, `attribution: "Garmin"`, prompt proíbe
  equiparar com WHOOP; WHOOP segue com as próprias chaves.
- **Memória:** turno com dados Garmin não grava `havok_memories`
  (§15.11 c/e). Telemetria: só o motivo do gate, sem métricas.
- **Histórico após revogação (Rev 2.5.1, resolvido):** resposta gerada com
  dados Garmin é gravada com `havok_messages.garmin_derived = true`
  (migration 049). Ela só volta ao modelo em turno com o gate liberado; após
  revogar, fica fora do contexto. O resumo persistente da thread
  (`havok_thread_summaries`, reenviado em todo turno) nunca inclui essas
  respostas. Memória: nunca gravada em turno Garmin. Caches: não há cache
  servidor de contexto; o SWR do app guarda só o que é exibido ao próprio
  usuário. A mensagem continua visível ao usuário (histórico dele) e sai com
  a exclusão da conta (cascata). Do lado da Anthropic: apagada em 30 dias
  (ver §3.4).
- **BAE determinístico (Dart):** `GarminAnalyticsEngine` em
  `lib/features/analytics/domain/services/`, independente de IA.

## 6. Normalização

- Métricas: FC de repouso, estresse médio/máximo (−1/−2 = sem dado →
  ausente), passos, Sleep Score, duração do sono, Body Battery; atividades
  (`wearable_activities`, provider `garmin`, `pending` até o usuário
  confirmar). Unidades e nomes Garmin preservados; nada inventado.
- Garantias já testadas: idempotência por hash, precedência por entrega
  (fora de ordem), sobreposição WHOOP/Garmin (50%), isolamento por usuário,
  desconectado → nada recriado, simulados nunca normalizados.
- Migration 048 recoloca na fila entregas reais `stored_raw` (encontradas: 0).
- **Retenção:** fila técnica 30 dias (processados) / 90 dias (dead). Dados
  normalizados: enquanto a conta existir ou até pedido de exclusão (Anexo A
  do Agreement: "duração da conta ou até exercer o direito de exclusão").
  Desconectar apaga tokens e para a recepção; o histórico normalizado fica
  até a exclusão de conta ou pedido (texto legal reflete isso).

## 7. Privacidade e exclusão

`delete-user-account` v60 (sem mudança): revoga na Garmin, apaga tokens;
`garmin_push_events`, `garmin_health_summaries`, `wearable_activities`,
`wearable_ai_consents` e `havok_*` caem na cascata de `auth.users`.
Eventos pendentes de usuário excluído: `user_id` nulo/cascata → `unknown_user`
/ removidos; desconectado → `disconnected`, nada recriado. Logs: só códigos.

## 8. Partner Verification

Starter: até 1.000 usuários, "unverified"; verificação formal só no
onboarding Enterprise (pedido comercial). Diferenciação: acesso à API (ativo)
≠ autorização de processamento por IA (§3.3, pendente) ≠ aprovação de
interfaces (§3.2, aviso de 30 dias) ≠ Partner Verification/Enterprise
(não iniciado). Nenhuma aprovação oficial foi recebida.

## 9. Checklist único de QA físico (iOS e Android, conta Garmin de TESTE)

Build: `--dart-define=GARMIN_HOME_CARD=true --dart-define=GARMIN_AI_CONSENT=true`.
Não usar a conta Garmin principal nas etapas destrutivas (13–18).

1. Perfil → Integrações → Garmin → Conectar → autorizar → volta ao app "Conectado" (iOS e Android).
2. Matar o app durante o OAuth e reabrir → estado consistente.
3. Sincronizar o relógio → em até alguns minutos, Home mostra o card com Body Battery/FC/Sono reais e "atualizado às HH:mm".
4. Sem sono/Body Battery no relógio → "--" (nunca 0).
5. Atividade gravada no relógio → aparece pendente em Atividades/Esportes; confirmar → XP uma vez.
6. Mesmo treino no WHOOP e Garmin → só uma atividade.
7. Modo avião → card mantém o último estado; sem toast duplicado.
8. Revogar "Health" no Garmin Connect → card "Ative o compartilhamento…" e métricas "--".
9. WHOOP + Garmin conectados → dois cards no carrossel, WHOOP intacto.
10. Tela Garmin → "HAVOK e dados Garmin": ler o texto, autorizar, ver "Ativado".
11. (Só após §3 cumprido e flags ligadas para a conta de QA) perguntar ao HAVOK sobre sono/estresse → resposta cita "Dados Garmin"; sem diagnóstico.
12. Revogar o consentimento → próxima pergunta ao HAVOK não usa Garmin; nenhuma memória nova com dado Garmin.
13. Editar uma atividade no Garmin Connect → `manuallyUpdatedActivities` substitui a pendente.
14. Alterar permissões no Garmin Connect → `userPermissionsChange` atualiza o status.
15. Remover o BLDR no Garmin Connect → `deregistrations` → card some, tela "Não conectado".
16. Reconectar → dados voltam a chegar.
17. Desconectar pelo app → Garmin Connect sem o BLDR.
18. Excluir a conta de teste conectada → sem linhas do usuário nas tabelas Garmin/consentimento; Garmin Connect sem o BLDR.
19. Screenshots reais de 3, 4, 8, 10 e 15 em iOS e Android (pacote §3.2).

## 10. Testes e builds (26/12/2026)

- Deno `_shared` (Garmin): 41 ok. HAVOK (inclui Garmin, gate, readers, equivalência, regressão legada): 93 ok.
- Flutter `test/features`: todos ok (inclui `garmin_rev25_test.dart`, 33 casos: estados × 320/440/1,3×; `garmin_analytics_engine_test.dart`, equivalência Dart↔TS).
- `dart analyze lib`: 0 erros.
- Build iOS (simulador, `xcodebuild`): ok. Build Android (`flutter build apk --debug`): ok
  (o `JAVA_HOME` do ambiente aponta para um Android Studio inexistente; o build
  usou o JDK do "Android Studio 2.app" só no comando).
- Capturas reais (widget renderizado): `garmin_rev25_shots/GARMIN_REV25/`. O
  logotipo Garmin não renderiza no ambiente de teste do Flutter; capturas de
  aparelho entram no QA §9 item 19.

## 11. Publicação (26/12/2026)

- Migration **048** (`20261226000048_garmin_ai_consent.sql`) aplicada; 3
  políticas RLS; `anon` sem acesso; 0 entregas reais recolocadas.
- `garmin-activities` publicada (versão da plataforma 14; `verify_jwt=false`
  igual ao `config.toml`). PUSH sem autenticação → 403. Dreno do cron ok.
- Secrets: `GARMIN_SIMULATION_MODE=false`, `GARMIN_NORMALIZE_*=true`.
  O `secrets set` incrementa o número de versão de todas as funções sem
  alterar código (`updated_at` inalterado).
- Rev 2.5.1: migration 049 aplicada (83 mensagens, 0 marcadas);
  `gerar-resposta-havok` versão 58 (correção do histórico), mesmas checagens.
- `gerar-resposta-havok` publicada (versão da plataforma 57, `verify_jwt=false`
  preservado): sem JWT 401, JWT inválido 401, OPTIONS 200. Flags Garmin e V3
  ausentes → comportamento idêntico ao anterior.
- Evidência de preservação: 12 simulados (`stored_raw`) intactos; 0 linhas
  Garmin normalizadas antes de entregas reais; WHOOP sem alteração de código.

## 12. Commits

- `201c116` — código, migration 048, testes e documentação da Rev 2.5.
- Registro da publicação: commit seguinte (este documento).

## 13. Build de QA interno (iPhone) — card + consentimento

As duas opções são constantes de compilação (`bool.fromEnvironment`): só
existem no build feito com elas; builds da loja não mudam.

```bash
flutter run --release -d <id-do-iPhone> --dart-define-from-file=dart_defines.dev.json --dart-define=GARMIN_HOME_CARD=true --dart-define=GARMIN_AI_CONSENT=true
```

- `<id-do-iPhone>`: `flutter devices`. `--release` exige assinatura válida
  (abrir `ios/Runner.xcworkspace` uma vez se o Xcode pedir o time).
- Para TestFlight interno: `flutter build ipa --dart-define-from-file=dart_defines.dev.json --dart-define=GARMIN_HOME_CARD=true --dart-define=GARMIN_AI_CONSENT=true`
  e enviar só ao grupo interno (não submeter à revisão pública).
- Instalar por cima do app da loja substitui o app (mesmo bundle id).
- A tela de consentimento grava em produção. A inferência continua desligada
  no servidor; autorizar só registra a escolha.

## 14. Ajuste Pontual 01 — card Garmin na Home (QA físico, 2026-12-26)

- **Causa:** o build instalado no iPhone não tinha `GARMIN_HOME_CARD=true`
  (foi gerado com o comando do QA 01 do HAVOK, só com
  `dart_defines.dev.json`). Prova no próprio aparelho: o consentimento de IA
  aparecia "indisponível", o que só acontece com `GARMIN_AI_CONSENT` falso —
  as duas opções vão no mesmo comando. As opções são constantes de
  compilação: sem elas o fornecedor Garmin nem é registrado.
- **Lógica confirmada por teste:** com a flag ligada, a conta conectada mostra
  o card Garmin sem nenhuma métrica ("--", rodapé "aguardando primeira
  sincronização"); permissões revogadas e reautenticação também mostram o
  card; desconectada some. Não há cache que esconda a conexão (falha de
  leitura mantém o último estado conhecido). Nenhum relógio é exigido.
- **Carrossel:** WHOOP → Garmin → "Conecte outro dispositivo" (CTA permanente,
  sempre o último); pontos = número de cards. Texto do CTA agora
  multi-provedor ("…com os dados dos seus wearables"); golden `none_440`
  atualizado só por esse texto.
- **"Sincronização em andamento":** a Garmin entrega por PUSH; o app não
  dispara sincronização, então esse estado não existe no card real (o mais
  próximo é "aguardando primeira sincronização").
- **Correção definitiva da ativação:** `garminHomeCardEnabled = kDebugMode ||
  GARMIN_HOME_CARD`. Todo build de desenvolvimento (Run pelo Xcode, config
  Debug) mostra o card sem dart-define, scheme ou ajuste no Xcode. Release
  (Archive/App Store) continua desligado até o aviso §6.6. Mesmo mecanismo
  de `workout_library_di.dart`. `GARMIN_AI_CONSENT` não mudou.
- **Preview removido** (commit seguinte ao 99f2e2c): sem tela, flag, fixtures
  ou textos de preview no app. Fixtures só nos testes.
- Testes: `test/shared/dashboard/garmin_home_carousel_test.dart` (12).


## 15. Garmin → BAE → HAVOK interno (2026-12-26)

Ativo em INTERNAL (v65, migration 050 aplicada), sem IA externa. Pendências contratuais consolidadas em `GARMIN_HAVOK_INTERNAL.md` §8. Ver `GARMIN_HAVOK_INTERNAL.md`. Flags `GARMIN_AI_*` não alteradas.
