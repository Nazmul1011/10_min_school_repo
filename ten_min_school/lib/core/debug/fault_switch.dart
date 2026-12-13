import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fault_switch.g.dart';

enum Fault { load, save }

/// The debug switch. It holds the faults that are armed. The mock API takes one
/// when it fails a request, so each fault happens once and turns itself off.
@Riverpod(keepAlive: true)
class FaultSwitch extends _$FaultSwitch {
  @override
  Set<Fault> build() => const {};

  void set(Fault fault, {required bool armed}) =>
      state = armed ? {...state, fault} : ({...state}..remove(fault));

  bool take(Fault fault) {
    final armed = state.contains(fault);
    if (armed) set(fault, armed: false);
    return armed;
  }
}
