# Implementation Plan: Contexto da home

**Branch**: `017-home-context` | **Date**: 2026-12-14 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/017-home-context/spec.md`

## Summary

A home mantém nome, sequência, calendário, card de começar ou continuar, ações rápidas e mês. O calendário passa a mostrar o nome da sessão em cada dia com treino, e a data de hoje fica só no título dessa faixa. A sequência mostra número e palavra. A grade descreve o destino real e inclui a criação rápida. A meta do mês só aparece se a pessoa definiu um alvo.

## Technical Context

**Language/Version**: Dart 3 / Flutter (app `iron_log`)

**Primary Dependencies**: Flutter, Riverpod, Drift, go_router

**Storage**: Treinos concluídos e rotina já no aparelho. Sem tabela nova e sem `pendingSync`. Não existe alvo mensal escolhido pela pessoa, então a meta não é exibida.

**Testing**: `flutter test` para sequência, nomes do dia e ausência de meta padrão. Conferência manual no quickstart.

**Target Platform**: iOS, Android e web do app

**Project Type**: mobile-app

**Performance Goals**: Com dados já salvos, os seis blocos aparecem sem trocar o nome por texto de carregamento nem o card por esqueleto.

**Constraints**: Nenhum bloco da home sai. Sem endpoint novo. Sem meta 12 inventada. Sem prometer catálogo. Cor da sequência nunca é o único sinal.

**Scale/Scope**: A home existente. A spec 016, que removia blocos, não se aplica.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- Offline-first: calendário, sequência e mês leem o que já está no aparelho. Nada novo entra na fila de sincronização. **Pass.**
- Arquitetura: regras de sequência e de nomes do dia no domínio da home. O template só compõe os blocos que já existem. **Pass.**
- Riverpod: o estado da home continua no controller `keepAlive`. A UI observa estado. **Pass.**
- Produto: Começar e Continuar seguem as rotas de execução e de retomada. A criação rápida usa a rota que já existe. **Pass.**
- Contrato: nenhum endpoint novo. **Pass.**

Revisão pós-design: os artefatos não criam schema sincronizável nem endpoint. Gate permanece aprovado.

## Project Structure

### Documentation (this feature)

```text
specs/017-home-context/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/home-context-ui.md
├── checklists/requirements.md
└── tasks.md
```

### Source Code (repository root)

```text
lib/features/home/domain/
lib/features/home/presentation/components/molecules/mini_calendar_strip.dart
lib/features/home/presentation/components/molecules/active_sequence_card.dart
lib/features/home/presentation/components/organisms/workout_quick_actions_grid.dart
lib/features/home/presentation/components/organisms/your_month_section.dart
lib/features/home/presentation/components/templates/home_template.dart
lib/features/home/presentation/providers/workout_calendar_provider.dart
test/features/home/
```

**Structure Decision**: Sequência e nomes do dia são funções puras. Os widgets atuais permanecem e passam a receber esse resultado. O template não perde bloco.

## Complexity Tracking

Nenhuma violação de constituição.
