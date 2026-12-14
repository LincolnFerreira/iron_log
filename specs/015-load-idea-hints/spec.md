# Feature Specification: Palpite de carga

**Feature Branch**: `015-load-idea-hints`

**Created**: 2026-12-14

**Status**: Draft

**Input**: User description: "Folga nas pontas do gráfico de evolução e um palpite visual, no treino do dia, de subir, manter ou segurar a carga, com aviso de que é só uma ideia e pode ser dispensado."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver o primeiro e o último ponto do gráfico (Priority: P1)

Quem abre a evolução de um exercício consegue enxergar o primeiro e o último
ponto sem eles ficarem colados na borda. Dá para tocar ou ler esses pontos
com a mesma clareza dos pontos do meio.

**Why this priority**: Sem essa folga, o ponto mais recente, que é o que a
pessoa veio conferir, fica difícil de ver.

**Independent Test**: Abrir um gráfico com vários dias e confirmar que o
primeiro e o último ponto têm espaço nas laterais.

**Acceptance Scenarios**:

1. **Given** um exercício com pelo menos dois dias de trabalho, **When** a pessoa abre o gráfico, **Then** o primeiro e o último ponto não ficam encostados nas bordas horizontais.
2. **Given** um gráfico que rola para o lado, **When** a pessoa vai até o fim, **Then** o último ponto continua visível e tocável.

---

### User Story 2 - Ver o palpite ao começar a sessão de hoje (Priority: P1)

Ao abrir a sessão que vai treinar hoje, cada exercício com histórico nessa
mesma sessão mostra um sinal discreto: subir, manter ou segurar. A cor vem
junto com a palavra e com um ícone. Tocar o sinal explica a ideia em uma
frase, sem tratar isso como ordem.

**Why this priority**: O momento útil é antes de repetir a sessão, não numa
tela separada.

**Independent Test**: Com a mesma carga repetida e as repetições bem mais
altas, abrir de novo essa sessão e ver o sinal de subir nesse exercício.

**Acceptance Scenarios**:

1. **Given** a mesma carga em pelo menos duas vezes recentes e as repetições subiram de forma clara (por exemplo, de 5 para 9), **When** a pessoa abre de novo essa sessão, **Then** o exercício mostra "Subir" e uma ideia de testar um pouco mais, voltando perto das repetições do início dessa sequência.
2. **Given** a última vez ficou abaixo da anterior em carga ou em repetições, **When** a pessoa abre a sessão, **Then** o exercício mostra "Segurar".
3. **Given** não há folga clara para subir nem queda, **When** a pessoa abre a sessão, **Then** o exercício mostra "Manter".
4. **Given** o exercício não tem histórico de trabalho nessa sessão, **When** a pessoa abre a sessão, **Then** esse exercício não mostra palpite.

---

### User Story 3 - Entender que é um palpite e dispensar o aviso (Priority: P2)

Na primeira vez, a pessoa lê que o sinal é um palpite, que não substitui um
profissional e que só deve mudar a carga se estiver confortável. Ela pode
pedir para não ver mais esse texto. Os sinais nos exercícios continuam.

**Why this priority**: O aviso protege a pessoa, mas não pode repetir para
sempre depois que ela já entendeu.

**Independent Test**: Dispensar o aviso, sair e voltar à sessão, e confirmar
que o texto sumiu e os sinais permanecem.

**Acceptance Scenarios**:

1. **Given** a pessoa ainda não dispensou o aviso, **When** abre o treino do dia, **Then** vê o texto de palpite, conforto e profissional.
2. **Given** ela escolhe não mostrar o aviso de novo, **When** abre outro treino, **Then** o texto não aparece e os sinais de subir, manter e segurar continuam.
3. **Given** ela toca um sinal, **When** o aviso ainda está ativo, **Then** a explicação daquele exercício também lembra que é um palpite.

### Edge Cases

- Menos de dois dias de trabalho na mesma sessão e na mesma linha de carga: nenhum palpite.
- Carga em outra unidade ou em outro aparelho não entra na conta do palpite da linha atual.
- Aquecimento e preparação não contam como trabalho.
- Um exercício sem sinal não deixa um espaço vazio no lugar do ícone.
- Dispensar o aviso vale para os próximos treinos, não só para a tela aberta.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O gráfico de evolução MUST deixar espaço horizontal antes do primeiro ponto e depois do último.
- **FR-002**: No treino do dia, um exercício com histórico de trabalho na mesma sessão MUST mostrar no máximo um palpite: Subir, Manter ou Segurar.
- **FR-003**: Cada palpite MUST ser reconhecível pela palavra e por um ícone, não só pela cor.
- **FR-004**: Subir MUST aparecer quando a carga recente ficou estável e as repetições subiram de forma clara. A explicação MUST citar uma carga um pouco maior e a ideia de voltar perto das repetições do começo dessa sequência.
- **FR-005**: Segurar MUST aparecer quando a última vez ficou abaixo da anterior em carga ou em repetições.
- **FR-006**: Manter MUST aparecer quando há histórico suficiente e não se aplica Subir nem Segurar.
- **FR-007**: O palpite MUST usar só a linha mais recente daquela sessão, sem misturar unidade ou aparelho.
- **FR-008**: A pessoa MUST poder ler que o palpite não substitui um profissional e que a carga só muda se ela estiver confortável.
- **FR-009**: A pessoa MUST poder dispensar esse aviso. Depois disso, o aviso MUST permanecer oculto e os sinais MUST continuar visíveis.
- **FR-010**: Tocar o sinal MUST mostrar a frase da ideia daquele exercício.

### Key Entities

- **Palpite de carga**: Subir, Manter ou Segurar, com uma frase curta, ligado a um exercício de uma sessão.
- **Aviso de palpite**: texto de limite e conforto, com a escolha de não mostrar de novo.
- **Ponto do gráfico**: um dia de trabalho já usado na evolução, com carga e repetições.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Em um gráfico com dois ou mais pontos, a pessoa enxerga o primeiro e o último ponto sem encostar a borda, na primeira abertura.
- **SC-002**: Em uma sessão com exercícios elegíveis, a pessoa identifica o palpite de cada um em menos de 5 segundos, pela palavra, sem depender só da cor.
- **SC-003**: Depois de dispensar o aviso, ele não volta em 100% das sessões seguintes, e os sinais continuam nos exercícios que têm histórico.
- **SC-004**: Nos casos de carga estável com ganho claro de repetições, de queda e de histórico insuficiente, o sinal mostrado coincide com Subir, Segurar ou nenhum sinal, respectivamente.

## Assumptions

- O palpite aparece no treino do dia da sessão, não como uma tela nova.
- "Ganho claro" de repetições significa pelo menos três repetições a mais entre o começo e o fim de uma sequência recente com a mesma carga.
- A carga sugerida ao subir é um passo pequeno acima da carga atual, não um salto grande.
- O aviso dispensado fica guardado neste aparelho.
- Exercício sem duas marcas de trabalho na mesma sessão não recebe palpite.
- O gráfico continua sendo o da evolução já existente; esta feature só pede a folga nas pontas.
