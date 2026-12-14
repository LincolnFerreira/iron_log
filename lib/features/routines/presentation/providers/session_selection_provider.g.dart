// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_selection_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(SessionExerciseSelectionNotifier)
final sessionExerciseSelectionProvider =
    SessionExerciseSelectionNotifierProvider._();

final class SessionExerciseSelectionNotifierProvider
    extends $NotifierProvider<SessionExerciseSelectionNotifier, void> {
  SessionExerciseSelectionNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionExerciseSelectionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionExerciseSelectionNotifierHash();

  @$internal
  @override
  SessionExerciseSelectionNotifier create() =>
      SessionExerciseSelectionNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$sessionExerciseSelectionNotifierHash() =>
    r'a0f9bd4b1e571c6fdd6d87419da0028729fe8fc2';

abstract class _$SessionExerciseSelectionNotifier extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
