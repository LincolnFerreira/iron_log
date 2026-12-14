import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/core/database/app_database.dart';

import 'schema.dart';

/// Guards the production local DB: the current schema (v9) must match the
/// committed snapshot exactly. Any table change needs a new schema dump,
/// a new migration step, and an updated snapshot here.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('schema v9 snapshot matches AppDatabase', () async {
    final connection = await verifier.startAt(9);
    final db = AppDatabase(connection);
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 9);
  });
}
