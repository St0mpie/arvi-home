// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_greeting.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(homeGreeting)
final homeGreetingProvider = HomeGreetingProvider._();

final class HomeGreetingProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  HomeGreetingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeGreetingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeGreetingHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return homeGreeting(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$homeGreetingHash() => r'a250092fcd19660474fff164e054f4bbc597f67d';
