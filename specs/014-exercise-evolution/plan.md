# Implementation Plan: Evolução do exercício

**Branch**: `014-exercise-evolution` | **Date**: 2026-12-11 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/014-exercise-evolution/spec.md`

## Summary

Tela de evolução aberta pelo histórico. Reusa a lista de treinos já autenticada,
escolhe um exercício e desenha um ponto por dia: a série de trabalho mais
pesada (fora aquecimento e preparação), com carga e repetição. Cartões mostram
o pico, a variação assinada e o último dia. Unidades diferentes não compartilham
o eixo.

## Technical Context

**Language/Version**: Dart / Flutter SDK ^3.8.1

**Primary Dependencies**: Riverpod (FutureProvider manual, como o histórico), go_router, fl_chart ^1.2.0 (já no pubspec), Dio via HttpService

**Storage**: Nenhum schema novo. Lê `GET /workout` (séries já incluídas com `weight`, `reps`, `label`, `weightUnit`).

**Testing**: `flutter test` no seletor puro de pontos

**Target Platform**: iOS, Android e web do app Flutter

**Project Type**: App mobile com API existente

**Performance Goals**: Cálculo local em cima da lista já usada pelo histórico; abertura percebida em menos de 5 segundos com o histórico carregado

**Constraints**: Não gravar treino. Não converter kg/lbs/placa. Não plotar Warm-up nem Feeder. Isolamento do usuário já garantido pelo endpoint autenticado.

**Scale/Scope**: Uma tela, um seletor, três cartões, um gráfico. Dezenas a poucas centenas de treinos por usuário.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- Flutter constitution: feature em `lib/features/exercise_evolution/`, domínio puro testável, UI em presentation, sem regra de negócio no widget além de exibir o modelo já calculado. **Pass.**
- Offline-first: v1 lê o mesmo histórico remoto que a tela de histórico. Não cria fila de sync nem coluna nova. **Pass.**
- Contrato: nenhum endpoint novo. O DTO do histórico passa a ler `label` e `weightUnit`, que a API já devolve. **Pass.**
- Domínio: lê execução (`WorkoutSession` → `SerieLog`), não altera o plano. **Pass.**
- Auth: o cliente chama o endpoint já guardado por `FirebaseAuthGuard`. **Pass.**

Revisão pós-design: os artefatos abaixo não introduzem schema, endpoint nem escrita. Gate permanece aprovado.

## Project Structure

### Documentation (this feature)

```text
specs/014-exercise-evolution/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/evolution-ui.md
├── checklists/requirements.md
└── tasks.md
```

### Source Code

```text
lib/features/exercise_evolution/
├── domain/exercise_evolution.dart
└── presentation/
    ├── providers/exercise_evolution_provider.dart
    └── pages/exercise_evolution_page.dart
lib/features/workout_history/data/models/workout_history_dto.dart
lib/features/workout_history/presentation/pages/workout_history_page.dart
lib/core/routes/app_router.dart
test/features/exercise_evolution/exercise_evolution_test.dart
```

## Complexity Tracking

Nenhuma violação de constituição a justificar.
