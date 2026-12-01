# Quickstart: Menu de Máquina no Card de Exercício

Feature: 012-exercise-station-menu | Data: 2026-10-08

Guia de validação manual + automatizada dos cenários de aceite da
[spec](./spec.md). Referências de comportamento detalhado:
[contracts/ui-contract.md](./contracts/ui-contract.md).

## Pré-requisitos

- App rodando com backend acessível (ou dados locais) e usuário logado.
- Dados de teste no módulo `training_place`:
  - Cenário A: **1 academia** com **1 estação** para o exercício alvo
    (equipamento Máquina/Cabo/Smith) → pré-seleção esperada.
  - Cenário A2: **várias estações** para o exercício alvo → pré-seleção da
    mais recentemente usada (última usada).
  - Cenário B: **1 academia** com **2+ estações** para o exercício alvo →
    escolha manual esperada ao trocar.
  - Cenário C: **sem estações** para o exercício alvo → estado vazio do
    seletor.
- Exercício de treino com equipamento que exige estação (gate verdadeiro) e um
  com equipamento livre (Barra/Haltere — gate falso) para contraste.

## Validação manual (fluxo ao vivo: `/workout/execution`)

### Cenário 1 — Sem estação: sem CTA na fileira (SC-01)

1. Abra um treino (execução ou retroativo) com exercício de máquina.
2. **Esperado**: fileira de chips mostra histórico + sugestão IA; **sem** chip
   "Escolher máquina".
3. Abra o menu ⋮ do card.
4. **Esperado**: itens `Editar`, `Escolher máquina` (e `Remover` se sessão).

### Cenário 2 — Escolher pelo menu em ≤3 toques (SC-02)

1. No estado do cenário 1, toque ⋮ → `Escolher máquina`.
2. No seletor, escolha uma estação (ou cadastre inline no cenário C).
3. **Esperado**: seletor fecha, chip com nickname aparece na fileira; histórico
   e sugestão passam a refletir a estação.

### Cenário 3 — Trocar via chip em ≤2 toques (SC-03)

1. Com estação selecionada, toque no chip do nickname.
2. Escolha outra estação.
3. **Esperado**: nickname atualizado no chip.

### Cenário 4 — Limpar via menu em ≤2 toques (SC-03)

1. Com estação selecionada, abra ⋮.
2. **Esperado**: itens `Alterar máquina` e `Remover máquina` presentes.
3. Toque `Remover máquina`.
4. **Esperado**: chip some; menu volta a `Escolher máquina`; exercício, séries
   e técnicas permanecem intactos.

### Cenário 5 — Pré-seleção (Cenário A de dados)

1. Configure estações elegíveis (1 única, ou várias — a mais recentemente
   usada será escolhida).
2. Adicione o exercício ao treino (stationId null).
3. **Esperado**: estação mais recentemente usada associada automaticamente
   (0 toques), chip do nickname aparece; **nenhum** chip "Escolher máquina" em
   momento algum.

### Cenário 6 — Regressões (DEVE permanecer igual)

- Equipamento Barra/Haltere: **nenhum** item de máquina no menu e **nenhum**
  chip, mesmo com estações cadastradas.
- Modo template (plano da sessão): itens de máquina e chip ausentes.
- Múltiplas academias: seletor/pré-seleção respeitam a academia do treino
  (comportamento atual).
- `Remover` (exercício) continua removendo o exercício inteiro, distinto de
  `Remover máquina`.

## Validação automatizada

```bash
# A partir de iron_log/
flutter test test/features/training_place/ test/features/workout_day/
```

Suites esperadas:

- `station_equipment_gate_test.dart` — inalterado e verde.
- `station_gym_scope_test.dart` (novo) — resolução 0/1/N academias.
- `station_context_chip_test.dart` (novo) — chip só com seleção; tap abre
  picker; sem long-press.
- `exercise_card_station_menu_test.dart` (novo) — itens do menu por estado;
  `Remover máquina` limpa só a estação; gate de modo template; fileira sem CTA
  sem seleção.

## Critérios de aceite resumidos

| Cenário | Aceite |
|---------|--------|
| Sem estação | Sem chip CTA; menu tem "Escolher máquina" |
| Com estação | Chip nickname visível; menu tem "Alterar/Remover máquina" |
| Troca | Chip → seletor (2 toques) |
| Limpar | Menu → "Remover máquina" (2 toques), preserva exercício |
| Pré-seleção | Candidata(s) existente(s): última usada aplicada automaticamente, 0 toques, sem chip vazio |
