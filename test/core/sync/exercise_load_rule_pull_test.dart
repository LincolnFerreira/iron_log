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

  Future<void> insertLocal({
    required String userId,
    required String exerciseId,
    int minReps = 10,
    int version = 1,
    bool pending = false,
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
            version: Value(version),
            pendingSync: Value(pending),
          ),
        );
  }

  Dio serverWith(List<Map<String, dynamic>> rows, {List<String>? calls}) {
    final dio = Dio(BaseOptions(baseUrl: 'http://test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          calls?.add('${options.method} ${options.path}');
          handler.resolve(
            Response<List<dynamic>>(
              requestOptions: options,
              statusCode: 200,
              data: rows,
            ),
          );
        },
      ),
    );
    return dio;
  }

  Map<String, dynamic> serverRow({
    required String exerciseId,
    int minReps = 12,
    int version = 5,
    bool deleted = false,
  }) => {
    'exerciseId': exerciseId,
    'sessionId': 's',
    'minReps': minReps,
    'workoutsThreshold': 4,
    'deleted': deleted,
    'version': version,
  };

  test('traz regras do servidor que não existem localmente', () async {
    await pullExerciseLoadRules(
      database: database,
      dio: serverWith([serverRow(exerciseId: 'ex1', minReps: 12)]),
      userId: 'u1',
    );

    final row = (await database.select(database.exerciseLoadRules).get()).single;
    expect(row.exerciseId, 'ex1');
    expect(row.minReps, 12);
    expect(row.version, 5);
    expect(row.pendingSync, isFalse);
    expect(row.syncedAt, isNotNull);
  });

  test('sobrescreve regra local sincronizada com a versão do servidor', () async {
    await insertLocal(userId: 'u1', exerciseId: 'ex1', minReps: 10, version: 1);

    await pullExerciseLoadRules(
      database: database,
      dio: serverWith([serverRow(exerciseId: 'ex1', minReps: 14, version: 7)]),
      userId: 'u1',
    );

    final row = (await database.select(database.exerciseLoadRules).get()).single;
    expect(row.minReps, 14);
    expect(row.version, 7);
  });

  test('não sobrescreve edição local pendente', () async {
    await insertLocal(
      userId: 'u1',
      exerciseId: 'ex1',
      minReps: 20,
      version: 2,
      pending: true,
    );

    await pullExerciseLoadRules(
      database: database,
      dio: serverWith([serverRow(exerciseId: 'ex1', minReps: 8, version: 9)]),
      userId: 'u1',
    );

    final row = (await database.select(database.exerciseLoadRules).get()).single;
    expect(row.minReps, 20);
    expect(row.pendingSync, isTrue);
  });

  test('aplica tombstone vindo do servidor', () async {
    await insertLocal(userId: 'u1', exerciseId: 'ex1');

    await pullExerciseLoadRules(
      database: database,
      dio: serverWith([serverRow(exerciseId: 'ex1', deleted: true, version: 3)]),
      userId: 'u1',
    );

    final row = (await database.select(database.exerciseLoadRules).get()).single;
    expect(row.deleted, isTrue);
  });

  test('não mexe em regras de outra conta', () async {
    await insertLocal(userId: 'u2', exerciseId: 'ex1', minReps: 15);

    await pullExerciseLoadRules(
      database: database,
      dio: serverWith([serverRow(exerciseId: 'ex1', minReps: 12)]),
      userId: 'u1',
    );

    final rows = await database.select(database.exerciseLoadRules).get();
    final other = rows.firstWhere((r) => r.userId == 'u2');
    expect(other.minReps, 15);
    expect(rows.where((r) => r.userId == 'u1'), hasLength(1));
  });

  test('sem userId não faz requisição', () async {
    final calls = <String>[];
    await pullExerciseLoadRules(
      database: database,
      dio: serverWith([serverRow(exerciseId: 'ex1')], calls: calls),
      userId: '',
    );

    expect(calls, isEmpty);
  });

  test('pede o endpoint /all', () async {
    final calls = <String>[];
    await pullExerciseLoadRules(
      database: database,
      dio: serverWith(const [], calls: calls),
      userId: 'u1',
    );

    expect(calls, ['GET ${ApiEndpoints.exerciseLoadRuleAll}']);
  });
}
