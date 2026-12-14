const homeStreakWord = 'dias seguidos';

/// Dias civis consecutivos até o último treino.
/// Vale se esse dia é hoje ou ontem. Senão, a sequência ativa é 0.
int activeHomeStreak(Iterable<DateTime> workoutDays, DateTime today) {
  final days = workoutDays
      .map((day) => DateTime(day.year, day.month, day.day))
      .toSet();
  if (days.isEmpty) return 0;
  final last = days.reduce((a, b) => a.isAfter(b) ? a : b);
  final todayDate = DateTime(today.year, today.month, today.day);
  final yesterday = todayDate.subtract(const Duration(days: 1));
  if (last != todayDate && last != yesterday) return 0;
  var count = 0;
  var cursor = last;
  while (days.contains(cursor)) {
    count++;
    cursor = cursor.subtract(const Duration(days: 1));
  }
  return count;
}
