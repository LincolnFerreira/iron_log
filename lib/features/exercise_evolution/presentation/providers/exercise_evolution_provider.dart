import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iron_log/features/exercise_evolution/domain/exercise_evolution.dart';
import 'package:iron_log/features/workout_history/workout_history_providers.dart';

final exerciseEvolutionSetsProvider = FutureProvider<List<EvolutionSet>>((
  ref,
) async {
  final workouts = await ref
      .read(workoutHistoryRemoteDataSourceProvider)
      .fetchWorkoutHistory();
  return [
    for (final workout in workouts)
      for (final serie in workout.series)
        if (serie.exercise.id.isNotEmpty)
          EvolutionSet(
            exerciseId: serie.exercise.id,
            exerciseName: serie.exercise.name,
            performedAt: workout.startedAt,
            weight: serie.weight,
            reps: serie.reps,
            label: serie.label,
            weightUnit: serie.weightUnit,
            sessionId: serie.sessionExercise?.session?.id ?? '',
            sessionName: serie.sessionExercise?.session?.name ?? '',
            stationKey: serie.stationId,
            stationLabel: serie.stationLabel,
          ),
  ];
});
