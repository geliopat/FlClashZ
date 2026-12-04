import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/component_integrity.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/state.dart' show isStartProvider;
import 'package:fl_clash/providers/zapret_diagnostics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:path/path.dart' as p;

final appDiagnosticsProvider =
    NotifierProvider<AppDiagnosticsController, AppDiagnosticsState>(
  AppDiagnosticsController.new,
);

/// What a check decided, kept apart from the words describing it so the
/// interface can show a fitting mark instead of a label while the saved
/// report still spells the label out.
enum DiagnosticTone {
  /// The check succeeded.
  pass,
  /// A service answers while it is idle; healthy in its own way.
  active,
  /// The check finished and its outcome deserves attention.
  warn,
  /// The check itself failed, or it found something broken.
  fail,
  /// Informational: the situation was never in scope for this run.
  info,
  /// Nothing could be measured: the source is absent or unavailable.
  muted,
}

class DiagnosticResult {
  const DiagnosticResult(this.tone, this.label, [this.detail]);

  final DiagnosticTone tone;
  /// The phrase naming the outcome. The report keeps it, the list does not.
  final String label;
  /// Whatever data travels with the phrase: a version, a count, a state pair.
  final String? detail;

  String get reportLine => detail == null ? label : "$label · $detail";
}

class AppDiagnosticsState {
  const AppDiagnosticsState({
    this.isRunning = false,
    this.observedAt,
    this.results = const {},
  });

  final bool isRunning;
  final DateTime? observedAt;
  final Map<String, DiagnosticResult> results;

  String get report => [
    if (observedAt != null)
      'FlClashZ · ${observedAt!.toLocal().toString().split('.').first}',
    ...results.entries.map((entry) => '${entry.key}: ${entry.value.reportLine}'),
  ].join('\n');

  AppDiagnosticsState copyWith({
    bool? isRunning,
    DateTime? observedAt,
    Map<String, DiagnosticResult>? results,
  }) => AppDiagnosticsState(
    isRunning: isRunning ?? this.isRunning,
    observedAt: observedAt ?? this.observedAt,
    results: results ?? this.results,
  );
}

class AppDiagnosticsController extends Notifier<AppDiagnosticsState> {
  @override
  AppDiagnosticsState build() => const AppDiagnosticsState();

  Future<String> _windowsStatus(String command) async {
    final root = Platform.environment['SystemRoot'];
    if (root == null) throw StateError('SystemRoot unavailable');
    final exe = p.join(
      root,
      'System32',
      'WindowsPowerShell',
      'v1.0',
      'powershell.exe',
    );
    final process = await Process.start(
      exe,
      ['-NoProfile', '-NonInteractive', '-Command', command],
    );
    final output = process.stdout.transform(systemEncoding.decoder).join();
    final errors = process.stderr.transform(systemEncoding.decoder).join();
    try {
      final (code, stdout, _) = await (
        process.exitCode,
        output,
        errors,
      ).wait.timeout(const Duration(seconds: 12));
      if (code != 0) throw StateError('Windows status unavailable');
      return stdout.trim();
    } on TimeoutException {
      process.kill();
      rethrow;
    }
  }

  Future<void> run() async {
    if (!Platform.isWindows || state.isRunning) return;

    final l = currentAppLocalizations;
    final ru = Intl.getCurrentLocale().toLowerCase().startsWith('ru');
    final profileId = ref.read(currentProfileIdProvider);
    final pushes = ref.read(setupActionProvider.notifier).pushes;
    final coreStatus = ref.read(coreStatusProvider);
    state = AppDiagnosticsState(
      isRunning: true,
      observedAt: DateTime.now(),
    );

    Future<void> check(
      String name,
      Future<DiagnosticResult> Function() task,
    ) async {
      if (!ref.mounted) return;
      late DiagnosticResult result;
      try {
        result = await task();
      } catch (_) {
        result = DiagnosticResult(DiagnosticTone.fail, l.forkCheckFailed);
      }
      if (!ref.mounted) return;
      state = state.copyWith(results: {...state.results, name: result});
    }

    final ok = l.forkPassed;
    final unavailable = l.forkUnavailable;
    final gone = DiagnosticResult(DiagnosticTone.muted, unavailable);
    try {
      await check('Mihomo', () async {
        if (ref.read(coreStatusProvider) != CoreStatus.connected) {
          return gone;
        }
        final core = ref.read(coreHandlerProvider);
        await core.getAppliedHosts();
        final version = await core.getCoreVersion();
        return version.trim().isEmpty ? gone : DiagnosticResult(DiagnosticTone.pass, ok, '$version');
      });
      await check(
        ru ? 'Применённая конфигурация' : 'Applied configuration',
        () async {
          if (ref.read(coreStatusProvider) != CoreStatus.connected) {
            return gone;
          }
          return await ref.read(setupActionProvider.notifier).inputsApplied()
              ? DiagnosticResult(DiagnosticTone.pass, ok)
              : DiagnosticResult(DiagnosticTone.warn, (ru
                  ? 'Применение текущих настроек не подтверждено'
                  : 'Current settings not confirmed applied'));
        },
      );
      await check('Core identity', () async {
        if (ref.read(coreStatusProvider) != CoreStatus.connected) {
          return gone;
        }
        final identity = await ref.read(coreHandlerProvider).getCoreIdentity();
        if (identity == null) return gone;
        final version = identity['version'];
        final engine = identity['engineRevision'];
        final host = identity['hostRevision'];
        if (version is! String ||
            engine is! String ||
            host is! String ||
            version.isEmpty ||
            engine.isEmpty ||
            host.isEmpty) {
          return gone;
        }
        return DiagnosticResult(DiagnosticTone.pass, ok, '$version · Engine: $engine · Host: $host');
      });
      await check('Core capabilities', () async {
        if (ref.read(coreStatusProvider) != CoreStatus.connected) {
          return gone;
        }
        final capabilities =
            await ref.read(coreHandlerProvider).getCoreCapabilities();
        return capabilities.isEmpty
            ? gone
            : DiagnosticResult(DiagnosticTone.pass, ok, (capabilities.toList()..sort()).join(', '));
      });
      await check('Helper / IPC', () async =>
          await helperClient.readiness(
                    timeout: const Duration(seconds: 3),
                    verifyHelperBinary: true,
                  ) ==
                  HelperReadiness.ready
              ? DiagnosticResult(DiagnosticTone.pass, ok)
              : gone);
      await check('Zapret', () async {
        final status = await helperClient.zapretStatus();
        final catalog = await helperClient.zapretStrategies();
        final strategies = '${catalog.length} ${l.forkStrategies}';
        return status.running
            ? DiagnosticResult(DiagnosticTone.active, l.forkRunning, strategies)
            : DiagnosticResult(DiagnosticTone.muted, l.forkStopped, strategies);
      });
      await check(l.forkComponentIntegrity, () async {
        final failures = await checkWindowsComponents();
        return failures.isEmpty
            ? DiagnosticResult(DiagnosticTone.pass, ok)
            : DiagnosticResult(DiagnosticTone.warn, '${l.forkMissingDamaged}: ${failures.length}');
      });
      await check(l.forkSettingsJson, () async {
        final saved = await preferences.getConfigMap();
        if (saved == null) return gone;
        Config.strictFromJson(saved);
        final current = ref.read(configProvider);
        Config.strictFromJson(
          jsonDecode(jsonEncode(current)) as Map<String, Object?>,
        );
        return DiagnosticResult(DiagnosticTone.pass, ok);
      });
      await check('TUN', () async {
        if (!ref.read(patchClashConfigProvider).tun.enable ||
            !ref.read(isStartProvider)) {
          return DiagnosticResult(DiagnosticTone.info, l.forkTunNotRequested);
        }
        if (ref.read(coreStatusProvider) != CoreStatus.connected) {
          return gone;
        }
        return await ref.read(coreHandlerProvider).getTunFailed()
            ? DiagnosticResult(DiagnosticTone.warn, l.forkTunFailure)
            : DiagnosticResult(DiagnosticTone.pass, l.forkTunNoFailure);
      });
      await check(l.forkSystemProxy, () async {
        final expected =
            ref.read(networkSettingProvider).systemProxy &&
            ref.read(isStartProvider);
        // Report only the enable flag; never expose proxy addresses or credentials.
        final actual = await _windowsStatus(
          r"$ErrorActionPreference='Stop'; $v=Get-ItemProperty -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings' -ErrorAction Stop; if ($v.ProxyEnable -eq 1) {'1'} else {'0'}",
        );
        if (actual != '0' && actual != '1') return gone;
        final enabled = actual == '1';
        final currentState = enabled ? l.enabled : l.disabled;
        if (enabled != expected) {
          final expectedState = expected ? l.enabled : l.disabled;
          return DiagnosticResult(DiagnosticTone.fail, l.forkCheckFailed, '${l.forkState}: $expectedState → Windows: $currentState');
        }
        return DiagnosticResult(DiagnosticTone.pass, ok, 'Windows: $currentState');
      });
      await check('WinDivert', () async {
        final running = (await helperClient.zapretStatus()).running;
        final drivers = await _windowsStatus(
          r"$ErrorActionPreference='Stop'; Get-CimInstance Win32_SystemDriver | Where-Object { $_.Name -like 'WinDivert*' } | ForEach-Object { $_.State }",
        );
        final active = drivers
            .split(RegExp(r'\s+'))
            .where((driverState) => driverState == 'Running')
            .length;
        if (active > 0) {
          return DiagnosticResult(DiagnosticTone.warn, ru
              ? 'Активных драйверов: $active · принадлежность FlClashZ не подтверждена'
              : 'Active drivers: $active · FlClashZ ownership unconfirmed');
        }
        return running
            ? DiagnosticResult(DiagnosticTone.fail, l.forkDriverNotFound)
            : DiagnosticResult(DiagnosticTone.muted, l.forkStopped);
      });
      await check(l.forkServiceJournal, () async {
        await helperClient.zapretLogArchive();
        return DiagnosticResult(DiagnosticTone.pass, ok);
      });
      await check(l.forkNetworkChecks, () async {
        final results = ref.read(zapretDiagnosticsProvider);
        if (results.checkedAt == null) {
          return DiagnosticResult(DiagnosticTone.info, ru ? 'Ещё не измерено' : 'Not measured yet');
        }
        final accepted = ZapretProbeTarget.values
            .where((target) => results.resultOf(target).accepted)
            .length;
        final confirmed = ZapretProbeTarget.values
            .where((target) =>
                results.resultOf(target).status != ZapretProbeStatus.checking)
            .length;
        return DiagnosticResult(DiagnosticTone.pass, ok, '$accepted/${ZapretProbeTarget.values.length} HTTPS · ${l.forkLatestDirect}'
            ' · ${ru ? 'Подтверждённых результатов' : 'Confirmed results'}: $confirmed'
            ' · ${results.checkedAt!.toLocal().toString().split('.').first}');
      });
    } finally {
      if (ref.mounted) {
        final results = {...state.results};
        if (profileId != ref.read(currentProfileIdProvider) ||
            pushes != ref.read(setupActionProvider.notifier).pushes ||
            coreStatus != ref.read(coreStatusProvider)) {
          results[ru ? 'Актуальность отчёта' : 'Report validity'] = DiagnosticResult(DiagnosticTone.warn, ru
              ? 'Состояние изменилось во время проверки. Повтори диагностику.'
              : 'State changed during checks. Run diagnostics again.');
        }
        state = state.copyWith(isRunning: false, results: results);
      }
    }
  }
}
