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

  test('schema v10 snapshot matches AppDatabase', () async {
    final connection = await verifier.startAt(10);
    final db = AppDatabase(connection);
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 10);
  });

  test('migration v9 -> v10 creates exercise_load_rules and keeps schema', () async {
    final connection = await verifier.startAt(9);
    final db = AppDatabase(connection);
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 10);
  });
}
