# Data Model: Sugestão de manter ou subir carga por exercício

**Date**: 2026-12-14 | **Plan**: [plan.md](plan.md) | **Research**: [research.md](research.md)

## Entidades existentes (reutilizadas, sem alteração)

### EvolutionPoint
Um ponto por dia, separado por equipamento e unidade.

| Campo | Tipo | Observação |
|-------|------|------------|
| `date` | DateTime | dia civil |
| `weight` | double | melhor carga do dia na linha |
| `reps` | int | reps da melhor série do dia |
| `weightUnit` | String | kg ou lb (normalizado) |

### EvolutionTrack
Linha de gráfico: uma combinação de equipamento e unidade para um exercício em uma sessão.

| Campo | Tipo |
|-------|------|
| `key` | String (`station|unit`) |
| `stationLabel` | String |
| `weightUnit` | String |
| `series` | ExerciseEvolutionSeries (points ordenados por data) |

## Entidades novas

### LoadGuidance (domínio, não persistida)

Resultado do cálculo da sugestão.

| Campo | Tipo | Regras |
|-------|------|--------|
| `kind` | enum `LoadGuidanceKind` | `raise`, `hold`, `none` |
| `ruleSource` | enum `LoadRuleSource` | `automatic`, `custom` |
| `sessionsConsidered` | int | `>= 0`; mostrado na UI (FR-006) |
| `referenceLoad` | double? | carga de referência para o próximo treino; `null` quando `kind == none` |
| `weightUnit` | String | igual à unidade da linha usada |

**Transições**: `none` quando há menos de 2 pontos (FR-005). Com 2 ou mais pontos, `raise` ou `hold` conforme a regra ativa. A regra muda `kind`, mas nunca altera os pontos.

### ExerciseLoadRule (domínio)

Regra personalizada de um exercício.

| Campo | Tipo | Validação |
|-------|------|-----------|
| `exerciseId` | String | obrigatório |
| `sessionId` | String | obrigatório; `sem-sessao` quando o treino não tem sessão |
| `minReps` | int | `1..50`; padrão `10` |
| `workoutsThreshold` | int | `1..10`; padrão `4` |

**Regra de domínio**: `kind = raise` quando os últimos `workoutsThreshold` pontos têm carga igual (tolerância 0,5 kg) e reps `>= minReps`. Caso contrário, `hold`.

### Regra automática (sem entidade)

`kind = raise` quando o número de pontos desde a última subida de carga é `>= 4`. Caso contrário, `hold`. A sugestão só aparece com 2 ou mais pontos.

## Tabela Drift nova

### exercise_load_rules

| Coluna | Tipo Drift | Constraint |
|--------|------------|------------|
| `exercise_id` | text | parte da chave primária |
| `session_id` | text | parte da chave primária; `''` quando sem sessão |
| `min_reps` | integer | `not null`, default 10 |
| `workouts_threshold` | integer | `not null`, default 4 |
| `version` | integer | `not null`, default 1 (incrementa a cada escrita) |
| `pending_sync` | boolean | `not null`, default true |
| `synced_at` | datetime | nullable |

**Chave primária**: `(exercise_id, session_id)`.

**Migração**: schema v4 -> v5. Criação da tabela, sem alteração das tabelas existentes.

**Escrita**: transação Drift de uma única linha (`insertOnConflictUpdate`), incrementando `version` e marcando `pending_sync = true`.

## Relações

- `ExerciseLoadRule` referencia `exerciseId` e `sessionId` de `EvolutionSet`. Não há chave estrangeira no banco, porque o exercício vem do histórico, que é a fonte de verdade.
- Uma regra por par `(exerciseId, sessionId)`. Se o mesmo exercício aparecer em duas sessões, cada uma tem regra própria.
