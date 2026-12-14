import 'dart:typed_data';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:fl_clash/common/common.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('dev.fluttercommunity.plus/device_info');

WindowsDeviceInfo _windowsInfo() => WindowsDeviceInfo(
  computerName: 'DESKTOP-TEST',
  numberOfCores: 8,
  systemMemoryInMegabytes: 16384,
  userName: 'alice',
  majorVersion: 10,
  minorVersion: 0,
  buildNumber: 22631,
  platformId: 2,
  csdVersion: '',
  servicePackMajor: 0,
  servicePackMinor: 0,
  suitMask: 256,
  productType: 1,
  reserved: 0,
  buildLab: '',
  buildLabEx: '',
  digitalProductId: Uint8List(0),
  displayVersion: '23H2',
  editionId: 'Professional',
  installDate: DateTime.utc(2024),
  productId: '00331-12345',
  productName: 'Windows 11 Pro',
  registeredOwner: '',
  releaseId: '23H2',
  deviceId: '12345678',
);

/// The Windows plugin reads the machine itself; tests hand it one instead.
class _WindowsPlugin extends DeviceInfoPlugin {
  _WindowsPlugin(this._info);

  final WindowsDeviceInfo _info;

  @override
  Future<BaseDeviceInfo> get deviceInfo async => _info;

  @override
  Future<WindowsDeviceInfo> get windowsInfo async => _info;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the compact id is 16 upper-case hex digits of the SHA-256', () {
    expect(compactHwid('machine'), matches(RegExp(r'^[0-9A-F]{16}$')));
    expect(compactHwid('machine'), compactHwid('machine'));
    expect(compactHwid('machine'), isNot(compactHwid('other')));
    expect(
      compactHwid('0F1E2D3C-4B5A-6978-8796-A5B4C3D2E1F0'),
      compactHwid('0F1E2D3C-4B5A-6978-8796-A5B4C3D2E1F0'),
    );
  });

  test('a Windows machine keeps the id FlClashX 0.4 sent for it', () {
    expect(
      compactHwid(windowsHwidSource('4C4C4544-0035-3010-8052-B4C04F4E3732')),
      'F9A4CB257CB6EA43',
    );
  });

  testWidgets('Windows sends the machine id with the OS, version and model', (
    tester,
  ) async {
    final identity = DeviceIdentity(plugin: _WindowsPlugin(_windowsInfo()));

    final headers = await identity.headers();

    expect(headers[deviceOsHeader], 'Windows');
    expect(headers[deviceOsVersionHeader], '23H2');
    expect(headers[deviceModelHeader], 'Windows 11 Pro');
    // The id is the machine's registry GUID where it reads, else the
    // plugin's computer, device and product ids; either way compacted.
    expect(headers[hwidHeader], matches(RegExp(r'^[0-9A-F]{16}$')));
  });

  testWidgets('the id is resolved once and then remembered', (tester) async {
    final identity = DeviceIdentity(plugin: _WindowsPlugin(_windowsInfo()));

    final first = await identity.headers();
    final second = await identity.headers();

    expect(second, first);
    expect(identical(first, second), isTrue);
  });

  testWidgets('a machine that answers nothing sends no device headers', (
    tester,
  ) async {
    // Without a handler the test binding never answers the plugin's channel,
    // so the refusal has to come from the handler itself.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _channel,
      (call) async => throw MissingPluginException(),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _channel,
        null,
      ),
    );

    expect(await DeviceIdentity().headers(), isEmpty);
  });
}
