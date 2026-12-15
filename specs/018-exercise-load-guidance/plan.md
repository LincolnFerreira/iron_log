# Implementation Plan: Sugestão de manter ou subir carga por exercício

**Branch**: `018-exercise-load-guidance` (não criada: hook `before_specify` não executado) | **Date**: 2026-12-14 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/018-exercise-load-guidance/spec.md`

## Summary

Mostrar, na lista de exercícios da sessão e na tela de gráfico do exercício, uma sugestão "Subir carga" ou "Manter carga" com a regra ativa (automática ou personalizada) e o número de sessões consideradas.

Abordagem técnica:

- Regra automática: sugerir subir quando o exercício tem 4 ou mais treinos desde a última subida de carga, com mínimo de 2 sessões para exibir qualquer sugestão.
- Regra personalizada por exercício: meta de reps mínima e número de treinos (`workoutsThreshold`), com valores padrão já preenchidos e ajuste rápido.
- Cálculo puro em `domain/`, sem Flutter e sem Drift, sobre os pontos já produzidos por `evolutionTracks`.
- Persistência local da regra personalizada em Drift, seguindo offline-first.
- Estado derivado via Riverpod (`@riverpod`), reaproveitando `exerciseEvolutionSetsProvider`.

## Technical Context

**Language/Version**: Dart ^3.8, Flutter 3.8+

**Primary Dependencies**: flutter_riverpod + riverpod_annotation (codegen), go_router, Drift (persistência local)

**Storage**: Drift (SQLite) para a regra personalizada. Schema atual: v4 (constituição). Esta feature exige migração para v5.

**Testing**: `flutter_test` em `test/` (unitário do cálculo, widget das telas). Patrol não é obrigatório nesta feature.

**Target Platform**: Android e iOS (app mobile-first)

**Project Type**: mobile-app (Flutter)

**Performance Goals**: cálculo da sugestão em menos de 16 ms por exercício, para não afetar o frame da lista (estimativa; ver research.md).

**Constraints**: offline-first (sem rede para calcular ou salvar a regra); sem alteração de start/finish de treino; strings em pt-BR inline.

**Scale/Scope**: histórico do usuário com até alguns milhares de séries; dezenas de exercícios por sessão.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Princípio | Verificação | Status |
|-----------|-------------|--------|
| I. Offline-first | Regra salva primeiro no Drift, com `version`, `pendingSync`, `syncedAt`. Sincronização com o backend via `SyncManager`. Cálculo não depende de rede. | Passa |
| II. Arquitetura por feature | Camadas `domain/`, `data/`, `presentation/` dentro de `exercise_evolution/`. | Passa |
| III. Riverpod | `@riverpod` com `AsyncNotifier` para salvar regra; `ref.watch` só em providers de estado; repositório via `ref.read`. Sem `StateNotifier`. | Passa |
| IV. Infra compartilhada | Reutiliza `AppSnackbar` e `AppTheme`. Sem endpoint novo nesta fase. | Passa |
| V. Escopo de produto | Sugestão informativa; não altera registros de treino (FR-009). Não é IA nem periodização automática. | Passa |
| VI. Testes | Testes unitários do cálculo e widget. Cenário offline documentado em quickstart.md. | Passa |
| Domínio Workout | Não toca em `workout_day`, start, finish ou outbox. | Passa |

**Resultado**: nenhum gate bloqueado. Sem violações pendentes.

## Project Structure

### Documentation (this feature)

```text
specs/018-exercise-load-guidance/
├── spec.md
├── plan.md                 # este arquivo
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   └── load-guidance-ui.md
└── checklists/
    └── requirements.md
```

### Source Code (repository root)

```text
lib/features/exercise_evolution/
├── domain/
│   ├── exercise_evolution.dart            # existente: evolutionTracks; loadIdea (015) é evoluído, não duplicado
│   ├── load_guidance.dart                 # NOVO: cálculo puro da sugestão
│   └── exercise_load_rule.dart            # NOVO: entidade da regra personalizada
├── data/
│   ├── datasources/
│   │   └── exercise_load_rule_local_datasource.dart   # NOVO: Drift
│   └── repositories/
│       └── exercise_load_rule_repository_impl.dart    # NOVO
├── presentation/
│   ├── providers/
│   │   ├── exercise_evolution_provider.dart           # existente
│   │   ├── exercise_load_rule_provider.dart           # NOVO: AsyncNotifier por exercício
│   │   └── exercise_load_guidance_provider.dart       # NOVO: estado derivado (family)
│   ├── pages/
│   │   └── exercise_evolution_page.dart               # existente: adiciona chip e card
│   └── widgets/
│       ├── load_guidance_chip.dart                    # NOVO
│       ├── load_guidance_card.dart                    # NOVO
│       └── load_rule_sheet.dart                       # NOVO: configuração da regra

lib/core/database/
├── exercise_load_rules_table.dart                     # NOVO
└── app_database.dart                                  # migração v4 -> v5

lib/core/api/api_endpoints.dart                        # NOVO endpoint da regra (sem duplicata)
lib/core/sync/                                         # registrar a regra no SyncManager

iron_log_back_end/                                     # mesma feature, outro repositório
├── prisma/schema.prisma                               # NOVO model ExerciseLoadRule
└── src/exercise-load-rule/                            # NOVO módulo: controller, service, DTOs

test/features/exercise_evolution/
├── domain/load_guidance_test.dart                     # NOVO
└── presentation/load_guidance_widget_test.dart        # NOVO
```

**Structure Decision**: a feature `exercise_evolution` já existe e concentra o domínio de evolução. A sugestão é uma extensão dela. A regra personalizada fica em Drift porque é um dado do usuário que precisa funcionar offline. Nenhum arquivo de `workout_day` é alterado.

## Complexity Tracking

> Sem violações da constituição. Itens de escopo decididos pelo usuário:

| Item | Por que é necessário | Alternativa mais simples rejeitada porque |
|------|----------------------|-------------------------------------------|
| Nova tabela Drift com migração v4 -> v5 | A regra personalizada precisa persistir entre sessões e funcionar offline | `SharedPreferences` fugiria do padrão offline-first e não teria `version`/`pendingSync` |
| Endpoint novo no backend (`iron_log_back_end`) para a regra personalizada | Sincronização entre dispositivos e com o princípio I | Versão só local foi descartada pelo usuário |
| Evolução do `loadIdea` existente (015) | Uma única sugestão no app, sem contradição entre telas | Sugestão paralela criaria duas respostas diferentes para o mesmo exercício |
