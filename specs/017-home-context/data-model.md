# Data model: Contexto da home

Nada disto sincroniza.

## Dia do calendário

Derivado dos treinos concluídos já no aparelho, agrupados pelo dia civil.

- Dia civil.
- Lista ordenada de rótulos. Cada rótulo é o nome da sessão ou "Treino avulso".
- Vazio quando não houve treino.

Dois treinos no mesmo dia produzem dois rótulos. A ordem é a do início de cada treino.

## Sequência

Derivada do conjunto de dias civis que têm pelo menos um treino.

- Último dia com treino.
- Contagem de dias consecutivos terminando nesse dia.
- Sequência ativa: essa contagem se o último dia é hoje ou ontem. Senão, 0.
- Palavra fixa junto do número: "dias seguidos".

## Sessão do card

Igual à regra já usada: rascunho não finalizado, senão escolha manual do mesmo dia civil, senão a sessão seguinte à última concluída, senão a primeira. O dia da semana não escolhe.

## Mês

- Treinos concluídos e séries do mês corrente, quando o resumo existe.
- Alvo mensal: ausente nesta entrega. A faixa de meta não é desenhada.

## Transições

1. Treino concluído hoje: o dia ganha o nome da sessão e a sequência inclui hoje.
2. Ontem sem treino e hoje sem treino: sequência ativa 0, mesmo que a semana anterior tenha sido cheia.
3. Dois treinos hoje: os dois nomes no mesmo dia. A sequência soma um dia, não dois.
4. Troca de conta: dias, sequência e mês passam a ser os dessa conta.
