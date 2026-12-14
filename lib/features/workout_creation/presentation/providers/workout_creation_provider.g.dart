// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_creation_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(WorkoutCreation)
final workoutCreationProvider = WorkoutCreationProvider._();

final class WorkoutCreationProvider
    extends $NotifierProvider<WorkoutCreation, WorkoutCreationState> {
  WorkoutCreationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workoutCreationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workoutCreationHash();

  @$internal
  @override
  WorkoutCreation create() => WorkoutCreation();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkoutCreationState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkoutCreationState>(value),
    );
  }
}

String _$workoutCreationHash() => r'75d8dd36d8fec556abe9b5ab337e7d0cff16689b';

abstract class _$WorkoutCreation extends $Notifier<WorkoutCreationState> {
  WorkoutCreationState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<WorkoutCreationState, WorkoutCreationState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WorkoutCreationState, WorkoutCreationState>,
              WorkoutCreationState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
