import 'package:drift/drift.dart';
import 'package:iron_log/core/database/app_database.dart' as db;
import 'package:iron_log/core/database/exercise_load_rules_table.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_load_rule.dart';

/// Persistência local da regra personalizada (feature 018). Offline-first:
/// cada gravação incrementa `version` e marca `pendingSync` para o sync.
/// "Voltar à automática" grava um tombstone (`deleted = true`) em vez de
/// apagar a linha, para o backend também remover a regra.
class ExerciseLoadRuleRepository {
  ExerciseLoadRuleRepository({required this.database, required this.userId});

  final db.AppDatabase database;
  final String userId;

  Expression<bool> Function(ExerciseLoadRules) _match(
    String sessionId,
    String exerciseId,
  ) {
    return (t) =>
        t.userId.equals(userId) &
        t.exerciseId.equals(exerciseId) &
        t.sessionId.equals(sessionId);
  }

  /// Regra ativa do exercício da sessão, ou `null` se o usuário usa a automática.
  Future<ExerciseLoadRule?> find({
    required String sessionId,
    required String exerciseId,
  }) async {
    final row =
        await (database.select(database.exerciseLoadRules)..where(
              (t) =>
                  _match(sessionId, exerciseId)(t) & t.deleted.equals(false),
            ))
            .getSingleOrNull();
    if (row == null) return null;
    return ExerciseLoadRule(
      exerciseId: row.exerciseId,
      sessionId: row.sessionId,
      minReps: row.minReps,
      workoutsThreshold: row.workoutsThreshold,
    );
  }

  /// Cria ou atualiza a regra. Transação de uma linha, `version + 1`.
  Future<void> save(ExerciseLoadRule rule) async {
    await _write(
      sessionId: rule.sessionId,
      exerciseId: rule.exerciseId,
      minReps: rule.minReps,
      workoutsThreshold: rule.workoutsThreshold,
      deleted: false,
    );
  }

  /// Volta para a automática: tombstone com `version + 1` e `pendingSync`.
  Future<void> delete({
    required String sessionId,
    required String exerciseId,
  }) async {
    final current = await _current(sessionId, exerciseId);
    await _write(
      sessionId: sessionId,
      exerciseId: exerciseId,
      minReps: current?.minReps ?? exerciseLoadRuleDefaultMinReps,
      workoutsThreshold:
          current?.workoutsThreshold ?? exerciseLoadRuleDefaultWorkouts,
      deleted: true,
    );
  }

  Future<db.ExerciseLoadRule?> _current(
    String sessionId,
    String exerciseId,
  ) {
    return (database.select(database.exerciseLoadRules)
          ..where(_match(sessionId, exerciseId)))
        .getSingleOrNull();
  }

  Future<void> _write({
    required String sessionId,
    required String exerciseId,
    required int minReps,
    required int workoutsThreshold,
    required bool deleted,
  }) async {
    await database.transaction(() async {
      final table = database.exerciseLoadRules;
      final current = await _current(sessionId, exerciseId);
      final nextVersion = (current?.version ?? 0) + 1;
      await database
          .into(table)
          .insertOnConflictUpdate(
            db.ExerciseLoadRulesCompanion(
              userId: Value(userId),
              exerciseId: Value(exerciseId),
              sessionId: Value(sessionId),
              minReps: Value(minReps),
              workoutsThreshold: Value(workoutsThreshold),
              deleted: Value(deleted),
              version: Value(nextVersion),
              pendingSync: const Value(true),
              syncedAt: const Value(null),
            ),
          );
    });
  }
}
