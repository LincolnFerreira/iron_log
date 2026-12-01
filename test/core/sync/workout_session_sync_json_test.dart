import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/core/sync/sync_manager.dart';

void main() {
  test('includes gym and device and keeps nulls', () {
    final started = DateTime.utc(2026, 11, 30, 10);
    final withPlace = workoutSessionSyncJson(
      id: 'w1',
      userId: 'u1',
      startedAt: started,
      isManual: false,
      gymId: 'gym-1',
      deviceId: 'phone',
      version: 1,
      pendingSync: true,
    );
    expect(withPlace['gymId'], 'gym-1');
    expect(withPlace['deviceId'], 'phone');
    expect(withPlace.containsKey('sessionId'), isFalse);

    final empty = workoutSessionSyncJson(
      id: 'w2',
      userId: 'u1',
      startedAt: started,
      isManual: false,
      version: 1,
      pendingSync: true,
    );
    expect(empty['gymId'], isNull);
    expect(empty['deviceId'], isNull);
  });
}
