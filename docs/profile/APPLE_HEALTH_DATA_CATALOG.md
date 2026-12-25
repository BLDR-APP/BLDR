# Apple Health — catálogo de dados

Estado em 25/12/2026 (Native Completion): camada de leitura implementada,
textos de permissão aplicados (pt-BR/EN/IT), build iOS completo OK;
validação física pendente (BL-10). Guia operacional: `docs/integrations/APPLE_HEALTH_GUIDE.md`.

> **Escopo:** só a capacidade técnica de **autorização e leitura sob
> demanda**. Nenhum consumidor usa os tipos novos. Não há coleta automática,
> persistência, sincronização nem compartilhamento. O uso por qualquer
> funcionalidade depende de autorização futura do responsável (BL-27).

Referência oficial: Apple Developer — HealthKit, `HKQuantityTypeIdentifier`,
`HKCategoryTypeIdentifier.sleepAnalysis`, `HKWorkoutType`,
`HKHealthStore.requestAuthorization(toShare:read:)` e
`authorizationStatus(for:)` (só reflete ESCRITA), e App Store Review
Guidelines 5.1.3 (Health and Health Research).

Base do app: deployment target do Runner **iOS 17.0** (Podfile 16.0). Todos
os tipos ELIGIBLE existem no iOS 17; o código ainda trata tipo ausente como
`HEALTH_UNKNOWN_TYPE`.

## Antes × depois

| | Antes | Depois |
|---|---|---|
| Tipos de leitura | 3 (`heartRate`, `activeEnergyBurned`, `workoutType`) | 40 (3 + 37 novos) |
| Tipos de escrita | 1 (`activeEnergyBurned`) | 1 — **inalterado** |
| Pedido de permissão | `requestPermission` (os 3 + escrita) | inalterado + `requestReadAccess(tipos)` só leitura, por subconjunto |
| Métodos de leitura | FC ao vivo, kcal do dia, treinos recentes | inalterados + `readQuantity`, `readLatestQuantity`, `readSleep`, `availableReadTypes` |
| Consumidores | Treino ativo, Home (kcal), Comunidade (treinos), leitor canônico | **os mesmos, sem mudança** |

## Métodos (Flutter → `bldr/healthkit` → `HealthKitService.swift`)

| Dart (`AppleHealthReader` / use case) | Canal | Retorno |
|---|---|---|
| `readableTypes` / `GetAppleHealthReadableTypes` | `availableReadTypes` | tipos reconhecidos no aparelho |
| `requestReadAccess` / `RequestAppleHealthReadAccess` | `requestReadAccess {keys}` | `sheetCompleted` (folha concluída ≠ leitura concedida) |
| `readQuantity` / `ReadAppleHealthQuantity` | `readQuantity {key,startMs,endMs}` | soma (cumulativo) ou média/mín./máx. (discreto), unidade, origens |
| `readLatest` / `ReadAppleHealthLatest` | `readLatestQuantity {key,endMs}` | último registro, datas, origem |
| `readSleep` / `ReadAppleHealthSleep` | `readSleep {startMs,endMs}` | segundos por estágio, origens |

Registrados no DI (`injection.dart`), sem chamadas no app (teste
`apple_health_reader_test.dart` falha se algum consumidor os importar).

**Estados:** sem HealthKit → `DataFailure` "não está disponível"; tipo
ausente na versão → `DataFailure`; sem registros → `hasData: false` (pode
ser falta de dados **ou** leitura negada: o iOS não distingue); erro de
consulta → `ServerFailure`. Valores nunca vão para log.

## Matriz

Leitura: L · Escrita: E · Watch: dado gerado/enriquecido pelo Apple Watch.
Classificação: EXISTING · ELIGIBLE · FUTURE · OUT OF SCOPE · UNSUPPORTED.

### Atividade e energia

| Dado | Identificador | Unid. | Hardware / Watch | L/E | Classe | Observação |
|---|---|---|---|---|---|---|
| Passos | `stepCount` | count | iPhone ou Watch | L | ELIGIBLE | |
| Distância caminhada/corrida | `distanceWalkingRunning` | m | iPhone/Watch | L | ELIGIBLE | |
| Distância de ciclismo | `distanceCycling` | m | Watch/apps | L | ELIGIBLE | |
| Distância de natação | `distanceSwimming` | m | Watch | L | ELIGIBLE | |
| Braçadas | `swimmingStrokeCount` | count | Watch | L | ELIGIBLE | |
| Minutos de exercício | `appleExerciseTime` | min | Watch | L | ELIGIBLE | só Watch |
| Tempo em pé | `appleStandTime` | min | Watch | L | ELIGIBLE | só Watch |
| Lances de escada | `flightsClimbed` | count | iPhone/Watch | L | ELIGIBLE | |
| Energia ativa | `activeEnergyBurned` | kcal | iPhone/Watch | L+E | EXISTING | escrita preservada |
| Energia basal | `basalEnergyBurned` | kcal | Watch | L | ELIGIBLE | |

### Treinos

| Dado | Identificador | Classe | Observação |
|---|---|---|---|
| Tipo, duração, distância, energia, FC média | `HKWorkoutType` + estatísticas | EXISTING | `fetchRecentWorkouts` (inalterado) |
| Métricas por modalidade dentro do treino | `HKWorkout.statistics(for:)` | FUTURE | dá para ler pelos tipos de Esportes no intervalo do treino |
| Rotas | `HKWorkoutRoute` | FUTURE | localização; exige finalidade aprovada |

### Composição corporal

| Dado | Identificador | Unid. | Classe |
|---|---|---|---|
| Peso | `bodyMass` | kg | ELIGIBLE |
| Altura | `height` | cm | ELIGIBLE |
| IMC | `bodyMassIndex` | count | ELIGIBLE |
| % de gordura | `bodyFatPercentage` | % (0–1) | ELIGIBLE |
| Massa magra | `leanBodyMass` | kg | ELIGIBLE |

### Cardiovascular

| Dado | Identificador | Unid. | Hardware | Classe |
|---|---|---|---|---|
| Frequência cardíaca | `heartRate` | count/min | Watch | EXISTING |
| FC de repouso | `restingHeartRate` | count/min | Watch | ELIGIBLE |
| FC média caminhando | `walkingHeartRateAverage` | count/min | Watch | ELIGIBLE |
| HRV (SDNN) | `heartRateVariabilitySDNN` | ms | Watch | ELIGIBLE |
| VO₂ máx. | `vo2Max` | ml/kg·min | Watch (estimativa em caminhada/corrida ao ar livre) | ELIGIBLE |
| Recuperação da FC (1 min) | `heartRateRecoveryOneMinute` | count/min | Watch, iOS 16+ | ELIGIBLE |
| ECG, ritmo irregular, FC alta/baixa | `HKElectrocardiogram`, eventos | — | — | OUT OF SCOPE (clínico) |

### Sono e recuperação

| Dado | Identificador | Unid. | Hardware | Classe | Observação |
|---|---|---|---|---|---|
| Sono e estágios | `sleepAnalysis` (categoria) | s | Watch (estágios watchOS 9+) | ELIGIBLE | core/deep/REM/acordado/na cama |
| Frequência respiratória | `respiratoryRate` | count/min | Watch (sono) | ELIGIBLE | |
| Saturação de oxigênio | `oxygenSaturation` | % (0–1) | Watch Series 6+; indisponível em alguns modelos/regiões | ELIGIBLE | avaliar privacidade antes de usar (BL-27) |
| Temperatura do pulso | `appleSleepingWristTemperature` | °C | Watch Series 8+ | FUTURE | ligada a ciclo menstrual; exige finalidade e avaliação de privacidade |

### Nutrição e hidratação

| Dado | Identificador | Unid. | Classe |
|---|---|---|---|
| Energia alimentar | `dietaryEnergyConsumed` | kcal | ELIGIBLE |
| Proteínas | `dietaryProtein` | g | ELIGIBLE |
| Carboidratos | `dietaryCarbohydrates` | g | ELIGIBLE |
| Gorduras | `dietaryFatTotal` | g | ELIGIBLE |
| Fibras | `dietaryFiber` | g | ELIGIBLE |
| Açúcares | `dietarySugar` | g | ELIGIBLE |
| Água | `dietaryWater` | mL | ELIGIBLE |
| Micronutrientes (sódio, cafeína, vitaminas…) | `dietarySodium`, `dietaryCaffeine`… | — | FUTURE (Nutrição não registra micronutrientes) |

### Esportes

| Dado | Identificador | Unid. | Hardware | Classe |
|---|---|---|---|---|
| Velocidade de corrida | `runningSpeed` | m/s | Watch | ELIGIBLE |
| Potência de corrida | `runningPower` | W | Watch SE 2/Series 6+ | ELIGIBLE |
| Comprimento da passada | `runningStrideLength` | m | Watch | ELIGIBLE |
| Oscilação vertical | `runningVerticalOscillation` | cm | Watch | ELIGIBLE |
| Tempo de contato com o solo | `runningGroundContactTime` | ms | Watch | ELIGIBLE |
| Cadência de corrida | — (derivada de `stepCount` no tempo) | — | — | UNSUPPORTED como tipo próprio |
| Velocidade de ciclismo | `cyclingSpeed` | m/s | Watch + sensor/GPS, iOS 17 | ELIGIBLE |
| Potência de ciclismo | `cyclingPower` | W | sensor Bluetooth, iOS 17 | ELIGIBLE |
| Cadência de ciclismo | `cyclingCadence` | count/min | sensor Bluetooth, iOS 17 | ELIGIBLE |
| Natação (distância, braçadas) | ver Atividade | | Watch | ELIGIBLE |

### Mobilidade e outros

| Dado | Classe | Justificativa |
|---|---|---|
| Velocidade/passo/assimetria de marcha, teste de 6 min, estabilidade | FUTURE | sem finalidade definida no BLDR |
| Clínicos (Health Records), reprodutivos, saúde sexual, glicemia, pressão, audição, mindfulness | OUT OF SCOPE | sem finalidade aprovada; minimização |

## Exemplos de uso futuro (só documentação)

```dart
// Exemplo — NÃO implementado em nenhuma funcionalidade.
final reader = getIt<RequestAppleHealthReadAccess>();
await reader(HealthReadType.ofGroup(HealthReadGroup.sleepRecovery));
final sleep = await getIt<ReadAppleHealthSleep>()(ontem20h, hoje10h);
final vo2 = await getIt<ReadAppleHealthLatest>()(HealthReadType.vo2Max,
    until: DateTime.now());
```

Possíveis usos (cada um precisa de autorização própria, BL-27): recuperação
sem WHOOP (sono, HRV, FC de repouso), peso/composição na Evolução,
nutrição/água importadas de outros apps, métricas de corrida/ciclismo em
Esportes, VO₂ máx. no Profile.

## Ampliar acesso (25/12/2026)

Botão na tela do Apple Health (`apple_health_expand_sheet.dart`, adaptação
mínima sem frame no Figma). Pede, por grupo e só sob escolha do usuário, a
autorização dos tipos novos de **Sono e recuperação**, **Composição
corporal** e **Atividade**. Nenhum dado é lido, guardado ou sincronizado;
os demais grupos continuam sem pedido até ganharem finalidade (BL-27).
