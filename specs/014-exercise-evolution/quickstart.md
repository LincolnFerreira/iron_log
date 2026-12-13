# Quickstart: Evolução do exercício

## Pré-requisitos

- App Flutter em `iron_log/` na branch `014-exercise-evolution`.
- Conta com treinos que tenham série de trabalho (carga e repetição).

## Teste automático

```bash
cd iron_log
flutter test test/features/exercise_evolution/exercise_evolution_test.dart
```

Esperado: o seletor ignora aquecimento, fica com a maior carga do dia, separa unidade e calcula variação negativa quando a carga cai.

## Teste manual

1. Abrir o app e entrar no Histórico.
2. Tocar em Evolução.
3. Escolher um exercício com mais de um dia (por exemplo Remada T ou Leg Press).
4. Confirmar um ponto por dia, a linha de carga e a de repetição, e os três cartões.
5. Confirmar que um dia só de aquecimento não cria ponto.
6. Se houver placa e kg no mesmo exercício, o aviso cita os dias deixados de fora.
