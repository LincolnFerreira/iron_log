# Quickstart: validação da sugestão de carga

**Date**: 2026-12-14 | **Plan**: [plan.md](plan.md) | **Contract**: [contracts/load-guidance-ui.md](contracts/load-guidance-ui.md)

## Pré-requisitos

- App rodando em dispositivo ou emulador com dados de teste.
- Pelo menos um exercício com histórico em duas sessões diferentes.
- Migração Drift v11 já está no app (a tabela `exercise_load_rules` sobe sozinha ao abrir).
- A regra de negócio implementada está em [decisoes.md](decisoes.md).

## Comandos

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test test/features/exercise_evolution
flutter run
```

## Cenários de validação

### 1. Sem sugestão com histórico insuficiente (FR-005)

1. Crie um exercício com uma única sessão.
2. Abra Evolução -> sessão -> lista de exercícios.
3. **Esperado**: o item do exercício não mostra chip de sugestão.

### 2. Sugestão automática "Subir carga" (User Story 1, cenário 1)

1. Registre o mesmo exercício, na mesma unidade, em 5 treinos sem subir a carga.
2. Abra a lista de exercícios da sessão.
3. **Esperado**: chip "Subir carga" com "Automática · 4 treinos".

### 3. Sugestão "Manter carga" (User Story 1, cenário 2)

1. Registre o mesmo exercício com carga igual em 2 treinos, com reps abaixo de 4 treinos.
2. **Esperado**: chip "Manter carga" com "Automática · 2 treinos".

### 4. Regra personalizada (User Story 2 e FR-007a)

1. Abra a tela de gráfico do exercício e toque em "Configurar regra".
2. Defina `minReps = 8` e `workoutsThreshold = 2`. Salve.
3. Registre 2 treinos com a mesma carga e 8 reps em cada.
4. **Esperado**: chip "Subir carga" com "Personalizada · 2 treinos", e a regra ativa aparece no card de resumo.

### 5. Offline (princípio I)

1. Ative o modo avião.
2. Edite a regra personalizada e salve.
3. **Esperado**: a regra é salva e aparece na tela. Sem rede, `pendingSync` fica verdadeiro. Ao sincronizar de novo, o app envia a regra e, se o servidor responder, marca como sincronizada.

### 6. Kg e lb não se misturam

1. Registre o exercício em kg em um treino e em lb em outro.
2. **Esperado**: a sugestão usa apenas a linha da unidade mais recente, e a unidade aparece no texto.

## Resultado desta entrega

Os cenários 1 a 6 foram cobertos por testes automáticos (domínio, widget, repositório, sync e migração Drift). O cenário 6 está em `exercise_evolution_test.dart` (`kg e lb não entram na mesma sugestão`). Não houve passagem manual no aparelho.

## Testes automatizados

- `load_guidance_test.dart`: cenários 2, 3 e 4 com dados sintéticos; limites (1 ponto, 2 pontos, carga com tolerância de 0,5 kg).
- `load_guidance_widget_test.dart`: chip aparece na lista, card aparece no gráfico, tela de regra salva e mostra erro amigável quando o Drift falha.
