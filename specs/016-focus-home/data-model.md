# Data model: Home focada

Nada disto sincroniza. Não incrementa versão nem marca pendência de envio.

## Sessão do card

Campos derivados, não gravados como entidade de treino:

- Rotina ativa (já salva).
- Sessões ordenadas pelo campo de ordem do plano.
- Rascunho não finalizado, se houver, com a sessão desse rascunho.
- Última sessão concluída desta rotina, neste aparelho e nesta conta.
- Sessão escolhida no card e o dia civil dessa escolha.

Regras:

- Rascunho não finalizado vence a escolha e a próxima do plano. O botão é Continuar.
- Sem rascunho, escolha manual do mesmo dia civil vence a próxima do plano.
- Sem escolha de hoje, a próxima é a sessão depois da última concluída. Depois da última da ordem, volta à primeira.
- Sem última concluída, a primeira da ordem.
- Concluir um treino grava essa sessão como última concluída e limpa a escolha manual.
- Mudar o dia civil descarta a escolha manual.

## Resumo do mês visível

Por conta, neste aparelho:

- Mês civil a que o resumo se refere.
- Treinos concluídos.
- Séries.

A linha só existe se esse resumo existir e for do mês corrente. Meta e quantidade de rotinas não entram na linha.

## Identidade visível

Nome e foto já conhecidos da conta. Não são substituídos por texto de carregamento quando já existem.

## Transições

1. Primeira abertura sem rotina salva: estado vazio, sem linha do mês.
2. Rotina salva: card com a sessão resolvida. Esqueleto não volta enquanto essa rotina estiver no estado.
3. Pessoa troca a sessão: escolha do dia atualizada; botão Começar usa essa sessão.
4. Pessoa conclui: última concluída atualizada; próxima abertura mostra a seguinte.
5. Resumo chega pela rede: substitui o resumo desta conta. Se for de outro mês, a linha some até chegar o mês corrente.
6. Troca de conta: leitura só dos dados dessa conta.
