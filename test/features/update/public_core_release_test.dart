import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/features/update/core_release_updater.dart';
import 'package:fl_clash/features/update/download.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final enabled = Platform.environment['FLCLASHZ_TEST_PUBLIC_CORE'] == '1';
  test('downloads exact public core through the real client updater', () async {
    final root = await Directory.systemTemp.createTemp('flclashz_public_core_');
    try {
      final updater = CoreReleaseUpdater(
        downloader: UpdateDownloader(root: () async => root),
        helper: HelperClient(),
      );
      // No mocks or custom transports: exercise the default latest URL.
      final offer = await updater.check();
      final version = Platform.environment['FLCLASHZ_EXPECTED_CORE_VERSION']!;
      expect(offer.manifest.version.value, version);
      expect(offer.manifest.engineRevision, Platform.environment['FLCLASHZ_EXPECTED_ENGINE_SHA']);
      expect(offer.manifest.hostRevision, Platform.environment['FLCLASHZ_EXPECTED_HOST_SHA']);
      expect(offer.manifest.hash, Platform.environment['FLCLASHZ_EXPECTED_CORE_SHA256']);
      final package = await updater.downloadOffer(offer);
      try {
        await package.manifest.verifyBinary(package.binary);
        expect(await package.binary.length(), offer.manifest.size);
        final identity = await Process.run(package.binary.path, ['--core-info']);
        expect(identity.exitCode, 0);
        final info = jsonDecode(identity.stdout as String) as Map<String, dynamic>;
        expect(info['version'], version);
        expect(info['engineRevision'], offer.manifest.engineRevision);
        expect(info['hostRevision'], offer.manifest.hostRevision);
      } finally {
        await package.dispose();
      }
    } finally {
      if (await root.exists()) await root.delete(recursive: true);
    }
  }, skip: enabled ? false : 'Explicit public release acceptance only',
     timeout: const Timeout(Duration(minutes: 5)));
}
