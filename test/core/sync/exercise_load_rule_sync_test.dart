import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/core/api/api_endpoints.dart';
import 'package:iron_log/core/database/app_database.dart';
import 'package:iron_log/core/sync/exercise_load_rule_sync.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> insertRule({
    required String userId,
    required String exerciseId,
    int minReps = 10,
    bool deleted = false,
    int version = 1,
  }) {
    return database
        .into(database.exerciseLoadRules)
        .insert(
          ExerciseLoadRulesCompanion(
            userId: Value(userId),
            exerciseId: Value(exerciseId),
            sessionId: const Value('s'),
            minReps: Value(minReps),
            workoutsThreshold: const Value(4),
            deleted: Value(deleted),
            version: Value(version),
            pendingSync: const Value(true),
          ),
        );
  }

  Dio fakeDio({
    List<RequestOptions>? sent,
    Future<void> Function(RequestOptions)? onRequest,
    bool fail = false,
  }) {
    final dio = Dio(BaseOptions(baseUrl: 'http://test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          sent?.add(options);
          await onRequest?.call(options);
          if (fail) {
            return handler.reject(
              DioException(requestOptions: options, message: 'offline'),
            );
          }
          handler.resolve(
            Response<void>(requestOptions: options, statusCode: 200),
          );
        },
      ),
    );
    return dio;
  }

  test('envia só as regras do usuário atual e marca como sincronizadas', () async {
    await insertRule(userId: 'u1', exerciseId: 'ex1', minReps: 12);
    await insertRule(userId: 'u2', exerciseId: 'ex2');
    final sent = <RequestOptions>[];

    await flushExerciseLoadRules(
      database: database,
      dio: fakeDio(sent: sent),
      userId: 'u1',
    );

    expect(sent, hasLength(1));
    expect(sent.single.path, ApiEndpoints.exerciseLoadRule);
    expect(sent.single.method, 'PUT');
    expect(sent.single.data['exerciseId'], 'ex1');
    expect(sent.single.data['minReps'], 12);

    final rows = await database.select(database.exerciseLoadRules).get();
    final mine = rows.firstWhere((r) => r.userId == 'u1');
    final theirs = rows.firstWhere((r) => r.userId == 'u2');
    expect(mine.pendingSync, isFalse);
    expect(mine.syncedAt, isNotNull);
    expect(theirs.pendingSync, isTrue);
  });

  test('envia o tombstone com deleted=true', () async {
    await insertRule(userId: 'u1', exerciseId: 'ex1', deleted: true);
    final sent = <RequestOptions>[];

    await flushExerciseLoadRules(
      database: database,
      dio: fakeDio(sent: sent),
      userId: 'u1',
    );

    expect(sent.single.data['deleted'], isTrue);
  });

  test('falha de rede mantém a regra pendente para a próxima tentativa', () async {
    await insertRule(userId: 'u1', exerciseId: 'ex1');

    await flushExerciseLoadRules(
      database: database,
      dio: fakeDio(fail: true),
      userId: 'u1',
    );

    final row = (await database.select(database.exerciseLoadRules).get()).single;
    expect(row.pendingSync, isTrue);
    expect(row.syncedAt, isNull);
  });

  test('não marca como sincronizada se a versão mudou durante o envio', () async {
    await insertRule(userId: 'u1', exerciseId: 'ex1', minReps: 10, version: 1);

    await flushExerciseLoadRules(
      database: database,
      dio: fakeDio(
        onRequest: (_) async {
          // Simula uma edição do usuário enquanto a requisição está em voo.
          await (database.update(database.exerciseLoadRules)
                ..where((r) => r.exerciseId.equals('ex1')))
              .write(
            const ExerciseLoadRulesCompanion(
              minReps: Value(15),
              version: Value(2),
              pendingSync: Value(true),
            ),
          );
        },
      ),
      userId: 'u1',
    );

    final row = (await database.select(database.exerciseLoadRules).get()).single;
    expect(row.version, 2);
    expect(row.pendingSync, isTrue);
  });

  test('sem userId não envia nada', () async {
    await insertRule(userId: 'u1', exerciseId: 'ex1');
    final sent = <RequestOptions>[];

    await flushExerciseLoadRules(
      database: database,
      dio: fakeDio(sent: sent),
      userId: '',
    );

    expect(sent, isEmpty);
    expect(
      await countPendingExerciseLoadRules(database: database, userId: ''),
      0,
    );
  });
}
