# Quickstart: Contexto da home

## Pré-requisitos

App `iron_log` na branch `017-home-context`, com rotina salva e pelo menos dois treinos concluídos em dias diferentes.

## Teste automático

Na raiz de `iron_log`:

```text
flutter test test/features/home/
```

Esperado: a sequência conta dias civis seguidos e zera se o último treino foi antes de ontem. Dois treinos no mesmo dia viram dois nomes e um dia na sequência. Dia sem sessão vira "Treino avulso". Meta padrão não é exibida.

## Conferência manual

1. Abrir a home. Continuam visíveis nome, sequência, calendário, card, ações rápidas e mês.
2. A data de hoje está no título do calendário. Não há outra linha só com o dia e o mês.
3. Um dia com Upper 1 mostra Upper 1. Um dia com dois treinos mostra os dois nomes.
4. A sequência mostra o número e "dias seguidos".
5. Nenhum card diz que há treinos novos para descobrir. "Criar rápido" abre a criação rápida. O card da lista abre as rotinas.
6. O mês não mostra meta 12.
7. Sair e voltar. O nome não vira texto de carregamento e o card não vira esqueleto.
8. Modo avião com dados salvos: os blocos continuam e há aviso de sem conexão.

Estados: [contracts/home-context-ui.md](./contracts/home-context-ui.md). Campos: [data-model.md](./data-model.md).
