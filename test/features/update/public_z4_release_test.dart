import 'dart:io';

import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/features/update/core_release_manifest.dart';
import 'package:fl_clash/features/update/core_release_updater.dart';
import 'package:fl_clash/features/update/download.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final enabled = Platform.environment['FLCLASHZ_TEST_PUBLIC_Z4'] == '1';
  test('downloads public Z4 through the real client updater', () async {
    final root = await Directory.systemTemp.createTemp('flclashz_public_z4_');
    try {
      final updater = CoreReleaseUpdater(
        downloader: UpdateDownloader(root: () async => root),
        helper: HelperClient(),
      );
      // No mocks or custom transports: exercise the default latest URL.
      final offer = await updater.check();
      expect(offer.manifest.version.value, 'v1.19.34-z.4');
      expect(offer.manifest.engineRevision, '60e54c2047e0fc8cc08940189ded5b5842fa8d5b');
      expect(offer.manifest.hostRevision, 'c376f196cf9158a8f62de5e0f2405a010590e449');
      expect(offer.manifest.hash, Platform.environment['FLCLASHZ_EXPECTED_CORE_SHA256']);
      expect(offer.manifest.version.compareTo(CoreReleaseVersion.parse('v1.19.34-z.3')), greaterThan(0));
      final package = await updater.downloadOffer(offer);
      try {
        await package.manifest.verifyBinary(package.binary);
        expect(await package.binary.length(), offer.manifest.size);
        final identity = await Process.run(package.binary.path, ['--core-info']);
        expect(identity.exitCode, 0);
        expect(identity.stdout, contains('v1.19.34-z.4'));
      } finally {
        await package.dispose();
      }
    } finally {
      if (await root.exists()) await root.delete(recursive: true);
    }
  }, skip: enabled ? false : 'Explicit public release acceptance only',
     timeout: const Timeout(Duration(minutes: 5)));
}
