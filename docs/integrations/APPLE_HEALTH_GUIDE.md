# Apple Health — guia e checklist (P5)

Atualizado em 25/12/2026. Fonte: código atual (`ios/Runner/HealthKitService.swift`,
`lib/features/integrations/data/health_kit_service.dart`) e a matriz já
auditada (`docs/profile/STABILIZATION_R1.md` §5).

## Estado real

| Tipo | Leitura | Escrita | Uso no BLDR | Justificado |
|---|---|---|---|---|
| Frequência cardíaca | sim (+ background delivery `.immediate`) | não | treino ao vivo, HAVOK, Analytics | sim |
| Energia ativa | sim | **sim** | calorias do dia, resumo pós-treino | sim |
| Treinos (HKWorkout) | sim | não | `wearable_activities` (`apple_health`) → confirmação | sim |

Nenhum tipo novo foi adicionado nesta etapa (nenhum consumidor novo o exige).

## Permissões — comportamento

- **Leitura não é detectável no iOS** (privacidade da Apple): o app não sabe
  se o usuário negou a leitura; leitura negada devolve listas vazias.
- `checkPermission` usa o status de **escrita** de energia ativa. "Conectado"
  em Integrações significa "escrita de calorias autorizada"; leitura parcial
  ou revogada aparece como dados vazios, não como erro (comportamento correto;
  a UI não deve prometer dados que não chegam).
- Revogação em Ajustes > Saúde > Acesso a Dados: o app volta a mostrar
  "Conecte…" na próxima abertura de Integrações (escrita) e para de receber
  dados (leitura).
- Apple Watch: preservado — o app do relógio (`ios/Watch Watch App`) e o
  stream de FC não foram alterados.
- Deduplicação: treinos Apple entram em `wearable_activities` com
  `UNIQUE(provider, external_activity_id)`; o PUSH Garmin descarta atividades
  que se sobrepõem ≥ 50% a uma Apple/WHOOP (`_shared/garmin_push.ts`). O
  treino feito no próprio BLDR continua passando pela confirmação existente
  (`confirm_wearable_activity`), que liga a atividade ao treino.

## Mudanças nativas necessárias — AGUARDANDO AUTORIZAÇÃO (arquivos protegidos)

1. **Texto de escrita impreciso.** `NSHealthUpdateUsageDescription` diz
   "registra seus treinos e calorias", mas o app só escreve **calorias**.
   Proposta: "O BLDR registra as calorias dos seus treinos no app Saúde."
2. **Texto de leitura incompleto.** `NSHealthShareUsageDescription` cita só
   FC; o app também lê treinos e energia ativa. Proposta: "O BLDR lê sua
   frequência cardíaca, calorias ativas e treinos para personalizar o treino
   e evitar registros duplicados."
3. **EN/IT.** Hoje só há pt-BR no `Info.plist`; não existe
   `InfoPlist.strings`. Criar `en.lproj/InfoPlist.strings` e
   `it.lproj/InfoPlist.strings` exige incluir os arquivos no
   `project.pbxproj` (protegido).
   - EN: "BLDR reads your heart rate, active calories and workouts to
     personalize training and avoid duplicate records." / "BLDR saves the
     calories from your workouts to the Health app."
   - IT: "BLDR legge frequenza cardiaca, calorie attive e allenamenti per
     personalizzare l'allenamento ed evitare registrazioni duplicate." /
     "BLDR salva le calorie dei tuoi allenamenti nell'app Salute."

## Checklist de validação física (iPhone + Apple Watch)

- [ ] Primeira conexão em Integrações: folha do iOS mostra 3 leituras + 1
      escrita; textos no idioma do aparelho (após item 3).
- [ ] Negar só a escrita: Integrações mostra "Conecte…".
- [ ] Negar só a leitura: app sem erro; calorias/treinos vazios.
- [ ] Revogar tudo em Ajustes e voltar: estado atualizado.
- [ ] Treino no Apple Watch → aparece para confirmação uma vez; confirmar →
      conta no streak/XP uma vez.
- [ ] Mesmo treino registrado por WHOOP/Garmin → não duplica.
- [ ] FC ao vivo durante treino ativo (stream) continua funcionando.
- [ ] Calorias escritas no app Saúde após concluir treino.

## Interface (rev. 1.1, 25/12/2026)

Apple Health usa a tela universal (158:131) com adaptações: status "Acesso
permitido" (= escrita de calorias autorizada, único status que o iOS expõe);
seção PERMISSÕES com FC e treinos como "Não informado pelo iOS" e calorias
com o status real; sem "Desconectar" (o BLDR não revoga permissão do
HealthKit); ação "Gerenciar permissões" abre os Ajustes do app; fora do iOS,
"Indisponível neste aparelho". Mudanças nativas continuam pendentes (BL-10).


## Rev. 1.1 — leitura ampliada

37 tipos novos de leitura (catálogo: `docs/profile/APPLE_HEALTH_DATA_CATALOG.md`),
via o mesmo canal `bldr/healthkit`. Escrita inalterada. Nenhum consumidor.

### Alterações nativas — dependem do responsável

| Arquivo | Alteração | Justificativa | Risco |
|---|---|---|---|
| `ios/Runner/Info.plist` | `NSHealthShareUsageDescription` → "O BLDR lê dados de atividade, treinos, frequência cardíaca, sono, composição corporal e nutrição do app Saúde, com sua permissão, para personalizar treinos, metas e recuperação. Nada é usado para publicidade." | O texto atual cita só frequência cardíaca; a App Review exige finalidade clara | Baixo; sem mudança de comportamento |
| `ios/Runner/{en,it}.lproj/InfoPlist.strings` (novos) | Mesmo texto em EN/IT para `NSHealthShareUsageDescription` e `NSHealthUpdateUsageDescription` | Localização do diálogo do sistema | Exige adicionar ao target (altera `project.pbxproj`, que tem mudança local sua — fazer pelo Xcode) |
| `Runner.entitlements` | **Nenhuma** | `com.apple.developer.healthkit` já existe; nenhum tipo novo exige entitlement extra (Clinical Records não é usado). `background-delivery` já existia (FC ao vivo) e não foi ampliado | — |
| Apple Developer Portal | **Nenhuma** | Capability HealthKit já habilitada no App ID | — |
| Apple Watch (`Watch Watch App`) | **Nenhuma** | Leitura é feita no iPhone; dados do Watch chegam pelo app Saúde | — |

**Passo a passo (Xcode, `ios/Runner.xcworkspace`):** Runner › Info › editar
`Privacy - Health Share Usage Description`; File › New › File › Strings File
`InfoPlist.strings`, marcar target Runner; Inspector › Localize… › English e
Italian; colar as chaves.

### Observação de build

O build iOS completo falhou nesta máquina no asset catalog do app do Watch
(`Watch Watch App/Assets.xcassets`: AppIcon sem conteúdo aplicável), antes
de compilar o Runner — problema preexistente, não relacionado. O Swift novo
passou em `swiftc -typecheck` para iOS 17.
