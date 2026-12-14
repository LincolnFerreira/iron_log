# Feature Specification: Contexto da home

**Feature Branch**: `017-home-context`

**Created**: 2026-12-14

**Status**: Draft

**Input**: User description: "Manter sequência, calendário, ações rápidas e o mês na home. O botão de começar já chama atenção. Corrigir o que repete ou promete o que o app não faz: o dia no calendário mostra a sessão, a sequência tem palavra e número, a meta só existe se a pessoa definiu, e o atalho diz o que realmente abre."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Abrir a home completa (Priority: P1)

Quem abre a home continua vendo o nome, a sequência, o calendário, o card de começar ou continuar, as ações rápidas e o mês. Nenhum desses blocos some para dar espaço ao botão. O botão de começar ou continuar continua o maior convite da tela.

**Why this priority**: A home já responde várias perguntas. Tirar um bloco para destacar o botão apaga contexto que a pessoa usa.

**Independent Test**: Abrir a home com rotina e histórico e contar os blocos. Os seis continuam visíveis.

**Acceptance Scenarios**:

1. **Given** uma conta com rotina e treinos no mês, **When** a pessoa abre a home, **Then** aparecem nome, sequência, calendário, card do treino, ações rápidas e mês.
2. **Given** a home aberta, **When** a pessoa olha o card, **Then** há um botão Começar ou, se houver treino não finalizado, Continuar.

---

### User Story 2 - Ver qual sessão caiu em cada dia (Priority: P1)

No calendário, um dia com treino mostra o nome da sessão daquele dia, não só uma marca de que houve treino. A data de hoje aparece uma vez, no título do calendário. A faixa de dias permanece.

**Why this priority**: Quem treina mais de um tipo de sessão precisa saber qual foi, sem abrir o histórico.

**Independent Test**: Ter dois dias com sessões diferentes e confirmar que cada dia mostra o próprio nome.

**Acceptance Scenarios**:

1. **Given** um dia com uma sessão concluída chamada Upper 1, **When** a pessoa olha o calendário, **Then** esse dia mostra Upper 1.
2. **Given** um dia com duas sessões concluídas, **When** a pessoa olha o calendário, **Then** os dois nomes aparecem nesse dia.
3. **Given** a home aberta, **When** a pessoa procura a data de hoje, **Then** ela está no título do calendário e não existe uma segunda linha só com o dia e o mês.

---

### User Story 3 - Ler a sequência sem depender da cor (Priority: P2)

A sequência mostra o número e a palavra que explica o que ele é. A cor pode acompanhar, e não é o único sinal.

**Why this priority**: Número sem palavra obriga a pessoa a adivinhar. Sequência errada incomoda mais do que sequência ausente, então o número tem de bater com os dias seguidos já registrados.

**Independent Test**: Com três dias seguidos de treino até hoje, a sequência mostra 3 e a palavra correspondente.

**Acceptance Scenarios**:

1. **Given** treinos em três dias civis seguidos, incluindo hoje, **When** a pessoa lê a sequência, **Then** vê 3 e uma palavra que nomeia a sequência.
2. **Given** o último treino foi antes de ontem, **When** a pessoa lê a sequência, **Then** o número não conta esses dias como sequência ativa.

---

### User Story 4 - Atalho que diz o destino (Priority: P2)

As ações rápidas continuam na home. O atalho que abre a lista de rotinas da pessoa usa um texto que descreve essa lista. Não promete descobrir treinos prontos. Se existir um atalho de criar treino rápido, ele aparece na grade e abre a criação rápida.

**Why this priority**: Um rótulo que promete catálogo e abre a própria lista quebra a confiança. Esconder a grade inteira não corrige o rótulo.

**Independent Test**: Tocar cada card da grade e conferir se o destino combina com o texto.

**Acceptance Scenarios**:

1. **Given** a home aberta, **When** a pessoa lê as ações rápidas, **Then** nenhuma diz que há treinos novos para descobrir.
2. **Given** o card da lista de rotinas, **When** a pessoa toca, **Then** abre a lista das rotinas dela.
3. **Given** a criação rápida disponível no produto, **When** a pessoa olha a grade, **Then** há um card visível que abre essa criação.

---

### User Story 5 - Mês sem meta inventada (Priority: P2)

O bloco do mês continua, com treinos e séries do mês. A meta e o progresso só aparecem se a pessoa definiu uma meta. Sem meta definida, o bloco não mostra 12 nem outra meta padrão.

**Why this priority**: O mês é útil. Uma meta que a pessoa não escolheu apresenta um alvo falso.

**Independent Test**: Sem meta definida, o mês mostra treinos e séries e não mostra alvo. Com meta definida, mostra o progresso até esse alvo.

**Acceptance Scenarios**:

1. **Given** nenhum alvo mensal definido pela pessoa, **When** ela abre a home, **Then** o mês mostra treinos e séries e não mostra meta.
2. **Given** a pessoa definiu um alvo mensal, **When** ela abre a home, **Then** o mês mostra quantos treinos faltam para esse alvo.

---

### Edge Cases

- Dia sem treino: o calendário não inventa nome de sessão.
- Treino fora de uma sessão do plano: o dia mostra um nome que deixa isso claro, como treino avulso.
- Sequência quebrada por um dia sem treino: o número recomeça no próximo dia com treino.
- Sem rotina: o card explica que não há sessão para começar. Sequência, calendário, ações e mês continuam na tela.
- Sem conexão: o que já está salvo neste aparelho continua visível, com aviso de sem conexão.
- Conta trocada: sequência, calendário e mês da conta anterior não aparecem.
- Treino não finalizado: o botão principal é Continuar. Começar outra sessão pede confirmação antes.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: A home MUST manter, juntos, nome, sequência, calendário, card de começar ou continuar, ações rápidas e bloco do mês.
- **FR-002**: A home MUST NOT remover um desses blocos para destacar o botão.
- **FR-003**: O card MUST ter um botão principal: Continuar, se houver treino não finalizado; senão, Começar na sessão exibida.
- **FR-004**: A sessão exibida MUST ser a do treino não finalizado, quando existir. Sem ele, MUST ser a sessão seguinte à última concluída da rotina ativa. Se nenhuma foi concluída, MUST ser a primeira. A pessoa MUST poder trocar a sessão no card, e essa escolha MUST valer até o fim do dia civil.
- **FR-005**: Cada dia do calendário com treino concluído MUST mostrar o nome da sessão desse treino. Dois treinos no mesmo dia MUST mostrar os dois nomes.
- **FR-006**: A data de hoje MUST aparecer uma vez, como título do calendário.
- **FR-007**: A sequência MUST mostrar número e palavra. O número MUST ser a quantidade de dias civis seguidos com treino, terminando no dia do último treino. Se esse dia não é hoje nem ontem, a sequência ativa MUST ser zero.
- **FR-008**: As ações rápidas MUST permanecer. O texto de cada card MUST descrever o destino real. MUST NOT prometer um catálogo de treinos prontos.
- **FR-009**: A criação rápida MUST aparecer como card na grade e abrir a criação rápida.
- **FR-010**: O mês MUST mostrar treinos concluídos e séries do mês corrente quando esse resumo existe. A meta MUST aparecer só se a pessoa definiu um alvo. Sem alvo, MUST NOT mostrar 12 nem outro número padrão.
- **FR-011**: Nome, rotina, sessão escolhida, sequência, calendário e último resumo do mês já conhecidos MUST continuar visíveis ao reabrir a home, sem texto de carregamento no lugar do nome e sem substituir o card por um estado de espera.
- **FR-012**: Sem conexão, a home MUST mostrar o que já está salvo e MUST avisar que está sem conexão.

### Key Entities

- **Sessão do card**: treino não finalizado, próxima sessão do plano, ou a sessão escolhida hoje.
- **Dia do calendário**: dia civil com zero, um ou mais treinos concluídos, cada um com o nome da sessão ou a marca de treino avulso.
- **Sequência**: dias civis seguidos com pelo menos um treino, até o último dia com treino.
- **Ação rápida**: atalho visível cujo texto é o destino.
- **Resumo do mês**: treinos e séries do mês corrente. Alvo mensal só se a pessoa definiu.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Em uma abertura com dados já salvos, os seis blocos estão visíveis e o nome não passa por um texto de carregamento.
- **SC-002**: Em uma amostra de 5 dias com sessão concluída, os 5 mostram o nome certo da sessão no calendário.
- **SC-003**: Com uma sequência de N dias seguidos até hoje, o número mostrado é N e existe uma palavra junto dele.
- **SC-004**: Nenhum card da grade usa texto de descobrir treinos novos. Cada toque abre o destino escrito no card.
- **SC-005**: Sem alvo definido pela pessoa, zero aberturas mostram a meta 12.

## Assumptions

- A spec anterior que pedia para tirar sequência, calendário e ações rápidas não vale para esta entrega. Esses blocos ficam.
- Não há catálogo de treinos prontos. O atalho da lista descreve as rotinas da própria pessoa.
- Não há, hoje, um alvo mensal escolhido pela pessoa. Até existir essa escolha, o mês não mostra meta.
- O palpite de carga continua na tela do treino, não na home.
- "Próxima sessão" segue a ordem do plano e volta à primeira depois da última.
- Dica do dia, clima e feed de outras pessoas ficam fora da home.
