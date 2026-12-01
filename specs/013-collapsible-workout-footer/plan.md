# Implementation Plan: Rodapé da Sessão de Treino Colapsável

**Branch**: `013-collapsible-workout-footer` | **Date**: 2026-10-08 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/013-collapsible-workout-footer/spec.md`

## Summary

Adicionar dois níveis de altura ao rodapé fixo da tela do treino
(`FooterActions`): "padrão" (idêntico ao atual) e "mínimo/peek" (handle +
título/resumo em uma linha + CTAs principais; assistente de cargas oculto),
acessíveis por gesto vertical de arraste na área superior do painel, com
coerência total com o botão expand existente. Nenhum fluxo funcional muda —
callbacks, condições de loading/disabled, lógica `workoutStarted` e expansão
automática ao iniciar treino permanecem intactos. A sheet modal da sessão
(`SessionExercisesSheet`) é **Fase 2 opcional**: apenas um novo snap inferior
menor que o mínimo atual, mantendo snap superior e regra de expand.

## Technical Context

**Language/Version**: Dart ^3.8, Flutter 3.8+

**Primary Dependencies**: flutter_riverpod (Riverpod 3), Flutter Material
(GestureDetector vertical drag, AnimatedSize/AnimatedSwitcher — sem pacotes
novos)

**Storage**: N/A — estado de colapso é efêmero de apresentação (não persiste).

**Testing**: flutter_test (widget tests em `test/`, chaves `e2e_*` via
`WorkoutTestKeys`).

**Target Platform**: Android/iOS (mobile-first, pt-BR)

**Project Type**: mobile-app (feature `workout_day`, presentation apenas)

**Performance Goals**: transição padrão↔peek animada (≤1s do soltar o dedo
até encaixe); zero rebuilds extras da lista durante o gesto.

**Constraints**: rodapé vive em `bottomNavigationBar` (`workout_day_screen.dart`)
— a solução não pode mudar o mecanismo de layout da tela; comportamento
funcional atual é congelado (FR-08); offline-first não é tocado.

**Scale/Scope**: Fase 1 = 2 arquivos alterados + 1 suite de testes nova;
Fase 2 = 1 arquivo + testes (opcional). Nenhuma nova tela, rota, provider de
estado global ou dependência.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Status | Notas |
|-----------|--------|-------|
| I. Offline-first e integridade de dados | ✅ PASS | Nenhuma escrita de dados; estado de colapso é local de UI, efêmero. |
| II. Arquitetura por feature | ✅ PASS | Mudança confinada a `workout_day/presentation` (`FooterActions` + tela não muda mecanismo de `bottomNavigationBar`). Sem novas camadas. |
| III. Estado com Riverpod | ✅ PASS | Nenhum provider novo; nível de colapso é estado local do widget (`setState`), como já é `_suggestionsMinimized` hoje. Sem `StateNotifier`. |
| IV. Infraestrutura core | ✅ PASS | Sem endpoints, sem componentes core novos; strings pt-BR inline. |
| V. Escopo de produto | ✅ PASS | Refinamento de UI de execução existente; sem expansão de domínio. |
| VI. Testes e qualidade | ✅ PASS | Widget tests com gesto simulado (drag) e asserts de callbacks; suites existentes do `workout_day` devem continuar verdes (SC-03). |

**Conclusão**: sem violações — sem necessidade de Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/013-collapsible-workout-footer/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output (máquina de estados de apresentação)
├── quickstart.md        # Phase 1 output
├── contracts/           # Phase 1 output (contrato de UI)
│   └── ui-contract.md
└── tasks.md             # Phase 2 output (/speckit-tasks — NÃO criado aqui)
```

### Source Code (repository root)

```text
lib/features/workout_day/presentation/
├── organisms/
│   └── footer_actions.dart            # (MODIFICADO, Fase 1) níveis padrão/peek + gesto de arraste na área superior
├── components/organisms/
│   └── session_exercises_sheet.dart   # (MODIFICADO, Fase 2 opcional) snap peek extra
└── workout_test_keys.dart             # (MODIFICADO) chaves e2e do handle/peek

test/features/workout_day/
└── footer_actions_collapse_test.dart  # (NOVO, Fase 1) gesto, estados, coerência do expand, callbacks preservados
```

**Structure Decision**: Mudança cirúrgica de apresentação em um organismo
existente. A tela (`workout_day_screen.dart`) NÃO muda: `FooterActions`
continua sendo o mesmo widget em `bottomNavigationBar`, com a mesma API
pública de callbacks — a colapsabilidade é interna ao painel.

## Design Notes (decisões-chave)

1. **Mecanismo de colapso**: máquina de estados local com dois níveis
   (`standard`, `peek`) + transição animada (`AnimatedSize`/`AnimatedSwitcher`).
   O arraste é baseado em limiar (threshold) na área superior — gesto arrasta,
   ao soltar decide o nível mais próximo e anima o encaixe. Não é
   `DraggableScrollableSheet` (incompatível com `bottomNavigationBar` e
   invasivo demais).
2. **Peek** = handle + linha única compacta de título/resumo + `_buildActions`
   atual. Assistente completo oculto. O resumo secundário (N exercícios • ~min)
   entra inline truncado na mesma linha quando couber (flexível no plano,
   desde que SC-01 ≥25% seja atingido).
3. **`_suggestionsMinimized` permanece como está** (estado ortogonal do
   assistente dentro do nível padrão); o novo nível de colapso não o duplica —
   ao sair do peek, restaura o estado de assistente que o usuário tinha.
4. **Botão expand**: no peek, o botão (mesma posição, à direita da linha de
   título) volta ao padrão; ícone coerente com o estado resultante.
5. **`workoutStarted`**: transição false→true segue hoje (assistente abre) e
   adicionalmente traz o painel de peek→padrão (FR-07). A animação existente
   ao passar `workoutStarted` não é alterada.
6. **Gesto**: apenas `GestureDetector` vertical na área do handle + linha de
   título (hit area ampliada, ~48dp). A lista e o restante do painel não
   participam (FR-09). Callbacks dos CTAs intocados (FR-06/08).
7. **Fase 2 (opcional)**: na sheet, novo snap `~0.14` (< 0.34) adicionado a
   `snapSizes`/`minChildSize`, mantendo `_sheetMax` e a regra de expand ao
   iniciar treino; toggle do handle ajustado para os 3 níveis.

## Complexity Tracking

> Não aplicável — nenhuma violação de constituição.
