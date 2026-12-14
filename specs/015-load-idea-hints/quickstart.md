# Quickstart: Palpite de carga

## Pré-requisito

App na branch `015-load-idea-hints`, com histórico de treino da mesma sessão.

## Gráfico

1. Abrir Evolução, uma sessão e um exercício com vários dias.
2. Confirmar espaço antes do primeiro ponto e depois do último, inclusive no fim da rolagem.

## Palpite

1. Registrar, na mesma sessão e unidade, a mesma carga em três dias, com repetições 5, 7 e 9.
2. Abrir de novo essa sessão no treino do dia.
3. O exercício mostra Subir. Ao tocar, a frase cita uma carga um pouco maior e as repetições perto de 5.
4. Com a última carga menor que a anterior, o sinal é Segurar.
5. Exercício sem dois dias de trabalho não mostra sinal.

## Aviso

1. Na primeira abertura do treino, o texto de palpite e conforto está visível.
2. Escolher não mostrar de novo, sair e voltar.
3. O texto não volta. Os sinais continuam.

## Teste automático

```text
flutter test test/features/exercise_evolution/exercise_evolution_test.dart
```

Esperado: os casos de mesma carga com mais repetições e de queda de carga passam, junto com os casos já existentes da evolução.
