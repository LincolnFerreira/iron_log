# Tasks: Contexto da home

**Input**: Design documents from `/specs/017-home-context/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/home-context-ui.md, quickstart.md

**Tests**: Incluídos porque o plano e o quickstart pedem `flutter test` para sequência, nomes do dia e meta.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

Paths are under `iron_log/`. Nenhum pacote novo e nenhuma rota nova.

## Phase 1: Setup

**Purpose**: Confirmar que a home não perde infra nem bloco por acidente

- [X] T001 Confirmar que `iron_log/pubspec.yaml` e `iron_log/lib/core/routes/app_router.dart` permanecem sem pacote e sem rota novos, e que `iron_log/lib/features/home/presentation/components/templates/home_template.dart` ainda monta sequência, calendário, card, ações rápidas e mês

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Regras puras de nome do dia e de sequência, usadas pelas histórias do calendário e da sequência

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [X] T002 Implementar o rótulo do dia em `iron_log/lib/features/home/domain/home_calendar_day.dart`: agrupar treinos concluídos pelo dia civil, na ordem de início, usar o nome da sessão ou "Treino avulso", e não inventar nome em dia vazio
- [X] T003 [P] Implementar a sequência em `iron_log/lib/features/home/domain/home_streak.dart`: dias civis consecutivos até o último treino, número ativo só se esse dia é hoje ou ontem, senão 0, com a palavra "dias seguidos"

**Checkpoint**: As duas funções existem e as histórias podem começar.

---

## Phase 3: User Story 1 - Abrir a home completa (Priority: P1) 🎯 MVP

**Goal**: Os seis blocos continuam na home, com um botão Começar ou Continuar

**Independent Test**: Abrir a home com rotina e histórico e ver nome, sequência, calendário, card, ações rápidas e mês ao mesmo tempo.

### Implementation for User Story 1

- [X] T004 [US1] Garantir em `iron_log/lib/features/home/presentation/components/templates/home_template.dart` a ordem nome, aviso de conexão, sequência, calendário, card, ações rápidas e mês, sem remover nenhum desses widgets
- [X] T005 [US1] Manter um botão Começar ou Continuar em `iron_log/lib/features/home/presentation/components/molecules/todays_workout_card.dart` e a navegação correspondente em `iron_log/lib/features/home/presentation/pages/home_page.dart`

**Checkpoint**: User Story 1 is independently testable

---

## Phase 4: User Story 2 - Ver qual sessão caiu em cada dia (Priority: P1)

**Goal**: O dia do calendário mostra o nome da sessão, e a data de hoje aparece uma vez

**Independent Test**: Dois dias com sessões diferentes mostram cada nome. Dois treinos no mesmo dia mostram os dois nomes. Não há uma segunda linha só com o dia e o mês.

### Tests for User Story 2

- [X] T006 [P] [US2] Cobrir um treino, dois treinos no mesmo dia, treino avulso e dia vazio em `iron_log/test/features/home/home_calendar_day_test.dart`

### Implementation for User Story 2

- [X] T007 [US2] Alimentar os nomes do dia a partir dos treinos concluídos já no aparelho em `iron_log/lib/features/home/presentation/providers/workout_calendar_provider.dart`
- [X] T008 [US2] Mostrar esses nomes em cada dia e a data de hoje só no título em `iron_log/lib/features/home/presentation/components/molecules/mini_calendar_strip.dart`, e retirar a linha solta de dia e mês de `iron_log/lib/features/home/presentation/components/templates/home_template.dart`

**Checkpoint**: User Story 2 is independently testable

---

## Phase 5: User Story 3 - Ler a sequência sem depender da cor (Priority: P2)

**Goal**: Número e a palavra "dias seguidos", zerando se o último treino foi antes de ontem

**Independent Test**: Três dias seguidos até hoje mostram 3 e a palavra. Último treino antes de ontem mostra 0.

### Tests for User Story 3

- [X] T009 [P] [US3] Cobrir sequência até hoje, até ontem e quebrada antes de ontem em `iron_log/test/features/home/home_streak_test.dart`

### Implementation for User Story 3

- [X] T010 [US3] Calcular a sequência com `home_streak.dart` em `iron_log/lib/features/home/presentation/providers/workout_calendar_provider.dart`
- [X] T011 [US3] Mostrar o número e "dias seguidos" juntos em `iron_log/lib/features/home/presentation/components/molecules/active_sequence_card.dart`

**Checkpoint**: User Story 3 is independently testable

---

## Phase 6: User Story 4 - Atalho que diz o destino (Priority: P2)

**Goal**: A grade fica, o texto não promete catálogo, e criar rápido aparece

**Independent Test**: Nenhum card fala em descobrir treinos. O card da lista abre as rotinas. "Criar rápido" abre a criação rápida.

### Implementation for User Story 4

- [X] T012 [US4] Reescrever os rótulos e incluir o terceiro card em `iron_log/lib/features/home/presentation/components/organisms/workout_quick_actions_grid.dart`
- [X] T013 [US4] Ligar o card "Criar rápido" a `/workout/quick-create` em `iron_log/lib/features/home/presentation/pages/home_page.dart` e em `iron_log/lib/features/home/presentation/components/templates/home_template.dart`

**Checkpoint**: User Story 4 is independently testable

---

## Phase 7: User Story 5 - Mês sem meta inventada (Priority: P2)

**Goal**: Treinos e séries continuam. A meta 12 não aparece

**Independent Test**: O bloco do mês mostra treinos e séries e não mostra alvo nem o número 12.

### Tests for User Story 5

- [X] T014 [P] [US5] Cobrir que a meta padrão não é exibida em `iron_log/test/features/home/home_month_test.dart`

### Implementation for User Story 5

- [X] T015 [US5] Tirar a faixa de meta e o fallback 12 de `iron_log/lib/features/home/presentation/components/organisms/your_month_section.dart` e de `iron_log/lib/features/home/presentation/components/templates/home_template.dart`, mantendo treinos e séries

**Checkpoint**: User Story 5 is independently testable

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: A home não apaga o que já está na tela, e a conta não vaza

- [X] T016 Manter nome e card já conhecidos sem texto de carregamento nem esqueleto no refresh em `iron_log/lib/features/home/presentation/providers/home_controller.dart` e `iron_log/lib/features/home/presentation/providers/home_header_providers.dart`
- [X] T017 Rodar `flutter test test/features/home/` e a conferência manual de `iron_log/specs/017-home-context/quickstart.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies
- **Foundational (Phase 2)**: Depends on Setup — BLOCKS all user stories
- **User Stories**: Depend on Foundational. US2 e US3 usam as funções da Fase 2. US4 e US5 editam o template depois da US1
- **Polish**: Depends on the desired stories

### User Story Dependencies

- **User Story 1 (P1)**: After Foundational. No dependency on the other stories
- **User Story 2 (P1)**: After Foundational. Muda o calendário e tira a linha solta do template
- **User Story 3 (P2)**: After Foundational. Independente da US2, no card de sequência
- **User Story 4 (P2)**: After US1, porque mexe na grade que a US1 mantém
- **User Story 5 (P2)**: After US1, porque mexe no mês que a US1 mantém

### Parallel Opportunities

- T002 and T003
- T006 and T009 after the domain files exist
- T011 and T012, because the streak card and the quick-action grid are different files
- T014 while the calendar work continues

### Parallel Example: User Story 2 and User Story 3

```text
T006 test/features/home/home_calendar_day_test.dart
T009 test/features/home/home_streak_test.dart
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1 and Phase 2
2. Complete Phase 3
3. Stop and confirm the six blocks are still on the home

### Incremental Delivery

1. Foundation → day labels and streak rule
2. User Story 1 → nothing removed
3. User Story 2 → session name on the calendar
4. User Story 3 → number plus words
5. User Story 4 → honest shortcuts, including quick create
6. User Story 5 → month without a fake goal
7. Polish → no false loading, then quickstart

---

## Notes

- Do not delete the streak, the calendar, the quick actions, or the month block
- Do not show goal 12
- Do not label a card as discovering new workouts
