import 'package:drift/drift.dart';
import 'package:iron_log/core/database/app_database.dart' as db;
import 'package:iron_log/core/database/exercise_load_rules_table.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_load_rule.dart';

/// Persistência local da regra personalizada (feature 018). Offline-first:
/// cada gravação incrementa `version` e marca `pendingSync` para o sync.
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

  /// Regra salva para o exercício da sessão, ou `null` se o usuário usa a automática.
  Future<ExerciseLoadRule?> find({
    required String sessionId,
    required String exerciseId,
  }) async {
    final row = await (database.select(database.exerciseLoadRules)
          ..where(_match(sessionId, exerciseId)))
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
    await database.transaction(() async {
      final table = database.exerciseLoadRules;
      final current = await (database.select(table)
            ..where(_match(rule.sessionId, rule.exerciseId)))
          .getSingleOrNull();
      final nextVersion = (current?.version ?? 0) + 1;
      await database
          .into(table)
          .insertOnConflictUpdate(
            db.ExerciseLoadRulesCompanion(
              userId: Value(userId),
              exerciseId: Value(rule.exerciseId),
              sessionId: Value(rule.sessionId),
              minReps: Value(rule.minReps),
              workoutsThreshold: Value(rule.workoutsThreshold),
              version: Value(nextVersion),
              pendingSync: const Value(true),
              syncedAt: const Value(null),
            ),
          );
    });
  }

  /// Volta para a regra automática removendo a linha local.
  /// TODO(018-sync): gravar tombstone para o backend apagar também.
  Future<void> delete({
    required String sessionId,
    required String exerciseId,
  }) async {
    await (database.delete(database.exerciseLoadRules)
          ..where(_match(sessionId, exerciseId)))
        .go();
  }
}
