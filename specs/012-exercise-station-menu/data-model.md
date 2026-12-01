# Data Model: Menu de Máquina no Card de Exercício

Feature: 012-exercise-station-menu | Data: 2026-10-08

> Nenhuma entidade, tabela ou campo novo. Este documento descreve as entidades
> existentes tocadas pela feature e suas transições de estado visíveis na UI.

## Entidades existentes (somente leitura/uso)

### WorkoutExercise (exercício do treino)

| Campo | Papel na feature |
|-------|------------------|
| `movementId` | Escopo da estação candidata (picker/pré-seleção) |
| `stationId` | Associação opcional com estação; **driver principal de estado da UI** (null ⇒ sem chip + item "Escolher máquina"; não-null ⇒ chip + "Alterar/Remover máquina") |
| `stationNickname` | Texto exibido no chip |
| `equipmentName` | Entrada do gate `stationEquipmentRequiresStation` |

### ExerciseStation (estação)

| Campo | Papel na feature |
|-------|------------------|
| `id` | Valor persistido em `WorkoutExercise.stationId` |
| `nickname` | Label do chip e das listas do seletor |
| `brand` | Subtítulo no seletor |
| escopo de academia | Determina candidatas (via `station_gym_scope`) |

### Gym (academia)

Escopo das estações candidatas: 1 academia ⇒ escopo direto; N ⇒
`gymIdForWorkout()`; 0 ⇒ `includeUnscoped`. Regra inalterada.

## Transições de estado da UI (por card de exercício)

```
                    ┌────────────────────────────────────────────┐
                    │ gate: exige estação && modo != template    │
                    └───────────────┬────────────────────────────┘
                 gate falso         │                    gate verdadeiro
              ┌─────────────────────┴──────────────────────┐
              │ stationId == null                          │ stationId != null
              │  · sem chip na fileira                     │  · chip compacto (nickname)
              │  · menu: "Escolher máquina"                │  · menu: "Alterar máquina"
              │  · pré-seleção: 1x última usada (se houver)│  · menu: "Remover máquina"
              └──────────────┬─────────────────────────────┘
                             │ escolher (menu ou chip) → picker → onStation(id, nickname)
                             ▼
                       stationId != null  ──"Remover máquina" (menu)──▶ stationId == null
```

- Escolher/trocar: persiste via `onStation` → `_applyStation` (caminho atual,
  intocado).
- Limpar: `onStation(null, null)` acionado pelo item de menu (não mais
  long-press).
- Exercício removido: fluxo existente de remoção do card, intocado — remove
  o exercício inteiro (diferente de "Remover máquina").
- Exercício muda de equipamento para tipo sem estação: gate passa a falso ⇒
  chip e itens de menu desaparecem (associação residual permanece nos dados,
  inerte — sem limpeza forçada).

## Contratos inalterados

- `ExerciseQueryKey(movementId, stationId)` — histórico/sugestão.
- Endpoints/DTOs de academia/estação (`training_place`), sync, schema Drift e
  Prisma.
- `StationPickerSheet` API pública (`exerciseId`, `gymId`, `includeUnscoped`,
  retorno `ExerciseStation?`).
