// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unified_exercise_search.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(ExerciseSearch)
final exerciseSearchProvider = ExerciseSearchProvider._();

final class ExerciseSearchProvider
    extends $NotifierProvider<ExerciseSearch, ExerciseSearchState> {
  ExerciseSearchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exerciseSearchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exerciseSearchHash();

  @$internal
  @override
  ExerciseSearch create() => ExerciseSearch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExerciseSearchState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExerciseSearchState>(value),
    );
  }
}

String _$exerciseSearchHash() => r'483c9c5d890b057f02ca8f33dc743e3d7296aea0';

abstract class _$ExerciseSearch extends $Notifier<ExerciseSearchState> {
  ExerciseSearchState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ExerciseSearchState, ExerciseSearchState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ExerciseSearchState, ExerciseSearchState>,
              ExerciseSearchState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
