# Implementation Plan: Menu de Máquina no Card de Exercício

**Branch**: `012-exercise-station-menu` | **Date**: 2026-10-08 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/012-exercise-station-menu/spec.md`

## Summary

Mover a entrada de escolha de máquina/estação do card de exercício para o menu
⋮ (junto de Editar/Remover), exibindo o chip de contexto **apenas** quando já
houver estação selecionada (mostrando o nickname). O seletor
(`StationPickerSheet`), a pré-seleção automática de estação única, a resolução
de academia e a persistência via `onStation`/`_applyStation` permanecem
inalterados. Limpeza da estação passa a ser feita pelo item de menu "Remover
máquina" (fim do long-press). Mudança 100% de UI no Flutter (`workout_day` +
`training_place`), sem backend, sync ou mudança de `ExerciseQueryKey`.

## Technical Context

**Language/Version**: Dart ^3.8, Flutter 3.8+

**Primary Dependencies**: flutter_riverpod (Riverpod 3, `@riverpod`),
flutter_material (PopupMenuButton/BottomSheet)

**Storage**: N/A — reutiliza a persistência existente da associação
(`WorkoutExercise.stationId/stationNickname` via `_applyStation`); nenhum
schema Drift/Prisma é tocado.

**Testing**: flutter_test (widget tests em `test/`), chaves de teste estáveis
quando necessário; Patrol E2E opcional para o fluxo completo.

**Target Platform**: Android/iOS (mobile-first, pt-BR)

**Project Type**: mobile-app (Flutter feature modules `workout_day` e
`training_place`)

**Performance Goals**: rebuild mínimo do card — o chip de estação aparece/some
por mudança de estado do exercício, sem providers novos.

**Constraints**: offline-first preservado (associação de estação continua
local-first); ≤3 toques para escolher pelo menu; sem regressão nos modos
`WorkoutScreenMode` (chip/menu ausentes em `template`).

**Scale/Scope**: ~4 arquivos alterados em `lib/features/` + testes; nenhuma
nova tela, rota ou provider de estado.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Status | Notas |
|-----------|--------|-------|
| I. Offline-first e integridade de dados | ✅ PASS | Nenhuma escrita nova: `onStation`/`_applyStation` e `touchStation` reutilizados como estão. Sem alteração de schema/sync. |
| II. Arquitetura por feature | ✅ PASS | Alterações confinadas a `training_place/presentation` (chip + helper do picker) e `workout_day/presentation/organisms/exercise_card.dart`. Sem novas camadas. |
| III. Estado com Riverpod | ✅ PASS | Nenhum provider novo de estado; UI continua `ref.watch` apenas em `workoutScreenModeProvider` (leitura de estado existente) e `ref.read` em repositório (padrão atual do chip). Sem `StateNotifier`. |
| IV. Infraestrutura core | ✅ PASS | Sem novos endpoints; sem duplicação de `endpoints.dart`; strings pt-BR inline (padrão atual). |
| V. Escopo de produto | ✅ PASS | Ajuste de registro fino existente (associação exercício→estação da 011); sem expansão de domínio. |
| VI. Testes e qualidade | ✅ PASS | Widget tests para visibilidade de chip/itens de menu e ação de limpar; `station_equipment_gate_test.dart` permanece verde. |

**Conclusão**: sem violações — sem necessidade de Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/012-exercise-station-menu/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output (contrato de UI/widgets)
│   └── ui-contract.md
└── tasks.md             # Phase 2 output (/speckit-tasks — NÃO criado aqui)
```

### Source Code (repository root)

```text
lib/features/training_place/
├── domain/
│   ├── station_equipment_gate.dart        # (inalterado) regra maquina/cabo/smith
│   └── station_gym_scope.dart             # (NOVO) resolve academia do treino (extração da lógica duplicada do chip)
├── presentation/
│   ├── widgets/
│   │   ├── station_picker_sheet.dart      # (inalterado) seletor + nova função top-level openStationPicker
│   │   └── station_context_chip.dart      # (MODIFICADO) chip somente com estação selecionada; sem CTA/long-press
│   └── training_place_providers.dart      # (inalterado)

lib/features/workout_day/presentation/organisms/
└── exercise_card.dart                     # (MODIFICADO) menu ⋮ com itens de máquina; chip condicionado a stationId != null

test/features/training_place/
├── station_equipment_gate_test.dart       # (inalterado, continua passando)
├── station_gym_scope_test.dart            # (NOVO) resolução de academia: 1 / N / 0
└── station_context_chip_test.dart         # (NOVO) chip só com seleção; tap abre picker

test/features/workout_day/
└── exercise_card_station_menu_test.dart   # (NOVO) itens do menu por estado; limpar via menu; modo template
```

**Structure Decision**: Sem novas features/telas — mudança cirúrgica em dois
módulos existentes (`training_place`, `workout_day`). A lógica de resolução de
academia (hoje duplicada em `_preselect` e `_open` do chip) é extraída para
`station_gym_scope.dart` e reutilizada pelo menu do card e pelo chip, evitando
uma terceira cópia quando o item de menu abrir o picker.

## Design Notes (decisões-chave)

1. **Chip somente-selecionado**: `StationContextChip` deixa de ter o estado
   "Escolher máquina" — renderiza apenas quando `exercise.stationId != null`,
   com o nickname; `onTap` abre o picker; `onLongPress` removido.
2. **Menu do card**: `PopupMenuButton` recebe itens condicionais
   (gate `stationEquipmentRequiresStation` + modo ≠ `template`):
   `Escolher máquina`/`Alterar máquina` (por estado) e `Remover máquina`
   (somente com seleção). Ordem: Editar → máquinas → Remover (alinhamento
   Prompt 1).
3. **Abertura do picker unificada**: função top-level `openStationPicker(...)`
   ao lado de `StationPickerSheet` encapsula resolução de academia +
   `showModalBottomSheet` + `touchStation` + callback `onStation`; usada pelo
   chip e pelo item de menu.
4. **Pré-seleção preservada**: a lógica de `_preselect` (associação automática
   da candidata mais recentemente usada) migra do `initState` do chip para o
   card/helper: quando o gate passa e `stationId == null`, o card dispara a
   pré-seleção uma única vez (post-frame) — sem montar nenhum chip "vazio".
   Decisão do produto: com múltiplas candidatas, a última usada é aplicada
   (sem regressão do auto-select).
5. **`ExerciseQueryKey` e contratos de sugestão/histórico**: intocados — o
   histórico/sugestão continuam usando `ExerciseQueryKey(movementId,
   stationId)`.

## Complexity Tracking

> Não aplicável — nenhuma violação de constituição.
