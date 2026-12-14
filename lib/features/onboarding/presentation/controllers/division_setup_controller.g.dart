// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'division_setup_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(DivisionSetupController)
final divisionSetupControllerProvider = DivisionSetupControllerProvider._();

final class DivisionSetupControllerProvider
    extends $NotifierProvider<DivisionSetupController, DivisionSetupState> {
  DivisionSetupControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'divisionSetupControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$divisionSetupControllerHash();

  @$internal
  @override
  DivisionSetupController create() => DivisionSetupController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DivisionSetupState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DivisionSetupState>(value),
    );
  }
}

String _$divisionSetupControllerHash() =>
    r'4e530a0cb251e982afbb9ba3d7e27064994711f2';

abstract class _$DivisionSetupController extends $Notifier<DivisionSetupState> {
  DivisionSetupState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DivisionSetupState, DivisionSetupState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DivisionSetupState, DivisionSetupState>,
              DivisionSetupState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
