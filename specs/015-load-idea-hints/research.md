# Research: Palpite de carga

## Decisão: margem no eixo do gráfico

**Decision**: O eixo horizontal começa antes do índice 0 e termina depois do último índice, cerca de 0,65 de ponto para cada lado.

**Rationale**: Os pontos deixam de encostar na borda sem mudar a escala da carga nem a rolagem.

**Alternatives considered**: Aumentar só a largura do cartão. Isso não afasta o ponto da borda do desenho.

## Decisão: palpite local, não serviço

**Decision**: Subir, Manter e Segurar são calculados no aparelho a partir dos pontos de trabalho já usados na evolução.

**Rationale**: A spec pede um palpite no momento de abrir a sessão. Não há regra nova no servidor e o treino continua offline.

**Alternatives considered**: Pedir sugestão a um serviço. Isso adiciona espera e trata o palpite como prescrição.

## Decisão: uma linha só

**Decision**: O palpite usa a linha cujo último ponto é o mais recente: mesma sessão, mesmo aparelho e mesma unidade.

**Rationale**: kg e lb, ou dois aparelhos, não formam uma sequência de progressão.

**Alternatives considered**: Juntar todas as linhas do exercício. Mistura cargas que a evolução já separa.

## Decisão: limiares

**Decision**: Subir quando a janela recente (até 3 pontos) está na mesma carga, com tolerância de 0,5, e as repetições sobem pelo menos 3. O passo sugerido é +5 a partir de 40, +2,5 a partir de 20, e +1 abaixo disso. Segurar quando a última carga cai mais que 0,5 ou, na mesma carga, as repetições caem 2 ou mais. O resto com pelo menos 2 pontos é Manter.

**Rationale**: O exemplo da remada a 90 kg, de 5 para 9 repetições, cai em Subir com ideia perto de 95. Uma oscilação de uma repetição não vira queda.

**Alternatives considered**: Subir com qualquer repetição a mais. Gera palpite cedo demais.

## Decisão: aviso dispensável

**Decision**: O texto de palpite, profissional e conforto aparece no topo do treino e de novo ao tocar o sinal, até a pessoa pedir para não ver de novo. A escolha fica num arquivo local. Os ícones permanecem.

**Rationale**: A spec separa o aviso dos sinais.

**Alternatives considered**: Esconder também os ícones. A spec proíbe.
