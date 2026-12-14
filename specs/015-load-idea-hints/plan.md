# Implementation Plan: Palpite de carga

**Branch**: `015-load-idea-hints` | **Date**: 2026-12-14 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/015-load-idea-hints/spec.md`

## Summary

O gráfico de evolução ganha margem horizontal antes do primeiro ponto e depois do último. No treino do dia, cada exercício com histórico de trabalho na mesma sessão mostra um palpite (Subir, Manter ou Segurar) com ícone, cor e palavra. O aviso de que é palpite fica no topo da sessão e some quando a pessoa dispensa, sem apagar os sinais.

## Technical Context

**Language/Version**: Dart 3 / Flutter (app `iron_log`)

**Primary Dependencies**: Flutter, Riverpod, fl_chart, path_provider

**Storage**: Preferência local de aviso dispensado em arquivo no diretório de suporte do app. Histórico já carregado pelo provider de evolução. Sem tabela nova.

**Testing**: `flutter test` em `test/features/exercise_evolution/`

**Target Platform**: iOS, Android e web do app

**Project Type**: mobile-app

**Performance Goals**: O palpite é cálculo local sobre a série já em memória. A lista do treino não espera rede extra.

**Constraints**: Offline para o cálculo e para o aviso. Sem endpoint novo. Sem misturar kg/lb nem aparelhos. Aquecimento e preparação fora. Cor nunca é o único sinal.

**Scale/Scope**: Um sinal por exercício da sessão aberta. Um aviso por aparelho.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- Flutter constitution: regra em `lib/features/exercise_evolution/domain/`, UI em presentation, o card só exibe o palpite já calculado. **Pass.**
- Offline-first: não grava treino nem marca `pendingSync`. O aviso dispensado é preferência deste aparelho. **Pass.**
- Contrato: nenhum endpoint novo. Reusa o histórico da evolução. **Pass.**
- Domínio: lê execução (`SerieLog` de trabalho) e não altera o plano da sessão. **Pass.**
- Auth: o histórico continua no endpoint já protegido. **Pass.**

Revisão pós-design: os artefatos abaixo não introduzem schema, endpoint nem escrita de treino. Gate permanece aprovado.

## Project Structure

### Documentation (this feature)

```text
specs/015-load-idea-hints/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/load-idea-ui.md
├── checklists/requirements.md
└── tasks.md
```

### Source Code (repository root)

```text
lib/features/exercise_evolution/domain/exercise_evolution.dart
lib/features/exercise_evolution/presentation/pages/exercise_evolution_page.dart
lib/features/exercise_evolution/presentation/widgets/load_idea_mark.dart
lib/features/workout_day/presentation/organisms/exercise_card.dart
lib/features/workout_day/presentation/pages/workout_day_screen.dart
test/features/exercise_evolution/exercise_evolution_test.dart
```

**Structure Decision**: O palpite mora no domínio da evolução. O treino do dia só coloca o sinal no card e o aviso no topo da sessão.

## Complexity Tracking

Nenhuma violação de constituição.
