// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'workout_timer_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider that manages the workout session timer
/// Stores the start timestamp and provides elapsed time calculation

@ProviderFor(WorkoutTimer)
final workoutTimerProvider = WorkoutTimerProvider._();

/// Provider that manages the workout session timer
/// Stores the start timestamp and provides elapsed time calculation
final class WorkoutTimerProvider
    extends $NotifierProvider<WorkoutTimer, DateTime?> {
  /// Provider that manages the workout session timer
  /// Stores the start timestamp and provides elapsed time calculation
  WorkoutTimerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workoutTimerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workoutTimerHash();

  @$internal
  @override
  WorkoutTimer create() => WorkoutTimer();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime?>(value),
    );
  }
}

String _$workoutTimerHash() => r'952dd72b7898a2c3331bc12c5404ffd95b5980ec';

/// Provider that manages the workout session timer
/// Stores the start timestamp and provides elapsed time calculation

abstract class _$WorkoutTimer extends $Notifier<DateTime?> {
  DateTime? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime?, DateTime?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime?, DateTime?>,
              DateTime?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
