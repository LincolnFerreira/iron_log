import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/core/database/app_database.dart';

import 'schema.dart';

/// Guards the production local DB. Each committed snapshot must match
/// AppDatabase, and every upgrade path must reach the current schema.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('schema v11 snapshot matches AppDatabase', () async {
    final connection = await verifier.startAt(11);
    final db = AppDatabase(connection);
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 11);
  });

  test('migração v10 -> v11 adiciona deleted e mantém o schema', () async {
    final connection = await verifier.startAt(10);
    final db = AppDatabase(connection);
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 11);
  });

  test('migração v9 -> v11 percorre todos os passos e mantém o schema', () async {
    final connection = await verifier.startAt(9);
    final db = AppDatabase(connection);
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 11);
  });
}
