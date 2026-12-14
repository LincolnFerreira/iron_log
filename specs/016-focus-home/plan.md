# Implementation Plan: Home focada

**Branch**: `016-focus-home` | **Date**: 2026-12-14 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/016-focus-home/spec.md`

## Summary

A home passa a ter uma ação: Continuar o treino não finalizado ou Começar a próxima sessão do plano. Nome, rotina e o último resumo do mês já conhecidos ficam na tela ao voltar. A grade de atalhos, a sequência, o calendário e o rótulo da data saem. A linha do mês só aparece com treinos e séries já obtidos, sem meta inventada.

## Technical Context

**Language/Version**: Dart 3 / Flutter (app `iron_log`)

**Primary Dependencies**: Flutter, Riverpod, Drift, go_router

**Storage**: Rotinas já no Drift. Rascunho ativo já local. Preferência deste aparelho para a última sessão concluída da rotina, a sessão escolhida no card (vale até mudar o dia) e o último resumo do mês. Sem tabela nova e sem `pendingSync`.

**Testing**: `flutter test` para a escolha da sessão e para não exibir meta nem zero sem resumo. Conferência manual da home no quickstart.

**Target Platform**: iOS, Android e web do app

**Project Type**: mobile-app

**Performance Goals**: Com rotina já salva, o card aparece sem esqueleto ao abrir e ao voltar. A rede atualiza por baixo.

**Constraints**: Offline com o que já está no aparelho. Sem endpoint novo. Sem escolher sessão pelo dia da semana. Um botão preenchido. Conta trocada não reaproveita nome, rotina nem resumo da conta anterior.

**Scale/Scope**: Uma tela, a home. Menu de baixo permanece.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- Offline-first: a home lê rotina e rascunho já gravados. A preferência da sessão e o resumo do mês não são entidades sincronizáveis e não marcam `pendingSync`. **Pass.**
- Arquitetura: regra da próxima sessão em domínio da home; a page só navega; o template só compõe. **Pass.**
- Riverpod: o controller que já é `keepAlive` continua a fonte do estado da home. UI observa estado, não repositório. **Pass.**
- Produto: começar e continuar seguem as rotas já registradas de execução e de retomada. Sem tela de treino nova. **Pass.**
- Contrato: nenhum endpoint novo. O resumo do mês reusa a leitura que a home já faz. **Pass.**

Revisão pós-design: os artefatos não criam schema sincronizável nem endpoint. Gate permanece aprovado.

## Project Structure

### Documentation (this feature)

```text
specs/016-focus-home/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/home-ui.md
├── checklists/requirements.md
└── tasks.md
```

### Source Code (repository root)

```text
lib/features/home/domain/
lib/features/home/presentation/providers/home_controller.dart
lib/features/home/presentation/components/templates/home_template.dart
lib/features/home/presentation/components/molecules/todays_workout_card.dart
lib/features/home/presentation/components/organisms/your_month_section.dart
lib/features/home/presentation/pages/home_page.dart
test/features/home/
```

**Structure Decision**: A escolha da sessão é função pura no domínio da home. O controller aplica essa função sobre a rotina do Drift, o rascunho ativo e a preferência local. O template deixa de montar sequência, calendário, data solta e grade de atalhos.

## Complexity Tracking

Nenhuma violação de constituição.
