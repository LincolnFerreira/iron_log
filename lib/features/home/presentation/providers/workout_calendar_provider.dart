import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/features/home/data/models/calendar_day_model.dart';
import 'package:iron_log/features/home/domain/home_calendar_day.dart';
import 'package:iron_log/features/home/domain/home_streak.dart';
import 'package:iron_log/features/home/home_providers.dart';

/// Fetches lightweight calendar data from GET /workout/calendar?days=14.
/// Much cheaper than loading full workout history with series[].
final workoutCalendarProvider = FutureProvider<CalendarResponse>((ref) async {
  return ref.read(homeRepositoryProvider).fetchWorkoutCalendar(days: 14);
});

/// Map of ISO date -> activity type (when provided by backend)
final workoutCalendarTypeProvider = Provider<Map<String, String>>((ref) {
  final calAsync = ref.watch(workoutCalendarProvider);
  return calAsync.maybeWhen(
    data: (cal) {
      final map = <String, String>{};
      for (final d in cal.workoutDays) {
        if (d.type != null && d.type!.isNotEmpty) {
          map[_isoDate(d.date)] = d.type!;
        }
      }
      return map;
    },
    orElse: () => {},
  );
});

/// ISO date strings (yyyy-MM-dd) with a workout logged.
final workoutCalendarDatesProvider = Provider<Set<String>>((ref) {
  final calAsync = ref.watch(workoutCalendarProvider);
  return calAsync.maybeWhen(
    data: (cal) => cal.workoutDays.map((d) => _isoDate(d.date)).toSet(),
    orElse: () => {},
  );
});

/// ISO date strings (yyyy-MM-dd) that the user has explicitly marked as rest.
final restDaysProvider = Provider<Set<String>>((ref) {
  final calAsync = ref.watch(workoutCalendarProvider);
  return calAsync.maybeWhen(
    data: (cal) => cal.restDays.toSet(),
    orElse: () => {},
  );
});

/// Nomes das sessões por dia (yyyy-MM-dd), na ordem de início.
final workoutDayLabelsProvider = Provider<Map<String, List<String>>>((ref) {
  final calAsync = ref.watch(workoutCalendarProvider);
  return calAsync.maybeWhen(
    data: (cal) {
      final labels = homeDayLabels([
        for (final day in cal.workoutDays)
          HomeWorkoutMark(startedAt: day.date, sessionName: day.sessionName),
      ]);
      return {
        for (final entry in labels.entries) _isoDate(entry.key): entry.value,
      };
    },
    orElse: () => {},
  );
});

/// Current training streak in consecutive days (ending today or yesterday).
final workoutStreakProvider = Provider<int>((ref) {
  final dates = ref.watch(workoutCalendarDatesProvider);
  if (dates.isEmpty) return 0;
  final days = dates.map(_dateFromIso);
  return activeHomeStreak(days, DateTime.now());
});

String _isoDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime _dateFromIso(String iso) {
  final parts = iso.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}
