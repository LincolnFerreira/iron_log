# Feature Specification: Sugestão de manter ou subir carga por exercício

**Feature Branch**: `018-exercise-load-guidance` (não criada: hook `before_specify` não executado)

**Created**: 2026-12-14

**Status**: Implementada. Regra de negócio e decisões: [decisoes.md](decisoes.md).

**Input**: User description: "Na tela de evolução, sugerir para cada exercício se o usuário deve manter a carga ou subir, com base no histórico de sessões e na quantidade de reps feitas."

## Clarifications

### Session 2026-12-14

- Q: Como definir a meta de reps para decidir entre "manter" e "subir carga"? → A: Híbrido: regra automática padrão + regra personalizada pelo usuário
- Q: Qual é o gatilho da regra automática para sugerir subir carga? → A: 4 ou mais treinos desde a última subida de carga
- Q: Qual é o histórico mínimo para exibir a sugestão? → A: 2 sessões do exercício
- Q: O que o usuário pode personalizar na regra? → A: Ambos (meta de reps e número de treinos), por exercício, com configuração simples e valores padrão já preenchidos

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Ver sugestão de carga por exercício (Priority: P1)

Como praticante, quero ver, na lista de exercícios de uma sessão e na tela de gráfico do exercício, uma sugestão clara de "manter carga" ou "subir carga", para decidir o peso do próximo treino sem analisar a tabela de pontos manualmente.

**Why this priority**: É o objetivo central da feature. Sem essa sugestão visível, a tela atual só mostra histórico e tendência.

**Independent Test**: Com um exercício que tenha histórico suficiente, abrir a lista da sessão e verificar que a sugestão aparece e corresponde à regra definida, sem abrir nenhuma outra tela.

**Acceptance Scenarios**:

1. **Given** um exercício cujas últimas sessões atingiram a meta de reps em todas as séries de trabalho, **When** o usuário abre a lista de exercícios da sessão, **Then** o item mostra a sugestão "Subir carga".
2. **Given** um exercício cujas últimas sessões não atingiram a meta de reps, **When** o usuário abre a lista de exercícios da sessão, **Then** o item mostra a sugestão "Manter carga".
3. **Given** um exercício com histórico insuficiente, **When** o usuário abre a lista, **Then** o item não mostra sugestão de carga, apenas o texto de tendência atual.
4. **Given** um exercício com sugestão, **When** o usuário abre a tela de gráfico desse exercício, **Then** a mesma sugestão aparece no bloco de resumo com a carga de referência para o próximo treino.

---

### User Story 2 - Entender o motivo da sugestão (Priority: P2)

Como praticante, quero saber em quais treinos a sugestão foi baseada, para confiar nela.

**Why this priority**: Sugestão sem justificativa tende a ser ignorada ou contestada; isso é secundário ao aparecimento da sugestão em si.

**Independent Test**: Abrir a tela de gráfico de um exercício com sugestão e verificar que o motivo (quantidade de sessões consideradas e reps atingidas) está descrito.

**Acceptance Scenarios**:

1. **Given** uma sugestão "Subir carga" baseada em N sessões, **When** o usuário abre a tela de gráfico, **Then** o texto informa que a sugestão considera as últimas N sessões e que a meta de reps foi atingida.

---

### Edge Cases

- O que acontece quando o exercício tem menos sessões do que o mínimo exigido pela regra? Não mostrar sugestão.
- Como o sistema trata séries de aquecimento? Séries de aquecimento são ignoradas, como já ocorre na evolução atual.
- Como o sistema trata exercícios com mais de uma forma de execução (`trackCount > 1`)? A sugestão é calculada por forma de execução, nunca misturando formas diferentes.
- Como o sistema trata carga mudada entre sessões (carga diferente da última)? A sugestão considera apenas sessões com a carga mais recente, ou reinicia a contagem.
- O que acontece sem conexão? A sugestão é calculada a partir dos dados locais, sem depender de rede.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: O sistema MUST exibir, para cada exercício com dados suficientes, uma das sugestões "Manter carga" ou "Subir carga" na lista de exercícios de uma sessão.
- **FR-002**: O sistema MUST exibir a mesma sugestão no resumo da tela de gráfico do exercício.
- **FR-003**: O sistema MUST calcular a sugestão apenas a partir de séries de trabalho, ignorando séries de aquecimento ou preparação.
- **FR-004**: O sistema MUST calcular a sugestão por forma de execução do exercício, sem misturar formas diferentes.
- **FR-005**: O sistema MUST NOT exibir sugestão quando o exercício tiver menos de 2 sessões.
- **FR-006**: O sistema MUST indicar quantas sessões foram consideradas na sugestão.
- **FR-007**: O sistema MUST usar, por padrão, uma regra automática baseada no histórico: sugerir subir carga quando o exercício tiver 4 ou mais treinos desde a última subida de carga. O usuário MAY definir a própria regra por exercício, com meta de reps e número de treinos, que substitui a automática enquanto estiver ativa. A configuração MUST começar com valores padrão já preenchidos e MUST poder ser ajustada em poucos toques.
- **FR-007a**: O sistema MUST informar ao usuário qual regra está ativa para cada exercício (automática ou personalizada) junto com a sugestão.
- **FR-008**: O sistema MUST reiniciar a contagem de sessões consideradas quando a carga de trabalho mudar.
- **FR-009**: A sugestão MUST ser apenas informativa; o sistema MUST NOT alterar registros de treino.
- **FR-010**: A sugestão MUST funcionar offline, usando apenas dados já armazenados localmente.
- **FR-011**: A sugestão "Subir carga" MUST ter uma animação sutil de destaque (uma única vez ao aparecer, sem loop). A cor do chip MUST variar conforme a sugestão: "Subir carga" em cor de destaque positivo, "Manter carga" em cor neutra. A animação MUST ser desativada quando o sistema pedir redução de movimento.

### Key Entities *(include if feature involves data)*

- **Exercício**: Nome e formas de execução. Já existe na evolução atual.
- **Sessão de exercício**: Conjunto de séries de trabalho de um exercício em um treino. Já existe na evolução atual.
- **Sugestão de carga**: Resultado calculado a partir das últimas sessões consideradas: manter, subir ou sem sugestão, mais a quantidade de sessões usadas.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: O usuário identifica a sugestão de um exercício em menos de 5 segundos, a partir da lista da sessão.
- **SC-002**: Em uma amostra de exercícios com histórico, 100% das sugestões exibidas são consistentes com a regra definida.
- **SC-003**: 90% dos usuários de teste conseguem explicar por que uma sugestão foi exibida, a partir da tela de gráfico.
- **SC-004**: Nenhum exercício com histórico insuficiente exibe sugestão.

## Assumptions

- A sugestão é apenas um indicador; o usuário decide a carga do próximo treino.
- O mínimo de 2 sessões para exibir sugestão foi definido na clarificação.
- Séries de aquecimento e preparação já são identificadas pelo código atual de evolução.
- Não há mudança de backend: os dados usados já são retornados pela evolução atual.
- Interface em português, como o restante do app.
