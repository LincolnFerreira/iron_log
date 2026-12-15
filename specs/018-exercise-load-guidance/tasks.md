# Tasks: Sugestão de manter ou subir carga por exercício

**Input**: Design documents from `specs/018-exercise-load-guidance/`
**Prerequisites**: plan.md (obrigatório), spec.md (obrigatório), research.md, data-model.md, contracts/, quickstart.md

**Repositórios**: `iron_log` (Flutter, este repositório) e `iron_log_back_end` (NestJS + Prisma). Caminhos de backend começam com `iron_log_back_end/`.

**Organização**: tarefas agrupadas por user story para implementação e teste independentes.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: pode rodar em paralelo (arquivos diferentes, sem dependência de tarefa incompleta)
- **[Story]**: US1, US2 (apenas nas fases de user story)

## Path Conventions

- App: `lib/features/exercise_evolution/`, `lib/core/`, `test/features/exercise_evolution/`
- Backend: `iron_log_back_end/prisma/`, `iron_log_back_end/src/exercise-load-rule/`

---

## Phase 1: Setup

**Purpose**: confirmar o ponto de partida antes de mudar código

- [X] T001 Confirmar que a branch `018-exercise-load-guidance` existe em ambos os repositórios (criar a partir da `main` se não existir)
- [X] T002 Rodar `flutter test test/features/exercise_evolution` e registrar a linha de base de testes passando em `specs/018-exercise-load-guidance/checklists/baseline.md`
- [X] T003 [P] Localizar todos os usos de `loadIdea` e `loadIdeaForExercise` com `rg "loadIdea" lib/` e listar em `specs/018-exercise-load-guidance/research.md` (seção 8, Call sites)

---

## Phase 2: Foundational (bloqueia todas as user stories)

**Purpose**: núcleo de cálculo unificado e persistência da regra, usados por US1 e US2

**CRITICAL**: nenhuma user story começa antes desta fase.

- [X] T004 Criar `lib/features/exercise_evolution/domain/load_guidance.dart` com `LoadGuidanceKind` (`raise`, `hold`, `none`), `LoadRuleSource` (`automatic`, `custom`) e a classe `LoadGuidance` (campos conforme data-model.md)
- [X] T005 Implementar em `lib/features/exercise_evolution/domain/load_guidance.dart` a função `loadGuidance(points, rule)` com a regra automática (4 treinos desde a última subida, mínimo 2 pontos) e a tolerância de 0,5 kg
- [X] T006 Substituir o critério interno de `loadIdea` em `lib/features/exercise_evolution/domain/exercise_evolution.dart` para chamar `loadGuidance`, mantendo a assinatura pública usada por `loadIdeaForExercise`
- [X] T007 [P] Criar `lib/features/exercise_evolution/domain/exercise_load_rule.dart` com a entidade `ExerciseLoadRule` (`exerciseId`, `sessionId`, `minReps`, `workoutsThreshold`) e validação de limites (1..50 e 1..10)
- [X] T008 [P] Criar `lib/core/database/exercise_load_rules_table.dart` com a tabela Drift `exercise_load_rules` (chave `(exercise_id, session_id)`, `version`, `pending_sync`, `synced_at`)
- [X] T009 Registrar a tabela e migrar o schema de v4 para v5 em `lib/core/database/app_database.dart`, e rodar `dart run build_runner build --delete-conflicting-outputs`
- [X] T010 [P] Criar `iron_log_back_end/prisma/schema.prisma` com o model `ExerciseLoadRule` (`userId`, `exerciseId`, `sessionId`, `minReps`, `workoutsThreshold`, `version`, `updatedAt`) e gerar a migration com `npx prisma migrate dev --name exercise_load_rule`
- [X] T011 Criar `lib/features/exercise_evolution/data/datasources/exercise_load_rule_local_datasource.dart` com leitura e escrita via Drift (transação de uma linha, `version + 1`, `pending_sync = true`)
- [X] T012 Criar `lib/features/exercise_evolution/data/repositories/exercise_load_rule_repository_impl.dart` e o provider abstrato de repositório que falha se não for sobrescrito, com override em `main.dart` (padrão `*ProvidersOverrides`)
- [X] T013 [P] Adicionar o endpoint da regra em `lib/core/api/api_endpoints.dart` (sem duplicar entradas existentes)
- [X] T014 Registrar a regra no `SyncManager` em `lib/core/sync/sync_manager.dart` para envio de `pending_sync` ao backend
- [X] T015 [P] Criar o módulo `iron_log_back_end/src/exercise-load-rule/` com controller, service e DTOs (`GET` e `PUT` por `exerciseId` e `sessionId`, autenticados pelo usuário do token)
- [X] T016 [P] Escrever `test/features/exercise_evolution/domain/load_guidance_test.dart` cobrindo: 0 pontos, 1 ponto (`none`), 2 pontos, 4 treinos sem subida (`raise`), tolerância de 0,5 kg, e separação kg/lb

**Checkpoint**: domínio, persistência local e endpoint prontos. US1 e US2 podem começar.

---

## Phase 3: User Story 1 - Ver sugestão de carga por exercício (Priority: P1) MVP

**Goal**: mostrar "Subir carga" ou "Manter carga" na lista de exercícios e no resumo do gráfico

**Independent Test**: abrir a lista de exercícios de uma sessão com histórico e verificar o chip correto (quickstart.md, cenários 1 a 3)

### Implementação

- [X] T017 [US1] Criar `lib/features/exercise_evolution/presentation/providers/exercise_load_guidance_provider.dart` com `@riverpod` e `.family` por `(sessionId, exerciseId)`, usando `ref.watch` em `exerciseEvolutionSetsProvider` e na regra
- [X] T018 [P] [US1] Criar `lib/features/exercise_evolution/presentation/widgets/load_guidance_chip.dart` com os textos "Subir carga" e "Manter carga" e a linha de origem (contrato, seção Lista)
- [X] T019 [US1] Adicionar o chip ao `_EvolutionTile` da lista de exercícios em `lib/features/exercise_evolution/presentation/pages/exercise_evolution_page.dart` (`ExerciseEvolutionExercisesPage`), sem chip quando `kind == none`
- [X] T020 [P] [US1] Criar `lib/features/exercise_evolution/presentation/widgets/load_guidance_card.dart` com carga de referência, sessões consideradas e regra ativa (contrato, seção Gráfico)
- [X] T021 [US1] Inserir o `LoadGuidanceCard` entre `_Summary` e o gráfico em `ExerciseEvolutionChartPage` em `exercise_evolution_page.dart`
- [X] T022 [US1] Atualizar o palpite do treino ao vivo, que usa `loadIdeaForExercise`, para a nova regra, nos arquivos identificados em T003 (sem mudar start, finish nem outbox de `workout_day`)
- [X] T023 [US1] Adicionar as chaves `e2e_load_guidance_chip` e `e2e_load_guidance_card` nos widgets correspondentes
- [X] T041 [P] [US1] Implementar em `load_guidance_chip.dart` o fade-in com escala (300 ms, uma vez) para "Subir carga", cores conforme contrato, e desativar a animação com `MediaQuery.disableAnimations` (FR-011)

### Testes da US1

- [X] T024 [P] [US1] Escrever `test/features/exercise_evolution/presentation/load_guidance_widget_test.dart`: chip aparece na lista, some com histórico de 1 sessão, card aparece no gráfico

**Checkpoint**: US1 funcional e testável sozinha (MVP).

---

## Phase 4: User Story 2 - Entender o motivo da sugestão (Priority: P2)

**Goal**: mostrar quantas sessões foram consideradas e qual regra está ativa

**Independent Test**: abrir a tela de gráfico de um exercício com sugestão e confirmar a frase de motivo (quickstart.md, cenário 2)

- [X] T025 [US2] Incluir `sessionsConsidered` no texto do chip e no card em `load_guidance_chip.dart` e `load_guidance_card.dart`, com a frase "Considerando os últimos N treinos"
- [X] T026 [US2] Incluir a linha "Regra automática" ou "Regra personalizada: M reps em N treinos" no `LoadGuidanceCard`, conforme FR-007a
- [X] T027 [P] [US2] Ajustar a mensagem de histórico insuficiente no card: "Ainda não há treinos suficientes para sugerir carga (mínimo 2)"

### Testes da US2

- [X] T028 [P] [US2] Adicionar em `load_guidance_widget_test.dart` o caso de texto de motivo com N sessões e a linha de regra ativa

**Checkpoint**: US1 e US2 funcionam de forma independente.

---

## Phase 5: Regra personalizada (configuração pelo usuário)

**Goal**: o usuário ajusta meta de reps e número de treinos por exercício, com valores padrão já preenchidos

**Independent Test**: salvar uma regra e ver a sugestão mudar conforme ela (quickstart.md, cenário 4). Observação: esta fase cobre FR-007 e FR-007a, mas ainda não há User Story própria no spec.md. Ver nota abaixo.

- [X] T029 Criar `lib/features/exercise_evolution/presentation/providers/exercise_load_rule_provider.dart` como `AsyncNotifier` com `@riverpod` para ler e salvar a regra por exercício, com `AsyncValue.guard`
- [X] T030 [P] Criar `lib/features/exercise_evolution/presentation/widgets/load_rule_sheet.dart` com steppers (meta de reps 1..50, padrão 10; treinos 1..10, padrão 4), botão "Salvar" e "Voltar à automática" com confirmação
- [X] T031 Adicionar o botão "Configurar regra" ao `LoadGuidanceCard` e abrir `LoadRuleSheet` em `load_guidance_card.dart`
- [X] T032 Usar `ref.listen` para fechar a folha e mostrar `AppSnackbar` de sucesso ou erro em `load_rule_sheet.dart` (mensagem amigável via `HttpErrorHandler.getUserFriendlyMessage()`)
- [X] T033 Fazer `loadGuidance` receber a regra personalizada quando existir, em `lib/features/exercise_evolution/domain/load_guidance.dart`, usando `minReps` e `workoutsThreshold`
- [X] T034 [P] Escrever `test/features/exercise_evolution/domain/load_guidance_custom_rule_test.dart` cobrindo regra personalizada atingida, não atingida e voltar à automática

---

## Phase 6: Polish & Cross-Cutting Concerns

- [X] T035 Rodar `flutter analyze` e corrigir avisos introduzidos pela feature
- [X] T036 [P] Validar o cenário offline do quickstart.md (cenário 5): salvar regra sem rede e conferir `pending_sync`
- [X] T037 [P] Validar o cenário "kg e lb não se misturam" (quickstart.md, cenário 6)
- [X] T038 Rodar `npm test` em `iron_log_back_end` para o módulo `exercise-load-rule`
- [X] T039 Atualizar a linha de baseline em `checklists/baseline.md` com o resultado final de testes
- [X] T040 Executar os cenários do quickstart.md de ponta a ponta e registrar o resultado (coberto por testes automáticos; sem passagem no aparelho, ver quickstart.md)

---

## Dependencies & Execution Order

- **Setup (Fase 1)**: sem dependências.
- **Foundational (Fase 2)**: depende de Setup. Bloqueia US1, US2 e a fase de regra personalizada.
- **US1 (Fase 3)**: depende de Foundational. É o MVP.
- **US2 (Fase 4)**: depende de US1 (usa o chip e o card).
- **Regra personalizada (Fase 5)**: depende de Foundational (usa o repositório e a entidade) e de US1 (usa o card).
- **Polish (Fase 6)**: depende das fases anteriores.

### Paralelismo

- Dentro da Fase 2: T007, T008, T010, T013, T015 e T016 mexem em arquivos diferentes.
- Dentro da US1: T018 e T020 em paralelo.
- Frontend e backend podem avançar em paralelo após T007 e T010.

## Implementation Strategy

### MVP (apenas US1)

1. Fase 1 e Fase 2.
2. Fase 3 (US1).
3. Validar com quickstart.md, cenários 1 a 3.

### Entrega incremental

1. MVP (US1).
2. US2 (motivo e regra ativa).
3. Regra personalizada.
4. Polish.

---

## Nota sobre o spec

A configuração da regra personalizada (FR-007 e FR-007a) não tem User Story própria em `spec.md`. A Fase 5 foi criada para cobrir isso. Antes de implementar, recomendo adicionar uma "User Story 3 - Configurar a regra de carga (P3)" ao spec, para manter o rastreamento entre spec e tasks.
