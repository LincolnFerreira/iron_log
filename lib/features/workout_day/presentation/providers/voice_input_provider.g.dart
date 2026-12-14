// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_input_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(VoiceInput)
final voiceInputProvider = VoiceInputProvider._();

final class VoiceInputProvider
    extends $NotifierProvider<VoiceInput, VoiceInputState> {
  VoiceInputProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'voiceInputProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$voiceInputHash();

  @$internal
  @override
  VoiceInput create() => VoiceInput();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VoiceInputState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VoiceInputState>(value),
    );
  }
}

String _$voiceInputHash() => r'7169f563d036fcf67980c37bab18b35771011fa3';

abstract class _$VoiceInput extends $Notifier<VoiceInputState> {
  VoiceInputState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<VoiceInputState, VoiceInputState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VoiceInputState, VoiceInputState>,
              VoiceInputState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
