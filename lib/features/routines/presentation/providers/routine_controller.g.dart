// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routine_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(RoutineController)
final routineControllerProvider = RoutineControllerProvider._();

final class RoutineControllerProvider
    extends $NotifierProvider<RoutineController, RoutineState> {
  RoutineControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routineControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routineControllerHash();

  @$internal
  @override
  RoutineController create() => RoutineController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RoutineState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RoutineState>(value),
    );
  }
}

String _$routineControllerHash() => r'ebe514ec5d17badfe12d19060bdfb2fc45577999';

abstract class _$RoutineController extends $Notifier<RoutineState> {
  RoutineState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RoutineState, RoutineState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RoutineState, RoutineState>,
              RoutineState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
