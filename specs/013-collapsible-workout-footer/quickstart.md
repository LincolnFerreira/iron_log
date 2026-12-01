# Quickstart: Rodapé da Sessão de Treino Colapsável

Feature: 013-collapsible-workout-footer | Data: 2026-10-08

Guia de validação manual + automatizada dos cenários de aceite da
[spec](./spec.md). Comportamento detalhado:
[contracts/ui-contract.md](./contracts/ui-contract.md) e
[data-model.md](./data-model.md).

## Pré-requisitos

- App rodando, usuário logado, rotina com sessão contendo ≥3 exercícios.
- Dois pontos de entrada para cobrir os momentos do treino:
  - **Ao vivo**: Home → Iniciar treino (rodapé com "Iniciar treino").
  - **Retroativo**: Histórico → registrar treino passado (rodapé já iniciado,
    botão "Salvar Treino").

## Validação manual (Fase 1 — rodapé fixo)

### Cenário 1 — Entrar no peek por gesto (SC-01, US1)

1. Abra a tela do treino (pré-início). Observe a altura do rodapé padrão.
2. Arraste o handle (ou a linha do título) para baixo ≥ limiar.
3. **Esperado**: painel encaixa animado no estado peek — apenas handle, uma
   linha de título/resumo e CTAs; assistente de cargas oculto.
4. **Esperado**: a lista de exercícios mostra materialmente mais conteúdo
   (≥25% a mais que no padrão).

### Cenário 2 — Voltar ao padrão (US1)

1. Em peek, arraste a área superior para cima (ou toque no handle).
2. **Esperado**: painel volta ao estado padrão com animação.

### Cenário 3 — Arraste parcial (snap, FR-04)

1. Arraste a área superior para baixo menos que o limiar e solte.
2. **Esperado**: painel encaixa animado no nível mais próximo (sem ficar
   "no meio").

### Cenário 4 — Coerência do botão expand (US2)

1. No padrão, use o botão expand para recolher/abrir o assistente.
   **Esperado**: comportamento idêntico ao de hoje.
2. Em peek, toque no botão expand. **Esperado**: volta ao padrão; ícone
   coerente com o estado resultante.

### Cenário 5 — Ações essenciais no peek (SC-02, US3)

1. Pré-início, em peek: toque "Iniciar treino". **Esperado**: treino inicia
   como hoje; assistente expande (regra atual) e painel volta ao padrão.
2. Em execução, em peek: "Finalizar Treino" e descartar funcionam como hoje
   (mesmas confirmações).
3. Retroativo, em peek: "Salvar Treino" dispara o fluxo de duração/finish
   como hoje.
4. Estados de loading: em peek, os botões exibem loading/disabled como hoje.

### Cenário 6 — Sem regressão (SC-03)

1. Use a tela sem nunca arrastar: fluxos de iniciar/rascunho/assistente/
   foco de série idênticos aos de hoje.
2. `flutter test` completo verde (suites existentes do `workout_day`
   inalteradas passam sem modificação).

## Validação manual (Fase 2 — sheet modal, se implementada)

1. Abra a sheet da sessão, arraste para baixo além do mínimo atual → encaixa
   no novo peek (handle + título).
2. Suba/toggle do handle → comportamento coerente entre os 3 pontos.
3. Inicie o treino com a sheet em peek → expande ao máximo como hoje.

## Validação automatizada

```bash
# A partir de iron_log/
flutter test test/features/workout_day/
```

Suite nova esperada: `test/features/workout_day/footer_actions_collapse_test.dart`
(gesto → peek, peek → padrão, snap, coerência do expand, CTAs preservados,
transições `workoutStarted`).

## Critérios de aceite resumidos

| Cenário | Aceite |
|---------|--------|
| Peek por gesto | Assistente oculto; handle+título+CTAs visíveis; ≥25% área extra |
| Voltar | Gesto para cima / tap handle / botão expand |
| Snap | Arraste parcial encaixa no nível mais próximo |
| Ações no peek | 1 toque, mesmos callbacks e estados de loading |
| Sem regressão | Fluxos e testes existentes inalterados |
