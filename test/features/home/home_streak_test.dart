import 'package:flutter_test/flutter_test.dart';
import 'package:iron_log/features/home/domain/home_streak.dart';

void main() {
  final today = DateTime(2026, 12, 14);

  test('três dias seguidos até hoje', () {
    expect(
      activeHomeStreak([
        DateTime(2026, 12, 12),
        DateTime(2026, 12, 13),
        DateTime(2026, 12, 14, 20),
      ], today),
      3,
    );
    expect(homeStreakWord, 'dias seguidos');
  });

  test('último treino ontem ainda conta', () {
    expect(
      activeHomeStreak([
        DateTime(2026, 12, 12),
        DateTime(2026, 12, 13),
      ], today),
      2,
    );
  });

  test('último treino antes de ontem zera', () {
    expect(activeHomeStreak([DateTime(2026, 12, 10)], today), 0);
  });
}
