# Data Model: Evolução do exercício

Modelo de leitura. Nada é persistido.

## Serie de entrada

Campos lidos de cada série do treino:

| Campo | Origem | Regra |
|-------|--------|--------|
| exerciseId | `series[].sessionExercise.exercise.id` ou `series[].exercise.id` | Obrigatório para agrupar |
| exerciseName | nome do exercício | Rótulo da lista |
| startedAt | treino | Vira dia civil no fuso local (`ano-mês-dia`) |
| weight | série | Número. Série sem peso numérico entra como 0 |
| reps | série | Inteiro |
| label | série | `Warm-up` e `Feeder` são excluídos. `Top Set`, `Back-Off`, vazio e qualquer outro rótulo contam |
| weightUnit | série | `kg`, `lbs` ou `placa`. Vazio vira `kg` |

## Ponto de evolução

Um por exercício, dia civil e unidade.

| Campo | Regra |
|-------|--------|
| date | Dia civil |
| weight | Maior carga de trabalho daquele dia e unidade |
| reps | Repetições da série vencedora. Empate de carga: mais repetições |
| weightUnit | Unidade da série vencedora |
| exerciseId / exerciseName | Identidade do exercício |

## Série exibida

Para o exercício escolhido:

- Agrupa os pontos pela unidade.
- A unidade com mais pontos é a exibida. Empate de contagem: ordem estável `kg`, `lbs`, `placa`.
- `ignoredDays` = pontos das outras unidades.
- `points` em ordem cronológica crescente.

## Resumo

| Campo | Cálculo |
|-------|---------|
| bestWeight | máximo de `weight` nos pontos exibidos |
| weightDelta | último `weight` − primeiro `weight` |
| repsDelta | último `reps` − primeiro `reps` |
| lastDate | data do último ponto |
| lastReps / lastWeight | valores do último ponto |

## Validação

- Lista de exercícios: ids distintos, nome alfabético ignorando maiúsculas.
- Sem ponto de trabalho: resumo vazio e a tela mostra o estado vazio.
