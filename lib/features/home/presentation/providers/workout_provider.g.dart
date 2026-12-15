// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(Workout)
final workoutProvider = WorkoutProvider._();

final class WorkoutProvider extends $NotifierProvider<Workout, WorkoutState> {
  WorkoutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workoutProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workoutHash();

  @$internal
  @override
  Workout create() => Workout();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkoutState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkoutState>(value),
    );
  }
}

String _$workoutHash() => r'b175ad0bc0d6b9b397a624a2b1cfad82f6bf33c0';

abstract class _$Workout extends $Notifier<WorkoutState> {
  WorkoutState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<WorkoutState, WorkoutState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkoutState, WorkoutState>,
              WorkoutState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
