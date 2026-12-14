# Contrato de UI: sugestão de carga

**Date**: 2026-12-14 | **Plan**: [../plan.md](../plan.md)

Este contrato descreve o que a UI mostra. Não é uma API HTTP: nenhuma rota de backend é criada nesta entrega.

## Lista de exercícios da sessão

Rota: `/history/evolution/:sessionId` (tela `ExerciseEvolutionExercisesPage`).

Cada item (`_EvolutionTile`) mostra:

| Elemento | Quando aparece | Texto |
|----------|----------------|-------|
| Subtítulo existente | Sempre | `dd/mm · carga × reps · tendência` (inalterado) |
| Chip de sugestão | Quando `kind != none` | `Subir carga` ou `Manter carga` |
| Linha de origem | Junto com o chip | `Automática · N treinos` ou `Personalizada · N treinos` |

Sem chip quando `kind == none` (FR-005).

### Cores e animação (FR-011)

| Sugestão | Cor | Animação |
|----------|-----|----------|
| `Subir carga` | Destaque positivo do tema (`AppColors`, sem nova cor fixa) | Fade-in com leve escala (de 0,96 para 1,0), 300 ms, uma vez ao aparecer |
| `Manter carga` | Neutra (superfície do tema) | Nenhuma |

Regras:

- A animação não se repete em rebuilds nem ao rolar a lista.
- Com `MediaQuery.disableAnimations` ativo, o chip aparece sem animação.
- Texto do chip mantém contraste mínimo de 4.5:1 sobre a cor de fundo.

## Tela de gráfico do exercício

Rota: `/history/evolution/:sessionId/:exerciseId` (tela `ExerciseEvolutionChartPage`).

Novo `LoadGuidanceCard`, posicionado entre `_Summary` e o gráfico:

| Campo | Texto |
|-------|-------|
| Sugestão | `Subir carga para X kg` ou `Manter X kg` |
| Motivo (FR-006) | `Considerando os últimos N treinos` |
| Regra ativa (FR-007a) | `Regra automática` ou `Regra personalizada: M reps em N treinos` |
| Ação | Botão `Configurar regra` que abre `LoadRuleSheet` |

## Folha de configuração da regra (`LoadRuleSheet`)

Aberta pelo botão `Configurar regra`. Campos:

| Campo | Controle | Padrão | Limites |
|-------|----------|--------|---------|
| Meta de reps mínima | stepper (-1 / +1) | 10 | 1 a 50 |
| Número de treinos | stepper (-1 / +1) | 4 | 1 a 10 |

Ações:

- `Salvar`: grava a regra. Em sucesso, fecha a folha e mostra `AppSnackbar` de sucesso.
- `Voltar à automática`: remove a regra personalizada do exercício. Confirmação antes.
- Erro ao salvar: `AppSnackbar` de erro com `HttpErrorHandler.getUserFriendlyMessage()` quando a origem for de rede, ou mensagem genérica quando for do banco local.

## Estados

| Estado | Comportamento |
|--------|---------------|
| Carregando histórico | Skeleton já existente (`_SessionSkeleton`) |
| Erro ao carregar | `_Message` já existente, com "Tentar novamente" |
| Regra sendo salva | Botão `Salvar` desabilitado com indicador de progresso |
| Histórico insuficiente | Sem card de sugestão; o card mostra "Ainda não há treinos suficientes para sugerir carga (mínimo 2)" |

## Chaves estáveis (testes)

- `e2e_load_guidance_chip`
- `e2e_load_guidance_card`
- `e2e_load_rule_save`
