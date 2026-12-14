# Feature Specification: Home focada

**Feature Branch**: `016-focus-home`

**Created**: 2026-12-14

**Status**: Draft

**Input**: User description: "A home deve ter um padrão: uma ação principal, dados estáveis já visíveis, e métricas sem número inventado. Sem grade extra de atalhos, sem data repetida, e a sessão do dia segue o plano ou o treino em andamento."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Começar ou continuar o treino (Priority: P1)

Quem abre a home vê o próprio nome e um único card do que fazer agora. Se há um treino não finalizado, o botão principal é Continuar. Se não há, o botão é Começar, na próxima sessão do plano. Dá para trocar a sessão dentro desse card. Rotinas, histórico e configuração continuam no menu de baixo.

**Why this priority**: A home existe para a pessoa entrar no treino. Atalhos que repetem o menu atrasam essa decisão.

**Independent Test**: Abrir a home com uma rotina ativa e confirmar que só há um botão preenchido para começar ou continuar, e que rotinas continuam acessíveis pelo menu.

**Acceptance Scenarios**:

1. **Given** uma rotina ativa e nenhum treino em andamento, **When** a pessoa abre a home, **Then** o card mostra a próxima sessão do plano e um botão Começar.
2. **Given** um treino não finalizado, **When** a pessoa abre a home, **Then** o botão principal é Continuar e leva a esse treino.
3. **Given** a home aberta, **When** a pessoa olha a tela, **Then** não há grade de atalhos para rotinas, e Treinos, Histórico e Config seguem no menu de baixo.
4. **Given** mais de uma sessão na rotina, **When** a pessoa troca a sessão no card, **Then** o botão Começar usa a sessão escolhida.

---

### User Story 2 - Ver o que já é conhecido, sem espera falsa (Priority: P1)

Nome, foto, rotina ativa, sessão escolhida e o último resumo do mês já conhecidos aparecem na hora. Voltar de outra tela, ou atualizar a home, não troca isso por um estado de carregamento nem por "Carregando...". Uma atualização mais nova substitui o conteúdo por baixo, sem apagar a tela.

**Why this priority**: Esses dados quase não mudam. Esconder o que já está salvo faz a home parecer lenta toda vez que a pessoa volta.

**Independent Test**: Abrir a home, sair para outra tela, voltar, e confirmar que nome e card do treino permanecem visíveis o tempo todo.

**Acceptance Scenarios**:

1. **Given** a pessoa já viu o próprio nome nesta conta, **When** abre a home de novo, **Then** o nome aparece de imediato, sem texto de carregamento.
2. **Given** a rotina ativa já foi salva neste aparelho, **When** a pessoa volta para a home, **Then** o card do treino continua visível e não é substituído por um esqueleto.
3. **Given** uma atualização chega depois, **When** o nome ou a rotina mudaram, **Then** a tela passa a mostrar o valor novo sem um intervalo em branco.

---

### User Story 3 - Ver o mês só com número real (Priority: P2)

Abaixo do card, uma linha mostra quantos treinos e quantas séries a pessoa fez no mês, usando o último resumo conhecido. Se esse resumo nunca chegou, a linha não aparece. A home não mostra zero nem uma meta que a pessoa não definiu.

**Why this priority**: Número inventado mente sobre o mês. Ausência honesta é melhor do que uma meta padrão.

**Independent Test**: Abrir a home sem nenhum resumo do mês salvo e confirmar que a seção do mês não aparece; depois, com um resumo salvo, confirmar os números desse resumo.

**Acceptance Scenarios**:

1. **Given** um resumo do mês já conhecido, **When** a pessoa abre a home sem conexão, **Then** a linha do mês mostra esses treinos e séries, não zero.
2. **Given** nenhum resumo do mês nesta conta, **When** a pessoa abre a home, **Then** a seção do mês não aparece.
3. **Given** a pessoa não definiu uma meta mensal, **When** a linha do mês aparece, **Then** ela não mostra meta nem progresso em direção a um número padrão.

---

### Edge Cases

- Sem rotina salva e sem conexão: a home explica que não há treino neste aparelho e que é preciso conectar pelo menos uma vez. Não oferece três atalhos no lugar do card.
- Sem rotina, com conexão: um único estado vazio leva a criar ou abrir rotinas. O menu de baixo continua o caminho estável.
- Rotina sem sessão: o card vazio explica que a rotina não tem sessão para começar.
- Treino em andamento e a pessoa toca em Começar de outra sessão: a home pergunta se ela quer continuar o treino não finalizado antes de abrir outro.
- Conta trocada no mesmo aparelho: nome, rotina e resumo do mês da conta anterior não aparecem na conta nova.
- Várias rotinas: a home usa a rotina marcada como ativa. Se nenhuma estiver marcada, usa a primeira disponível e a pessoa troca de rotina pela área de Treinos.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: A home MUST mostrar, nesta ordem, o nome da pessoa, um card do que fazer agora, e a linha do mês somente quando houver resumo conhecido.
- **FR-002**: O card MUST ter um único botão principal: Continuar, se houver treino não finalizado; senão, Começar na sessão exibida.
- **FR-003**: A sessão exibida MUST ser a do treino não finalizado, quando existir. Sem ele, MUST ser a sessão seguinte à última sessão concluída da rotina ativa. Se nenhuma sessão foi concluída, MUST ser a primeira sessão da rotina.
- **FR-004**: A pessoa MUST poder trocar a sessão dentro do card. Essa escolha MUST valer até ela trocar de novo, concluir o treino, ou mudar o dia.
- **FR-005**: A home MUST NOT escolher a sessão pelo dia da semana.
- **FR-006**: A home MUST NOT mostrar uma grade de atalhos para rotinas. Treinos, Histórico e Configuração MUST continuar no menu de baixo.
- **FR-007**: Nome, foto, rotina ativa, sessão escolhida e último resumo do mês MUST permanecer visíveis depois da primeira vez em que foram conhecidos nesta conta, inclusive ao voltar para a home e ao atualizar.
- **FR-008**: A home MUST NOT substituir nome ou card já conhecidos por um estado de carregamento.
- **FR-009**: A linha do mês MUST mostrar apenas treinos concluídos e séries do mês corrente a partir do último resumo conhecido.
- **FR-010**: A home MUST NOT exibir zero no lugar de um resumo que ainda não existe, e MUST NOT exibir uma meta mensal que a pessoa não definiu.
- **FR-011**: Sem conexão, a home MUST continuar mostrando o que já está salvo neste aparelho e MUST avisar que está sem conexão.
- **FR-012**: A home MUST NOT repetir a data do dia em um rótulo separado quando o card já identifica a sessão. Sequência de dias e faixa de calendário MUST sair da home nesta entrega.

### Key Entities

- **Rotina ativa**: plano em uso, com sessões ordenadas.
- **Sessão do card**: sessão em andamento, próxima do plano, ou a que a pessoa escolheu no card.
- **Treino não finalizado**: execução começada e ainda não encerrada neste aparelho.
- **Resumo do mês**: treinos concluídos e séries do mês corrente, da última vez em que esse resumo foi obtido para a conta.
- **Identidade visível**: nome e foto já conhecidos da conta neste aparelho.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Com rotina já salva, a pessoa vê o card do treino em menos de 1 segundo ao abrir ou ao voltar para a home, sem a tela ficar em branco ou em esqueleto.
- **SC-002**: Em uma observação da home, existe um único botão preenchido de começar ou continuar.
- **SC-003**: Em 10 aberturas seguidas da mesma conta, com os mesmos dados salvos, o nome exibido não passa por um texto de carregamento.
- **SC-004**: Sem resumo do mês salvo, zero pessoas veem a meta 12 ou contagem zero apresentada como resultado do mês.
- **SC-005**: Quem já tem rotina ativa chega ao treino em um toque no botão principal, ou em dois toques se precisar confirmar que vai continuar o treino não finalizado.

## Assumptions

- O público é quem já treina com uma rotina própria. Descobrir rotinas prontas de um catálogo fica fora desta entrega.
- Não existe, hoje, uma meta mensal definida pela pessoa. A linha do mês não mostra meta até que essa definição exista em outra entrega.
- Sequência de dias e calendário da home não respondem algo que o card e o mês não respondam, então saem desta tela. Histórico continua no menu.
- O palpite de carga permanece na tela do treino, não na home.
- Aviso de falta de conexão permanece, com o texto de que os treinos salvos neste aparelho estão sendo mostrados.
- "Próxima sessão" percorre as sessões na ordem do plano e volta à primeira depois da última.
