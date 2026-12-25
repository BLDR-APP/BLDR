# Apple Health — guia (estado atual)

Atualizado em 25/12/2026 (Native Completion). Fontes: `ios/Runner/HealthKitService.swift`,
`ios/Runner/AppDelegate.swift`, `lib/features/integrations/data/health_kit_service.dart`.
Catálogo completo de tipos: `docs/profile/APPLE_HEALTH_DATA_CATALOG.md`.

## Estado atual

| Camada | Estado |
|---|---|
| Leitura em uso pelo app | FC (+ stream ao vivo com background delivery já existente), energia ativa, treinos (`HKWorkout`) |
| Leitura disponível sob demanda (sem consumidores) | +37 tipos via `AppleHealthReader` (atividade, energia basal, composição corporal, cardiovascular, sono, respiração, SpO₂, nutrição/água, corrida/ciclismo) |
| Escrita | só energia ativa (calorias dos treinos) — inalterada |
| Textos de permissão | `Info.plist` (pt-BR base) + `InfoPlist.strings` pt-BR/EN/IT no target Runner |
| Entitlements / capabilities / Developer Portal | sem mudança (HealthKit já habilitado; sem Clinical Records) |
| Build iOS completo | ✅ (Runner + Watch) |
| Validação física | pendente (checklist abaixo) |

## Textos de permissão (vigentes)

Fiéis aos usos atuais; não prometem recursos ainda não implementados.

- **Leitura (PT):** "O BLDR lê, com a sua permissão, dados do app Saúde como
  frequência cardíaca, calorias ativas e treinos, para acompanhar seus
  treinos e mostrar sua atividade no app. Outros tipos de dado só são lidos
  quando você autoriza um recurso que os utiliza. Seus dados de saúde não são
  usados para publicidade."
- **Escrita (PT):** "O BLDR grava no app Saúde as calorias ativas dos treinos
  que você registra no app."
- EN e IT equivalentes em `ios/Runner/{en,it}.lproj/InfoPlist.strings`.

Se um recurso futuro passar a usar os tipos ampliados (BL-27), revisar estes
textos junto com a autorização do recurso.

## Permissões — comportamento

- **Leitura não é detectável no iOS:** leitura negada e ausência de registros
  devolvem o mesmo resultado vazio (`hasData: false`). O app nunca mostra
  "negado" nem "concedido" para leitura.
- `checkPermission` usa o status de **escrita** de energia ativa; "Acesso
  permitido" na tela de wearable significa isso.
- `requestReadAccess(tipos)` pede só leitura (`toShare` vazio) de um
  subconjunto; nunca é chamado na inicialização nem por telas atuais.
- Revogação em Ajustes › Saúde › Acesso a Dados: o app volta a "Conecte…" e
  passa a receber vazios.
- Apple Watch: o app do relógio e o stream de FC não foram alterados; os
  dados do Watch chegam ao iPhone pelo app Saúde.
- Deduplicação existente: treinos Apple em `wearable_activities` com
  `UNIQUE(provider, external_activity_id)`; Garmin descarta sobreposição
  ≥ 50% (`_shared/garmin_push.ts`). Nenhuma regra nova.

## Interface

Tela universal de wearable (158:131): "Acesso permitido" (escrita de
calorias), FC e treinos como "Não informado pelo iOS", sem "Desconectar",
"Gerenciar permissões" abre os Ajustes; fora do iOS, "Indisponível neste
aparelho". Os tipos ampliados não aparecem na interface.

## Build iOS — como compilar

Usar o Xcode (`ios/Runner.xcworkspace`) ou:

```bash
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Debug -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

**Não passar `-sdk iphonesimulator`** (nem usar `flutter build ios
--simulator`, que faz o mesmo): o SDK forçado vale para todos os targets e o
asset catalog do Watch passa a ser compilado com `--platform
iphonesimulator`, gerando "AppIcon did not have any applicable content". O
ícone e o target do Watch estão corretos (`1024.png` universal/watchOS).

## Checklist de validação física (iPhone + Apple Watch)

- [ ] Primeira conexão: folha do iOS mostra 3 leituras + 1 escrita, com os
      textos novos no idioma do aparelho (PT, EN, IT).
- [ ] Nenhuma folha nova de permissão aparece ao abrir o app ou as telas.
- [ ] Negar só a escrita: tela mostra "Conecte…"; negar só a leitura: sem erro, dados vazios.
- [ ] Revogar tudo em Ajustes e voltar: estado atualizado.
- [ ] Treino no Apple Watch → confirmação uma vez; streak/XP uma vez.
- [ ] Mesmo treino por WHOOP/Garmin → não duplica.
- [ ] FC ao vivo no treino ativo continua funcionando.
- [ ] Calorias gravadas no app Saúde após concluir treino.
- [ ] Build de debug: `RequestAppleHealthReadAccess` com um grupo mostra só
      aquele grupo, só leitura; leituras retornam dados ou `hasData: false`.
- [ ] Nenhum dado novo aparece no Supabase.

## Histórico

- P5 (25/12/2026): 3 leituras + 1 escrita auditadas; textos e EN/IT ficaram
  pendentes por serem arquivos protegidos.
- Rev. 1.1: +37 tipos de leitura sob demanda (sem consumidores); build
  completo parecia bloqueado pelo AppIcon do Watch.
- Native Completion: textos e `InfoPlist.strings` aplicados com autorização;
  causa do "bloqueio" identificada (SDK forçado no comando), build completo OK.
