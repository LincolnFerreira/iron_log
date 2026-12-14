# Tasks: Palpite de carga

**Input**: Design documents from `/specs/015-load-idea-hints/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/load-idea-ui.md, quickstart.md

**Tests**: Incluídos para os limiares de Subir e Segurar, porque o quickstart e o plano exigem `flutter test` nessa história.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

- App Flutter em `iron_log/lib/` e testes em `iron_log/test/`

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Confirmar que a feature usa a evolução já existente

- [X] T001 Confirmar que a série de trabalho já está em `iron_log/lib/features/exercise_evolution/domain/exercise_evolution.dart` e que o histórico chega por `iron_log/lib/features/exercise_evolution/presentation/providers/exercise_evolution_provider.dart`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Nada de endpoint, schema ou fila de sync

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [X] T002 Registrar no plano que o aviso dispensado é arquivo local via `path_provider`, sem `pendingSync`, em `iron_log/specs/015-load-idea-hints/plan.md`

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

---

## Phase 3: User Story 1 - Ver o primeiro e o último ponto do gráfico (Priority: P1) 🎯 MVP

**Goal**: O primeiro e o último ponto não encostam na borda horizontal

**Independent Test**: Abrir a evolução de um exercício com vários dias e ver espaço antes do primeiro ponto e depois do último, inclusive no fim da rolagem

### Implementation for User Story 1

- [X] T003 [US1] Afastar o eixo horizontal cerca de 0,65 ponto antes do índice 0 e depois do último índice em `iron_log/lib/features/exercise_evolution/presentation/pages/exercise_evolution_page.dart`

**Checkpoint**: User Story 1 works on its own

---

## Phase 4: User Story 2 - Ver o palpite ao começar a sessão de hoje (Priority: P1)

**Goal**: Cada exercício com histórico na sessão mostra Subir, Manter ou Segurar com ícone, cor e palavra

**Independent Test**: Mesma carga e repetições de 5 para 9 mostram Subir e uma carga um pouco maior. Queda mostra Segurar. Sem dois dias, nenhum sinal

### Tests for User Story 2

- [X] T004 [P] [US2] Cobrir mesma carga com mais repetições e queda de carga em `iron_log/test/features/exercise_evolution/exercise_evolution_test.dart`

### Implementation for User Story 2

- [X] T005 [US2] Calcular `LoadIdea` e `loadIdeaForExercise` com a linha mais recente, tolerância 0,5, ganho de 3 repetições e passo +5 / +2,5 / +1 em `iron_log/lib/features/exercise_evolution/domain/exercise_evolution.dart`
- [X] T006 [US2] Exibir o sinal com ícone, cor, palavra e nome acessível em `iron_log/lib/features/exercise_evolution/presentation/widgets/load_idea_mark.dart`
- [X] T007 [US2] Colocar o sinal no cabeçalho do exercício da sessão em `iron_log/lib/features/workout_day/presentation/organisms/exercise_card.dart`

**Checkpoint**: User Story 2 works without the dismissible notice

---

## Phase 5: User Story 3 - Entender que é um palpite e dispensar o aviso (Priority: P2)

**Goal**: O texto de palpite, profissional e conforto aparece até a pessoa dispensar. Os sinais continuam

**Independent Test**: Dispensar o aviso, reabrir o treino e ver o texto ausente com os sinais ainda nos exercícios

### Implementation for User Story 3

- [X] T008 [US3] Mostrar o aviso no topo do treino e gravar a dispensa em arquivo local em `iron_log/lib/features/exercise_evolution/presentation/widgets/load_idea_mark.dart` e `iron_log/lib/features/workout_day/presentation/pages/workout_day_screen.dart`
- [X] T009 [US3] Repetir o aviso ao tocar o sinal enquanto ele não foi dispensado, em `iron_log/lib/features/exercise_evolution/presentation/widgets/load_idea_mark.dart`

**Checkpoint**: All user stories should now be independently functional

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Fechar a validação do quickstart

- [X] T010 Seguir `iron_log/specs/015-load-idea-hints/quickstart.md` e rodar `flutter test test/features/exercise_evolution/exercise_evolution_test.dart`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - BLOCKS all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User Story 1 does not depend on User Story 2
  - User Story 3 depends on the signal from User Story 2
- **Polish (Final Phase)**: Depends on the desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational (Phase 2) - No dependencies on other stories
- **User Story 2 (P1)**: Can start after Foundational (Phase 2) - Independently testable
- **User Story 3 (P2)**: Starts after the signal widget of User Story 2 exists

### Within Each User Story

- Tests for User Story 2 are written against the domain rules
- Domain calculation before the card
- Card before the dismissible notice

### Parallel Opportunities

- T003 and T004 edit different files and can run together after Phase 2
- T006 waits for T005
- T007 waits for T006
- T008 and T009 share `load_idea_mark.dart` and stay sequential

---

## Parallel Example: User Story 1 and User Story 2

```text
Task: "T003 chart padding in exercise_evolution_page.dart"
Task: "T004 load idea tests in exercise_evolution_test.dart"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: First and last chart points have horizontal room

### Incremental Delivery

1. Setup + Foundational
2. User Story 1 → chart edges
3. User Story 2 → signals on today's session
4. User Story 3 → dismissible notice
5. Phase 6 → quickstart

### Parallel Team Strategy

1. After Phase 2, one person does the chart and another starts the domain tests
2. The notice waits until the signal widget exists

---

## Notes

- [P] tasks = different files, no dependencies
- [Story] label maps task to specific user story for traceability
- Do not add an endpoint or a sync column
- Color is never the only cue: word and icon stay with it
