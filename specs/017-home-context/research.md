# Research: Contexto da home

## Blocos que ficam

- **Decision**: Nome, sequência, calendário, card, ações rápidas e mês permanecem. A spec 016 deixa de valer para o que ela mandava remover.
- **Rationale**: O botão já é o maior convite. Os outros blocos respondem perguntas diferentes.
- **Alternatives considered**: Esconder sequência e calendário para reduzir a tela. Foi rejeitado.

## Nome da sessão no dia

- **Decision**: Cada dia civil lista os nomes das sessões dos treinos concluídos naquele dia, na ordem em que começaram. Sem nome de sessão, o dia mostra "Treino avulso". Dia sem treino não ganha nome. Dois treinos mostram os dois nomes. A data de hoje é o título da faixa. A linha solta do dia e do mês sai, a faixa fica.
- **Rationale**: A pessoa quer saber qual sessão foi, não só que houve treino. O treino concluído neste aparelho é a fonte. Não há coluna nova.
- **Alternatives considered**: Só um ponto colorido. Abrir o histórico para ver o nome. Inventar nome pelo dia da semana.

## Sequência

- **Decision**: Contar dias civis consecutivos com pelo menos um treino, de trás para frente a partir do último dia com treino. Se esse dia é hoje ou ontem, o número é essa contagem. Se é mais antigo, a sequência ativa é 0. O card mostra o número e a palavra "dias seguidos".
- **Rationale**: A spec exige número e palavra, e zera quando a sequência quebrou antes de ontem.
- **Alternatives considered**: Contar só treinos da semana corrente. Esconder o número e deixar só a cor.

## Ações rápidas

- **Decision**: A grade fica com três cards. "Minhas rotinas" abre a lista de rotinas. O card que hoje diz "Novas rotinas" passa a "Minhas rotinas" se for o mesmo destino, ou o texto deixa de prometer descoberta e nomeia a lista. O terceiro card, "Criar rápido", abre a criação rápida que já existe.
- **Rationale**: Dois cards não podem prometer destinos diferentes e abrir a mesma lista sem o texto dizer isso. A criação rápida já existe e estava invisível.
- **Alternatives considered**: Apagar a grade. Manter "Novas rotinas" como rótulo falso.

## Meta do mês

- **Decision**: Treinos e séries do mês corrente continuam. A faixa de meta e o número 12 não aparecem, porque a pessoa não definiu alvo. Quando um alvo existir numa entrega futura, a faixa volta com esse número.
- **Rationale**: A spec proíbe meta padrão. Não há alvo gravado pela pessoa.
- **Alternatives considered**: Continuar mostrando 12. Esconder o mês inteiro.

## O que já está na tela

- **Decision**: Reabrir a home não troca nome conhecido por texto de carregamento nem card conhecido por esqueleto. A sessão do card segue o treino não finalizado, a escolha do dia, ou a próxima da ordem do plano.
- **Rationale**: Já está especificado e não depende de tirar blocos.
- **Alternatives considered**: Voltar a escolher a sessão pelo dia da semana.
