import 'dart:convert';

import 'package:iron_log/features/home/data/home_memory_store.dart';
import 'package:iron_log/features/home/domain/home_month.dart';

class HomeLocalSnapshot {
  const HomeLocalSnapshot({
    this.lastCompletedByRoutine = const {},
    this.manualRoutineId,
    this.manualSessionId,
    this.manualDay,
    this.month,
  });

  final Map<String, String> lastCompletedByRoutine;
  final String? manualRoutineId;
  final String? manualSessionId;
  final DateTime? manualDay;
  final HomeMonthSummary? month;
}

class HomeLocalMemory {
  HomeLocalMemory(this.userId);

  final String userId;

  Future<HomeLocalSnapshot> read() async {
    final raw = await readHomeMemory(userId);
    if (raw == null || raw.isEmpty) return const HomeLocalSnapshot();
    final json = jsonDecode(raw);
    if (json is! Map<String, dynamic>) return const HomeLocalSnapshot();
    final completed = <String, String>{};
    final rawCompleted = json['lastCompleted'];
    if (rawCompleted is Map) {
      rawCompleted.forEach((key, value) {
        if (key is String && value is String) completed[key] = value;
      });
    }
    DateTime? manualDay;
    final day = json['manualDay'];
    if (day is String) manualDay = DateTime.tryParse(day);
    HomeMonthSummary? month;
    final rawMonth = json['month'];
    if (rawMonth is Map) {
      final year = rawMonth['year'];
      final monthNumber = rawMonth['month'];
      final workouts = rawMonth['workouts'];
      final series = rawMonth['series'];
      if (year is int &&
          monthNumber is int &&
          workouts is int &&
          series is int) {
        month = HomeMonthSummary(
          year: year,
          month: monthNumber,
          workouts: workouts,
          series: series,
        );
      }
    }
    return HomeLocalSnapshot(
      lastCompletedByRoutine: completed,
      manualRoutineId: json['manualRoutineId'] as String?,
      manualSessionId: json['manualSessionId'] as String?,
      manualDay: manualDay,
      month: month,
    );
  }

  Future<void> recordCompleted(String routineId, String sessionId) async {
    final current = await read();
    final completed = Map<String, String>.of(current.lastCompletedByRoutine);
    completed[routineId] = sessionId;
    await _write(
      current.copy(
        lastCompletedByRoutine: completed,
        clearManual: current.manualRoutineId == routineId,
      ),
    );
  }

  Future<void> recordManual(
    String routineId,
    String sessionId,
    DateTime day,
  ) async {
    final current = await read();
    await _write(
      HomeLocalSnapshot(
        lastCompletedByRoutine: current.lastCompletedByRoutine,
        manualRoutineId: routineId,
        manualSessionId: sessionId,
        manualDay: day,
        month: current.month,
      ),
    );
  }

  Future<void> recordMonth(HomeMonthSummary month) async {
    final current = await read();
    await _write(
      HomeLocalSnapshot(
        lastCompletedByRoutine: current.lastCompletedByRoutine,
        manualRoutineId: current.manualRoutineId,
        manualSessionId: current.manualSessionId,
        manualDay: current.manualDay,
        month: month,
      ),
    );
  }

  Future<void> _write(HomeLocalSnapshot snapshot) {
    return writeHomeMemory(userId, jsonEncode(snapshot.toJson()));
  }
}

extension on HomeLocalSnapshot {
  HomeLocalSnapshot copy({
    Map<String, String>? lastCompletedByRoutine,
    bool clearManual = false,
  }) {
    return HomeLocalSnapshot(
      lastCompletedByRoutine:
          lastCompletedByRoutine ?? this.lastCompletedByRoutine,
      manualRoutineId: clearManual ? null : manualRoutineId,
      manualSessionId: clearManual ? null : manualSessionId,
      manualDay: clearManual ? null : manualDay,
      month: month,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'lastCompleted': lastCompletedByRoutine,
      'manualRoutineId': manualRoutineId,
      'manualSessionId': manualSessionId,
      'manualDay': manualDay?.toIso8601String(),
      'month': month == null
          ? null
          : {
              'year': month!.year,
              'month': month!.month,
              'workouts': month!.workouts,
              'series': month!.series,
            },
    };
  }
}
