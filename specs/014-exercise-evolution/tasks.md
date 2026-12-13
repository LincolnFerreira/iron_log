# Tasks: Evolução do exercício

**Input**: Design documents from `/specs/014-exercise-evolution/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/evolution-ui.md

**Tests**: Incluído o teste do seletor puro, porque a regra de “melhor do dia” é o risco da feature.

**Organization**: Por história de usuário.

## Format: `[ID] [P?] [Story] Description`

## Phase 1: Setup

- [x] T001 Confirm `fl_chart` in `iron_log/pubspec.yaml` and add the feature folder `iron_log/lib/features/exercise_evolution/`

## Phase 2: Foundational

- [x] T002 Read `label` and `weightUnit` in `iron_log/lib/features/workout_history/data/models/workout_history_dto.dart`

## Phase 3: User Story 1 - Gráfico carga × repetição (Priority: P1)

**Goal**: Um ponto por dia com a série de trabalho mais pesada, e o gráfico disso.

**Independent Test**: `flutter test test/features/exercise_evolution/exercise_evolution_test.dart` e a tela com um exercício de vários dias.

- [x] T003 [P] [US1] Pure selector in `iron_log/lib/features/exercise_evolution/domain/exercise_evolution.dart`
- [x] T004 [P] [US1] Selector tests in `iron_log/test/features/exercise_evolution/exercise_evolution_test.dart`
- [x] T005 [US1] Provider over the history datasource in `iron_log/lib/features/exercise_evolution/presentation/providers/exercise_evolution_provider.dart`
- [x] T006 [US1] Line chart on `iron_log/lib/features/exercise_evolution/presentation/pages/exercise_evolution_page.dart`

## Phase 4: User Story 2 - Cartões (Priority: P2)

**Goal**: Melhor carga, variação assinada e último treino.

**Independent Test**: Dois pontos com carga final menor mostram variação negativa nos cartões.

- [x] T007 [US2] Summary cards on `iron_log/lib/features/exercise_evolution/presentation/pages/exercise_evolution_page.dart`

## Phase 5: User Story 3 - Entrada pelo histórico (Priority: P2)

**Goal**: Atalho no histórico e rota da tela, com vazio e erro.

**Independent Test**: No histórico, um toque abre `/history/evolution`.

- [x] T008 [US3] Route in `iron_log/lib/core/routes/app_router.dart`
- [x] T009 [US3] Evolução action in `iron_log/lib/features/workout_history/presentation/pages/workout_history_page.dart`
- [x] T010 [US3] Empty and error states on `iron_log/lib/features/exercise_evolution/presentation/pages/exercise_evolution_page.dart`

## Phase 6: Polish

- [x] T011 Run the selector test and fix failures

## Dependencies

- T002 before T005
- T003 before T004, T005, T006
- T006 before T007 and T010
- T008 before the manual route check
- US1 antes de US2 (os cartões leem o mesmo modelo)

## Parallel example

- T003 e T004 podem ser escritos juntos; T004 não compila sem T003.

## Implementation strategy

MVP é a história 1 (seletor + gráfico). Cartões e atalho completam a v1 pedida e entram no mesmo incremento porque a tela não fica descoberta sem o atalho.
