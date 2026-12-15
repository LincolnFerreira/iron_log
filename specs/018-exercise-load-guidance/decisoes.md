# Decisões e regra de negócio — sugestão de carga (018)

Documento do que está implementado. Não é prescrição de treino: é um palpite do app para o próximo treino.

## Regra de negócio

A sugestão vale para um exercício de uma sessão. O app olha só a forma de trabalho mais recente (a linha cujo último dia é o mais novo). Aquecimento e preparação (`Warm-up`, `Feeder`) não entram. De cada dia fica a maior carga; se a carga empatar, ficam as maiores repetições.

Há três resultados:

- **Sem sugestão.** Menos de 2 treinos nessa linha. O chip some. O card diz que ainda não há treinos suficientes.
- **Manter carga.** Há histórico, mas a condição de subir não foi atingida. A referência é a última carga.
- **Subir carga.** A condição foi atingida. A referência é a última carga mais um degrau.

O degrau depende da última carga, na mesma unidade, sem converter:

- 40 ou mais: +5
- 20 até menos de 40: +2,5
- abaixo de 20: +1

Duas cargas são "a mesma" quando a diferença é menor que 0,51. Isso evita tratar 20 e 20,5 como subida.

### Regra automática

É a padrão, quando o usuário não salvou uma regra.

Sobe quando já se passaram 4 treinos depois da última subida de carga. Se a carga nunca subiu, o primeiro treino não conta como "depois de uma subida", então a sugestão de subir aparece no 5º treino seguido.

### Regra personalizada

O usuário define, por exercício e sessão:

- meta de repetições, de 1 a 50 (padrão 10)
- treinos seguidos, de 1 a 10 (padrão 4)

Sobe quando, nos últimos N treinos (N é o número configurado), todos têm a mesma carga e todos batem a meta de repetições. Se ainda não há N treinos, mantém.

"Voltar à automática" não apaga o histórico de sync: grava uma marcação (`deleted`). A sugestão volta a usar a regra automática. Salvar de novo reativa a regra personalizada.

A chave é usuário + exercício + sessão. Sessão vazia significa treino que não veio de uma sessão do plano.

### kg e lb

kg e lb nunca entram na mesma linha. A sugestão usa só a linha da unidade do treino mais recente, e o texto mostra essa unidade. Não há conversão.

### Onde aparece

- Lista de exercícios da evolução: chip "Subir carga" ou "Manter carga". Sem sugestão, não há chip. "Subir carga" faz um fade com escala de 300 ms, uma vez, e some se o sistema estiver com reduzir movimento.
- Gráfico: card com a carga de referência, quantos treinos entraram na conta, e qual regra está ativa. Se for personalizada, o texto traz a meta (por exemplo, "10 reps em 4 treinos").
- Treino ao vivo: o ícone usa a mesma conta. "Segurar" deixou de existir. Queda de carga sugere manter.

O card avisa que é um palpite do app, não uma prescrição.

## Decisões

1. **Uma regra só.** A sugestão nova substitui o critério antigo de `loadIdea` (feature 015). O ícone do treino ao vivo e a evolução usam `loadGuidance`.
2. **Híbrida.** Automática por padrão. O usuário pode trocar por exercício, na folha "Configurar regra", e voltar quando quiser.
3. **Linha mais recente.** Se o exercício tem mais de uma forma (máquina ou unidade diferente), a sugestão segue a que foi feita por último. O gráfico deixa escolher a forma, mas o card não troca junto com essa escolha.
4. **Offline primeiro.** A regra é salva no banco local (Drift, schema v11). Cada gravação sobe a versão e marca `pendingSync`. Sem rede, continua pendente.
5. **Sync nos dois sentidos.** No sync, o app envia as regras pendentes do usuário logado (`PUT /exercise-load-rule`) e depois puxa a lista do servidor (`GET /exercise-load-rule/all`). Edição pendente no aparelho não é sobrescrita. Regra de outra conta não é enviada.
6. **Versão.** O aparelho e o servidor incrementam a versão cada um no seu lado. Depois do pull, a linha local fica com a versão do servidor. Não há tela de conflito.
7. **Banco de produção.** A tabela `ExerciseLoadRule` foi criada lá (migração aditiva). As migrações de academia e de `clientMutationId`/`isActive` também foram aplicadas, porque o código já dependia delas e o banco não as tinha. A tabela `WorkoutTextImport` (18 linhas) e a coluna `Routine.source` ficaram: não estão no `schema.prisma` atual. Não rodar `prisma migrate dev` contra a produção, porque ele proporia apagar essa tabela.
8. **O que não entrou.** O app não foi percorrido no aparelho. O pull traz todas as regras do usuário a cada sync, sem filtro por data.

## Onde está no código

- Cálculo: `lib/features/exercise_evolution/domain/load_guidance.dart`
- Palpite ao vivo: `loadIdea` em `exercise_evolution.dart` e `load_idea_mark.dart`
- Tela: `load_guidance_chip.dart`, `load_guidance_card.dart`, `load_rule_sheet.dart`
- Local: tabela `exercise_load_rules`, repositório `exercise_load_rule_repository.dart`
- Servidor: `iron_log_back_end/src/exercise-load-rule/`
- Sync: `lib/core/sync/exercise_load_rule_sync.dart`
