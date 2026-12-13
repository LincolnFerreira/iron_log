# Feature Specification: Evolução do exercício

**Feature Branch**: `014-exercise-evolution`

**Created**: 2026-12-11

**Status**: Draft

**Input**: User description: "Dashboard v1 para escolher um exercício e ver, ao longo do tempo, a carga e a repetição do melhor trabalho do dia, incluindo subida e queda."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver carga e repetição de um exercício no tempo (Priority: P1)

Quem treina abre a evolução a partir do histórico, escolhe um exercício que já
registrou e vê um gráfico com um ponto por dia de treino. Cada ponto é a série
de trabalho mais pesada daquele dia: a carga e as repetições dessa série.
Aquecimento e preparação não entram. A linha sobe quando a carga ou a
repetição melhora e desce quando piora.

**Why this priority**: É o pedido da v1. Sem o gráfico por exercício não há
evolução visível.

**Independent Test**: Com treinos já registrados de um exercício, abrir a
evolução, escolher esse exercício e conferir que cada dia mostra a série de
trabalho mais pesada, na ordem das datas, e que aquecimento não aparece.

**Acceptance Scenarios**:

1. **Given** treinos com o mesmo exercício em dias diferentes, **When** a pessoa escolhe esse exercício, **Then** o gráfico mostra um ponto por dia, do mais antigo ao mais recente, com a carga e a repetição da série de trabalho mais pesada daquele dia.
2. **Given** um dia com aquecimento mais leve e uma série de trabalho mais pesada, **When** o ponto daquele dia é calculado, **Then** o ponto usa a série de trabalho e ignora aquecimento e preparação.
3. **Given** a carga do último ponto é menor que a do primeiro, **When** a pessoa lê o resumo, **Then** a variação aparece negativa, deixando a queda tão visível quanto a subida.
4. **Given** dois trabalhos no mesmo dia com a mesma carga, **When** o ponto é escolhido, **Then** vale o de mais repetições.

---

### User Story 2 - Resumo do período em cartões (Priority: P2)

Acima do gráfico, três leituras rápidas: a melhor carga do período, a variação
desde o primeiro ponto até o último, e a data do último treino daquele
exercício com a carga e as repetições daquele dia.

**Why this priority**: O gráfico sozinho exige ler o eixo. Os cartões respondem
“qual foi o pico” e “estou melhor ou pior que no começo” sem interpretar a linha.

**Independent Test**: Com pelo menos dois pontos, os cartões mostram o maior
peso, a diferença assinada entre o último e o primeiro ponto, e a data do
último ponto.

**Acceptance Scenarios**:

1. **Given** vários pontos, **When** a tela abre, **Then** o cartão de melhor carga mostra o maior peso entre os pontos, com a unidade.
2. **Given** o primeiro ponto e o último, **When** a variação é lida, **Then** ela é o último menos o primeiro, em carga e em repetição, com sinal.
3. **Given** um único ponto, **When** a variação é lida, **Then** a variação é zero e o último treino é esse único dia.

---

### User Story 3 - Chegar na evolução pelo histórico (Priority: P2)

A entrada fica no histórico de treinos, num atalho “Evolução”. A lista de
exercícios contém só os que a pessoa já registrou, em ordem alfabética. O
primeiro da lista vem selecionado.

**Why this priority**: Sem a entrada, o gráfico não é descobrível. A lista
evita digitar um nome que não existe no histórico.

**Independent Test**: Na tela de histórico, acionar Evolução e ver a lista
preenchida com os exercícios dos treinos carregados.

**Acceptance Scenarios**:

1. **Given** a pessoa está no histórico, **When** aciona Evolução, **Then** abre a tela de evolução do próprio usuário.
2. **Given** treinos com vários exercícios, **When** a lista abre, **Then** cada exercício aparece uma vez, em ordem alfabética.
3. **Given** nenhum treino com série, **When** a tela abre, **Then** uma mensagem diz que ainda não há série para comparar, sem gráfico vazio enganoso.

---

### Edge Cases

- Séries só de aquecimento ou preparação num dia não geram ponto naquele dia.
- Carga em unidades diferentes (kg, lbs, placa) não compartilham o mesmo eixo. O gráfico usa a unidade com mais dias. As demais ficam de fora, com um aviso de quantos dias foram deixados de lado.
- Série sem unidade entra como kg.
- Dois treinos no mesmo dia civil contam como um único ponto: a série de trabalho mais pesada entre eles.
- Falha ao carregar o histórico mostra erro e um jeito de tentar de novo.
- Exercício com um único ponto desenha o ponto e os cartões, sem sugerir tendência.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: A pessoa autenticada vê apenas as séries dos próprios treinos.
- **FR-002**: A pessoa escolhe um exercício entre os que já aparecem no histórico.
- **FR-003**: Cada ponto representa um dia civil e a série de trabalho de maior carga naquele dia; em empate de carga, a de mais repetições.
- **FR-004**: Aquecimento e preparação não contam como série de trabalho.
- **FR-005**: O gráfico mostra carga e repetição ao longo das datas, na ordem cronológica.
- **FR-006**: A pessoa lê a melhor carga do período, a variação do primeiro ao último ponto (carga e repetição, com sinal) e a data do último ponto.
- **FR-007**: Unidades diferentes não são somadas nem plotadas no mesmo eixo. Prevalece a unidade com mais dias.
- **FR-008**: Sem série de trabalho, a tela explica que não há o que comparar.
- **FR-009**: A entrada fica no histórico de treinos.

### Key Entities

- **Ponto de evolução**: dia, exercício, carga, repetição e unidade. Um por dia e por unidade.
- **Série de trabalho**: série registrada que não é aquecimento nem preparação.
- **Resumo do período**: melhor carga, variação assinada e último dia.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Com o histórico já carregado, a pessoa escolhe um exercício e vê o gráfico em menos de 5 segundos, sem novo cadastro.
- **SC-002**: Em uma amostra de dias com aquecimento e trabalho, 100% dos pontos usam a série de trabalho mais pesada, nunca o aquecimento.
- **SC-003**: Quando a carga cai do primeiro ao último ponto, a variação exibida é negativa em 100% desses casos.
- **SC-004**: A pessoa encontra a evolução a partir do histórico em um único toque.

## Assumptions

- A v1 usa os treinos que o histórico já lista. Não cria treino, não altera série e não estima carga faltante.
- “Melhor do dia” é a maior carga de trabalho, não a soma do volume.
- O dia civil segue o fuso do aparelho.
- Um único eixo mistura só uma unidade. Conversão entre kg, lbs e placa fica fora da v1.
- O visual de apoio são cartões de leitura rápida mais um gráfico de duas linhas, no espírito de um painel de acompanhamento.
