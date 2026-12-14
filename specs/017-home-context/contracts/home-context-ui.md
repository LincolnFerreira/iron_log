# Contrato de interface: Contexto da home

Não há endpoint novo. A pessoa vê os blocos abaixo, nesta ordem.

1. Nome e foto.
2. Aviso de sem conexão, só quando não há conexão.
3. Sequência, com número e a palavra "dias seguidos".
4. Calendário, com a data de hoje no título e o nome da sessão em cada dia que teve treino.
5. Card com um botão Começar ou Continuar.
6. Ações rápidas, três cards: lista de rotinas, lista de rotinas com texto que não promete catálogo se o destino for o mesmo, e criar rápido. Cada texto descreve o destino.
7. Mês, com treinos e séries. Sem faixa de meta.
8. Menu de baixo: Home, Treinos, Histórico, Configuração.

## Calendário

| Situação | O que o dia mostra |
| --- | --- |
| Sem treino | Nenhuma sessão |
| Um treino com sessão | O nome da sessão |
| Um treino sem sessão | Treino avulso |
| Dois treinos | Os dois nomes, na ordem em que começaram |

Não há uma segunda linha só com o dia da semana e o mês.

## Sequência

O número e a palavra aparecem juntos. Se o último treino foi antes de ontem, o número é 0.

## Mês

Sem alvo definido pela pessoa, não aparece meta nem o número 12.

## Carregamento

Nome já conhecido permanece. Card de rotina já conhecida permanece. Os outros blocos usam o que já está salvo e não apagam a home inteira enquanto uma atualização chega.
