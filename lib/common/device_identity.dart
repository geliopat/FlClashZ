import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:win32_registry/win32_registry.dart';

import 'print.dart';

const hwidHeader = 'x-hwid';
const deviceOsHeader = 'x-device-os';
const deviceOsVersionHeader = 'x-ver-os';
const deviceModelHeader = 'x-device-model';

const _machineGuidKey = r'SOFTWARE\Microsoft\Cryptography';
const _compactHwidLength = 16;

/// Request headers that tell a panel which device, OS and model this is.
class DeviceIdentity {
  DeviceIdentity({DeviceInfoPlugin? plugin})
    : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;
  Future<Map<String, String>>? _headers;

  /// Resolved once per run; nothing is persisted, since the same inputs give
  /// the same id again.
  Future<Map<String, String>> headers() => _headers ??= _resolve();

  Future<Map<String, String>> _resolve() async {
    try {
      final (id, os, version, model) = await _platformDetails();
      final hwid = id == null || id.isEmpty ? null : compactHwid(id);
      return {
        hwidHeader: ?hwid,
        deviceOsHeader: ?os,
        if (version != null && version.isNotEmpty)
          deviceOsVersionHeader: version,
        if (model != null && model.isNotEmpty) deviceModelHeader: model,
      };
    } catch (error) {
      commonPrint.log('device identity unavailable: $error');
      return const {};
    }
  }

  Future<(String?, String?, String?, String?)> _platformDetails() async {
    final guid = _machineGuid();
    WindowsDeviceInfo? info;
    try {
      info = await _plugin.windowsInfo;
    } on RangeError {
      // An InstallDate past DateTime's range must not cost the HWID.
      info = null;
    }
    return (
      guid != null
          ? windowsHwidSource(guid)
          : info == null
          ? null
          : '${info.computerName}-${info.deviceId}-${info.productId}',
      'Windows',
      info?.displayVersion,
      info?.productName,
    );
  }

  String? _machineGuid() {
    try {
      final key = LOCAL_MACHINE.open(_machineGuidKey);
      try {
        return switch (key.getValue('MachineGuid')) {
          StringValue(:final value) => value,
          _ => null,
        };
      } finally {
        key.close();
      }
    } catch (_) {
      return null;
    }
  }
}

/// The first 16 hex digits of the SHA-256 of [id], upper-cased: the panel
/// sees a short opaque token, never the machine id itself.
@visibleForTesting
String compactHwid(String id) => sha256
    .convert(utf8.encode(id))
    .toString()
    .substring(0, _compactHwidLength)
    .toUpperCase();

/// FlClashX 0.4 hashed win32_registry 2's `toString()`; panels know devices by it.
@visibleForTesting
String windowsHwidSource(String machineGuid) =>
    'StringValue(MachineGuid, $machineGuid)';

DeviceIdentity deviceIdentity = DeviceIdentity();
