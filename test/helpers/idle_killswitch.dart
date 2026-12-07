import 'package:fl_clash/providers/killswitch.dart';

/// A deterministic idle killswitch for widget tests that do not talk to the
/// Helper. The Windows WFP engine itself is covered by the Helper's Rust
/// tests; the client only needs to render the row and route the taps.
class IdleKillswitch extends KillswitchController {
  @override
  KillswitchState build() => const KillswitchState();

  @override
  Future<void> refresh() async {}

  @override
  Future<void> setEnabled(bool desired) async {}

  @override
  Future<void> syncTun(bool tunActive) async {}
}