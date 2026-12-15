# Research: Sugestão de manter ou subir carga por exercício

**Date**: 2026-12-14 | **Plan**: [plan.md](plan.md)

## 1. Sobreposição com o palpite de carga existente (feature 015)

**Decision**: evoluir o `loadIdea` existente (feature 015) em vez de criar uma sugestão paralela. Uma única regra alimenta a lista de exercícios, o gráfico e o treino ao vivo. Decisão confirmada pelo usuário.

**Rationale**: o histórico já mostra a oportunidade de subir carga; a feature nova deve melhorar essa lógica, não duplicá-la.

**Rationale**: `lib/features/exercise_evolution/domain/exercise_evolution.dart` já tem `loadIdea` e `loadIdeaForExercise` (feature 015), que retornam `raise`, `hold` ou `ease` a partir de três pontos com carga estável e queda de reps. A regra nova usa critérios diferentes (contagem de treinos desde a última subida, mínimo de 2 sessões, regra personalizada). Substituir o existente muda o comportamento de uma feature já entregue.

**Alternatives considered**:
- Substituir `loadIdea` pela nova regra: reduz duplicação, mas muda a tela de execução sem pedido explícito.
- Reaproveitar `loadIdea` como regra automática: não cobre "treinos desde a última subida" nem a regra personalizada.

**Risco**: o usuário pode ver duas sugestões diferentes para o mesmo exercício (uma no treino ao vivo, outra na evolução). Precisa de decisão antes da implementação da UI.

## 2. Cálculo de "treinos desde a última subida de carga"

**Decision**: usar a lista de pontos por dia de `evolutionTracks` (um ponto por dia, melhor série do dia). Percorrer do mais recente para o mais antigo, contando pontos até encontrar um ponto com carga menor que o atual.

**Rationale**: `evolutionTracks` já separa por equipamento e unidade (kg e lb não se misturam), e já deduplica por dia. Assim, "treino" equivale a "dia com série de trabalho", o que é coerente com a evolução atual.

**Definição de subida**: uma subida acontece quando a carga do ponto é maior que a carga do ponto anterior por mais de 0,5 kg (mesma tolerância `_sameLoad` já usada em `loadIdea`).

**Alternatives considered**:
- Contar sessões de plano (`sessionId`): não serve, porque um exercício pode aparecer em sessões diferentes e o plano pode mudar.
- Contar por semana: descartado, porque a spec fala em treinos, não em semanas.

## 3. Critério da regra personalizada

**Decision**: a regra personalizada tem dois campos: `minReps` (meta de reps mínima em todas as séries de trabalho do dia) e `workoutsThreshold` (número de treinos consecutivos que precisam atingir a meta com a mesma carga). "Subir carga" quando os últimos `workoutsThreshold` pontos têm carga igual e reps maiores ou iguais a `minReps`.

**Rationale**: resposta do usuário na clarificação (Q3: ambos, meta de reps e número de treinos, por exercício).

**Valores padrão**: `minReps = 10`, `workoutsThreshold = 4` (mesmo valor da regra automática, para coerência). Esses padrões são uma suposição, a validar com o usuário.

**Alternatives considered**: faixa de reps (mínimo e máximo): mais precisa, mas adiciona um campo sem pedido. Fica como evolução.

## 4. Persistência da regra personalizada

**Decision**: tabela Drift `exercise_load_rules` com chave `(exerciseId, sessionId)`, campos `minReps`, `workoutsThreshold`, `version`, `pendingSync`, `syncedAt`. Migração v4 -> v5.

**Rationale**: constituição, princípio I (escrita local antes de rede; campos de sync em toda entidade sincronizável).

**Sincronização**: fora desta entrega (ver Complexity Tracking no plan.md).

**Alternatives considered**: `SharedPreferences` (descartado: sem campos de sync e fora do padrão do projeto).

## 5. Gerenciamento de estado

**Decision**:
- `exerciseLoadRuleProvider(exerciseId)`: `AsyncNotifier` com `@riverpod`, que lê e grava a regra.
- `exerciseLoadGuidanceProvider(sessionId, exerciseId)`: provider derivado com `ref.watch` em `exerciseEvolutionSetsProvider` e `exerciseLoadRuleProvider`, sem duplicar estado.

**Rationale**: constituição, princípio III (`@riverpod`, `AsyncNotifier`, `.family`, estado derivado).

## 6. Desempenho do cálculo

**Decision**: cálculo síncrono e puro, por exercício, executado sobre a lista já carregada em memória.

**Rationale**: o cálculo percorre no máximo alguns milhares de pontos. Não há I/O. Se medir acima de 16 ms em dispositivo real, mover para `compute` (isolate). Este número é uma estimativa, não medida.

## 7. Decisões confirmadas pelo usuário

1. **Duplicidade com 015**: unificar. A regra nova substitui o critério de `loadIdea` e é usada também no treino ao vivo (`loadIdeaForExercise`). Ajustes de cálculo passam a valer nos dois lugares.
2. **Sincronização da regra personalizada**: criar o endpoint no backend (`iron_log_back_end`) nesta feature, com sincronização via `SyncManager`. A violação de Complexity Tracking deixa de existir.

## 8. Call sites de loadIdea

- `loadIdea` e `loadIdeaForExercise` em `lib/features/exercise_evolution/domain/exercise_evolution.dart`. Os dois agora delegam para `loadGuidance`.
- `LoadIdeaMark` em `lib/features/exercise_evolution/presentation/widgets/load_idea_mark.dart` chama `loadIdeaForExercise` e passa a regra personalizada salva.
- Testes em `test/features/exercise_evolution/exercise_evolution_test.dart`.
