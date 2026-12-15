import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/core/database/app_database.dart' as db;
import 'package:iron_log/features/exercise_evolution/data/exercise_load_rule_repository.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_load_rule.dart';

void main() {
  late db.AppDatabase database;
  late ExerciseLoadRuleRepository repo;

  setUp(() {
    database = db.AppDatabase(NativeDatabase.memory());
    repo = ExerciseLoadRuleRepository(database: database, userId: 'u1');
  });

  tearDown(() async {
    await database.close();
  });

  ExerciseLoadRule rule({int minReps = 10, int workouts = 4}) =>
      ExerciseLoadRule(
        exerciseId: 'ex',
        sessionId: 's',
        minReps: minReps,
        workoutsThreshold: workouts,
      );

  test('find retorna null quando não há regra salva', () async {
    expect(await repo.find(sessionId: 's', exerciseId: 'ex'), isNull);
  });

  test('save grava e find devolve a mesma regra', () async {
    await repo.save(rule(minReps: 12, workouts: 3));
    final found = await repo.find(sessionId: 's', exerciseId: 'ex');
    expect(found?.minReps, 12);
    expect(found?.workoutsThreshold, 3);
  });

  test('save em seguida atualiza sem duplicar e incrementa version', () async {
    await repo.save(rule(minReps: 10));
    await repo.save(rule(minReps: 15));
    final rows = await database.select(database.exerciseLoadRules).get();
    expect(rows, hasLength(1));
    expect(rows.single.minReps, 15);
    expect(rows.single.version, 2);
    expect(rows.single.pendingSync, isTrue);
  });

  test('delete volta para a automática (find vira null)', () async {
    await repo.save(rule());
    await repo.delete(sessionId: 's', exerciseId: 'ex');
    expect(await repo.find(sessionId: 's', exerciseId: 'ex'), isNull);
  });

  test('delete grava tombstone com version incrementada para o sync', () async {
    await repo.save(rule());
    await repo.delete(sessionId: 's', exerciseId: 'ex');
    final rows = await database.select(database.exerciseLoadRules).get();
    expect(rows, hasLength(1));
    expect(rows.single.deleted, isTrue);
    expect(rows.single.version, 2);
    expect(rows.single.pendingSync, isTrue);
  });

  test('salvar de novo depois de voltar à automática reativa a regra', () async {
    await repo.save(rule(minReps: 12));
    await repo.delete(sessionId: 's', exerciseId: 'ex');
    await repo.save(rule(minReps: 14));
    final found = await repo.find(sessionId: 's', exerciseId: 'ex');
    expect(found?.minReps, 14);
  });

  test('regras de outro usuário não aparecem', () async {
    await repo.save(rule());
    final other = ExerciseLoadRuleRepository(database: database, userId: 'u2');
    expect(await other.find(sessionId: 's', exerciseId: 'ex'), isNull);
  });
}
