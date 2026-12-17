import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:fl_clash/features/update/core_release_manifest.dart';
import 'package:fl_clash/features/update/core_release_updater.dart';
import 'package:fl_clash/features/update/download.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/features/update/manifest_signature.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final binary = utf8.encode('test core payload');
  final engine = List.filled(40, 'a').join();
  final host = List.filled(40, 'b').join();
  final hash = sha256.convert(binary).toString();
  late Map<String, Object> manifest;
  late String publicKey;

  setUp(() async {
    manifest = {
      'schema': 1,
      'product': 'FlClashZ-core',
      'version': 'v1.19.34-z.2',
      'mihomoVersion': 'v1.19.34',
      'engineRevision': engine,
      'hostRevision': host,
      'ipcRevision': 1,
      'os': 'windows',
      'arch': 'amd64',
      'name': 'FlClashCore.exe',
      'size': binary.length,
      'sha256': hash,
      'url': 'https://example.com/core.exe',
    };
    // Explicit fixture for the Go signer's canonical LF-delimited format.
    final signed = await signUpdateManifest(
      utf8.encode('flclashz-core-manifest-v1\n1\nFlClashZ-core\nv1.19.34-z.2\nv1.19.34\n$engine\n$host\n1\nwindows\namd64\nFlClashCore.exe\n${binary.length}\n$hash\n'),
      List.generate(32, (i) => i),
    );
    publicKey = signed.publicKey;
    manifest['signature'] = signed.signature;
  });

  Future<CoreReleaseManifest> verify() => CoreReleaseManifest.verify(
    utf8.encode(jsonEncode(manifest)),
    keys: [publicKey],
  );

  test('Z4 and Z5 signed releases require their additive capabilities', () {
    final z3 = CoreReleaseVersion.parse('v1.19.34-z.3');
    final z4 = CoreReleaseVersion.parse('v1.19.34-z.4');
    final z5 = CoreReleaseVersion.parse('v1.19.34-z.5');
    final future = CoreReleaseVersion.parse('v1.20.0-z.5');
    expect(requiredCapabilitiesForCoreRelease(null), requiredWindowsCoreCapabilities);
    expect(requiredCapabilitiesForCoreRelease(z3), requiredWindowsCoreCapabilities);
    expect(requiredCapabilitiesForCoreRelease(z4),
        {...requiredWindowsCoreCapabilities, profileGeoDataCapability});
    expect(requiredCapabilitiesForCoreRelease(z5),
        {...requiredWindowsCoreCapabilities, profileGeoDataCapability, speedTestCancelCapability});
    expect(requiredCapabilitiesForCoreRelease(future),
        {...requiredWindowsCoreCapabilities, profileGeoDataCapability, speedTestCancelCapability});
  });

  test('validates signed identity and exact binary bytes', () async {
    final verified = await verify();
    final directory = await Directory.systemTemp.createTemp('core_release_test_');
    try {
      final file = File('${directory.path}/FlClashCore.exe');
      await file.writeAsBytes(binary);
      await verified.verifyBinary(file);
      await file.writeAsBytes(List.filled(binary.length, 0));
      await expectLater(verified.verifyBinary(file), throwsFormatException);
    } finally {
      await directory.delete(recursive: true);
    }
  });

  test('cancelled verification stops before accepting a valid executable', () async {
    final verified = await verify();
    final directory = await Directory.systemTemp.createTemp('core_verify_cancel_');
    try {
      final file = File('${directory.path}/FlClashCore.exe');
      await file.writeAsBytes(binary);
      var checks = 0;
      final cancelled = StateError('cancelled');
      await expectLater(verified.verifyBinary(file, checkCancelled: () {
        if (++checks == 2) throw cancelled;
      }), throwsA(same(cancelled)));
      expect(checks, 2);
      // Cancellation never changes the file or makes verification optional.
      await verified.verifyBinary(file);
      expect(await file.readAsBytes(), binary);
    } finally {
      await directory.delete(recursive: true);
    }
  });

  test('rejects changed signed provenance and incompatible IPC', () async {
    manifest['hostRevision'] = List.filled(40, 'c').join();
    await expectLater(verify(), throwsFormatException);
    manifest['hostRevision'] = host;
    manifest['ipcRevision'] = 2;
    await expectLater(verify(), throwsFormatException);
  });

  test('allows HTTPS mirror, not arbitrary insecure transport', () async {
    manifest['url'] = 'https://mirror.example.com/core.exe';
    expect((await verify()).uri.host, 'mirror.example.com');
    manifest['url'] = 'http://mirror.example.com/core.exe';
    await expectLater(verify(), throwsFormatException);
  });

  test('fails closed without a trusted signing key', () async {
    await expectLater(CoreReleaseManifest.verify(
      utf8.encode(jsonEncode(manifest)), keys: [],
    ), throwsFormatException);
  });

  // Historical Z3 validation still works without extra inputs. New signed
  // candidate workflows supply their exact reviewed identity.
  final candidateVersion = Platform.environment['FLCLASHZ_EXPECTED_CORE_VERSION'] ?? 'v1.19.34-z.3';
  final candidateEngine = Platform.environment['FLCLASHZ_EXPECTED_ENGINE_SHA'] ?? 'd6f29e555e63906208d9b5cba098af802126ba24';
  final candidateHost = Platform.environment['FLCLASHZ_EXPECTED_HOST_SHA'] ?? '03c93c9adf1d847be367f1ecd1f3381d6bb25183';

  test('authenticates actual candidate core with the configured test key', () async {
    final directory = Platform.environment['FLCLASHZ_TEST_SIGNED_CORE_DIR'];
    if (directory == null) return;
    final bytes = await File('$directory/core-manifest.json').readAsBytes();
    final verified = await CoreReleaseManifest.verify(bytes);
    expect(verified.version.value, candidateVersion);
    expect(verified.engineRevision, candidateEngine);
    expect(verified.hostRevision, candidateHost);
    await verified.verifyBinary(File('$directory/FlClashCore.exe'));
    final modified = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    modified['version'] = candidateVersion == 'v1.19.34-z.4' ? 'v1.19.34-z.5' : 'v1.19.34-z.4';
    await expectLater(CoreReleaseManifest.verify(utf8.encode(jsonEncode(modified))), throwsFormatException);
  });

  test('downloads the exact candidate using the actual client downloader and isolated transport', () async {
    final directory = Platform.environment['FLCLASHZ_TEST_SIGNED_CORE_DIR'];
    if (directory == null) return;
    final expected = await CoreReleaseManifest.verify(
      await File('$directory/core-manifest.json').readAsBytes(),
    );
    await expected.verifyBinary(File('$directory/FlClashCore.exe'));
    final root = await Directory.systemTemp.createTemp('core_release_download_');
    try {
      // Serve the exact pre-publication executable through the real downloader
      // using an isolated transport fixture. Never use a production signing key.
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
        final name = options.uri.pathSegments.last;
        if (options.uri.scheme != 'https' || options.uri.host != 'github.com' ||
            (name != 'core-manifest.json' && name != 'FlClashCore.exe')) {
          handler.reject(DioException(requestOptions: options, error: 'unexpected fixture URL'));
          return;
        }
        final file = File('$directory/$name');
        final bytes = await file.readAsBytes();
        handler.resolve(Response<ResponseBody>(
          requestOptions: options, statusCode: 200,
          data: ResponseBody.fromBytes(bytes, 200, headers: {
            Headers.contentLengthHeader: ['${bytes.length}'],
          }),
        ));
      }));
      final updater = CoreReleaseUpdater(
        downloader: UpdateDownloader(root: () async => root, dio: dio),
        helper: HelperClient(),
      );
      final offer = await updater.check(url:
        'https://github.com/geliopat/Clash.Meta/releases/download/flclashz-core-$candidateVersion/core-manifest.json');
      expect(offer.manifest.version.value, candidateVersion);
      expect(offer.manifest.hash, expected.hash);
      expect(offer.manifest.hostRevision, candidateHost);
      expect(offer.manifest.engineRevision, expected.engineRevision);
      final downloaded = await updater.downloadOffer(offer);
      try {
        await downloaded.manifest.verifyBinary(downloaded.binary);
        expect(await downloaded.binary.length(), expected.size);
      } finally {
        await downloaded.dispose();
      }
    } finally {
      if (await root.exists()) await root.delete(recursive: true);
    }
  }, timeout: const Timeout(Duration(minutes: 4)));

  test('bundled Z4 identity does not offer Z4 or older releases', () {
    final identity = {
      'version': '',
      'engineRevision': '60e54c2047e0fc8cc08940189ded5b5842fa8d5b',
      'hostRevision': '',
    };
    bool available(String version, {Map<String, dynamic>? running, String? committed}) =>
      isNewCoreRelease(offered: CoreReleaseVersion.parse(version),
        bundledMihomo: 'v1.19.34', runningIdentity: running ?? identity,
        committed: committed == null ? null : CoreReleaseVersion.parse(committed));
    expect(runningCoreReleaseVersion(identity)?.value, 'v1.19.34-z.4');
    expect(available('v1.19.34-z.3'), isFalse);
    expect(available('v1.19.34-z.4'), isFalse);
    expect(available('v1.19.34-z.5'), isTrue);
    expect(available('v1.20.0-z.1'), isTrue);
    expect(available('v1.19.34-z.5', running: {...identity, 'version': 'v1.19.34-z.5'}), isFalse);
    expect(available('v1.19.34-z.5', committed: 'v1.19.34-z.5'), isFalse);
    expect(available('v1.19.34-z.4', running: {...identity, 'engineRevision': 'unknown'}), isTrue);
  });

  test('bundled Z5 reports the adapter version even with the Z4 engine pin', () {
    final identity = <String, dynamic>{
      'version': '',
      'bundledVersion': 'v1.19.34-z.5',
      'engineRevision': '60e54c2047e0fc8cc08940189ded5b5842fa8d5b',
    };
    expect(runningCoreReleaseVersion(identity)?.value, 'v1.19.34-z.5');
    expect(isNewCoreRelease(
      offered: CoreReleaseVersion.parse('v1.19.34-z.5'),
      bundledMihomo: 'v1.19.34', runningIdentity: identity), isFalse);
    expect(isNewCoreRelease(
      offered: CoreReleaseVersion.parse('v1.19.34-z.6'),
      bundledMihomo: 'v1.19.34', runningIdentity: identity), isTrue);
    expect(runningCoreReleaseVersion({...identity, 'bundledVersion': ''}), isNull);
    expect(runningCoreReleaseVersion({...identity, 'version': 'v1.19.34-z.6'})?.value,
      'v1.19.34-z.6');
  });

  test('the a8705078 engine pin resolves through the baseline map', () {
    // The 1.4.x bundled Core shares its sources with the reviewed
    // v1.19.35-z.1; an identity without the bundledVersion field must
    // resolve through the registry, and the offer must not claim anything
    // newer than the revision actually running.
    final identity = <String, dynamic>{
      'version': '',
      'engineRevision': 'a8705078b99bcf60cbf4db283a19b5f3a836016b',
      'hostRevision': '',
    };
    expect(runningCoreReleaseVersion(identity)?.value, 'v1.19.35-z.1');
    expect(isNewCoreRelease(
      offered: CoreReleaseVersion.parse('v1.19.35-z.1'),
      bundledMihomo: 'v1.19.35', runningIdentity: identity), isFalse);
    expect(isNewCoreRelease(
      offered: CoreReleaseVersion.parse('v1.19.35-z.2'),
      bundledMihomo: 'v1.19.35', runningIdentity: identity), isTrue);
  });

  test('orders independent revisions numerically', () {
    final a = CoreReleaseVersion.parse('v1.19.34-z.9');
    final b = CoreReleaseVersion.parse('v1.19.34-z.10');
    final c = CoreReleaseVersion.parse('v1.20.0-z.1');
    expect(a.compareTo(b), lessThan(0));
    expect(b.compareTo(c), lessThan(0));
    expect(() => CoreReleaseVersion.parse('v1.19.34-z.0'), throwsFormatException);
  });
}
