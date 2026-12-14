// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_day_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(WorkoutDayExercises)
final workoutDayExercisesProvider = WorkoutDayExercisesProvider._();

final class WorkoutDayExercisesProvider
    extends
        $NotifierProvider<
          WorkoutDayExercises,
          AsyncValue<List<WorkoutExercise>>
        > {
  WorkoutDayExercisesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workoutDayExercisesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workoutDayExercisesHash();

  @$internal
  @override
  WorkoutDayExercises create() => WorkoutDayExercises();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<WorkoutExercise>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<WorkoutExercise>>>(
        value,
      ),
    );
  }
}

String _$workoutDayExercisesHash() =>
    r'446ac922a8d7aecd30561aa2fe72a179dc1b19f4';

abstract class _$WorkoutDayExercises
    extends $Notifier<AsyncValue<List<WorkoutExercise>>> {
  AsyncValue<List<WorkoutExercise>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<
              AsyncValue<List<WorkoutExercise>>,
              AsyncValue<List<WorkoutExercise>>
            >;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<WorkoutExercise>>,
                AsyncValue<List<WorkoutExercise>>
              >,
              AsyncValue<List<WorkoutExercise>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
