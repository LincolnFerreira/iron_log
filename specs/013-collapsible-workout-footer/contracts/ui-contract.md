# UI Contract: Rodapé Colapsável (FooterActions)

Feature: 013-collapsible-workout-footer | Data: 2026-10-08

Contrato de interface entre o rodapé, a tela hospedeira e os testes (sem API
REST). Referências de comportamento: [data-model.md](../data-model.md).

## 1. API pública do `FooterActions` — CONGELADA

Todos os parâmetros atuais permanecem com a mesma semântica e não ganham
parâmetros novos obrigatórios:

```dart
FooterActions({
  VoidCallback? onStartWorkout,   // inalterado
  VoidCallback? onFinishWorkout,  // inalterado
  VoidCallback? onDiscard,        // inalterado
  VoidCallback? onSaveTrain,      // inalterado
  VoidCallback? onMoreOptions,    // inalterado
  String? sessionTitle,
  bool workoutStarted,            // inalterado (regras de transição preservadas)
  bool isLoading,                 // inalterado (loading/disabled dos CTAs)
  bool isManual,
  List<WorkoutExercise> exercises,
})
```

`workout_day_screen.dart` NÃO muda: `FooterActions` segue como
`bottomNavigationBar`.

## 2. Níveis de colapso

| Nível | Conteúdo | Altura alvo |
|-------|----------|-------------|
| `standard` | idêntico ao rodapé atual (handle + header 2 linhas + assistente opcional + CTAs) | atual |
| `peek` | handle + 1 linha compacta (título + resumo inline truncado + botão expand) + CTAs | ~108–124dp |

Meta SC-01: peek libera ≥25% mais área visível da lista vs. padrão em telas
típicas.

## 3. Gesto (FR-03/FR-04/FR-09)

- **Área sensível**: handle + linha de título (hit area vertical ≥48dp).
  `GestureDetector` vertical `translucent` — filhos permanecem tocáveis.
- **Arrastar para baixo** (deslocamento acumulado ≥ limiar ~48px): entra em
  `peek`.
- **Arrastar para cima**: retorna a `standard`.
- **Soltar entre limiares**: snap animado no nível mais próximo (duração
  compatível com animações do produto hoje, ≤1s até encaixe — SC-04).
- A lista de exercícios e o resto do painel NÃO respondem ao arraste.

## 4. Botão expand (FR-05)

| Estado | Ícone | Ação |
|--------|-------|------|
| `standard`, assistente aberto | `expand_less` (atual) | recolhe assistente (hoje) |
| `standard`, assistente recolhido | `expand_more` (atual) | abre assistente (hoje) |
| `peek` | `expand_less` | volta a `standard` (restaura assistente como estava) |

Nenhum novo botão é criado; o existente é reutilizado.

## 5. Preservação de comportamento (FR-06/FR-07/FR-08)

- `_buildActions` reutilizado sem modificação: mesmos callbacks
  (`onStartWorkout`/`onFinishWorkout`/`onDiscard`/`onSaveTrain`), mesmas
  condições de `isLoading`/disabled, mesmas test keys
  (`e2e_start_workout`, `e2e_finish_workout`).
- Transições de `workoutStarted` em `didUpdateWidget`: regras atuais
  preservadas; adicionalmente, false→true traz o painel de `peek` para
  `standard`.
- Troca de exercício focado: re-seed do assistente inalterado; nível de
  colapso NÃO muda.
- Estado de colapso inicial da tela: `standard` (não persiste).

## 6. Test keys (E2E Patrol)

Adicionar em `workout_test_keys.dart`:

- `e2e_footer_handle` — área sensível de arraste (handle + linha de título)
- `e2e_footer_peek` — painel no estado peek (para asserts de presença/ausência)

## 7. Fase 2 — `SessionExercisesSheet` (opcional)

| Aspecto | Contrato |
|---------|----------|
| Snap points | novo ponto inferior `~0.14` (< 0.34); `0.92` mantido |
| Toggle do handle | alterna entre extremos coerentes com os 3 pontos |
| `workoutStarted` / abrir lista | expande a `0.92` como hoje |
| Conteúdo no peek | handle + título; corpo essencial mínimo |
