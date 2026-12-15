import 'dart:ffi';
import 'dart:io';

import 'package:fl_clash/features/update/platform.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('hasInnoUninstaller', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('inno'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('a portable copy has none', () async {
      File('${dir.path}/FlClashX.exe').createSync();
      expect(await hasInnoUninstaller(dir), isFalse);
    });

    test('the setup leaves unins000, or unins001 over a 0.4 install', () async {
      File('${dir.path}/unins001.exe').createSync();
      File('${dir.path}/unins001.dat').createSync();
      expect(await hasInnoUninstaller(dir), isTrue);

      File('${dir.path}/unins001.exe').deleteSync();
      File('${dir.path}/UNINS000.EXE').createSync();
      expect(await hasInnoUninstaller(dir), isTrue);
    });

    test('a missing folder counts as none', () async {
      expect(await hasInnoUninstaller(Directory('${dir.path}/gone')), isFalse);
    });
  });

  test('desktop arch names follow the release assets', () {
    expect(desktopArch(Abi.windowsX64), 'amd64');
    expect(desktopArch(Abi.windowsArm64), 'arm64');
    expect(desktopArch(Abi.androidArm64), isNull);
  });
}