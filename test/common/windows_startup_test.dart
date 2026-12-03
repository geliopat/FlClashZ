import 'dart:io';

import 'package:fl_clash/common/windows_startup.dart';
import 'package:flutter_test/flutter_test.dart';

Future<String> _taskPolicy(String name, {bool change = false}) async {
  final root = Platform.environment['SystemRoot']!;
  final result = await Process.run(
    '$root\\System32\\WindowsPowerShell\\v1.0\\powershell.exe',
    ['-NoProfile', '-NonInteractive', '-Command', r'''
$ErrorActionPreference = 'Stop'
$sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$name = $env:FLCLASHZ_TEST_TASK_NAME + '-' + $sid
if ($env:FLCLASHZ_TEST_CHANGE_POLICY -eq '1') {
  $settings = New-ScheduledTaskSettingsSet -MultipleInstances Queue -RestartCount 3 -RestartInterval (New-TimeSpan -Minutes 1) -ExecutionTimeLimit ([TimeSpan]::Zero) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
  Set-ScheduledTask -TaskName $name -TaskPath '\' -Settings $settings | Out-Null
}
(Get-ScheduledTask -TaskName $name -TaskPath '\').Settings.MultipleInstances
'''],
    environment: {
      'FLCLASHZ_TEST_TASK_NAME': name,
      'FLCLASHZ_TEST_CHANGE_POLICY': change ? '1' : '0',
    },
  ).timeout(const Duration(seconds: 30));
  expect(result.exitCode, 0, reason: result.stderr.toString());
  return result.stdout.toString().trim();
}

void main() {
  test('startup registration is interactive and limited, never SYSTEM', () {
    const script = WindowsStartupTask.script;
    expect(script, contains('-LogonType Interactive -RunLevel Limited'));
    expect(script, contains('PT10S'));
    expect(script, contains('-RestartCount 3'));
    expect(script, contains('-MultipleInstances IgnoreNew'));
    expect(script, contains('Task ownership mismatch'));
    expect(script, isNot(contains('-RunLevel Highest')));
  });

  test('Windows scheduler creates, reconciles and removes an isolated task', () async {
    final task = WindowsStartupTask(
      name: 'FlClashZ-CI-$pid-${DateTime.now().millisecondsSinceEpoch}',
      executable: Platform.resolvedExecutable,
    );
    try {
      expect(await task.isEnabled(), isFalse);
      expect(await task.enable(), isTrue);
      expect(await task.isEnabled(), isTrue);
      expect(await _taskPolicy(task.name), 'IgnoreNew');
      expect(await _taskPolicy(task.name, change: true), 'Queue');
      expect(await task.enable(), isTrue);
      expect(await _taskPolicy(task.name), 'IgnoreNew');
      expect(await task.disable(), isTrue);
      expect(await task.isEnabled(), isFalse);
    } finally {
      await task.disable();
    }
  }, skip: !Platform.isWindows || Platform.environment['FLCLASHZ_TEST_STARTUP_TASK'] != '1');
}
