# Contract: Evolução na UI

Não há endpoint novo. A tela consome a lista já usada pelo histórico.

## Leitura

- **Chamada**: `GET /workout` autenticada (mesmo cliente do histórico).
- **Campos usados por série**: `weight`, `reps`, `label`, `weightUnit`, exercício (`id`, `name`) e `startedAt` do treino.
- **Quem pode ver**: o usuário da sessão. O servidor já recusa treino de outra pessoa.

## Tela `/history/evolution`

- Entrada: ação “Evolução” na barra do histórico.
- Lista: um item por exercício que tenha ao menos uma série, ordem alfabética.
- Seleção inicial: o primeiro item.
- Gráfico: eixo de datas; linha de carga (eixo esquerdo) e linha de repetição (eixo direito); toque no ponto mostra data, carga, unidade e repetições.
- Cartões: melhor carga, variação desde o início (carga e repetição, com sinal), último treino.
- Aviso: quando `ignoredDays` > 0, texto dizendo quantos dias ficaram de fora por outra unidade.
- Vazio: nenhum exercício com série.
- Erro: mensagem e ação de tentar de novo, repetindo a carga do histórico.

## Fora deste contrato

- Gravar ou editar série.
- Converter unidade.
- Comparar dois exercícios no mesmo gráfico.
