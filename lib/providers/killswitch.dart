import 'dart:io';

import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final killswitchControllerProvider =
    NotifierProvider<KillswitchController, KillswitchState>(KillswitchController.new);

/// The killswitch row's view of the Helper: whether the endpoint answers,
/// the user's persisted choice, and whether the WFP rule currently blocks.
class KillswitchState {
  final bool available;
  final bool busy;
  final bool desired;
  final bool ruleEnabled;
  final String? error;

  const KillswitchState({
    this.available = false,
    this.busy = false,
    this.desired = false,
    this.ruleEnabled = false,
    this.error,
  });

  KillswitchState copyWith({
    bool? available,
    bool? busy,
    bool? desired,
    bool? ruleEnabled,
    String? error,
  }) => KillswitchState(
    available: available ?? this.available,
    busy: busy ?? this.busy,
    desired: desired ?? this.desired,
    ruleEnabled: ruleEnabled ?? this.ruleEnabled,
    error: error ?? this.error,
  );
}

/// Drives the Helper's TUN-only killswitch. The Helper owns the rule and the
/// persisted choice; the client reports every TUN transition so the rule
/// arms only while TUN is up, and reads the status back on display.
class KillswitchController extends Notifier<KillswitchState> {
  @override
  KillswitchState build() => const KillswitchState();

  // The WFP engine exists only on Windows; anywhere else the row stays
  // hidden instead of reporting an error.
  static bool get supported => Platform.isWindows;

  Future<void> refresh() async {
    if (!supported || state.busy) return;
    try {
      final status = await helperClient.killswitchStatus();
      if (!ref.mounted) return;
      state = state.copyWith(
        available: true,
        busy: false,
        error: null,
        desired: status.desired,
        ruleEnabled: status.ruleEnabled,
      );
    } on HelperException catch (error) {
      if (!ref.mounted) return;
      // An unsupported platform is a quiet "no killswitch here"; anything
      // else is a Helper that exists but did not answer, shown as such.
      if (error.code == 'unsupportedPlatform') {
        state = state.copyWith(available: false, busy: false, error: null);
      } else {
        state = state.copyWith(available: false, busy: false, error: error.message);
      }
    } catch (error) {
      if (!ref.mounted) return;
      commonPrint.log(
        'Killswitch refresh failed: $error',
        logLevel: LogLevel.warning,
      );
      state = state.copyWith(available: false, busy: false);
    }
  }

  /// The user flipped the switch. The choice persists on the Helper; the
  /// rule arms only while TUN is up, which the Helper learns from this call.
  Future<void> setEnabled(bool desired) async {
    if (!supported || state.busy) return;
    state = state.copyWith(busy: true);
    try {
      final tunActive = ref.read(
        patchClashConfigProvider.select((state) => state.tun.enable),
      );
      final status = await helperClient.setKillswitch(
        desired: desired,
        tunActive: tunActive,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        available: true,
        busy: false,
        error: null,
        desired: status.desired,
        ruleEnabled: status.ruleEnabled,
      );
    } on HelperException catch (error) {
      if (ref.mounted) {
        state = state.copyWith(busy: false, error: error.message);
      }
      rethrow;
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(busy: false);
      }
      rethrow;
    }
  }

  /// A TUN transition: re-report the choice so the rule follows TUN up and
  /// down. Failures are logged, not surfaced - the next interaction retries.
  Future<void> syncTun(bool tunActive) async {
    if (!supported) return;
    if (!state.available && !state.desired) return;
    try {
      final status = await helperClient.setKillswitch(
        desired: state.desired,
        tunActive: tunActive,
      );
      if (!ref.mounted) return;
      state = state.copyWith(
        available: true,
        error: null,
        ruleEnabled: status.ruleEnabled,
      );
    } catch (error) {
      commonPrint.log(
        'Killswitch TUN sync failed: $error',
        logLevel: LogLevel.warning,
      );
    }
  }
}