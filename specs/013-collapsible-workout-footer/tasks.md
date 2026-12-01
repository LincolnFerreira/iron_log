# Tasks: Rodapé da Sessão de Treino Colapsável

**Input**: Design documents from `/specs/013-collapsible-workout-footer/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/ui-contract.md, quickstart.md

**Tests**: Incluídos conforme spec (SC-03 exige suites existentes verdes) e
quickstart.md — widget tests com `flutter_test` em `test/`.

**Organization**: Tasks agrupadas por user story (US1–US4 da spec).
US4 (sheet modal) é **Fase 2 opcional** — implementar somente se solicitado.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Pode rodar em paralelo (arquivos distintos, sem dependência de task incompleta)
- **[Story]**: User story de origem (US1–US4)
- Caminhos exatos em todas as descriptions

## Path Conventions

Mobile Flutter (monorepo `iron_log/`): código em `lib/features/workout_day/`,
testes em `test/features/workout_day/`.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Garantir baseline verde antes de qualquer mudança

- [X] T001 Executar `flutter test test/features/workout_day/` e registrar o baseline atual como verde antes de iniciar alterações

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Chaves de teste compartilhadas por todas as user stories.

**⚠️ CRITICAL**: Nenhuma user story pode começar antes desta fase.

- [X] T002 [P] Adicionar chaves `e2e_footer_handle` e `e2e_footer_peek` em `lib/features/workout_day/presentation/workout_test_keys.dart` (bloco comentado "013-collapsible-workout-footer") conforme contracts/ui-contract.md §6

**Checkpoint**: Chaves prontas — user stories podem começar.

---

## Phase 3: User Story 1 — Puxar o rodapé para baixo e ganhar área de lista (Priority: P1) 🎯 MVP

**Goal**: Gesto vertical na área superior do rodapé alterna entre os níveis
"padrão" (atual) e "peek" (handle + linha de título/resumo + CTAs; assistente
oculto), com snap animado e ≥25% de área extra da lista.

**Independent Test**: Arrastar o handle para baixo colapsa para peek com
animação; arrastar para cima (ou tocar o handle) restaura; arraste parcial
encaixa no nível mais próximo.

### Tests for User Story 1 ⚠️

> **NOTE**: Escrever primeiro, garantir que FALHAM antes da implementação.

- [X] T003 [P] [US1] Criar widget test `test/features/workout_day/footer_actions_collapse_test.dart` com harness mínimo (ProviderScope + MaterialApp + `FooterActions` com 2–3 `WorkoutExercise`): drag para baixo no `WorkoutTestKeys.footerHandle` (≥48px) oculta o assistente e exibe o painel com `WorkoutTestKeys.footerPeek`; drag para cima restaura; drag parcial (<48px) não muda o nível; nível inicial sempre `standard`

### Implementation for User Story 1

- [X] T004 [US1] Em `lib/features/workout_day/presentation/organisms/footer_actions.dart`: adicionar enum local de nível (`standard` | `peek`) com estado `setState` local (sem provider), e `GestureDetector` vertical `translucent` envolvendo handle + header (hit area ≥48dp) que acumula deslocamento e decide por limiar (~48px) em `onVerticalDragEnd` conforme contracts/ui-contract.md §3 (depende de T002, T003)
- [X] T005 [US1] Em `lib/features/workout_day/presentation/organisms/footer_actions.dart`: renderização do nível peek — linha compacta única (título + resumo "N exercícios • ~min min" inline truncado + botão expand à direita), assistente oculto, `_buildActions` reutilizado sem alteração; transição animada entre níveis com `AnimatedSize`/`AnimatedSwitcher` (≤1s até encaixe); aplicar `WorkoutTestKeys.footerHandle` e `footerPeek` (depende de T004)

**Checkpoint**: US1 funcional e testável isoladamente — MVP (gesto + estados).

---

## Phase 4: User Story 2 — Botão expand coerente com os novos estados (Priority: P1)

**Goal**: O botão expand existente permanece como toggle do assistente no
padrão e sai do peek quando acionado, sempre com ícone coerente — sem
estados ambíguos.

**Independent Test**: Alternar gestos e toques no botão: o painel está
sempre em exatamente um nível e a seta corresponde ao estado exibido.

### Tests for User Story 2 ⚠️

- [X] T006 [P] [US2] Adicionar casos ao `test/features/workout_day/footer_actions_collapse_test.dart`: no padrão, toggle do botão expand recolhe/abre o assistente como hoje (ícones expand_less/expand_more); em peek, tocar o botão volta ao padrão e restaura o estado de assistente anterior; após sequência gesto+toques, o painel está sempre em exatamente um nível (depende de T003)

### Implementation for User Story 2

- [X] T007 [US2] Em `lib/features/workout_day/presentation/organisms/footer_actions.dart`: onPressed do botão expand ramifica por nível — em `peek`: volta a `standard` preservando `_suggestionsMinimized` anterior; em `standard`: toggle atual do assistente inalterado; ícone: `expand_less` em peek (depende de T005, T006)

**Checkpoint**: US1 + US2 funcionam de forma independente.

---

## Phase 5: User Story 3 — Ações essenciais acessíveis no estado colapsado (Priority: P2)

**Goal**: Todos os CTAs essenciais permanecem visíveis e funcionais no peek,
com callbacks, loading/disabled e lógica `workoutStarted` idênticos aos de
hoje.

**Independent Test**: Em peek, acionar cada CTA em cada momento (pré-início,
execução, manual) e confirmar callbacks disparados e estados de loading
iguais aos atuais.

### Tests for User Story 3 ⚠️

- [X] T008 [P] [US3] Adicionar casos ao `test/features/workout_day/footer_actions_collapse_test.dart`: em peek — "Iniciar treino" dispara `onStartWorkout` (key `e2e_start_workout`); `workoutStarted: true` dispara `onFinishWorkout`/descarte; `isManual: true` dispara `onSaveTrain`-fluxo (botão "Salvar Treino"); `isLoading: true` desabilita CTAs em peek; transição `workoutStarted` false→true com painel em peek restaura `standard` e abre assistente (depende de T003)

### Implementation for User Story 3

- [X] T009 [US3] Em `lib/features/workout_day/presentation/organisms/footer_actions.dart`: garantir que a transição `workoutStarted` false→true em `didUpdateWidget` além da regra atual (assistente abre) também restaure nível `standard`; nenhuma outra lógica funcional alterada — revisar que callbacks/loading/disabled não foram tocados (depende de T008)

**Checkpoint**: Fluxos essenciais funcionam em peek; sem regressões.

---

## Phase 6: User Story 4 — (Fase 2, opcional) Snap inferior extra na sheet modal (Priority: P3)

**Goal**: `SessionExercisesSheet` ganha snap peek (~0.14) inferior ao mínimo
atual (0.34), mantendo snap superior (0.92) e expand ao iniciar treino.

**Independent Test**: Arrastar a sheet abaixo de 0.34 encaixa em ~0.14;
toggle do handle alterna extremos; iniciar treino expande ao máximo.

**⚠️ IMPLEMENTAR APENAS SE SOLICITADO (fase 2 condicional pós-avaliação da Fase 1)**

### Tests for User Story 4 ⚠️

- [ ] T010 [P] [US4] Criar `test/features/workout_day/session_sheet_peek_test.dart`: arraste até o novo snap inferior; toggle do handle entre extremos; `workoutStarted` true expande a `_sheetMax` mesmo a partir do peek (depende de T002)

### Implementation for User Story 4

- [ ] T011 [US4] Em `lib/features/workout_day/presentation/components/organisms/session_exercises_sheet.dart`: adicionar snap peek (`static const double _sheetPeek ≈ 0.14`) em `snapSizes` e `minChildSize`; ajustar `_toggleSheetExtent` para os 3 pontos (meio-entre-extremos); manter expand a `_sheetMax` nas regras existentes de `workoutStarted`/`_showExerciseList` (depende de T010)

**Checkpoint**: Ambas as superfícies com nível peek (se Fase 2 executada).

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Validação cruzada e consistência final

- [X] T012 [P] Revisar comentários/docstrings do rodapé em `lib/features/workout_day/presentation/organisms/footer_actions.dart` documentando os dois níveis e a regra de preservação do `_suggestionsMinimized`
- [X] T013 Rodar `flutter test` completo e `flutter analyze` em `lib/features/workout_day/` — suites existentes verdes sem modificação (SC-03)
- [ ] T014 Executar validação manual do `specs/013-collapsible-workout-footer/quickstart.md` (cenários 1–6; Fase 2 apenas se implementada) — medir a área extra da lista no peek (SC-01 ≥25%)
- [X] T015 [P] Remediação da análise: cobrir edge cases C1 (troca de `workoutFooterFocusProvider` em peek preserva o nível) e C2 (exercises vazio — peek não se aplica) em `test/features/workout_day/footer_actions_collapse_test.dart`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: imediato.
- **Foundational (Phase 2)**: T002 — bloqueia todas as user stories.
- **User Stories**: US1 → US2 → US3 (mesmo arquivo `footer_actions.dart` — sequencial). US4 independente (arquivo distinto) mas condicional à decisão de fase 2.
- **Polish (Phase 7)**: após os stories executados.

### User Story Dependencies

- **US1 (P1)**: após T002 — base do mecanismo de níveis.
- **US2 (P1)**: após US1 (o botão expand no peek depende do nível existir).
- **US3 (P2)**: após US1 (transição workoutStarted com peek); validação não-regressiva por cima.
- **US4 (P3)**: independente de US1–US3 (arquivo distinto); fase 2 opcional.

### Within Each User Story

- Testes primeiro (falham), depois implementação.
- Nível/estado → gesto → renderização → coerência do toggle → preservação de fluxos.

### Parallel Opportunities

- T002 ∥ nada crítico (única task foundational, rápida).
- T003, T006, T008, T010 são suites distintas, mas T006/T008 dependem do mecanismo de T004 — na prática executar após US1.
- T012 ∥ T013 no Polish (arquivos distintos), antes de T014.

---

## Parallel Example: Foundational + US1

```bash
# Teste primeiro (falha):
Task: "Criar footer_actions_collapse_test.dart com harness mínimo (T003)"

# Depois, implementação sequencial no mesmo arquivo:
Task: "Máquina de estados de nível + gesto (T004)"
Task: "Renderização peek + animação (T005)"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Phase 1 (T001) → Phase 2 (T002)
2. Phase 3 (T003–T005)
3. **STOP and VALIDATE**: cenários 1–3 do quickstart com US1 sozinha (gesto +
   peek + snap); medir SC-01.

### Incremental Delivery

1. Setup + Foundational → US1 (MVP) → US2 → US3
2. Avaliar necessidade da Fase 2 (US4) — implementar apenas se solicitado
3. Polish fecha com validação full (T013) e quickstart (T014)

### Notes

- `workout_day_screen.dart` NÃO deve ser modificado (contrato §1).
- `_buildActions` e callbacks NÃO são alterados (FR-06/FR-08) — somente a
  estrutura em volta.
- `_suggestionsMinimized` NÃO é unificado com o novo nível (R-2).
- Commits Conventional Commits por story
  (`feat(workout-day): rodapé colapsável — níveis padrão/peek por gesto`).

---

## Verification Checklist (done when)

- [ ] Todas as tasks concluídas marcadas `[X]`
- [ ] `flutter test` completo verde (SC-03)
- [ ] SC-01 medido em device/emulador (≥25% área extra)
- [ ] Quickstart cenários 1–6 validados manualmente
