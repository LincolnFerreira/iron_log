# Feature Specification: Menu de Máquina no Card de Exercício

**Feature Branch**: `012-exercise-station-menu`

**Created**: 2026-10-08

**Status**: Draft

**Input**: User description: "Reorganizar a escolha de máquina/estação no card de exercício — entrada pelo menu ⋮; chip de contexto visível apenas quando já houver estação selecionada."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Escolher máquina pelo menu ⋮ sem poluir o card (Priority: P1)

Usuário está registrando um treino e o card de um exercício que exige estação
(equipamento do tipo máquina, cabo ou Smith) ainda não tem máquina associada.
Hoje, um chip "Escolher máquina" ocupa permanentemente a fileira de chips do
card mesmo sem seleção. Após esta feature, quando nenhuma estação estiver
selecionada, a fileira de chips NÃO exibe nenhum CTA de máquina. A escolha
fica disponível no menu de três pontos (⋮) do card, junto das ações existentes
(Editar, Remover), como um item "Escolher máquina".

**Why this priority**: Elimina a poluição visual relatada pelo usuário e é o
caminho de descoberta primário para associar máquina — sem ele, o usuário não
consegue escolher máquina quando não há pré-seleção.

**Independent Test**: Abrir um treino com exercício de máquina sem estação
selecionada e verificar que a fileira de chips não mostra CTA de máquina e que
o menu ⋮ contém o item "Escolher máquina" que abre o seletor de estações.

**Acceptance Scenarios**:

1. **Given** um exercício que exige estação sem estação selecionada, **When** o
   card é renderizado, **Then** a fileira de chips NÃO contém o chip
   "Escolher máquina".
2. **Given** o mesmo estado, **When** o usuário abre o menu ⋮ do card, **Then**
   existe o item "Escolher máquina" (antes de "Remover").
3. **Given** o menu aberto, **When** o usuário toca em "Escolher máquina",
   **Then** o seletor de estações abre e, ao escolher uma estação, a associação
   é persistida no exercício e o card passa a identificar a máquina.
4. **Given** que a escolha requer no máximo 3 toques típicos, **When** o usuário
   escolhe a máquina pelo menu, **Then** o fluxo completo (abrir menu → item →
   escolher estação no seletor) é concluído em ≤3 toques.

---

### User Story 2 - Chip compacto apenas quando há máquina selecionada (Priority: P1)

Quando o exercício já possui uma estação selecionada, o card exibe um chip
compacto na fileira de chips mostrando o apelido (nickname) da estação —
identificação visível sem ocupar espaço de CTA permanente. Com máquina
selecionada, o item do menu muda para "Alterar máquina".

**Why this priority**: Garante que a informação de contexto (qual máquina) fica
visível durante o treino sem reintroduzir o CTA poluente; é a contraparte
visual do Item 1.

**Independent Test**: Selecionar uma estação para um exercício e verificar que
um chip com o nickname aparece na fileira de chips e que o menu ⋮ mostra
"Alterar máquina".

**Acceptance Scenarios**:

1. **Given** um exercício com estação selecionada, **When** o card é
   renderizado, **Then** a fileira de chips exibe um chip compacto com o
   nickname da estação (não o rótulo "Escolher máquina").
2. **Given** o chip visível, **When** o usuário toca no chip, **Then** o
   seletor de estações abre para troca direta (caminho mais curto de troca).
3. **Given** o menu ⋮ aberto com estação selecionada, **When** o usuário lê os
   itens, **Then** o item de máquina está rotulado "Alterar máquina" (não
   "Escolher máquina").

---

### User Story 3 - Limpar máquina pelo menu, sem depender de long-press (Priority: P2)

Com uma estação selecionada, o usuário consegue remover a associação sem
recorrer ao gesto escondido de long-press no chip: o menu ⋮ passa a oferecer
o item "Remover máquina" quando há seleção.

**Why this priority**: Descoberta da ação de limpeza — hoje é inacessível para
quem não conhece o long-press; corrige uma lacuna de usabilidade, mas depende
do menu já existir (US1).

**Independent Test**: Com estação selecionada, abrir o menu ⋮, tocar
"Remover máquina" e verificar que a associação é limpa e o chip desaparece.

**Acceptance Scenarios**:

1. **Given** um exercício com estação selecionada, **When** o usuário abre o
   menu ⋮, **Then** existe o item "Remover máquina".
2. **Given** o menu aberto, **When** o usuário toca em "Remover máquina",
   **Then** a estação deixa de estar associada ao exercício, o chip some da
   fileira e o item do menu volta a ser "Escolher máquina".
3. **Given** um exercício sem estação selecionada, **When** o menu ⋮ é aberto,
   **Then** o item "Remover máquina" NÃO é exibido.

---

### User Story 4 - Pré-seleção automática preservada (Priority: P2)

Quando existir ao menos uma estação candidata para o exercício (mesma regra
de escopo de academia de hoje, ordenada pela mais recentemente usada), o
sistema associa automaticamente a primeira candidata ao exercício, sem
precisar de interação — e sem exibir nenhum chip "vazio"/CTA antes disso. O
usuário percebe apenas o chip com o nickname já preenchido.

**Why this priority**: Preserva um comportamento existente que elimina toques
na maioria dos casos (usuário com uma academia e estações já usadas); sem ele,
a mudança de UI adicionaria atrito regressivo.

**Independent Test**: Cadastrar estações elegíveis para um exercício que exige
estação, abrir o treino e verificar que a estação mais recentemente usada é
associada automaticamente e o chip do nickname aparece, sem chip de CTA.

**Acceptance Scenarios**:

1. **Given** uma única estação candidata para o exercício, **When** o card é
   exibido com estação ainda não associada, **Then** a estação é associada
   automaticamente e o chip do nickname aparece, sem chip de CTA.
2. **Given** múltiplas estações candidatas, **When** o card é exibido, **Then**
   a estação mais recentemente usada é pré-selecionada automaticamente
   (comportamento atual de ordenação por último uso preservado).
3. **Given** que nenhuma estação foi pré-selecionada (nenhuma candidata),
   **When** o card é renderizado, **Then** nenhum chip de máquina "vazio" é
   exibido na fileira e o item "Escolher máquina" permanece no menu.

---

### Edge Cases

- **Múltiplas academias**: quando o usuário tem mais de uma academia
  cadastrada, a resolução da academia do treino (que define o escopo das
  estações candidatas) segue a regra atual; o seletor e a pré-seleção
  respeitam esse escopo.
- **Uma única academia**: o escopo das estações é a própria academia, sem
  pergunta adicional ao usuário.
- **Sem estações cadastradas**: quando não há nenhuma estação elegível para o
  exercício, o usuário recebe feedback claro (ex.: o seletor abre com estado
  vazio explicativo) em vez de um menu/seletor que parece quebrado. O item de
  menu continua acessível para permitir a verificação.
- **Exercício deixa de exigir estação**: se o equipamento do exercício muda
  (ou o exercício é trocado) para um tipo que não exige estação (barra,
  haltere, peso do corpo etc.), o chip de máquina some do card e o item de
  menu de máquina não é exibido; nenhuma associação residual é promovida à
  interface.
- **Remover exercício vs limpar estação**: "Remover" (menu) continua removendo
  o exercício inteiro do treino; "Remover máquina" limpa apenas a associação
  da estação, mantendo o exercício, séries e configurações intactas. As duas
  ações coexistem no menu de forma inequívoca (rótulos distintos).
- **Modo template**: o item de menu de máquina e o chip não aparecem quando o
  card é exibido no modo de plano/template (comportamento atual preservado).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-01**: O sistema MUST exibir o ponto de entrada para escolha de máquina
  apenas no menu de três pontos (⋮) do card de exercício enquanto nenhuma
  estação estiver selecionada — sem nenhum chip/CTA de máquina na fileira de
  chips nesse estado.
- **FR-02**: O item de menu de máquina MUST aparecer somente para exercícios
  cujo equipamento exija estação (mesma regra de elegibilidade atual:
  máquina, cabo ou Smith) e somente fora do modo template.
- **FR-03**: O rótulo do item de menu MUST refletir o estado: "Escolher
  máquina" quando não há estação selecionada e "Alterar máquina" quando há.
- **FR-04**: Ao acionar o item de menu, o sistema MUST abrir o mesmo seletor
  de estações usado hoje, mantendo intactas a resolução de academia, o escopo
  de estações candidatas, o registro de uso da estação escolhida e a
  persistência da associação no exercício.
- **FR-05**: Quando houver estação selecionada, o sistema MUST exibir um chip
  compacto na fileira de chips identificando a estação pelo nickname.
- **FR-06**: O toque no chip de estação selecionada MUST abrir o seletor de
  estações para troca direta (caminho mais curto de alteração).
- **FR-07**: O sistema MUST oferecer a limpeza da associação de estação por um
  caminho descobrível no menu ⋮ (item "Remover máquina"), disponível somente
  quando há estação selecionada, sem exigir long-press no chip.
- **FR-08**: O sistema MUST preservar a pré-seleção automática da estação
  quando existir ao menos uma estação candidata, associando a mais
  recentemente usada sem interação e sem exibir chip de CTA previamente.
- **FR-09**: Quando não houver estações elegíveis cadastradas, o sistema MUST
  apresentar feedback claro ao usuário ao acionar a escolha (estado vazio
  explicativo no seletor).
- **FR-10**: Quando o exercício deixar de exigir estação por equipamento, o
  sistema MUST ocultar o chip de máquina e o item de menu correspondentes.
- **FR-11**: A ação "Remover máquina" MUST afetar apenas a associação da
  estação — MUST NOT remover o exercício, suas séries ou configurações.
- **FR-12**: O histórico e a sugestão de carga do exercício MUST continuar
  respeitando a estação associada quando definida (comportamento inalterado).
- **FR-13**: A ordem e a copy dos itens do menu MUST ser consistentes com o
  menu unificado do card (Editar, ações de máquina, Remover), conforme
  alinhamento de produto.

### Key Entities *(include if feature involves data)*

- **Exercício de treino (workout)**: possui associação opcional com uma
  estação (identificador + nickname exibível) e um equipamento que determina
  se exige estação.
- **Estação (station)**: equipamento físico de academia com apelido
  (nickname); pertence ao escopo de uma academia; registro de uso recente
  (última utilizada) é mantido.
- **Academia (gym)**: agrupa estações; com uma academia, o escopo é direto;
  com múltiplas, segue a resolução de academia do treino atual.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-01**: Em 100% dos casos com estação não selecionada, a fileira de chips
  do card não exibe CTA de máquina (verificável por inspeção visual e teste de
  widget).
- **SC-02**: Um usuário consegue escolher a máquina pelo menu em até 3 toques
  típicos (menu → item → estação no seletor); com pré-seleção aplicável, 0
  toques.
- **SC-03**: Um usuário consegue trocar a máquina em até 2 toques a partir do
  chip (toque no chip → estação no seletor) e limpar a máquina em até 2 toques
  (menu → "Remover máquina").
- **SC-04**: Com estação selecionada, o card identifica a máquina visivelmente
  (chip com nickname) em 100% dos casos, sem exibir rótulo de CTA
  ("Escolher máquina") em nenhum estado.
- **SC-05**: O comportamento existente do seletor, da pré-seleção (última
  usada quando há candidatas), da regra de equipamento e do modo template é
  preservado sem regressões (testes existentes continuam passando, com
  ajustes apenas para a nova entrada via menu).

## Assumptions

- A UX mais simples para o chip é: toque no chip abre o seletor diretamente
  (troca em 1 toque no chip) e a limpeza fica exclusivamente no menu ⋮ —
  remove a dependência de long-press (gesto não descobrível) sem adicionar
  um segundo gesto ao chip.
- A copy dos itens em pt-BR: "Escolher máquina" (sem seleção), "Alterar
  máquina" (com seleção, para trocar pelo menu), "Remover máquina" (com
  seleção, para limpar). A ordem no menu segue o alinhamento com o menu
  unificado do card (Prompt 1): Editar → ações de máquina → Remover.
- A regra de elegibilidade (equipamentos máquina/cabo/Smith exigem estação) e
  o gate de modo template permanecem exatamente os mesmos de hoje.
- A pré-seleção automática (primeira candidata por último uso) e a resolução
  de academia (uma vs múltiplas) permanecem as mesmas de hoje; apenas a
  superfície de entrada muda. Decisão validada com o produto (2026-10-08):
  com múltiplas candidatas, a mais recentemente usada é pré-selecionada —
  sem regressão do auto-select.
- Nenhuma mudança de dados, sincronização ou backend é necessária: a
  associação de estação e a persistência já existentes são reutilizadas.

## Dependencies

- Alinhamento de produto com o menu unificado do ExerciseCard (Prompt 1) —
  copy e ordem dos itens devem ser consistentes entre as features.
- Comportamento existente preservado como dependência: seletor de estações,
  resolução de academia do treino, persistência da associação e gate por
  equipamento/modo.
