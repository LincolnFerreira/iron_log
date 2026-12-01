import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/core/sync/sync_manager.dart';

void main() {
  test('only ids listed in synced leave the pending set', () {
    const synced = [
      {'entity': 'WorkoutSession', 'entityId': 'ok'},
    ];
    expect(
      syncResultClearsPending(synced: synced, entityId: 'ok'),
      isTrue,
    );
    expect(
      syncResultClearsPending(synced: synced, entityId: 'failed'),
      isFalse,
    );
    expect(
      syncResultClearsPending(synced: const [], entityId: 'ok'),
      isFalse,
    );
  });
}
