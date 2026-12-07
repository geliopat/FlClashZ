import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/common/build_identity.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gate for the installed-build identity item: the application must be able
/// to tie what runs on the machine to what the release shipped, without a
/// person hashing files by hand. The mechanism is asserted here, the wiring
/// (startup log line, About page line) reads the same [BuildIdentity].
void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('build_identity_test');
  });
  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  File write(String name, String content) {
    final file = File('${temp.path}/$name')..writeAsBytesSync(utf8.encode(content));
    return file;
  }

  test('the identity ties the running files to their digests', () async {
    final gui = write('gui.exe', 'gui-binary');
    final core = write('FlClashCore.exe', 'core-binary');

    final identity = await computeBuildIdentity(
      appVersion: '1.3.2-dev',
      buildNumber: '42',
      guiPath: gui.path,
      corePath: core.path,
    );

    expect(identity.appVersion, '1.3.2-dev');
    expect(identity.buildNumber, '42');
    expect(identity.guiSha256,
        sha256.convert(utf8.encode('gui-binary')).toString());
    expect(identity.coreSha256,
        sha256.convert(utf8.encode('core-binary')).toString());

    // The one line the application log carries names every part, so a reader
    // can compare the installation against the release without tooling.
    final line = identity.toLogLine();
    expect(line, startsWith('build identity: version=1.3.2-dev+42'));
    expect(line, contains('gui=${identity.guiSha256}'));
    expect(line, contains('core=${identity.coreSha256}'));
  });

  test('a missing core leaves the digest empty instead of failing', () async {
    final gui = write('gui.exe', 'gui');

    final identity = await computeBuildIdentity(
      appVersion: '1.0.0',
      buildNumber: '1',
      guiPath: gui.path,
      corePath: '${temp.path}/absent.exe',
    );

    expect(identity.coreSha256, '');
    expect(identity.toLogLine(), endsWith('core='));
    expect(identity.guiSha256, isNotEmpty);
  });

  test('the hasher and the existence check are injectable', () async {
    // A gate must be able to assert the mechanism without real executables,
    // and the production default stays the isolate hasher.
    final identity = await computeBuildIdentity(
      appVersion: '2.0.0',
      buildNumber: '9',
      guiPath: 'ignored',
      corePath: 'ignored',
      hashFile: (path) async => 'fake-$path-digest',
      fileExists: (path) async => true,
    );

    expect(identity.guiSha256, 'fake-ignored-digest');
    expect(identity.coreSha256, 'fake-ignored-digest');
  });
}
