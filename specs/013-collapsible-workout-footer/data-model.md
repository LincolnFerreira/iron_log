# Data Model: Rodapé da Sessão de Treino Colapsável

Feature: 013-collapsible-workout-footer | Data: 2026-10-08

> Nenhuma entidade de dados, tabela ou campo novo. Este documento descreve a
> **máquina de estados de apresentação** do rodapé.

## Entidade de apresentação: Estado visual do rodapé

Estado local do widget (efêmero, não persistido, sem provider global).

| Campo | Tipo | Papel |
|-------|------|-------|
| nível de colapso | enum (`standard` \| `peek`) | Novo — qual altura o painel tem |
| assistente recolhido | bool (`_suggestionsMinimized` existente) | Inalterado — toggle do assistente dentro do nível `standard` |

## Transições

```
                    ┌──────────────────────────────────────────────┐
                    │          Nível: STANDARD (atual)             │
                    │  handle + header + assistente + CTAs         │
                    └──────┬───────────────────────┬───────────────┘
        arraste p/ baixo   │                       │  arraste p/ cima ou tap handle
        (≥ limiar)         ▼                       ▼  ou botão expand
                    ┌──────────────────────────────────────────────┐
                    │           Nível: PEEK (novo)                 │
                    │  handle + linha título/resumo + CTAs         │
                    │  (assistente oculto)                         │
                    └──────────────────────────────────────────────┘

Regras de transição (preservação de comportamento):
- workoutStarted false→true: assistente abre (regra atual) + peek→standard
  (FR-07). Regra true→false inalterada.
- Troca de exercício focado: re-seed do assistente como hoje; nível NÃO muda.
- Arraste solto entre limiares: snap animado no nível mais próximo.
- Em qualquer momento, exatamente 1 nível ativo (SC-05).
```

## Conteúdo por nível

| Componente do rodapé | Standard (hoje) | Peek (novo) |
|----------------------|-----------------|-------------|
| Handle | visível | visível (área de arraste) |
| Título da sessão | visível (2 linhas: título + resumo) | visível em 1 linha compacta (resumo inline truncado) |
| Botão expand | visível (toggle assistente) | visível (ação = voltar ao padrão) |
| Assistente de cargas | visível se `!_suggestionsMinimized` | **oculto** |
| CTAs (`_buildActions`) | visíveis | **visíveis — idênticos** |

## Momento do treino × CTAs no peek (regras atuais, inalteradas)

| Momento | CTAs exibidos |
|---------|---------------|
| Pré-início (ao vivo) | Salvar rascunho · **Iniciar treino** · Mais opções |
| Execução ao vivo | **Finalizar Treino** · Descartar |
| Manual/retroativo | **Salvar Treino** |
| Ediçao de histórico | **Finalizar Treino** · Descardar (idem execução) |

## Entidades existentes (somente leitura — intocadas)

- `WorkoutExercise` (lista do rodapé), `WorkoutFooterFocus` (foco do
  assistente), `ExerciseQueryKey` (sugestão/histórico), providers de treino.
- `SessionExercisesSheet`: `DraggableScrollableSheet` (Fase 2 apenas
  constantes de snap; sem entidades novas).
