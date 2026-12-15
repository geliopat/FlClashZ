import 'dart:ffi';
import 'dart:io';

import 'package:fl_clash/features/update/asset.dart';
import 'package:fl_clash/features/update/identity.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;

enum UpdateInstallResult { exiting, handedOff, openedImage }

typedef ExitApp = Future<void> Function();

Future<ProcessResult> runProcess(
  String executable,
  List<String> arguments, {
  Map<String, String>? environment,
}) => Process.run(executable, arguments, environment: environment);

abstract class UpdatePlatform {
  UpdateTarget get target;

  Future<void> verify(File file);

  Future<UpdateInstallResult> install(File file);
}

/// What the dialog offers when the platform could not be worked out: the
/// release page alone.
class ManualUpdatePlatform implements UpdatePlatform {
  @override
  final UpdateTarget target;

  const ManualUpdatePlatform([
    this.target = const UpdateTarget(UpdateInstallKind.unsupported, []),
  ]);

  @override
  Future<void> verify(File file) => throw UnsupportedError('manual update');

  @override
  Future<UpdateInstallResult> install(File file) =>
      throw UnsupportedError('manual update');
}

String? desktopArch(Abi abi) => switch (abi) {
  Abi.macosArm64 || Abi.windowsArm64 || Abi.linuxArm64 => 'arm64',
  Abi.macosX64 || Abi.windowsX64 || Abi.linuxX64 => 'amd64',
  _ => null,
};

Future<UpdatePlatform> resolveUpdatePlatform({required ExitApp exitApp}) async {
  final executable = Platform.resolvedExecutable;
  final arch = desktopArch(Abi.current());
  final archs = [?arch];
  final installed = await hasInnoUninstaller(Directory(p.dirname(executable)));
  return WindowsUpdatePlatform(
    executable: executable,
    target: UpdateTarget(
      installed ? UpdateInstallKind.windows : UpdateInstallKind.unsupported,
      archs,
    ),
    run: runProcess,
    exitApp: exitApp,
  );
}

Future<void> _mustRun(
  ProcessRunner run,
  String executable,
  List<String> arguments, {
  Map<String, String>? environment,
}) async {
  final ProcessResult result;
  try {
    result = await run(executable, arguments, environment: environment);
  } on ProcessException catch (error) {
    throw UpdateException(UpdateErrorKind.installFailed, error.message);
  }
  if (result.exitCode != 0) {
    throw UpdateException(
      UpdateErrorKind.installFailed,
      '${p.basename(executable)}: ${'${result.stderr}'.trim()}',
    );
  }
}

/// Opens this copy of the app again once it has quit.
Future<void> relaunchSelfAfterExit() async {
  final executable = Platform.resolvedExecutable;
  await Process.start(
    windowsPowerShell,
    [
      '-NoProfile',
      '-NonInteractive',
      '-WindowStyle',
      'Hidden',
      '-Command',
      _restartScript,
    ],
    environment: {
      _restartPidVariable: '$pid',
      _restartExecutableVariable: executable,
    },
    mode: ProcessStartMode.detached,
  );
}

const _restartPidVariable = 'FLCLASHX_RESTART_PID';
const _restartExecutableVariable = 'FLCLASHX_RESTART_EXE';
const _restartScript =
    'Wait-Process -Id \$env:$_restartPidVariable -ErrorAction SilentlyContinue; '
    'Start-Process -FilePath \$env:$_restartExecutableVariable';

class WindowsUpdatePlatform implements UpdatePlatform {
  final String executable;
  final ProcessRunner run;
  final ExitApp exitApp;

  @override
  final UpdateTarget target;

  WindowsUpdatePlatform({
    required this.executable,
    required this.target,
    required this.run,
    required this.exitApp,
  });

  static const _setupVariable = 'FLCLASHX_UPDATE_SETUP';

  @override
  Future<void> verify(File file) =>
      verifyWindowsUpdate(running: executable, candidate: file.path, run: run);

  /// The setup asks for elevation, which CreateProcess refuses outright;
  /// Start-Process goes through ShellExecute and raises the UAC prompt, and
  /// fails when the user declines it, before the app has quit.
  @override
  Future<UpdateInstallResult> install(File file) async {
    await _mustRun(
      run,
      windowsPowerShell,
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        'Start-Process -FilePath \$env:$_setupVariable',
      ],
      environment: {_setupVariable: file.path},
    );
    await exitApp();
    return UpdateInstallResult.exiting;
  }
}

final _innoUninstaller = RegExp(r'^unins\d{3}\.exe$', caseSensitive: false);

/// Whether the setup installed this copy: Inno Setup leaves its uninstaller
/// beside the app. Over a FlClashX 0.4 install it is `unins001.exe`, since the
/// old app's `unins000.exe` held the name until the setup retired it.
@visibleForTesting
Future<bool> hasInnoUninstaller(Directory directory) async {
  try {
    return await directory.list().any(
      (entry) => _innoUninstaller.hasMatch(p.basename(entry.path)),
    );
  } on FileSystemException {
    return false;
  }
}
