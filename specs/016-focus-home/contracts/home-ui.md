# Contrato de interface: Home

Não há endpoint novo. A home continua podendo atualizar o resumo do mês pela leitura que já existe. Este contrato descreve o que a pessoa vê.

## Ordem

1. Nome e foto.
2. Aviso de sem conexão, só quando não há conexão e a tela está mostrando o que já está salvo.
3. Um card.
4. Linha do mês, só com resumo do mês corrente já conhecido.
5. Menu de baixo: Home, Treinos, Histórico, Configuração.

Não aparecem: grade de atalhos, sequência de dias, faixa de calendário, rótulo solto da data, meta mensal, contagem de rotinas.

## Card

| Situação | Conteúdo | Botão |
| --- | --- | --- |
| Treino não finalizado | Esse treino | Continuar |
| Rotina com sessão resolvida | Nome da rotina e da sessão, com troca de sessão | Começar |
| Rotina sem sessão | Explica que não há sessão para começar | Nenhum botão de começar |
| Nenhuma rotina, com conexão | Um caminho para rotinas | Nenhum segundo atalho |
| Nenhuma rotina, sem conexão | Explica que não há treino salvo e que é preciso conectar uma vez | Nenhum atalho extra |

Começar com treino não finalizado pergunta se a pessoa quer continuar antes de abrir outro.

## Carregamento

- Com nome já conhecido: o nome permanece.
- Com rotina já no estado: o card permanece. Atualizar não mostra esqueleto.
- Sem rotina salva ainda: esqueleto no lugar do card, uma vez, até a leitura local terminar.
- Sem resumo do mês: a linha não existe. Não mostra 0 nem meta 12.

## Toques

- Começar abre a execução da sessão exibida. Se a rotina tem mais de uma sessão e a pessoa ainda não escolheu no card, a troca continua disponível no próprio card; o botão não abre um segundo fluxo obrigatório além da confirmação de treino não finalizado.
- Continuar abre a retomada do treino não finalizado.
- Menu de baixo abre Treinos, Histórico ou Configuração sem empilhar uma home nova.
