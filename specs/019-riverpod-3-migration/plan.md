# Plano: migração Riverpod 2.6 para 3.x e generator 4.x

**Date**: 2026-12-14 | **Status**: Rascunho para aprovação | **Bloqueia**: `/speckit-implement` da feature 018 na parte de persistência (Fase 2)

## Contexto

- `pubspec.yaml` usa `flutter_riverpod ^2.6.1`, `riverpod_annotation ^2.6.1` e `riverpod_generator ^2.4.0`. A constituição (v1.2.3) diz Riverpod 3 e proíbe `StateNotifier` em código novo.
- O `riverpod_generator` 2.x puxa um `analyzer` antigo. Com Dart 3.13, o `build_runner` falha com `visitDotShorthandPropertyAccess` (ver feature 018, bloqueio de codegen).
- Fontes: [Migrating from 2.0 to 3.0](https://riverpod.dev/docs/3.0_migration), [riverpod_generator changelog](https://pub.dev/packages/riverpod_generator/changelog), [riverpod #4416](https://github.com/rrousselGit/riverpod/issues/4416) e o relato de migração de 261 providers (Zenn, 2026-11).

## Inventário (levantado com grep em `lib/`, 353 arquivos)

| Item | Contagem aproximada | Ação |
|------|---------------------|------|
| `StateProvider` | 13 | Migrar para `Notifier` ou importar de `legacy.dart` (decisão por caso) |
| Providers escritos à mão (`final x = ...Provider`) | ~60 | Migrar para `@riverpod` quando o padrão for simples |
| `@riverpod` / `@Riverpod` já em uso | 14 | Manter; só ajustar à API 3 |
| `StateNotifier` / `ChangeNotifierProvider` | 0 | Nada a fazer |
| `FamilyNotifier` / `FamilyAsyncNotifier` | 0 | Nada a fazer |
| `ref.mounted` | 0 | Adicionar onde houver `ref` depois de `await` |

Os números são aproximados: o regex de providers escritos à mão pode contar casos a mais ou a menos. A primeira tarefa da implementação confirma o número exato.

## Estratégia (PRs separados, nesta ordem)

1. **PR A: Flutter e Dart**. Confirmar que o Flutter do ambiente é 3.47 ou superior, com Dart 3.13. Ajustar as declarações de versão do Flutter que existirem no repositório. Sem mudança de código.
2. **PR B: Riverpod 3 sem generator**. Subir `flutter_riverpod`, `riverpod` e `riverpod_annotation` para 3.x. Corrigir as quebras de API (`legacy.dart`, `ref.mounted`, `ProviderException`). Rodar `flutter test` completo.
3. **PR C: generator 4.x**. Subir `riverpod_generator` para 4.x e `build_runner` junto. Regenerar. Confirmar que a feature 018 consegue rodar o codegen.
4. **PR D: migração gradual dos providers escritos à mão** para `@riverpod`, por feature, um PR por feature. Não misturar com PR B ou C.

Cada PR precisa passar em `flutter test` e `flutter analyze` antes de ir para o próximo.

## Riscos

- **Dot shorthand e analyzer**: o bloqueio atual vem da cadeia analyzer → generator. Só se resolve de fato no PR C. O override de `analyzer` (`^8.1.0`) é um paliativo e não entra nesta migração, para não misturar dependências.
- **Comportamento de `autoDispose`**: o padrão do `@riverpod` é `autoDispose`, enquanto providers escritos à mão costumam ser `keepAlive`. Cada migração precisa declarar `keepAlive` explicitamente e ser revisada.
- **Regeneração destrutiva**: o `build_runner --delete-conflicting-outputs` apagou arquivos `.g.dart` versionados em uma tentativa anterior. Antes de rodar, fazer commit ou stash dos `.g.dart`, e rodar sem `--delete-conflicting-outputs` quando possível.
- **Testes**: `getTestProviderOverrides()` precisa ser revisado, porque overrides mudam com `NotifierProvider`.

## Critérios de pronto

- `pubspec.lock` com `riverpod` 3.x e `riverpod_generator` 4.x.
- `build_runner build` roda sem erro, sem flags extras.
- `flutter test` passa, e `flutter analyze` sem novos avisos.
- Nenhum `StateProvider` sem decisão registrada.

## Decisões (tomadas com base em risco e escopo)

1. **Providers escritos à mão: migração incremental, não em lote.** Só a PR D migra providers, uma feature por vez, e só quando a feature for tocada. Os demais ficam como backlog documentado. Motivo: migrar ~60 providers de uma vez mistura risco de comportamento (`autoDispose`) com a troca de versão, e torna a revisão inviável.
2. **PR A (verificação de SDK): concluída nesta etapa.** O ambiente tem Dart 3.13.7 (Flutter com Dart 3.13 ou superior), que atende ao requisito de `freezed` 4 e `analyzer` 13. O `pubspec.yaml` declara `sdk: ^3.8.1`, então a restrição do projeto não precisa mudar. Revisão das declarações feita: não existem `.tool-versions` nem `mise.toml`. O único workflow (`.github/workflows/firebase.yml`) usa `channel: "stable"`, sem versão fixada. Nada bloqueia o PR B por versão de Flutter.
3. **Ordem:** PR A (revisão das declarações) -> PR B (Riverpod 3 sem generator) -> PR C (generator 4.x). A feature 018 continua parada na Fase 2 até o PR C.

## Achado da tentativa de resolver a PR B (2026-12-14)

Tentativa de subir `flutter_riverpod` para 3.5.0, `riverpod_annotation` para 4.0.8 e `riverpod_generator` para 4.0.10 falhou na resolução de dependências. Motivo: `riverpod_generator` 4.x exige `analyzer` 13 e `build` 3+, e `drift_dev` 2.14-2.31 (o que o projeto usa) exige `analyzer` até 8-10. A cadeia continua até `drift_flutter` ^0.2.7, que segura `sqlite3` ^2.4.6, e `drift_dev` 2.32+ pede `sqlite3` mais novo.

Consequência: **a PR B não é isolada.** A migração precisa incluir também Drift (`drift_dev`, `drift_flutter`, `sqlite3`). Isso muda o escopo e o risco do plano. As mudanças de dependência foram revertidas; o `pubspec.yaml` e o `pubspec.lock` estão iguais ao commit, e `flutter pub get` passa.

Ajuste de escopo proposto: PR B passa a ser "Riverpod 3 + Drift atualizado", e o PR C continua sendo o generator 4.x.

## Restrição: o banco local é produção

O Drift local (`iron_log_db`, hoje schema v9) já está instalado nos celulares dos usuários. Qualquer mudança de dependência do Drift ou de schema roda direto nos dados reais. Por isso:

1. **Nenhuma migração destrutiva.** Só `createTable`, `addColumn` e índices novos. Nada de `DROP`, rename ou recriação de tabela com perda de dados.
2. **Upgrade do Drift em PR separada, antes do Riverpod.** Essa PR não muda schema, só dependência, e precisa provar que o schema gerado é idêntico ao atual (`drift_dev schema dump` e comparação com o schema v9).
3. **Testes de migração obrigatórios** com o `SchemaVerifier` do Drift, partindo de v9 com dados de exemplo, antes de liberar qualquer PR.
4. **Migrações são aditivas e reversíveis em código**, mas não existe downgrade de schema em produção. Então toda migração precisa ser validada em teste antes de ir para o app publicado.
5. **Feature 018 (v10)** só cria a tabela `exercise_load_rules`. É aditiva, mas só deve ser liberada depois que o Drift estiver validado.

Ordem revisada: PR B0 (Drift atualizado, sem mudança de schema, com verificação de schema) -> PR B (Riverpod 3) -> PR C (generator 4.x) -> feature 018 (v10).

## Pesquisa sobre o acoplamento Drift x Riverpod (2026-12-14)

- `drift_dev` 2.31 aceita `analyzer` 8.x e 10.x; 2.32.1 aceita `analyzer` 10 a 12; 2.34.6 aceita `analyzer` 14.x ([changelog do drift_dev](https://pub.dev/packages/drift_dev/changelog)).
- `riverpod_generator` 4.0.10 exige `analyzer` 13 a 15 ([changelog](https://pub.dev/packages/riverpod_generator/changelog)). Na série 4.0.x inicial, exigia `analyzer` 9 e conflitava com `drift_dev` 2.32+ ([issue #4698](https://github.com/rrousselGit/riverpod/issues/4698)).
- Workaround comunitário de fixar `analyzer` 10 em `dependency_overrides` quebra o generator com `Only elements annotated with @riverpod are supported` ([issue #4698](https://github.com/rrousselGit/riverpod/issues/4698), comentário de 2026-04-02). **Não usar.**
- O mantenedor do Riverpod fechou a issue dizendo que vai tratar a compatibilidade em uma atualização futura. Não há data.

**Conclusão:** Drift e `riverpod_generator` estão acoplados pelo `analyzer`. Não dá para atualizar só o Drift (B0) de forma isolada sem o generator. A combinação viável é `riverpod_generator` 4.0.10 + `drift_dev` 2.34.x (analyzer 14). Assim, B0 e C viram **uma única PR de toolchain**, como no relato de migração citado acima.

**Verificação de schema (restrição de produção):** mesmo sem a foto v9 pelo CLI, dá para verificar de forma semântica:
- `SchemaVerifier` com `migrateAndValidate` em testes (exige snapshot de schema, gerado com `drift_dev schema dump` no toolchain novo, a partir do código v9 atual).
- `validateDatabaseSchema()` no `beforeOpen`, em `kDebugMode`, para comparar o banco real com o schema esperado.
- Como o schema continua v9, a verificação prova que o runtime do Drift novo gera o mesmo schema semântico.

Ordem revisada: PR de toolchain (Drift 2.34 + Riverpod 3 + generator 4.0.10, com verificação de schema v9) -> feature 018 (v10).

## Pesquisa sobre `sqlite3_flutter_libs` 0.6.0+eol (2026-12-14)

- `sqlite3_flutter_libs` 0.6.0+eol não é substituto: é um pacote vazio, deprecado. Ele existe só para impedir que apps usem o `sqlite3_flutter_libs` antigo.
- O caminho oficial é `drift` 2.32+ com `sqlite3` 3.x, que usa build hooks para empacotar o SQLite automaticamente. Remover `sqlite3_flutter_libs` e `sqlcipher_flutter_libs` do pubspec ([doc de plataformas do drift](https://drift.simonbinder.eu/platforms/); [guia de upgrade do sqlite3 3.x](https://github.com/simolus3/sqlite3.dart/blob/main/UPGRADING_TO_V3.md)).
- Mudanças que afetam o app publicado:
  1. **Versão do SQLite nativa muda.** O 0.5.41 bundlava 3.51.1; o sqlite3 3.x baixa binários próprios do GitHub do pacote. Precisa confirmar a versão final no Android e no iOS.
  2. **`sqlite3.wasm` na web** precisa ser atualizado para um build 3.x (`web/`), senão o worker da web quebra.
  3. **Workaround de Android antigo** (`applyWorkaroundToOpenSqlite3OnOldAndroidVersions`) deve ser removido, se o código usar.
  4. **Build hooks** precisam funcionar no Flutter stable atual.
- `drift_flutter` 0.3.x deixa de depender de `sqlite3_flutter_libs`, o que destrava a resolução que falhou.

**Conclusão:** a opção 3 mostrou que a solução é migrar para `sqlite3` 3.x e remover o pacote EOL, e não substituí-lo. Essa mudança troca o binário do SQLite nos celulares, então precisa de verificação no Android e no iOS antes de release.

## Backlog (fora desta migração)

- Migrar os ~60 providers escritos à mão, por feature, no PR D.
- Os 13 `StateProvider` entram no PR D, com decisão por caso (`Notifier` ou `legacy.dart`).
