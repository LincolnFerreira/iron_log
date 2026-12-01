# Feature Specification: Rodapé da Sessão de Treino Colapsável

**Feature Branch**: `013-collapsible-workout-footer`

**Created**: 2026-10-08

**Status**: Draft

**Input**: User description: "Permitir que o painel inferior da sessão de treino (resumo + 'Iniciar treino' / assistente de cargas) colapse mais ao gesto de puxar para baixo, liberando área da lista de exercícios — sem alterar o comportamento funcional atual."

## User Scenarios & Testing *(mandatory)*

> **Escopo de superfícies (decisão)**: Esta feature cobre **em fases**.
> **Fase 1 (MVP)**: rodapé fixo da tela do dia (`FooterActions`, o painel com
> resumo + "Iniciar treino" + assistente de cargas). **Fase 2 (opcional,
> P3)**: sheet modal da sessão (`SessionExercisesSheet`), que já é arrastável
> hoje e ganharia apenas um novo ponto de encaixe inferior. A recomendação é
> entregar a Fase 1 primeiro e avaliar a Fase 2 só se o ganho de área for
> insuficiente.

### User Story 1 - Puxar o rodapé para baixo e ganhar área de lista (Priority: P1)

Durante a montagem de um treino (ou durante a execução), o usuário quer ver
mais exercícios da lista ao mesmo tempo. Hoje o rodapé fixo ocupa uma altura
fixa com resumo + assistente de cargas + botões, reduzível apenas parcialmente
pelo botão de expandir/recolher o assistente. Com esta feature, o usuário
puxa a área superior do rodapé (handle visual ou área do título) para baixo
e o painel entra num estado "mínimo/peek": apenas o essencial permanece
visível — handle, título/resumo curto da sessão e os botões de ação
principais. O assistente de cargas (chips de peso, contadores e texto de
ajuda) fica oculto neste estado, liberando materialmente mais pixels da
lista de exercícios.

**Why this priority**: É o ganho central da feature — mais área útil de lista
com um gesto natural de bottom sheet, sem tocar em nenhum fluxo funcional.

**Independent Test**: Em uma tela típica, medir a altura do rodapé no estado
padrão e no estado peek após arrastar o handle para baixo; verificar que no
estado peek restam visíveis handle, título/resumo e CTAs principais.

**Acceptance Scenarios**:

1. **Given** o rodapé no estado padrão (atual), **When** o usuário arrasta o
   handle (ou área superior do painel) para baixo, **Then** o painel colapsa
   para o estado peek com animação e a lista de exercícios ganha área visível
   correspondente.
2. **Given** o rodapé no estado peek, **When** o usuário arrasta a área
   superior para cima (ou toca no handle), **Then** o painel retorna ao
   estado padrão.
3. **Given** o estado peek ativo, **When** o usuário observa o rodapé, **Then**
   permanecem visíveis: o handle, o título/resumo curto da sessão (uma linha)
   e os botões de ação principais do estado atual (Iniciar treino / Finalizar
   + Descartar / Salvar Treino, conforme o momento).
4. **Given** um arraste parcial e solto, **When** o gesto termina entre os
   dois níveis, **Then** o painel encaixa (snap) no nível mais próximo.
5. **Given** uma tela típica, **When** comparado ao estado padrão atual,
   **Then** o estado peek libera pelo menos 25% mais área visível da lista de
   exercícios.

---

### User Story 2 - Botão expand coerente com os novos estados (Priority: P1)

O usuário que hoje usa o botão de expandir/recolher o assistente de cargas
não deve encontrar comportamento contraditório após a adição dos níveis de
colapso. O botão existente continua funcionando como toggle do assistente
dentro do estado padrão, e deve refletir/permitir sair do estado peek de
forma coerente (sem duplicar lógica nem criar estados conflitantes).

**Why this priority**: Sem coerência do toggle existente, haveria duas
"verdades" de estado visual no mesmo painel — fonte de bugs e confusão.

**Independent Test**: Alternar entre gestos de arraste e toques no botão
expand, verificando que o painel sempre está em exatamente um dos estados
definidos e que a seta do botão corresponde ao estado exibido.

**Acceptance Scenarios**:

1. **Given** o rodapé no estado peek, **When** o usuário toca no botão de
   expand existente, **Then** o painel volta ao estado padrão (mesmo efeito
   de sair do peek pelo gesto) e o ícone do botão reflete o estado resultante.
2. **Given** o rodapé no estado padrão, **When** o usuário usa o botão expand
   para ocultar o assistente, **Then** o comportamento é equivalente ao de
   hoje (apenas o assistente se recolhe; sem entrar em peek automaticamente).
3. **Given** qualquer sequência de gestos e toques, **When** o painel é
   observado, **Then** ele está sempre em exatamente um dos estados definidos
   (padrão ou peek) — nunca num estado intermediário ou ambíguo.

---

### User Story 3 - Ações essenciais acessíveis no estado colapsado (Priority: P2)

No estado peek, o usuário não perde a capacidade de agir: iniciar o treino,
finalizar/descartar (quando em execução) ou salvar o treino manual permanecem
acessíveis com um toque, nas mesmas condições de habilitação/loading de hoje.
Ao tocar em um CTA no estado peek, a ação é executada normalmente.

**Why this priority**: Garante que o ganho de área não custe acessibilidade
das ações — requisito de aceitação da feature.

**Independent Test**: Colapsar ao peek e executar cada ação principal em
cada momento do fluxo (pré-início, execução, manual), confirmando que os
callbacks disparados e os estados de loading/disabled são os mesmos de hoje.

**Acceptance Scenarios**:

1. **Given** o rodapé em peek antes do treino iniciar, **When** o usuário
   toca em "Iniciar treino", **Then** o treino inicia exatamente como hoje
   (mesmo callback, mesmas condições).
2. **Given** o rodapé em peek com treino em execução, **When** o usuário toca
   em "Finalizar Treino" ou no botão de descartar, **Then** as ações
   funcionam como hoje.
3. **Given** o treino iniciado, **When** o rodapé entra no estado padrão
   pela regra atual (expansão automática do assistente), **Then** o
   comportamento é o mesmo de hoje — a expansão automática não é suprimida
   nem alterada pela existência do peek.

---

### User Story 4 - (Fase 2, opcional) Snap inferior extra na sheet modal da sessão (Priority: P3)

Se, após a Fase 1, a necessidade de área persistir na superfície da sheet
modal da sessão, a sheet ganha um novo ponto de encaixe inferior menor que o
mínimo atual, permitindo encolher além do estado de hoje, mantendo o snap
superior e a regra de expansão automática ao iniciar treino. O toque no
handle continua alternando entre os extremos.

**Why this priority**: A sheet já é arrastável; o ganho é incremental e
depende de decisão pós-Fase 1.

**Independent Test**: Arrastar a sheet modal para baixo e verificar que ela
encaixa num nível inferior ao mínimo atual, com o conteúdo essencial
visível, e que iniciar treino ainda a expande ao máximo.

**Acceptance Scenarios**:

1. **Given** a sheet modal aberta no mínimo atual, **When** o usuário arrasta
   para baixo, **Then** ela encaixa num novo nível peek inferior ao mínimo de
   hoje.
2. **Given** a sheet em peek, **When** o treino é iniciado, **Then** a sheet
   expande ao máximo exatamente como hoje.
3. **Given** a sheet em qualquer nível, **When** o usuário toca no handle,
   **Then** alterna entre os extremos de forma coerente com os novos níveis.

---

### Edge Cases

- **Arraste durante carregamento (loading)**: os botões permanecem com as
  mesmas condições de disabled/loading; o gesto de colapso não interfere
  (o painel pode colapsar, os CTAs apenas permanecem desabilitados como hoje).
- **Teclado aberto**: o comportamento de safe area/teclado não é alterado;
  colapsar com teclado aberto simplesmente oculta o assistente (o ajuste de
  teclado segue o mecanismo existente da tela).
- **Rodapé sem exercícios**: quando a lista de exercícios está vazia, o
  rodapé não é exibido (comportamento atual) — nenhum estado peek se aplica.
- **Troca de exercício focado**: a re-seed do assistente de cargas (regra
  atual de troca de exercício) não é afetada pelo nível de colapso; se o
  painel está em peek e o foco muda, ele permanece em peek (não força
  expansão — a única expansão automática continua sendo a do início do
  treino).
- **Scroll da lista até o fim**: o rodapé colapsado não intercepta gestos da
  lista; apenas a área superior do painel responde ao arraste.
- **Acessibilidade/toque alternativo**: usuários que não descobrem o gesto
  continuam com o botão expand como caminho para ocultar o assistente
  (equivalência com hoje, US2).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-01**: O rodapé fixo da tela do dia MUST oferecer pelo menos dois
  níveis de altura: "padrão" (idêntico ao atual) e "mínimo/peek".
- **FR-02**: No estado peek, o rodapé MUST exibir apenas: handle visual,
  título/resumo curto da sessão (uma linha) e os botões de ação principais
  do momento; o assistente de cargas (chips, contadores, dicas e avisos)
  MUST ficar oculto.
- **FR-03**: O sistema MUST permitir entrar no estado peek por gesto vertical
  de arraste para baixo na área superior do rodapé (handle e/ou área do
  título) e retornar ao padrão arrastando para cima ou tocando o handle.
- **FR-04**: Um arraste solto entre os níveis MUST encaixar (snap) no nível
  mais próximo, com animação equivalente à do produto hoje.
- **FR-05**: O botão expand existente MUST permanecer funcional como toggle
  do assistente no estado padrão (experiência equivalente à de hoje) e MUST
  sair do peek quando acionado com o painel colapsado, mantendo ícone
  coerente com o estado exibido.
- **FR-06**: Os CTAs principais (Iniciar treino, Finalizar, Descartar,
  Salvar Treino manual) MUST permanecer visíveis e utilizáveis no estado
  peek, com os mesmos callbacks, condições de loading/disabled e lógica de
  foco de hoje.
- **FR-07**: A expansão automática ao iniciar o treino (regra atual) MUST
  permanecer inalterada e MUST prevalecer sobre o estado peek.
- **FR-08**: Nenhum fluxo funcional MUST ser alterado: iniciar treino,
  salvar rascunho, assistente quando o treino está iniciado, animação ao
  passar `workoutStarted` e toggle atual onde já existe comportam-se como
  hoje.
- **FR-09**: Apenas a área superior do rodapé (handle/área do título) MUST
  responder ao gesto de arraste; a lista de exercícios MUST NOT ter seu
  scroll ou gestos afetados.
- **FR-10**: (Fase 2) Se implementada a sheet modal da sessão, ela MUST
  ganhar um snap inferior menor que o mínimo atual, mantendo o snap superior
  e a regra de expandir ao máximo ao iniciar treino.

### Key Entities *(include if feature involves data)*

- **Estado visual do rodapé**: nível de colapso (padrão | peek) — estado
  puramente de apresentação, sem persistência entre sessões.
- **Momento do treino**: pré-início, execução ao vivo, manual/retroativo —
  determina quais CTAs são essenciais no peek (regras atuais).

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-01**: No estado peek, a área visível da lista de exercícios aumenta em
  pelo menos 25% em comparação ao estado padrão atual, em telas típicas
  (verificável por medição de altura do painel).
- **SC-02**: 100% das ações essenciais (Iniciar/Finalizar/Descartar/Salvar)
  permanecem acessíveis com 1 toque no estado peek, com os mesmos resultados
  funcionais de hoje.
- **SC-03**: Usuários que utilizam apenas o botão expand obtêm experiência
  equivalente à atual (zero mudança de comportamento nos fluxos existentes —
  validado pelos testes existentes continuando verdes).
- **SC-04**: O usuário transita entre padrão e peek em um único gesto, com
  encaixe animado em ≤1s a partir de soltar o dedo.
- **SC-05**: Em nenhuma circunstância o painel fica em estado ambíguo
  (nenhum dos dois níveis definidos) após gesto ou toque.

## Assumptions

- Escopo mínimo recomendado: apenas o rodapé fixo (`FooterActions`) na Fase
  1; a sheet modal da sessão é Fase 2 opcional (US4, P3).
- "Essencial no peek" = handle + título/resumo curto (uma linha) + CTAs
  principais. O resumo secundário (contagem de exercícios/estimativa de
  minutos) pode permanecer na mesma linha do título ou ser omitido no peek —
  detalhe de layout decidido no plano, desde que a meta de SC-01 seja
  atingida.
- O estado de colapso é efêmero (não persiste entre aberturas da tela); ao
  reabrir a tela, o rodapé começa no estado padrão atual.
- O gesto de arraste é adicional ao toggle por botão; o botão expand existente
  permanece como caminho acessível/descobrível.
- Nenhuma mudança de navegação, dados, sync ou backend.

## Dependencies

- Comportamento atual do rodapé (callbacks de iniciar/finalizar/descartar/
  salvar, lógica `workoutStarted`, foco do assistente) é dependência
  congelada — a feature apenas adiciona estados de colapso por cima.
- Coerência visual com a sheet modal existente (handle já presente nas duas
  superfícies) — sem dependência de código compartilhada obrigatória.
