# Research: Evolução do exercício

## Decision: fl_chart, já dependência do app

- **Decision**: Usar `fl_chart` (LineChart) para as duas linhas.
- **Rationale**: Está no `pubspec.yaml` (`fl_chart: ^1.2.0`) e ainda não é usado na UI. Evita uma segunda biblioteca de gráfico. O painel de referência é um conjunto de cartões de leitura rápida; o gráfico entra dentro desse painel.
- **Alternatives considered**: ApexCharts / ng2-charts (o exemplo é Angular; não rodam no Flutter). Syncfusion (licença e peso extra).

## Decision: calcular no cliente a partir de GET /workout

- **Decision**: Estender a leitura do DTO de série com `label` e `weightUnit` e agregar no domínio.
- **Rationale**: `findByUser` já inclui as séries com esses campos. `GET /workout/exercise/:id/last-sets` devolve só as últimas séries do treino mais recente e corta em 10. Não serve para uma linha no tempo.
- **Alternatives considered**: Endpoint novo de progressão. Adia a v1 e duplica uma agregação que cabe em memória no aparelho.

## Decision: um ponto por dia civil, maior carga de trabalho

- **Decision**: Ignorar rótulos `Warm-up` e `Feeder` (os rótulos do app). No dia, ficar com a maior carga; empate fica com mais repetições. Dia sem série de trabalho não gera ponto.
- **Rationale**: Combina com a regra já combinada na conversa da v1 e com os rótulos `SeriesEntry.backendLabel`.
- **Alternatives considered**: Plotar toda série (zigue-zague da sessão). Somar volume (não responde repetição × carga).

## Decision: uma unidade por gráfico

- **Decision**: A unidade com mais pontos prevalece. As outras são contadas num aviso e ficam fora do eixo. Unidade ausente conta como kg.
- **Rationale**: kg, lbs e placa não são a mesma escala. Conversão ficaria inventando dado.
- **Alternatives considered**: Três gráficos. Converter placa com a regra do leg press (depende do exercício e não está no histórico de forma confiável).
