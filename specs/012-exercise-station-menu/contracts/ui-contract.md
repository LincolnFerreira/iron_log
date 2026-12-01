# UI Contract: Entrada de Máquina no ExerciseCard

Feature: 012-exercise-station-menu | Data: 2026-10-08

Contrato de interface entre os componentes de UI envolvidos (sem API REST).

## 1. `openStationPicker` (training_place/presentation)

Nova função top-level ao lado de `StationPickerSheet` — única via de abertura
do seletor (usada pelo chip e pelo menu do card):

```dart
Future<void> openStationPicker({
  required BuildContext context,
  required WidgetRef ref,
  required String exerciseId,
  required void Function(String? stationId, String? stationNickname) onStation,
});
```

Comportamento (idêntico ao `_open` atual do chip):

1. Resolve escopo de academia via `stationGymScope(ref.read(trainingPlaceRepositoryProvider))`
   → `(gymId, includeUnscoped)`.
2. `showModalBottomSheet<ExerciseStation?>` com `StationPickerSheet`.
3. Se resultado não-nulo: `touchStation(id)` e `onStation(id, nickname)`.
4. Se nulo (dismiss): no-op.

## 2. `stationGymScope` (training_place/domain)

```dart
Future<({String? gymId, bool includeUnscoped})> stationGymScope(
  TrainingPlaceRepository repo,
);
```

| Academias | gymId | includeUnscoped |
|-----------|-------|-----------------|
| 1 | `gyms.first.id` | true |
| >1 | `await repo.gymIdForWorkout()` | false |
| 0 | null | true |

## 3. `StationContextChip` (training_place/presentation/widgets)

Pré-condição do contrato: renderizado **somente** com `exercise.stationId != null`.

| Aspecto | Contrato |
|---------|----------|
| Label | `exercise.stationNickname` (fallback "Máquina" se nickname nulo) |
| `onTap` | Abre o seletor via `openStationPicker` (troca) |
| `onLongPress` | **Removido** |
| Removido do contrato | Estado/label "Escolher máquina" |

API pública mantida: `exercise` + `onStation` (mesmos parâmetros de hoje).

## 4. ExerciseCard — menu ⋮ e fileira de chips

### Gate único (elegibilidade de máquina)

`stationGate(ref)` = `workoutScreenModeProvider` != `WorkoutScreenMode.template`
&& `stationEquipmentRequiresStation(exercise.equipmentName)`.

(Refatoração de nome de `_showsStationChip`; semântica idêntica.)

### Fileira de chips

| Estado | Conteúdo |
|--------|----------|
| `stationId == null` | Histórico + sugestão IA — **sem** chip de máquina |
| `stationId != null` | Histórico + `StationContextChip` (nickname) + sugestão IA |

### Itens do menu ⋮ (ordem fixa)

| # | Item | Condição | Ação |
|---|------|----------|------|
| 1 | Editar | sempre | `_showEditOptions()` (atual) |
| 2 | Escolher máquina | gate && `stationId == null` | `openStationPicker` |
| 2' | Alterar máquina | gate && `stationId != null` | `openStationPicker` |
| 3 | Remover máquina | gate && `stationId != null` | `onStation(null, null)` |
| 4 | Remover | `sessionId != null` (atual) | `_showRemoveConfirmation()` (atual) |

### `_handleMenuAction` — novos valores

- `'choose_station'` → `openStationPicker(...)` (mesmo handler para "Alterar").
- `'clear_station'` → `_applyStation(null, null)`.

### Pré-seleção

Quando gate ativo && `stationId == null` && pré-seleção ainda não executada
para o card: pós-frame, busca estação única candidata (mesma lógica atual do
chip, via `station_gym_scope` + `listStations(limit: 1)`) e aplica
`onStation(id, nickname)`. Executa no máximo uma vez por card.

## 5. Contadores de toques (critério SC-02/SC-03)

| Ação | Toques |
|------|--------|
| Escolher pelo menu (sem pré-seleção) | 3 (⋮ → item → estação) |
| Com pré-seleção aplicável | 0 |
| Trocar via chip | 2 (chip → estação) |
| Limpar via menu | 2 (⋮ → Remover máquina) |

## 6. Test keys (E2E Patrol)

Adicionar chaves estáveis nos novos pontos de interação, prefixo existente
respeitado:

- Menu item: `e2e_menu_choose_station` / `e2e_menu_clear_station`
- Chip com seleção: `e2e_station_chip`
