// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fault_switch.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The debug switch. It holds the faults that are armed. The mock API takes one
/// when it fails a request, so each fault happens once and turns itself off.

@ProviderFor(FaultSwitch)
final faultSwitchProvider = FaultSwitchProvider._();

/// The debug switch. It holds the faults that are armed. The mock API takes one
/// when it fails a request, so each fault happens once and turns itself off.
final class FaultSwitchProvider
    extends $NotifierProvider<FaultSwitch, Set<Fault>> {
  /// The debug switch. It holds the faults that are armed. The mock API takes one
  /// when it fails a request, so each fault happens once and turns itself off.
  FaultSwitchProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'faultSwitchProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$faultSwitchHash();

  @$internal
  @override
  FaultSwitch create() => FaultSwitch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<Fault> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<Fault>>(value),
    );
  }
}

String _$faultSwitchHash() => r'67b91fd3e9f0a8bd602cdf2dbffeb9c4e2be3000';

/// The debug switch. It holds the faults that are armed. The mock API takes one
/// when it fails a request, so each fault happens once and turns itself off.

abstract class _$FaultSwitch extends $Notifier<Set<Fault>> {
  Set<Fault> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref = this.ref as $Ref<Set<Fault>, Set<Fault>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<Fault>, Set<Fault>>,
              Set<Fault>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
