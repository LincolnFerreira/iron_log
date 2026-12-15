import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:iron_log/core/api/api_endpoints.dart';
import 'package:iron_log/core/database/app_database.dart';

/// Envia as regras de carga pendentes (feature 018) para o servidor.
///
/// Só envia regras do usuário atual: linhas de outra conta que ficaram no
/// aparelho não podem ser enviadas com o token de quem está logado.
/// Marca como sincronizada apenas se a versão não mudou durante o envio,
/// para não apagar uma edição feita enquanto a requisição estava em voo.
Future<void> flushExerciseLoadRules({
  required AppDatabase database,
  required Dio dio,
  required String userId,
}) async {
  if (userId.isEmpty) return;

  final pending = await (database.select(database.exerciseLoadRules)
        ..where((r) => r.pendingSync.equals(true) & r.userId.equals(userId)))
      .get();

  for (final rule in pending) {
    try {
      await dio.put<void>(
        ApiEndpoints.exerciseLoadRule,
        data: {
          'exerciseId': rule.exerciseId,
          'sessionId': rule.sessionId,
          'minReps': rule.minReps,
          'workoutsThreshold': rule.workoutsThreshold,
          'deleted': rule.deleted,
        },
      );
      await (database.update(database.exerciseLoadRules)
            ..where(
              (r) =>
                  r.userId.equals(userId) &
                  r.exerciseId.equals(rule.exerciseId) &
                  r.sessionId.equals(rule.sessionId) &
                  r.version.equals(rule.version),
            ))
          .write(
        ExerciseLoadRulesCompanion(
          pendingSync: const Value(false),
          syncedAt: Value(DateTime.now()),
        ),
      );
    } on Exception catch (error) {
      if (kDebugMode) {
        debugPrint(
          'ExerciseLoadRuleSync: regra ${rule.exerciseId} não enviada: $error',
        );
      }
    }
  }
}

/// Traz do servidor todas as regras do usuário e reconcilia com o local.
///
/// Regra local com `pendingSync = true` nunca é sobrescrita: é uma edição
/// mais nova que ainda vai ser enviada. As demais assumem a versão do servidor.
Future<void> pullExerciseLoadRules({
  required AppDatabase database,
  required Dio dio,
  required String userId,
}) async {
  if (userId.isEmpty) return;

  final response = await dio.get<List<dynamic>>(
    ApiEndpoints.exerciseLoadRuleAll,
  );
  final items = response.data ?? const <dynamic>[];

  for (final raw in items) {
    final item = raw as Map<String, dynamic>;
    final exerciseId = item['exerciseId'] as String;
    final sessionId = (item['sessionId'] as String?) ?? '';

    final local = await (database.select(database.exerciseLoadRules)
          ..where(
            (r) =>
                r.userId.equals(userId) &
                r.exerciseId.equals(exerciseId) &
                r.sessionId.equals(sessionId),
          ))
        .getSingleOrNull();

    if (local != null && local.pendingSync) continue;

    await database
        .into(database.exerciseLoadRules)
        .insertOnConflictUpdate(
          ExerciseLoadRulesCompanion(
            userId: Value(userId),
            exerciseId: Value(exerciseId),
            sessionId: Value(sessionId),
            minReps: Value(item['minReps'] as int),
            workoutsThreshold: Value(item['workoutsThreshold'] as int),
            deleted: Value(item['deleted'] as bool),
            version: Value(item['version'] as int),
            pendingSync: const Value(false),
            syncedAt: Value(DateTime.now()),
          ),
        );
  }
}

/// Quantas regras do usuário atual aguardam envio.
Future<int> countPendingExerciseLoadRules({
  required AppDatabase database,
  required String userId,
}) async {
  if (userId.isEmpty) return 0;
  final rows = await (database.select(database.exerciseLoadRules)
        ..where((r) => r.pendingSync.equals(true) & r.userId.equals(userId)))
      .get();
  return rows.length;
}
