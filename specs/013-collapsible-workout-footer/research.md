# Research: Rodapé da Sessão de Treino Colapsável

Feature: 013-collapsible-workout-footer | Branch: `013-collapsible-workout-footer` | Data: 2026-10-08

## R-1: Como tornar o rodapé arrastável sem mudar o mecanismo da tela?

**Finding**: `FooterActions` é renderizado em `bottomNavigationBar` de
`workout_day_screen.dart` (não é overlay nem sheet). `DraggableScrollableSheet`
exige estar em uma camada que preencha a tela e mudaria o mecanismo de layout
da tela inteira.

**Decision**: Manter `FooterActions` como widget em `bottomNavigationBar` e
implementar máquina de estados local de dois níveis (`standard`, `peek`) com
transição animada (`AnimatedSize`/`AnimatedSwitcher`) e gesto de arraste com
limiar na área superior (handle + linha de título, hit area ≥48dp).

**Rationale**: Diff mínimo, zero mudança na tela hospedeira, zero risco aos
fluxos funcionais (FR-08). O requisito é colapso em dois estados com snap —
não arraste contínuo —, então animação por limiar é suficiente e mais simples.

**Alternatives considered**: `DraggableScrollableSheet` — rejeitado
(incompatível com `bottomNavigationBar`; refatoração da tela, fora do escopo).
Pacotes de bottom sheet — rejeitado (nova dependência para algo que o
framework nativo cobre).

## R-2: Relação entre o novo nível de colapso e `_suggestionsMinimized`

**Finding**: Hoje o rodapé já tem um recolhimento parcial:
`_suggestionsMinimized` oculta a faixa de chips + ajuda do assistente,
controlado pelo botão `expand_more/expand_less` e sincronizado com
`workoutStarted` em `didUpdateWidget` e na troca de exercício focado.

**Decision**: `_suggestionsMinimized` permanece exatamente como está
(ortogonal, dentro do nível padrão). O novo estado `peek` é um nível acima
(mais colapsado): oculta o assistente inteiro. Ao sair do peek, restaura o
`_suggestionsMinimized` que o usuário tinha antes. A transição
`workoutStarted` false→true, além da regra atual, também traz peek→padrão.

**Rationale**: Preserva o comportamento existente (FR-08, SC-03) sem duplicar
nem reinterpretar o toggle atual; evita estados contraditórios (US2).

**Alternatives considered**: Unificar os dois mecanismos em um único enum de
3 níveis (expandido/padrão/peek) — rejeitado nesta fase: reescreveria a
semântica do toggle atual com risco de regressão; pode ser reavaliado no
refactor futuro.

## R-3: O que exatamente fica visível no peek?

**Finding**: Componentes atuais do rodapé: handle (36×2.5), header de sessão
(título 18px + linha de resumo "N exercícios • ~min"), assistente de cargas
(linha header + chips + dica), ações (1–3 botões conforme momento: Iniciar /
Finalizar+Descartar / Salvar Treino manual).

**Decision**: Peek = handle + linha compacta única (título da sessão +
resumo inline truncado) + `_buildActions` (mesmos botões de hoje). O botão
expand migra para a linha compacta (posição direita). Altura alvo ≈ 108–124dp
(vs ~230–260dp do padrão com assistente expandido), garantindo ≥25% de área
extra da lista (SC-01) em telas típicas.

**Rationale**: Cumpre FR-02 ("só o essencial") e mantém os CTAs com as
mesmas condições de loading/disabled (FR-06) — `_buildActions` é reutilizado
sem alteração.

## R-4: Como o gesto não conflita com o scroll da lista nem com o teclado?

**Finding**: A lista de exercícios vive no corpo da tela (scroll próprio); o
rodapé não é rolável. O teclado é tratado pela tela (safe area existente no
`SafeArea(top: false)` do rodapé).

**Decision**: `GestureDetector` com `onVerticalDrag*` apenas na área superior
(handle + linha de título) com `behavior` que não bloqueia os filhos
(`translucent`); limiar de decisão ~48px acumulados. Nenhuma interação com
o mecanismo de teclado/safe area (escopo OUT).

**Rationale**: FR-09 (lista ilesa) + menor superfície de risco; gesto
limitado à "alça" é o padrão mental de bottom sheet.

## R-5: Fase 2 — snap extra na sheet modal é seguro?

**Finding**: `SessionExercisesSheet` usa `DraggableScrollableSheet` com
`minChildSize: 0.34`, `snapSizes: [0.34, 0.92]`, toggle do handle por
ponto médio e expand automático ao `workoutStarted` / ao abrir lista.

**Decision**: (Fase 2) Adicionar snap `~0.14` em `snapSizes` e baixar
`minChildSize`; ajustar o toggle do handle para alternar entre extremos
considerando os três pontos; expandir ao máximo ao iniciar treino segue
igual. Conteúdo essencial no peek da sheet: handle + título.

**Rationale**: Mudança de constantes + toggle localizado; nenhum fluxo
funcional da sheet muda. Fase 2 é condicional à avaliação pós-Fase 1
(recomendação da spec).
