import 'package:bldr_fitness/features/workout_library/domain/entities/library_plan.dart';
import 'package:bldr_fitness/features/workouts/domain/entities/bldr_muscle.dart';

/// FIXTURES DE DESENVOLVIMENTO — dados FICTÍCIOS para testar a interface.
///
/// - Alcançáveis só via `FixtureLibraryCatalogRepository`, registrado apenas
///   sob `kDebugMode` (ver `workout_library_di.dart`).
/// - Prescrições mínimas, rotuladas como teste; NÃO são o catálogo v1.0/v1.1
///   nem foram validadas por profissional.
/// - Nomes de exercício genéricos; `exerciseDbId` fica null porque nenhum ID
///   validado foi encontrado no código (não inventar IDs).
abstract final class LibraryDevFixtures {
  static List<LibraryPlan> get all => [
        _fullBody,
        _ppl,
        _upperLower,
        _abWeekly,
        _abAlternating,
        _singleSession,
        _strength5x5,
        _goatRotating,
        _goatTwoEditions,
        _goatLocked,
        _homeBodyweight,
        _homeDumbbells,
        _homeBands,
      ];

  // ── helpers ────────────────────────────────────────────────────────────
  static Prescription _w(int sets, int reps) =>
      Prescription(sets: sets, min: reps);
  static Prescription _r(int sets, int min, int max, {String? rir}) =>
      Prescription(sets: sets, min: min, max: max, rir: rir);

  static SessionExercise _x(
    String name,
    List<Prescription> p,
    List<BldrMuscle> primary, {
    List<BldrMuscle> secondary = const [],
    List<String> equipment = const [],
    int? rest,
    String? technique,
  }) =>
      SessionExercise(
        name: name,
        prescriptions: p,
        primaryMuscles: primary,
        secondaryMuscles: secondary,
        equipmentOptions: equipment,
        restSeconds: rest,
        technique: technique,
      );

  static const _m = BldrMuscle.values;
  static final _chest = _m.byName('chest');
  static final _front = _m.byName('frontDelts');
  static final _side = _m.byName('sideDelts');
  static final _rear = _m.byName('rearDelts');
  static final _bi = _m.byName('biceps');
  static final _tri = _m.byName('triceps');
  static final _lats = _m.byName('lats');
  static final _traps = _m.byName('traps');
  static final _low = _m.byName('lowerBack');
  static final _quads = _m.byName('quads');
  static final _hams = _m.byName('hamstrings');
  static final _glutes = _m.byName('glutes');
  static final _calves = _m.byName('calves');
  static final _abs = _m.byName('abs');
  static final _obl = _m.byName('obliques');

  static LibrarySession _push(String key, {bool simple = false}) =>
      LibrarySession(key: key, name: 'Push', estimatedMinutes: 50, exercises: [
        _x('Supino reto', [_w(3, 8)], [_chest],
            secondary: [_tri, _front],
            equipment: simple ? const [] : ['Máquina', 'Barra'],
            rest: 90),
        _x('Supino inclinado', [_w(3, 10)], [_chest],
            secondary: [_front], rest: 90),
        _x('Desenvolvimento', [_w(3, 10)], [_front, _side],
            secondary: [_tri], rest: 90),
        _x('Tríceps na polia', [_w(3, 12)], [_tri], rest: 60),
      ]);

  static LibrarySession _pull(String key) =>
      LibrarySession(key: key, name: 'Pull', estimatedMinutes: 50, exercises: [
        _x('Puxada frontal', [_w(4, 8)], [_lats], secondary: [_bi], rest: 120),
        _x('Remada sentada', [_w(3, 10)], [_lats, _traps],
            secondary: [_rear], rest: 90),
        _x('Crucifixo invertido', [_w(3, 12)], [_rear], rest: 60),
        _x('Rosca direta', [_w(3, 10)], [_bi], rest: 60),
      ]);

  static LibrarySession _legs(String key) =>
      LibrarySession(key: key, name: 'Legs', estimatedMinutes: 45, exercises: [
        _x('Leg press 45°', [_w(4, 8)], [_quads],
            secondary: [_glutes], rest: 120),
        _x('Mesa flexora', [_w(3, 10)], [_hams], rest: 90),
        _x('Panturrilha em pé', [_w(4, 12)], [_calves], rest: 60),
      ]);

  static const _howShort =
      'Ficha de TESTE. Siga a ordem das sessões e descanse conforme indicado.';
  static const _howLong =
      'Ficha de TESTE com texto longo para validar quebra de linha e rolagem. '
      'Siga a ordem exata das sessões; se faltar um dia, retome a sequência de '
      'onde parou. Aumente a carga quando completar o topo da faixa com boa '
      'execução. Faça as séries de aquecimento antes das séries de trabalho e '
      'respeite o descanso de cada exercício. Este conteúdo é fictício e não '
      'substitui a orientação de um profissional de educação física.';

  // ── Clássicos ──────────────────────────────────────────────────────────
  /// Representável pelo Engine (reps fixas, sem extras): testa importação OK.
  static final _fullBody = LibraryPlan(
    id: 'DEV-CL01',
    collection: LibraryCollection.classic,
    title: 'Full Body 3x',
    description:
        'Três treinos com movimentos compostos de alta densidade (teste).',
    goal: LibraryGoal.hypertrophy,
    level: LibraryLevel.beginner,
    equipment: LibraryEquipment.gym,
    pattern: const WeeklyPattern(daysPerWeek: 3),
    estimatedMinutes: 40,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [
          _push('A', simple: true),
          LibrarySession(
              key: 'B',
              name: 'Pull',
              estimatedMinutes: 40,
              exercises: [
                _x('Puxada frontal', [_w(3, 10)], [_lats], rest: 90),
                _x('Rosca direta', [_w(3, 10)], [_bi], rest: 60),
              ]),
          LibrarySession(
              key: 'C',
              name: 'Legs',
              estimatedMinutes: 40,
              exercises: [
                _x('Agachamento livre', [_w(3, 8)], [_quads, _glutes],
                    rest: 120),
                _x(
                    'Prancha',
                    [
                      const Prescription(
                          sets: 3, min: 30, unit: PrescriptionUnit.seconds),
                    ],
                    [_abs],
                    rest: 45),
              ]),
        ],
      ),
    ],
  );

  static final _ppl = LibraryPlan(
    id: 'DEV-CL02',
    collection: LibraryCollection.classic,
    title: 'Push • Pull • Legs',
    description:
        'Sessões para empurrar, puxar e pernas, com descanso por exercício e '
        'alternativas de equipamento (teste).',
    goal: LibraryGoal.hypertrophy,
    level: LibraryLevel.intermediate,
    equipment: LibraryEquipment.gym,
    pattern: const WeeklyPattern(daysPerWeek: 3),
    estimatedMinutes: 50,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howLong,
        sessions: [_push('A'), _pull('B'), _legs('C')],
        sources: const [
          LibrarySource(
            title: 'Referência fictícia de teste',
            kind: SourceKind.editorial,
            classification: SourceClassification.bldrAdaptation,
          ),
        ],
      ),
    ],
  );

  static final _upperLower = LibraryPlan(
    id: 'DEV-CL03',
    collection: LibraryCollection.classic,
    title: 'Upper • Lower',
    description: 'Superior e inferior alternados com faixas de repetição.',
    goal: LibraryGoal.hypertrophy,
    level: LibraryLevel.advanced,
    equipment: LibraryEquipment.gym,
    pattern: const WeeklyPattern(daysPerWeek: 4),
    estimatedMinutes: 55,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [
          for (final k in ['A', 'B', 'C', 'D'])
            LibrarySession(
              key: k,
              name: k == 'A' || k == 'C' ? 'Upper' : 'Lower',
              estimatedMinutes: 55,
              exercises: k == 'A' || k == 'C'
                  ? [
                      _x(
                          'Supino reto',
                          [
                            const Prescription(
                                sets: 2, min: 12, role: SetRole.warmup),
                            _r(3, 6, 10, rir: '1–2'),
                          ],
                          [_chest],
                          rest: 120),
                      _x('Remada curvada', [_r(3, 8, 12)], [_lats, _traps],
                          rest: 90),
                    ]
                  : [
                      _x(
                          'Agachamento búlgaro',
                          [
                            const Prescription(sets: 3, min: 10, perSide: true),
                          ],
                          [_quads, _glutes],
                          rest: 90),
                      _x('Stiff', [_r(3, 8, 12)], [_hams, _low], rest: 90),
                    ],
            ),
        ],
      ),
    ],
  );

  static final _abWeekly = LibraryPlan(
    id: 'DEV-CL04',
    collection: LibraryCollection.classic,
    title: 'A • B | Superior e Inferior',
    description: 'Dois treinos por semana para iniciantes (teste).',
    goal: LibraryGoal.conditioning,
    level: LibraryLevel.beginner,
    equipment: LibraryEquipment.gym,
    pattern: const WeeklyPattern(daysPerWeek: 2),
    estimatedMinutes: 35,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [_push('A', simple: true), _legs('B')],
      ),
    ],
  );

  /// Alternância semanal ABA/BAB.
  static final _abAlternating = LibraryPlan(
    id: 'DEV-CL05',
    collection: LibraryCollection.classic,
    title: 'ABA / BAB alternado',
    description: 'Três sessões por semana alternando a ordem a cada semana.',
    goal: LibraryGoal.strength,
    level: LibraryLevel.intermediate,
    equipment: LibraryEquipment.gym,
    pattern: const WeeklyPattern(daysPerWeek: 3, weekVariants: 2),
    estimatedMinutes: 60,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [_push('A', simple: true), _pull('B')],
      ),
    ],
  );

  /// Uma única sessão.
  static final _singleSession = LibraryPlan(
    id: 'DEV-CL06',
    collection: LibraryCollection.classic,
    title: 'Sessão única de força',
    description: 'Uma sessão repetida com cardio por minutos (teste).',
    goal: LibraryGoal.strength,
    level: LibraryLevel.beginner,
    equipment: LibraryEquipment.gym,
    pattern: const WeeklyPattern(daysPerWeek: 2),
    estimatedMinutes: 30,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [
          LibrarySession(
              key: 'A',
              name: 'Full',
              estimatedMinutes: 30,
              exercises: [
                _x('Levantamento terra', [_w(5, 5)], [_hams, _low, _glutes],
                    rest: 180),
                _x('Bicicleta ergométrica', [
                  const Prescription(
                      sets: 1, min: 10, unit: PrescriptionUnit.minutes),
                ], [
                  _quads
                ]),
              ]),
        ],
      ),
    ],
  );

  static final _strength5x5 = LibraryPlan(
    id: 'DEV-CL07',
    collection: LibraryCollection.classic,
    title: 'Força 5 dias',
    description: 'Cinco sessões de força com técnica de intensidade (teste).',
    goal: LibraryGoal.strength,
    level: LibraryLevel.advanced,
    equipment: LibraryEquipment.gym,
    pattern: const WeeklyPattern(daysPerWeek: 5),
    estimatedMinutes: 70,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [
          _push('A'),
          _pull('B'),
          _legs('C'),
          LibrarySession(
              key: 'D',
              name: 'Ombros',
              estimatedMinutes: 50,
              exercises: [
                _x('Elevação lateral', [_w(4, 12)], [_side],
                    rest: 60, technique: 'Drop set'),
              ]),
          LibrarySession(
              key: 'E',
              name: 'Core',
              estimatedMinutes: 30,
              exercises: [
                _x('Abdominal oblíquo', [_w(3, 15)], [_obl, _abs], rest: 45),
              ]),
        ],
      ),
    ],
  );

  // ── GOAT (fictícios: nenhum atleta real) ───────────────────────────────
  /// Ciclo rotativo de 9 dias com 7 sessões (pontos A–G).
  static final _goatRotating = LibraryPlan(
    id: 'DEV-GT01',
    collection: LibraryCollection.goat,
    title: 'Split Rotativo (teste)',
    description:
        'Ficha fictícia em ciclo rotativo de 9 dias com sete sessões e dois '
        'descansos, para testar o rótulo de ciclo e os pontos A–G.',
    goal: LibraryGoal.hypertrophy,
    level: LibraryLevel.advanced,
    equipment: LibraryEquipment.gym,
    pattern: const RotatingPattern(
      cycleLengthDays: 9,
      sequence: ['A', 'B', 'C', null, 'D', 'E', 'F', null, 'G'],
    ),
    estimatedMinutes: 75,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howLong,
        sessions: [
          _push('A'),
          _pull('B'),
          _legs('C'),
          _push('D'),
          _pull('E'),
          _legs('F'),
          LibrarySession(
              key: 'G',
              name: 'Braços',
              estimatedMinutes: 45,
              exercises: [
                _x(
                    'Rosca alternada',
                    [
                      const Prescription(sets: 3, min: 10, perSide: true),
                    ],
                    [_bi],
                    rest: 60),
                _x('Tríceps francês', [_r(3, 10, 12)], [_tri], rest: 60),
              ]),
        ],
        sources: const [
          LibrarySource(
            title: 'Fonte primária fictícia (teste)',
            kind: SourceKind.primary,
            classification: SourceClassification.editorialReconstruction,
          ),
        ],
      ),
    ],
  );

  /// Duas edições disponíveis (P-U1) e divisão ABC2x.
  static final _goatTwoEditions = LibraryPlan(
    id: 'DEV-GT02',
    collection: LibraryCollection.goat,
    title: 'Split Clássico 6x (teste)',
    description:
        'Ficha fictícia de seis dias treinando cada grupo duas vezes na semana, '
        'com edição histórica e adaptada.',
    goal: LibraryGoal.hypertrophy,
    level: LibraryLevel.advanced,
    equipment: LibraryEquipment.gym,
    pattern: const WeeklyPattern(daysPerWeek: 6),
    estimatedMinutes: 90,
    splitLabel: 'ABC2x',
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [_push('A'), _pull('B'), _legs('C')],
        sources: const [
          LibrarySource(
            title: 'Adaptação BLDR (teste)',
            kind: SourceKind.editorial,
            classification: SourceClassification.bldrAdaptation,
          ),
        ],
      ),
      PlanEdition(
        kind: EditionKind.historical,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howLong,
        sessions: [
          _push('A'),
          _pull('B'),
          LibrarySession(
              key: 'C',
              name: 'Legs',
              estimatedMinutes: 60,
              exercises: [
                _x('Agachamento livre', [_r(5, 6, 10)], [_quads, _glutes],
                    rest: 150),
              ]),
        ],
        sources: const [
          LibrarySource(
            title: 'Documento histórico fictício (teste)',
            kind: SourceKind.primary,
            classification: SourceClassification.documented,
          ),
        ],
      ),
    ],
  );

  /// Edição histórica indisponível: não aparece como importável.
  static final _goatLocked = LibraryPlan(
    id: 'DEV-GT03',
    collection: LibraryCollection.goat,
    title: 'Split Máquinas 5x (teste)',
    description: 'Ficha fictícia com foco em máquinas e edição histórica '
        'indisponível.',
    goal: LibraryGoal.hypertrophy,
    level: LibraryLevel.advanced,
    equipment: LibraryEquipment.gym,
    pattern: const WeeklyPattern(daysPerWeek: 5),
    estimatedMinutes: 65,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [_push('A'), _pull('B'), _legs('C'), _push('D'), _pull('E')],
      ),
      const PlanEdition(
        kind: EditionKind.historical,
        status: EditionStatus.unavailable,
        version: '0.0.0-dev',
      ),
    ],
  );

  // ── Em casa ────────────────────────────────────────────────────────────
  static final _homeBodyweight = LibraryPlan(
    id: 'DEV-HC01',
    collection: LibraryCollection.home,
    title: 'Total em casa',
    description: 'Circuitos com peso do corpo, flexões e pranchas (teste).',
    goal: LibraryGoal.conditioning,
    level: LibraryLevel.beginner,
    equipment: LibraryEquipment.bodyweight,
    pattern: const WeeklyPattern(daysPerWeek: 2),
    estimatedMinutes: 30,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [
          LibrarySession(
              key: 'A',
              name: 'Circuito',
              estimatedMinutes: 30,
              exercises: [
                _x('Flexão de braço', [_w(3, 12)], [_chest, _tri], rest: 45),
                _x(
                    'Prancha',
                    [
                      const Prescription(
                          sets: 3, min: 40, unit: PrescriptionUnit.seconds),
                    ],
                    [_abs],
                    rest: 30),
              ]),
          LibrarySession(
              key: 'B',
              name: 'Pernas',
              estimatedMinutes: 30,
              exercises: [
                _x('Agachamento livre', [_w(3, 15)], [_quads, _glutes],
                    rest: 45),
              ]),
        ],
      ),
    ],
  );

  static final _homeDumbbells = LibraryPlan(
    id: 'DEV-HC02',
    collection: LibraryCollection.home,
    title: 'Halteres 4x',
    description: 'Quatro sessões só com halteres e faixas de reps (teste).',
    goal: LibraryGoal.hypertrophy,
    level: LibraryLevel.intermediate,
    equipment: LibraryEquipment.dumbbells,
    pattern: const WeeklyPattern(daysPerWeek: 4),
    estimatedMinutes: 45,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [
          for (final k in ['A', 'B', 'C', 'D'])
            LibrarySession(
                key: k,
                name: 'Halteres $k',
                estimatedMinutes: 45,
                exercises: [
                  _x(
                      'Remada unilateral',
                      [
                        const Prescription(
                            sets: 3, min: 8, max: 12, perSide: true),
                      ],
                      [_lats],
                      rest: 75),
                ]),
        ],
      ),
    ],
  );

  static final _homeBands = LibraryPlan(
    id: 'DEV-HC03',
    collection: LibraryCollection.home,
    title: 'Elásticos 6x',
    description: 'Seis sessões curtas com elásticos (teste).',
    goal: LibraryGoal.conditioning,
    level: LibraryLevel.advanced,
    equipment: LibraryEquipment.bands,
    pattern: const WeeklyPattern(daysPerWeek: 6),
    estimatedMinutes: 25,
    isDevFixture: true,
    editions: [
      PlanEdition(
        kind: EditionKind.adapted,
        status: EditionStatus.available,
        version: '0.1.0-dev',
        howToUse: _howShort,
        sessions: [
          for (final k in ['A', 'B', 'C', 'D', 'E', 'F'])
            LibrarySession(
                key: k,
                name: 'Elástico $k',
                estimatedMinutes: 25,
                exercises: [
                  _x('Remada com elástico', [_w(3, 15)], [_lats, _rear],
                      rest: 45),
                ]),
        ],
      ),
    ],
  );
}
