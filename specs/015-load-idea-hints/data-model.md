# Data model: Palpite de carga

## Ponto de trabalho

Já existente na evolução.

- Data civil
- Carga
- Repetições
- Unidade

Aquecimento e preparação não geram ponto.

## Linha

Já existente. Pontos do mesmo exercício, da mesma sessão, do mesmo aparelho e da mesma unidade, em ordem de data.

## Palpite

Calculado, não persistido.

- Ideia: Subir, Manter ou Segurar
- Rótulo visível: a mesma palavra
- Frase: o que aconteceu e a ideia de carga

Regras:

- Menos de 2 pontos na linha escolhida: sem palpite
- Linha escolhida: a de último ponto mais recente
- Subir, Segurar e Manter seguem os limiares de `research.md`
- Um exercício da sessão tem no máximo um palpite

## Aviso

Preferência deste aparelho.

- Visível ou dispensado
- Dispensar não apaga palpites
- Não sincroniza e não altera treino

## Transições

- Sem histórico → nenhum sinal
- Dois ou mais pontos → um sinal
- Aviso visível → dispensado, e permanece dispensado neste aparelho
