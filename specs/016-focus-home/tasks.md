# Tasks: Home focada

**Input**: Design documents from `/specs/016-focus-home/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/home-ui.md, quickstart.md

**Tests**: Incluídos porque o plano e o quickstart pedem `flutter test` para a escolha da sessão e para o resumo ausente.

**Organization**: Tasks are grouped by user story to enable independent implementation and testing of each story.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Path Conventions

Paths are under `iron_log/` (app Flutter). Nenhum pacote novo e nenhuma rota nova.

## Phase 1: Setup

**Purpose**: Confirmar que a feature não abre infra nova

- [X] T001 Confirmar que `iron_log/pubspec.yaml` e `iron_log/lib/core/routes/app_router.dart` permanecem sem pacote e sem rota novos para esta feature

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Regra da sessão e memória local por conta, usadas pelas três histórias

**⚠️ CRITICAL**: No user story work can begin until this phase is complete

- [X] T002 Implementar a resolução da sessão do card em `iron_log/lib/features/home/domain/home_session.dart`: rascunho não finalizado vence; senão a escolha manual do mesmo dia civil; senão a sessão seguinte à última concluída; senão a primeira da ordem; depois da última volta à primeira; o dia da semana não entra
- [X] T003 [P] Gravar e ler, por conta, a última sessão concluída, a escolha manual com o dia civil, e o último resumo do mês em `iron_log/lib/features/home/data/home_local_memory.dart`, sem `pendingSync` e sem tabela nova

**Checkpoint**: A função pura e a memória local existem. As histórias podem começar.

---

## Phase 3: User Story 1 - Começar ou continuar o treino (Priority: P1) 🎯 MVP

**Goal**: Um card, um botão preenchido, sessão do plano ou do treino em andamento, sem grade de atalhos

**Independent Test**: Com rotina ativa, a home mostra Começar na próxima sessão, ou Continuar se houver treino não finalizado. Não há grade "Ações rápidas", sequência, calendário nem data solta. Treinos, Histórico e Config seguem no menu de baixo.

### Tests for User Story 1

- [X] T004 [P] [US1] Cobrir a resolução da sessão em `iron_log/test/features/home/home_session_test.dart` (rascunho vence, escolha do mesmo dia vence, outro dia descarta, volta à primeira, dia da semana ignorado)

### Implementation for User Story 1

- [X] T005 [US1] Trocar o índice pelo dia da semana em `iron_log/lib/features/home/presentation/providers/home_controller.dart` pela resolução de `home_session.dart`, lendo rascunho ativo, última sessão concluída e escolha do dia
- [X] T006 [P] [US1] Remover sequência, calendário, rótulo da data e grade de atalhos de `iron_log/lib/features/home/presentation/components/templates/home_template.dart`, mantendo nome, aviso de sem conexão, card e menu
- [X] T007 [US1] Deixar um botão Continuar ou Começar, e a troca de sessão dentro do card, em `iron_log/lib/features/home/presentation/components/molecules/todays_workout_card.dart` e `iron_log/lib/features/home/presentation/components/molecules/active_workout_card.dart`
- [X] T008 [US1] Ao concluir um treino, gravar a sessão como última concluída e limpar a escolha manual a partir de `iron_log/lib/features/workout_day/presentation/controllers/workout_finish_flow.dart`
- [X] T009 [US1] Manter Começar na execução, Continuar na retomada, e a pergunta se já há treino não finalizado, em `iron_log/lib/features/home/presentation/pages/home_page.dart`, sem empilhar outra home no menu

**Checkpoint**: User Story 1 is independently testable

---

## Phase 4: User Story 2 - Ver o que já é conhecido (Priority: P1)

**Goal**: Nome e card já conhecidos não somem ao abrir de novo nem ao voltar de outra tela

**Independent Test**: Sair para Histórico e voltar. O nome não vira "Carregando..." e o card não vira esqueleto se a rotina já estava na tela.

### Implementation for User Story 2

- [X] T010 [US2] Em `iron_log/lib/features/home/presentation/providers/home_controller.dart`, não ligar carregamento no refresh quando a rotina ativa já está no estado; esqueleto só na primeira leitura sem rotina salva
- [X] T011 [P] [US2] Em `iron_log/lib/features/home/presentation/providers/home_header_providers.dart`, mostrar o nome já conhecido da conta e não o texto "Carregando..." quando esse nome existe
- [X] T012 [US2] Persistir a sessão escolhida no card com o dia civil pela memória de `iron_log/lib/features/home/data/home_local_memory.dart`, e reler isso no refresh de `home_controller.dart`

**Checkpoint**: User Story 2 is independently testable

---

## Phase 5: User Story 3 - Mês só com número real (Priority: P2)

**Goal**: Linha do mês com treinos e séries do último resumo do mês corrente, ou ausência da linha

**Independent Test**: Sem resumo salvo, a seção não aparece. Com resumo, aparecem treinos e séries, sem meta e sem zero no lugar de resumo inexistente.

### Tests for User Story 3

- [X] T013 [P] [US3] Cobrir resumo ausente, resumo de outro mês e resumo do mês corrente em `iron_log/test/features/home/home_month_test.dart`, sem meta 12 e sem zero fabricado

### Implementation for User Story 3

- [X] T014 [US3] Guardar o último resumo por conta em `iron_log/lib/features/home/data/home_local_memory.dart` e só publicar treinos e séries do mês corrente em `iron_log/lib/features/home/presentation/providers/home_controller.dart`
- [X] T015 [US3] Mostrar só treinos e séries, e não renderizar a seção sem resumo, em `iron_log/lib/features/home/presentation/components/organisms/your_month_section.dart` e `iron_log/lib/features/home/presentation/components/templates/home_template.dart`

**Checkpoint**: User Story 3 is independently testable

---

## Phase 6: Polish & Cross-Cutting Concerns

**Purpose**: Isolamento de conta e a conferência do quickstart

- [X] T016 Chavear a memória de `iron_log/lib/features/home/data/home_local_memory.dart` pela conta, para nome, sessão e resumo da conta anterior não aparecerem depois da troca
- [X] T017 Rodar `flutter test test/features/home/` e a conferência manual de `iron_log/specs/016-focus-home/quickstart.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies
- **Foundational (Phase 2)**: Depends on Setup — BLOCKS all user stories
- **User Stories (Phase 3+)**: Depend on Foundational. US2 usa o card da US1. US3 usa o template da US1. Dá para seguir P1 → P1 → P2
- **Polish**: Depends on the desired stories

### User Story Dependencies

- **User Story 1 (P1)**: After Foundational. No dependency on US2 or US3
- **User Story 2 (P1)**: After Foundational. Integra no controller e no card da US1
- **User Story 3 (P2)**: After Foundational. Integra no template da US1

### Parallel Opportunities

- T002 and T003 (different files)
- T004 and T006 after T002
- T011 while T010 is in the controller, because the greeting file is separate
- T013 while US1 UI work continues, because the month test file is separate

### Parallel Example: User Story 1

```text
T004 test/features/home/home_session_test.dart
T006 home_template.dart
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1 and Phase 2
2. Complete Phase 3
3. Stop and validate the card: Começar, Continuar, sem grade extra

### Incremental Delivery

1. Foundation → session rule and local memory
2. User Story 1 → one primary action
3. User Story 2 → no false loading
4. User Story 3 → honest month line
5. Polish → account isolation and quickstart

---

## Notes

- Tasks use checkbox, ID, optional [P], story label only on story phases, and a file path
- Do not add a monthly goal and do not choose the session from the weekday
