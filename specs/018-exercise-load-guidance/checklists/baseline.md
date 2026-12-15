# Baseline de testes — feature 018

Rodado em 15/12/2026, branch `018-exercise-load-guidance`.

- `flutter test test/features/exercise_evolution test/core/sync test/drift`: 61 testes, todos passando (inclui kg e lb separados).
- Regra de negócio e decisões: `specs/018-exercise-load-guidance/decisoes.md`.
- `npx jest src/exercise-load-rule/exercise-load-rule.service.spec.ts`: 6 testes, todos passando.
- Teste de integração contra o banco de produção (`exercise-load-rule.integration.spec.ts`): passou, e os usuários de teste foram apagados.
- `flutter analyze` na feature e no sync: sem erros. Restam avisos `info` que já existiam no projeto (catch sem `on`, casts dinâmicos).
