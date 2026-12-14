# Research: Home focada

## Próxima sessão

- **Decision**: A sessão do card é a do rascunho não finalizado, se existir. Sem rascunho, é a sessão seguinte à última concluída da rotina ativa, guardada neste aparelho ao finalizar. Sem nenhuma concluída, é a primeira da ordem do plano. A troca manual no card vale até o dia mudar, até concluir, ou até a pessoa trocar de novo. O dia da semana não entra na conta.
- **Rationale**: A tabela local de treinos concluídos não guarda o id da sessão do plano. Uma preferência local por rotina resolve a spec sem migração nem contrato novo. A escolha do dia evita que um refresh desfaça o que a pessoa acabou de selecionar.
- **Alternatives considered**: Índice pelo dia da semana (é o comportamento atual e a spec o proíbe). Ler o histórico remoto para achar a última sessão (deixa a home sem próxima sessão offline). Coluna nova em treino concluído com sincronização (fora do escopo e mexe em entidade sincronizável).

## O que permanece visível

- **Decision**: Se o estado da home já tem nome e rotina, atualizar não liga carregamento nem troca o card por esqueleto. O esqueleto só aparece na primeira abertura desta conta neste aparelho, quando ainda não há rotina salva. O nome usa o que a autenticação já tem; não mostra "Carregando...".
- **Rationale**: A spec pede o card em menos de um segundo quando a rotina já está salva. O refresh de hoje zera `isLoading` e apaga o card.
- **Alternatives considered**: Esqueleto em todo refresh (é o comportamento atual). Cache só em memória, perdido ao reabrir o processo (não cobre a primeira pintura depois de fechar o app; a rotina no Drift já cobre isso).

## Resumo do mês

- **Decision**: Guardar neste aparelho o último resumo obtido para a conta: treinos concluídos e séries do mês. Mostrar a linha só com esses dois números. Não mostrar meta, nem o padrão 12, nem zero quando não há resumo. Atualização com rede substitui o resumo salvo. Sem rede, fica o último.
- **Rationale**: O resumo hoje só existe na resposta remota e o fallback visual é 0 e meta 12. A spec trata isso como número inventado.
- **Alternatives considered**: Calcular o mês varrendo treinos locais (duplica a regra do resumo e pode divergir). Continuar a meta 12 (a spec proíbe).

## O que sai da home

- **Decision**: Remover da composição da home a grade de atalhos, a sequência, a faixa de calendário e o rótulo do dia. O menu de baixo segue para Treinos, Histórico e Configuração. O estado vazio sem rotina tem um único caminho para rotinas.
- **Rationale**: Esses blocos repetem a decisão do card ou o menu. A spec tira sequência e calendário desta entrega.
- **Alternatives considered**: Esconder a grade e manter calendário (a spec pede a saída dos dois).

## Conta

- **Decision**: Nome, preferência de sessão e resumo do mês ficam associados à conta. Trocar de conta não mostra os da anterior.
- **Rationale**: A spec exige isolamento ao trocar de conta no mesmo aparelho.
- **Alternatives considered**: Uma preferência global do aparelho (vaza a sessão e o mês entre contas).
