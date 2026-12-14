# Quickstart: Home focada

## Pré-requisitos

App `iron_log` na branch `016-focus-home`, com uma conta que já tenha rotina salva neste aparelho.

## Teste automático

Na raiz de `iron_log`:

```text
flutter test test/features/home/
```

Esperado: a função da próxima sessão ignora o dia da semana; depois da última sessão da ordem volta à primeira; rascunho não finalizado vence; escolha manual do mesmo dia vence a próxima; outro dia descarta a escolha; resumo ausente não vira zero nem meta.

## Conferência manual

1. Abrir a home com rotina salva. O card aparece sem esqueleto. Há um botão Começar. Não há grade "Ações rápidas", sequência, calendário nem data solta.
2. Sair para Histórico e voltar. Nome e card não somem nem viram "Carregando...".
3. Com um treino não finalizado, o botão é Continuar e abre esse treino.
4. Trocar a sessão no card, fechar e abrir a home no mesmo dia. A sessão escolhida permanece. No dia seguinte, volta a ser a próxima do plano.
5. Concluir uma sessão. A abertura seguinte mostra a sessão seguinte da ordem.
6. Sem resumo do mês salvo, a linha do mês não aparece. Com resumo, mostra treinos e séries, sem meta.
7. Modo avião com rotina já salva: o card continua e há aviso de sem conexão.
8. Trocar de conta: não aparece nome, sessão escolhida nem mês da conta anterior.

Detalhe de estados: [contracts/home-ui.md](./contracts/home-ui.md). Campos: [data-model.md](./data-model.md).
