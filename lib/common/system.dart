import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:ffi/ffi.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/core_manifest.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

typedef ProcessRunner =
    Future<ProcessResult> Function(String executable, List<String> arguments);

class System {
  static System? _instance;

  // The Android TV detection is gone with the platform's other callers; the
  // getter stays until they leave, and now always answers false.
  final bool _isTV = false;

  @visibleForTesting
  ProcessRunner runProcess = Process.run;

  System._internal();

  factory System() {
    _instance ??= System._internal();
    return _instance!;
  }

  bool get isDesktop => isWindows || isMacOS || isLinux;

  bool get isWindows => Platform.isWindows;

  bool get isMacOS => Platform.isMacOS;

  bool get isAndroid => Platform.isAndroid;

  bool get isLinux => Platform.isLinux;

  bool get isTV => _isTV;

  Future<int> init() async {
    final BaseDeviceInfo deviceInfo;
    try {
      deviceInfo = await DeviceInfoPlugin().deviceInfo;
    } on RangeError {
      // Some Windows installs keep an InstallDate past DateTime's range.
      if (isWindows) return 0;
      rethrow;
    }
    return switch (Platform.operatingSystem) {
      'macos' => (deviceInfo as MacOsDeviceInfo).majorVersion,
      'android' => (deviceInfo as AndroidDeviceInfo).version.sdkInt,
      'windows' => (deviceInfo as WindowsDeviceInfo).majorVersion,
      String() => 0,
    };
  }

  /// Reinstalls the Windows Helper from the currently running app bundle.
  /// Unlike the normal authorization check, this deliberately replaces an
  /// already-running service so newly added Helper endpoints become available.
  Future<AuthorizeCode> updateHelperService() async {
    if (!isWindows || windows == null) {
      return AuthorizeCode.error;
    }
    return windows!.registerService(forceReinstall: true);
  }

  /// The Windows Helper service is the only way a Core gets its privileges
  /// here; every other platform's authorization path left with them.
  Future<AuthorizeCode> authorizeCore() async {
    if (system.isWindows) {
      return await windows?.registerService() ?? AuthorizeCode.error;
    }
    return AuthorizeCode.error;
  }

  Future<void> openDirectory(String path) async {
    await runProcess('explorer', [path]);
  }
}

final system = System();

class Windows {
  static Windows? _instance;
  static const _swHide = 0;
  static const _swShowNormal = 1;
  late DynamicLibrary _shell32;

  Windows._internal() {
    _shell32 = DynamicLibrary.open('shell32.dll');
  }

  factory Windows() {
    _instance ??= Windows._internal();
    return _instance!;
  }

  bool runas(String command, String arguments, {bool showWindow = true}) {
    final commandPtr = command.toNativeUtf16();
    final argumentsPtr = arguments.toNativeUtf16();
    final operationPtr = 'runas'.toNativeUtf16();

    final shellExecute = _shell32
        .lookupFunction<
          Int32 Function(
            Pointer<Utf16> hwnd,
            Pointer<Utf16> lpOperation,
            Pointer<Utf16> lpFile,
            Pointer<Utf16> lpParameters,
            Pointer<Utf16> lpDirectory,
            Int32 nShowCmd,
          ),
          int Function(
            Pointer<Utf16> hwnd,
            Pointer<Utf16> lpOperation,
            Pointer<Utf16> lpFile,
            Pointer<Utf16> lpParameters,
            Pointer<Utf16> lpDirectory,
            int nShowCmd,
          )
        >('ShellExecuteW');

    final result = shellExecute(
      nullptr,
      operationPtr,
      commandPtr,
      argumentsPtr,
      nullptr,
      showWindow ? _swShowNormal : _swHide,
    );

    calloc.free(commandPtr);
    calloc.free(argumentsPtr);
    calloc.free(operationPtr);

    commonPrint.log(
      'windows runas: $command $arguments resultCode:$result',
      logLevel: LogLevel.warning,
    );

    if (result <= 32) {
      return false;
    }
    return true;
  }

  /// The installer may be another administrator, so this process names the owner.
  @visibleForTesting
  static String installArguments(int ownerPid) =>
      'install --owner-pid $ownerPid';

  // Keep this exact-name list synchronized with retired_windows_helper_names
  // in the Rust installer. Never remove generic WinDivert or Zapret services.
  static const retiredHelperServices = ['FlClashZPreHelperService'];

  Future<AuthorizeCode>? _registration;
  String? _registrationError;

  /// Read-only preflight: never replace a live service here, because it
  /// may own the current Mihomo process. Repair belongs to the restart worker.
  Future<bool> helperNeedsRepair() async {
    final readiness = await helperClient.readiness(
      timeout: const Duration(seconds: 3),
      logFailure: false,
      verifyHelperBinary: true,
    );
    return readiness != HelperReadiness.ready || await _hasRetiredHelper();
  }

  Future<HelperReadiness> ensureHelperReady({bool forceReinstall = false}) async {
    final result = await registerService(forceReinstall: forceReinstall);
    if (result != AuthorizeCode.none && result != AuthorizeCode.success) {
      throw HelperException(
        code: 'helperUpdateFailed',
        message: _registrationError ?? 'Не удалось проверить или обновить Helper',
      );
    }
    return HelperReadiness.ready;
  }

  void _recordRegistrationError(String message) {
    _registrationError = message;
    commonPrint.log(message, logLevel: LogLevel.error);
  }

  Future<AuthorizeCode> registerService({bool forceReinstall = false}) {
    final active = _registration;
    if (active != null) {
      return forceReinstall
          ? active.then((_) => registerService(forceReinstall: true))
          : active;
    }
    return _registration ??= _registerService(forceReinstall).whenComplete(() {
      _registration = null;
    });
  }

  Future<bool> _hasRetiredHelper() async {
    final root = Platform.environment['SystemRoot'] ?? r'C:\Windows';
    for (final service in retiredHelperServices) {
      final result = await system.runProcess(
        '$root\\System32\\sc.exe',
        ['query', service],
      );
      if (result.exitCode == 0 || result.exitCode == 1072) return true;
      if (result.exitCode != 1060) {
        throw StateError('Cannot inspect Helper service $service: ${result.exitCode}');
      }
    }
    return false;
  }

  Future<bool> _isHelperServiceStartingOrRunning() async {
    final root = Platform.environment['SystemRoot'] ?? r'C:\Windows';
    final result = await system.runProcess(
      '$root\\System32\\sc.exe',
      ['query', appHelperService],
    );
    final output = result.stdout.toString() + '\n' + result.stderr.toString();
    if (result.exitCode == 1060 ||
        result.exitCode == 1072 ||
        RegExp(r'FAILED\s+1060\b').hasMatch(output)) {
      return false;
    }
    if (result.exitCode != 0) {
      throw StateError(
        'Cannot inspect Helper service ' + appHelperService + ': ' + result.exitCode.toString(),
      );
    }
    return helperServiceMayBeStarting(output);
  }

  @visibleForTesting
  static bool helperServiceMayBeStarting(String output) {
    final state = RegExp(
      r'^\s*STATE\s*:\s*(\d+)\b',
      caseSensitive: false,
      multiLine: true,
    ).firstMatch(output);
    final code = int.tryParse(state?.group(1) ?? '');
    return code == 2 || code == 4;
  }

  Future<bool> _verifyBundledCore() async {
    final expected = await CoreManifest.readCoreSha256();
    if (expected == null) return false;
    try {
      final actual = await sha256.bind(File(appPath.corePath).openRead()).first;
      return actual.toString() == expected;
    } catch (_) {
      return false;
    }
  }

  // Wait for the elevated installer itself, not merely for the old service
  // to answer a ping. This also detects UAC cancellation and installer errors.
  Future<bool> _installAndWait() async {
    final helper = File(appPath.helperPath);
    if (!await helper.exists()) {
      _recordRegistrationError('Helper executable not found: ${helper.path}');
      return false;
    }
    final root = Platform.environment['SystemRoot'] ?? r'C:\Windows';
    final escaped = helper.path.replaceAll("'", "''");
    final command = 'try { '
        "\$p = Start-Process -FilePath '$escaped' "
        "-ArgumentList '${installArguments(pid)}' "
        '-Verb RunAs -Wait -PassThru -ErrorAction Stop; '
        'exit \$p.ExitCode } catch { [Console]::Error.WriteLine(\$_.Exception.Message); exit 1 }';
    final bytes = <int>[
      for (final unit in command.codeUnits) ...[unit & 0xff, unit >> 8],
    ];
    final result = await system.runProcess(
      '$root\\System32\\WindowsPowerShell\\v1.0\\powershell.exe',
      ['-NoProfile', '-NonInteractive', '-WindowStyle', 'Hidden',
       '-EncodedCommand', base64Encode(bytes)],
    );
    if (result.exitCode != 0) {
      _recordRegistrationError('Helper installer failed (exit ${result.exitCode}): ${result.stderr.toString().trim()} ${result.stdout.toString().trim()}');
    }
    return result.exitCode == 0;
  }

  Future<AuthorizeCode> _registerService(bool forceReinstall) async {
    _registrationError = null;
    try {
      final retired = await _hasRetiredHelper();
      final result = await registerHelperService(
        _installAndWait,
        forceReinstall: forceReinstall || retired,
        verifyBundledCore: _verifyBundledCore,
        verifyHelperBinary: true,
        onFailure: (message) { _registrationError ??= message; },
        startupTimeout: const Duration(seconds: 30),
        isExistingServiceActive: _isHelperServiceStartingOrRunning,
      );
      if (result == AuthorizeCode.success && await _hasRetiredHelper()) {
        _recordRegistrationError('Legacy Helper services remain after installation');
        return AuthorizeCode.error;
      }
      return result;
    } catch (error) {
      _recordRegistrationError('Helper startup verification failed: $error');
      return AuthorizeCode.error;
    }
  }
}

typedef ElevatedHelperInstaller = Future<bool> Function();
typedef HelperReadinessCheck = Future<HelperReadiness> Function(
  Duration timeout,
  bool verifyHelperBinary,
);

@visibleForTesting
Future<AuthorizeCode> registerHelperService(
  ElevatedHelperInstaller install, {
  bool forceReinstall = false,
  Future<bool> Function()? verifyBundledCore,
  bool verifyHelperBinary = false,
  void Function(String)? onFailure,
  Duration startupTimeout = const Duration(seconds: 6),
  Duration existingServiceTimeout = const Duration(seconds: 30),
  Future<bool> Function()? isExistingServiceActive,
  HelperReadinessCheck? readinessCheck,
}) async {
  final checkReadiness = readinessCheck ??
      (Duration timeout, bool verify) => helperClient.readiness(
        timeout: timeout,
        verifyHelperBinary: verify,
      );
  final readiness = await checkReadiness(
    const Duration(seconds: 6),
    verifyHelperBinary,
  );
  switch (readiness) {
    case HelperReadiness.ready:
      if (!forceReinstall) {
        commonPrint.log('helper service is ready');
        return AuthorizeCode.none;
      }
      commonPrint.log(
        'forced Helper service reinstall requested',
        logLevel: LogLevel.warning,
      );
      break;
    case HelperReadiness.manifestMissing:
      onFailure?.call('Core manifest is missing or invalid');
      commonPrint.log(
        'Core manifest is missing or invalid; Helper service unavailable, '
        'falling back to direct Core',
        logLevel: LogLevel.warning,
      );
      dialogs.showNotifier(
        currentAppLocalizations.helperCorruptTip,
        level: MessageLevel.error,
      );
      return AuthorizeCode.error;
    case HelperReadiness.coreMismatch:
      if (verifyBundledCore != null) {
        commonPrint.log('Installed Helper reports a Core mismatch; verifying bundled Core before repair',
            logLevel: LogLevel.warning);
        break;
      }
      onFailure?.call('Core SHA256 does not match the bundled manifest');
      commonPrint.log(
        'The Core on disk does not match the bundled manifest, so the Helper '
        'refuses it; a package build may have stripped the binary',
        logLevel: LogLevel.error,
      );
      dialogs.showNotifier(
        currentAppLocalizations.helperCorruptTip,
        level: MessageLevel.error,
      );
      return AuthorizeCode.error;
    case HelperReadiness.notReady:
      if (!forceReinstall &&
          isExistingServiceActive != null &&
          await isExistingServiceActive()) {
        commonPrint.log(
          'Windows Helper service is starting or running; waiting for its endpoint',
        );
        final becameReady = await _waitForHelperService(
          timeout: existingServiceTimeout,
          verifyHelperBinary: verifyHelperBinary,
          readinessCheck: readinessCheck,
        );
        if (becameReady) {
          commonPrint.log('Windows Helper became ready after system startup');
          return AuthorizeCode.success;
        }
      }
      break;
  }

  if (verifyBundledCore != null && !await verifyBundledCore()) {
    onFailure?.call('Bundled Core SHA256 verification failed');
    commonPrint.log('Bundled Core verification failed; installed services were not changed',
        logLevel: LogLevel.error);
    dialogs.showNotifier(currentAppLocalizations.helperCorruptTip,
        level: MessageLevel.error);
    return AuthorizeCode.error;
  }
  commonPrint.log(
    'helper service is unavailable, requesting elevated installation',
    logLevel: LogLevel.warning,
  );
  if (!await install()) {
    onFailure?.call('Elevated Helper installation failed or was cancelled');
    commonPrint.log(
      'failed to launch elevated helper installation',
      logLevel: LogLevel.error,
    );
    return AuthorizeCode.error;
  }

  final isRunning = await _waitForHelperService(
    verifyHelperBinary: verifyHelperBinary,
    timeout: startupTimeout,
    readinessCheck: readinessCheck,
  );
  if (!isRunning) {
    onFailure?.call('Helper did not become ready after installation: protocol, path or binary mismatch');
  }
  commonPrint.log(
    isRunning
        ? 'helper service installation completed'
        : 'helper service did not become ready after installation',
    logLevel: isRunning ? LogLevel.info : LogLevel.error,
  );
  return isRunning ? AuthorizeCode.success : AuthorizeCode.error;
}

Future<bool> _waitForHelperService({
  Duration timeout = const Duration(seconds: 6),
  bool verifyHelperBinary = false,
  HelperReadinessCheck? readinessCheck,
}) async {
  const interval = Duration(seconds: 1);
  final checkReadiness = readinessCheck ??
      (Duration timeout, bool verify) => helperClient.readiness(
        timeout: timeout,
        logFailure: false,
        verifyHelperBinary: verify,
      );
  final stopwatch = Stopwatch()..start();
  while (true) {
    final remaining = timeout - stopwatch.elapsed;
    if (remaining <= Duration.zero) return false;
    final isRunning =
        await checkReadiness(remaining, verifyHelperBinary) ==
        HelperReadiness.ready;
    if (isRunning) return true;
    final delay = timeout - stopwatch.elapsed;
    if (delay <= Duration.zero) return false;
    await Future.delayed(delay < interval ? delay : interval);
  }
}

final windows = system.isWindows ? Windows() : null;