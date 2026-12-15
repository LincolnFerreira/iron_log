import 'package:drift/drift.dart';

/// Regra personalizada de sugestão de carga por exercício (feature 018).
class ExerciseLoadRules extends Table {
  @override
  String get tableName => 'exercise_load_rules';

  TextColumn get userId => text()();
  TextColumn get exerciseId => text()();
  // '' quando o treino não nasceu de uma sessão do plano.
  TextColumn get sessionId => text().withDefault(const Constant(''))();

  IntColumn get minReps => integer().withDefault(const Constant(10))();
  IntColumn get workoutsThreshold => integer().withDefault(const Constant(4))();

  // Tombstone: "voltar à automática" marca deleted=true para o sync propagar.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  // Offline-first sync fields
  IntColumn get version => integer().withDefault(const Constant(1))();
  BoolColumn get pendingSync => boolean().withDefault(const Constant(true))();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {userId, exerciseId, sessionId};

  @override
  List<Set<Column>> get indices => [
    {pendingSync},
  ];
}
