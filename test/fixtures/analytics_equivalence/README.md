# Fixtures de equivalência — BAE (Dart) × HAVOK Analytics (TypeScript)

Fonte única de casos para as duas implementações. Cada arquivo é lido por:

- Dart (referência): `test/features/analytics/analytics_equivalence_test.dart`
- TypeScript: `supabase/functions/gerar-resposta-havok/analytics/equivalence_test.ts`

Regra: mudou uma regra analítica → atualizar o BAE, o espelho TS e o
`expected` aqui no MESMO commit; os dois testes precisam passar. Ver
`docs/redesign/ADR_HAVOK_ANALYTICS_V3.md` §Sincronização.
