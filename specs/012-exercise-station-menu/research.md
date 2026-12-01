# Research: Menu de Máquina no Card de Exercício

Feature: 012-exercise-station-menu | Branch: `012-exercise-station-menu` | Data: 2026-10-08

## R-1: Onde vive a lógica de abertura do picker hoje?

**Finding**: Toda a orquestração (resolver academia → abrir
`StationPickerSheet` → `touchStation` → `onStation`) está dentro de
`StationContextChip._open()`
(`lib/features/training_place/presentation/widgets/station_context_chip.dart`).
A resolução de academia é duplicada em `_preselect()` e `_open()`:

- 1 academia → `gymId = gyms.first.id`
- N academias → `await repo.gymIdForWorkout()`
- 0 academias → `gymId = null`, `includeUnscoped = gyms.length <= 1`

**Decision**: Extrair a resolução de academia para
`lib/features/training_place/domain/station_gym_scope.dart` (função pura sobre
o repositório) e a abertura completa do picker para uma função top-level
`openStationPicker` ao lado de `StationPickerSheet`.

**Rationale**: Com o item de menu do card (`exercise_card.dart`) também
abrindo o picker, uma terceira cópia da orquestração seria inevitável sem
extração. Função top-level (não provider) porque não há estado — é um
side-effect de UI com `ref.read` no repositório (constituição III:
repositório via `ref.read`).

**Alternatives considered**: Provider de serviço DI (`@riverpod`) — rejeitado;
sem estado, adicionaria indireção sem benefício. Deixar o card duplicar a
lógica — rejeitado (violaria DRY e a regra de não duplicar da 008).

## R-2: Como o menu ⋮ do card ganha os itens de máquina sem quebrar Editar/Remover?

**Finding**: `exercise_card.dart` já usa `PopupMenuButton<String>` com
`_handleMenuAction` (`switch` sobre `value`) e itens condicionais
(`Remover` só quando `widget.sessionId != null`). O gate de estação é
`_showsStationChip` (`workoutScreenModeProvider` != template &&
`stationEquipmentRequiresStation(equipmentName)`).

**Decision**: Adicionar valores `'choose_station'` e `'clear_station'` ao
mesmo menu, com os mesmos gates: itens de máquina exibidos quando gate passa;
label `Escolher máquina` vs `Alterar máquina` por `exercise.stationId`;
`Remover máquina` só quando `stationId != null`. Ordem: Editar → máquinas →
Remover.

**Rationale**: Reuso direto do mecanismo existente; padrão de itens
condicionais já estabelecido no mesmo widget; nenhuma mudança de navegação ou
estado.

**Alternatives considered**: Menu separado para máquina — rejeitado (duplicaria
o botão ⋮, contra o objetivo do Prompt 1 de menu unificado).

## R-3: O que acontece com o long-press do chip?

**Finding**: Hoje, `onLongPress` com `stationId != null` chama
`widget.onStation(null, null)` (limpa). Gesto não descobrível (spec US3).

**Decision**: Remover o `onLongPress`. A limpeza passa a ser exclusivamente o
item de menu "Remover máquina" (2 toques). O chip mantém apenas `onTap` →
picker (troca em 1 toque + 1 no seletor).

**Rationale**: Spec define a UX mais simples como: chip = identificação +
troca direta; limpeza = menu (descobrível). Mantém os dois gestos no chip
(tap e long-press) confiundiria toque com destrutivo.

**Alternatives considered**: Long-press mantido em paralelo — rejeitado
(redundante com o menu e mantém gesto oculto como única via em widgets
custom).

## R-4: Onde fica a pré-seleção automática?

**Finding**: Hoje a pré-seleção é disparada no `initState` do
`StationContextChip` (que era montado mesmo sem seleção). Com o chip agora
restrito a `stationId != null`, o `initState` do chip não é mais o gatilho.

**Decision**: Mover o disparo da pré-seleção para o card: quando o gate passa,
`stationId == null` e a pré-seleção ainda não rodou para aquele exercício,
executar a mesma lógica (busca estação única candidata → `onStation`). Flag
local de "já pré-selecionou" no estado do card (por exercício), mesma
semântica de `_preselected` atual.

**Rationale**: Preserva comportamento FR-08 sem exibir chip vazio; mantém a
execução pós-frame (`addPostFrameCallback`) para não mutar estado durante
build.

**Alternatives considered**: Pré-seleção no provider de exercícios — rejeitado
(escopo OUT: tocar em `workoutDayExercisesProvider` amplia o diff e o risco);
manter no chip montado oculto — rejeitado (reintroduz widget fantasma).

## R-5: Feedback quando não há estações cadastradas

**Finding**: `StationPickerSheet` hoje renderiza a lista vazia silenciosamente
(só o campo "Outra máquina"). Criar estação inline no seletor já é suportado
(`_create`).

**Decision**: Sem mudança no fluxo de criação inline; adicionar apenas um
texto de estado vazio no seletor quando a lista vem vazia ("Nenhuma máquina
cadastrada para este exercício — cadastre abaixo"), dentro do arquivo
existente do seletor.

**Rationale**: Atende FR-09 com o menor diff possível; o item de menu
permanece acessível e o usuário entende o estado.

## R-6: Modo template e modos de persistência

**Finding**: `_showsStationChip` já bloqueia `WorkoutScreenMode.template`;
`_applyStation` usa `updateExerciseExecution`/`updateExerciseLog` conforme o
modo (ramificação existente em `_applyStation` via `TechniqueBlockMapper`).
Nada disso muda.

**Decision**: O gate do item de menu reutiliza exatamente `_showsStationChip`
(renomeado para refletir "exige estação", ex. `_stationGateActive`) — um único
ponto de verdade para elegibilidade.

**Rationale**: Comportamento DEVE permanecer igual (spec); um único gate evita
divergência entre chip e menu.
