# Tasks: Menu de Máquina no Card de Exercício

**Input**: Design documents from `/specs/012-exercise-station-menu/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/ui-contract.md, quickstart.md

**Tests**: Incluídos conforme spec (SC-05 exige suites sem regressão) e
quickstart.md — widget tests com `flutter_test` em `test/`.

**Organization**: Tasks agrupadas por user story (US1–US4 da spec) para
implementação e teste independentes.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Pode rodar em paralelo (arquivos distintos, sem dependência de task incompleta)
- **[Story]**: User story de origem (US1–US4)
- Caminhos exatos em todas as descriptions

## Path Conventions

Mobile Flutter (monorepo `iron_log/`): código em `lib/features/`, testes em
`test/features/`.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Garantir baseline verde antes de qualquer mudança

- [x] T001 Executar `flutter test test/features/training_place/ test/features/workout_day/` e confirmar baseline verde (`station_equipment_gate_test.dart` incluído) antes de iniciar alterações

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Infra compartilhada por todas as user stories — extração da
orquestração do picker (research.md R-1). Nenhuma user story pode começar sem
isso.

**⚠️ CRITICAL**: Nenhuma user story pode começar antes desta fase.

- [X] T002 [P] Criar helper `stationGymScope` em `lib/features/training_place/domain/station_gym_scope.dart` resolvendo `(gymId, includeUnscoped)` a partir do `TrainingPlaceRepository` (1 academia → `gyms.first.id`; N → `gymIdForWorkout()`; 0 → null/unscoped) conforme contracts/ui-contract.md §2
- [X] T003 [P] Criar teste `test/features/training_place/station_gym_scope_test.dart` cobrindo 0, 1 e N academias com repositório fake (escrever primeiro, falhar)
- [X] T004 Criar função top-level `openStationPicker({context, ref, exerciseId, onStation})` em `lib/features/training_place/presentation/widgets/station_picker_sheet.dart` encapsulando `stationGymScope` + `showModalBottomSheet<ExerciseStation?>` + `touchStation` + `onStation` conforme contracts/ui-contract.md §1 (depende de T002)
- [X] T005 Refatorar `StationContextChip._open` em `lib/features/training_place/presentation/widgets/station_context_chip.dart` para usar `openStationPicker` (comportamento idêntico; depende de T004) e rodar `flutter test` confirmando baseline verde

**Checkpoint**: Fundação pronta — orquestração do picker centralizada; user
stories podem começar.

---

## Phase 3: User Story 1 — Escolher máquina pelo menu ⋮ sem poluir o card (Priority: P1) 🎯 MVP

**Goal**: Com estação não selecionada, fileira de chips sem CTA de máquina e
escolha disponível pelo item "Escolher máquina" no menu ⋮ (≤3 toques).

**Independent Test**: Exercício com gate ativo e `stationId == null`: fileira
sem chip de máquina; menu ⋮ tem "Escolher máquina"; escolher pelo menu abre o
seletor e persiste a associação.

### Tests for User Story 1 ⚠️

> **NOTE**: Escrever primeiro, garantir que FALHAM antes da implementação.

- [X] T006 [P] [US1] Criar widget test `test/features/workout_day/exercise_card_station_menu_test.dart`: exercício com gate ativo e `stationId == null` — sem texto "Escolher máquina" na fileira de chips e item "Escolher máquina" presente no menu ⋮ (também cobrir gate falso: sem item de máquina; e modo `template`: sem item)

### Implementation for User Story 1

- [X] T007 [US1] Em `lib/features/workout_day/presentation/organisms/exercise_card.dart`: adicionar item `Escolher máquina` ao `PopupMenuButton` (condição: gate atual de `_showsStationChip` && `exercise.stationId == null`), com test key `e2e_menu_choose_station`, posicionado entre `Editar` e `Remover` (depende de T005, T006)
- [X] T008 [US1] Em `lib/features/workout_day/presentation/organisms/exercise_card.dart`: tratar `'choose_station'` em `_handleMenuAction` chamando `openStationPicker` com `onStation: _applyStation` (depende de T007)
- [X] T009 [US1] Em `lib/features/workout_day/presentation/organisms/exercise_card.dart`: remover a montagem de `StationContextChip` quando `exercise.stationId == null` em `_buildChipsRow` (fileira sem CTA de máquina sem seleção; dependes de T006)

**Checkpoint**: US1 funcional e testável isoladamente — MVP.

---

## Phase 4: User Story 2 — Chip compacto apenas com estação selecionada (Priority: P1)

**Goal**: Com estação selecionada, chip compacto com nickname na fileira; menu
mostra "Alterar máquina"; troca pelo chip em ≤2 toques.

**Independent Test**: Com `stationId != null`: chip com nickname visível; tap
no chip abre o seletor; menu ⋮ rotula "Alterar máquina".

### Tests for User Story 2 ⚠️

- [X] T010 [P] [US2] Criar widget test `test/features/training_place/station_context_chip_test.dart`: `StationContextChip` renderiza `stationNickname` quando `stationId != null`; tap dispara abertura do picker (mock via `openStationPicker` injectável ou reprodução de callback); sem label "Escolher máquina" em nenhum estado (depende de T005)

### Implementation for User Story 2

- [X] T011 [US2] Modificar `lib/features/training_place/presentation/widgets/station_context_chip.dart`: renderizar somente estado selecionado — label `exercise.stationNickname` (fallback "Máquina"), remover label/estado "Escolher máquina", remover lógica de `onLongPress` (migra em T014), tap via `openStationPicker`, test key `e2e_station_chip` (depende de T010)
- [X] T012 [US2] Em `lib/features/workout_day/presentation/organisms/exercise_card.dart`: label do item de menu muda para `Alterar máquina` quando `exercise.stationId != null` (mesmo valor `'choose_station'` em `_handleMenuAction`; dependes de T007, T008)

**Checkpoint**: US1 + US2 funcionam de forma independente.

---

## Phase 5: User Story 3 — Limpar máquina pelo menu, sem long-press (Priority: P2)

**Goal**: Limpeza da associação via item "Remover máquina" no menu ⋮ (≤2
toques), preservando o exercício e suas séries.

**Independent Test**: Com estação selecionada: menu tem "Remover máquina";
acionar limpa a associação (chip some, item volta a "Escolher máquina"),
mantendo séries/técnicas.

### Tests for User Story 3 ⚠️

- [X] T013 [P] [US3] Adicionar casos ao `test/features/workout_day/exercise_card_station_menu_test.dart`: com `stationId != null` — item `Remover máquina` com test key `e2e_menu_clear_station` presente; sem seleção — item ausente; acionar limpa estação e o menu volta a "Escolher máquina" sem remover exercício/séries (depende de T006)

### Implementation for User Story 3

- [X] T014 [US3] Em `lib/features/workout_day/presentation/organisms/exercise_card.dart`: adicionar item `Remover máquina` ao menu (condição: gate && `exercise.stationId != null`), após "Alterar máquina" e antes de "Remover"; tratar `'clear_station'` em `_handleMenuAction` chamando `_applyStation(null, null)` (depende de T012, T013)

**Checkpoint**: Fluxos escolher/trocar/limpar completos pelo menu.

---

## Phase 6: User Story 4 — Pré-seleção automática preservada (Priority: P2)

**Goal**: Com uma única estação candidata, associação automática sem
interação e sem chip "vazio" (research.md R-4).

**Independent Test**: 1 estação candidata + `stationId == null`: associação
aplicada automaticamente (pós-frame), chip do nickname aparece, 0 toques; com
N candidatas, nenhuma pré-seleção.

### Tests for User Story 4 ⚠️

- [X] T015 [P] [US4] Adicionar casos ao `test/features/workout_day/exercise_card_station_menu_test.dart`: repositório fake com 1 estação candidata → `onStation` aplicado automaticamente (pump pós-frame) e chip renderizado sem qualquer "Escolher máquina"; com 2 estações → a primeira (última usada, ordem do repo) é aplicada automaticamente; sem candidatas → nenhuma aplicação (depende de T006)

### Implementation for User Story 4

- [X] T016 [US4] Em `lib/features/workout_day/presentation/organisms/exercise_card.dart`: migrar a pré-seleção do `initState` do chip — quando gate ativo, `stationId == null` e pré-seleção não executada (flag por card), disparar pós-frame (`addPostFrameCallback`) `stationGymScope` + `listStations(exerciseId: movementId, gymId, includeUnscoped, limit: 1)` e aplicar a primeira (última usada) via `_applyStation` (depende de T009, T015)

**Checkpoint**: Todos os user stories funcionam independentemente.

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Validação cruzada e consistência final

- [X] T017 [P] Verificar estado vazio do seletor: adicionar texto explicativo em `lib/features/training_place/presentation/widgets/station_picker_sheet.dart` quando `_stations` vazio e não carregando ("Nenhuma máquina cadastrada para este exercício — cadastre abaixo") conforme research.md R-5 (FR-09)
- [X] T018 [P] Atualizar/remover referências obsoletas ao comportamento antigo do chip (labels "Escolher máquina", long-press) em comentários/docs de `lib/features/training_place/` e `lib/features/workout_day/`
- [X] T019 Rodar `flutter test` completo e `flutter analyze` em `lib/features/training_place/` + `lib/features/workout_day/` sem regressões (SC-05)
- [ ] T020 Executar validação manual do `specs/012-exercise-station-menu/quickstart.md` (cenários 1–6) em execução ao vivo e registro manual/retroativo

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: imediato.
- **Foundational (Phase 2)**: depende de T001; **bloqueia todas as user stories** (T002–T005).
- **User Stories (Phases 3–6)**: dependem da Foundational; ordem recomendada US1 → US2 → US3 → US4 (compartilham `exercise_card.dart` — executar sequencialmente).
- **Polish (Phase 7)**: depende de todos os stories desejados.

### User Story Dependencies

- **US1 (P1)**: após Foundational — sem dependência de outros stories.
- **US2 (P1)**: após US1 (mesmo arquivo `exercise_card.dart`; label condicional usa o item criado em T007).
- **US3 (P2)**: após US2 (ordem de itens no menu).
- **US4 (P2)**: após US1 (pré-seleção aplica sem chip CTA — condição criada em T009).

### Within Each User Story

- Testes primeiro (falham), depois implementação.
- Gate/condição → item de menu → handler → integração com picker.

### Parallel Opportunities

- T002 ∥ T003 (arquivos distintos).
- T006 ∥ T010 (suites de teste distintas) após Foundational.
- T013 ∥ T015 (mesmo arquivo de teste — na prática sequenciais, mas independentes da implementação em andamento de outro story).
- T017 ∥ T018 no Polish.

---

## Parallel Example: Foundational

```bash
# Lançar juntos (arquivos distintos):
Task: "Criar stationGymScope em lib/features/training_place/domain/station_gym_scope.dart"
Task: "Criar teste test/features/training_place/station_gym_scope_test.dart"
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Phase 1 (T001) → Phase 2 (T002–T005)
2. Phase 3 (T006–T009)
3. **STOP and VALIDATE**: cenários 1–2 do quickstart com US1 sozinha

### Incremental Delivery

1. Foundational → US1 (MVP) → US2 → US3 → US4
2. Cada story agrega valor sem quebrar o anterior
3. Polish fecha com validação full (`flutter test` + quickstart)

### Notes

- `ExerciseQueryKey`, contratos de sugestão/histórico, `StationPickerSheet`
  API e persistência `onStation`/`_applyStation` são INTOCADOS (escopo OUT).
- `station_equipment_gate.dart` e seu teste permanecem inalterados.
- Commits Conventional Commits por story (`feat(workout-day): ...`,
  `refactor(training-place): ...`).
