import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:fl_clash/common/service_probe.dart' show directOutbound;
import 'package:fl_clash/common/speedtest_token.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/speed_test.dart';
import 'package:fl_clash/providers/vpn_speedtest.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/riverpod.dart';

// This suite talks to a real loopback HttpServer with a real dart:io
// HttpClient, so it deliberately does NOT initialize TestWidgetsFlutterBinding:
// the binding replaces HttpClient with a fake that answers 400 to every
// request, which would make the whole suite meaningless.

/// A minimal stand-in for the real speedtest server: it seals the token on
/// /bootstrap, answers /ping, streams /download and counts /upload, all
/// behind the same token gate.
class _FakeServer {
  _FakeServer({
    this.pingDelay = Duration.zero,
    this.sealToken,
    this.bootstrapMissing = false,
    this.wrongKeySeal = false,
  });

  final String token = 'test-token';

  /// Which token /bootstrap seals; defaults to the gate [token]. Sealing a
  /// different one simulates a server whose token rotated under the client.
  final String? sealToken;

  /// Simulates a server without a seal_key: /bootstrap answers 404 like an
  /// unknown path.
  final bool bootstrapMissing;

  /// Simulates a server sealing under a different key than the client
  /// embeds: the seal parses but never opens.
  final bool wrongKeySeal;
  final String clientIp = '203.0.113.7';
  final double uploadMbps = 123.5;
  final Duration pingDelay;

  /// Every request path seen so far, for assertions about the flow order.
  final paths = <String>[];
  late final HttpServer _server;

  String get url => 'http://127.0.0.1:${_server.port}';

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen(_handle);
  }

  Future<void> stop() => _server.close(force: true);

  /// Seals [token] with the seal key, exactly the way the real server
  /// does: AES-256-GCM, base64url of nonce || ciphertext || tag, no
  /// padding. Built here from the raw package instead of the client
  /// helper, so a wire-format mismatch fails the suite. With
  /// [wrongKeySeal] the seal is made under a different key, which parses
  /// but never opens on the client.
  Future<String> _seal(String token) async {
    final keyHex = wrongKeySeal
        ? '0000000000000000000000000000000000000000000000000000000000000000'
        : speedtestSealKeyHex;
    final box = await AesGcm.with256bits().encrypt(
      utf8.encode(token),
      nonce: List<int>.filled(12, 0x5a),
      secretKey: SecretKey(parseHexBytes(keyHex)),
    );
    return base64Url.encode(box.concatenation()).replaceAll('=', '');
  }

  void _handle(HttpRequest request) {
    paths.add('${request.method} ${request.uri.path}');
    Future<void> run() async {
      if (request.uri.path == '/bootstrap') {
        if (bootstrapMissing) {
          _respond(request, 404, '{"error":"not-found"}');
          return;
        }
        request.response.headers.set(
          'X-Bootstrap-Token',
          await _seal(sealToken ?? token),
        );
        request.response.headers.set('Cache-Control', 'no-store');
        request.response.statusCode = 200;
        await request.response.close();
        return;
      }
      if (request.headers.value('X-API-Token') != token) {
        _respond(request, 401, '{"error":"unauthorized"}');
        return;
      }
      if (request.uri.path == '/ping') {
        if (pingDelay > Duration.zero) {
          await Future<void>.delayed(pingDelay);
        }
        _respond(request, 200, '{"ok":true,"client_ip":"$clientIp"}');
        return;
      }
      if (request.uri.path == '/download') {
        final size =
            int.tryParse(request.uri.queryParameters['size'] ?? '') ?? 0;
        request.response.headers.contentType = ContentType.binary;
        // Stream in blocks so the client sees a real, progressive body.
        final block = Uint8List(min(256 * 1024, max(size, 1)));
        var remaining = size;
        while (remaining > 0) {
          final piece = min(block.length, remaining);
          request.response.add(block.sublist(0, piece));
          remaining -= piece;
        }
        await request.response.close();
        return;
      }
      if (request.uri.path == '/upload' && request.method == 'POST') {
        var received = 0;
        await for (final chunk in request) {
          received += (chunk as List<int>).length;
        }
        _respond(
          request,
          200,
          '{"upload_mbps":$uploadMbps,"bytes":$received,"seconds":1}',
        );
        return;
      }
      _respond(request, 404, '{"error":"not-found"}');
    }

    run().catchError((Object _) {
      // A cancelled client tears the socket down mid-flight; that is fine.
    });
  }

  void _respond(HttpRequest request, int status, String body) {
    request.response.statusCode = status;
    request.response.headers.contentType = ContentType('application', 'json');
    request.response.write(body);
    request.response.close();
  }
}

class _FixedSettings extends VpnSpeedtestSettingsController {
  _FixedSettings(this.fixed);
  final VpnSpeedtestSettings fixed;

  @override
  VpnSpeedtestSettings build() => fixed;
}

VpnSpeedtestSettings _settings(String serverUrl, {int pingCount = 5}) =>
    VpnSpeedtestSettings(
      serverUrl: serverUrl,
      downloadSizeMb: 10,
      uploadSizeMb: 10,
      pingCount: pingCount,
      timeoutSeconds: 10,
      streams: 1,
    );

VpnSpeedtestDeps _deps({
  bool vpnRunning = true,
  VpnOutboundCheck check = const VpnOutboundCheck(),
}) => VpnSpeedtestDeps(
  vpnRunning: () => vpnRunning,
  checkOutboundIp: () async => check,
  createClient: () => HttpClient(),
);

/// The core stand-in for the Yandex path: the direct verdict measures
/// through the Go core, so the tests answer the measurement there and keep
/// the fake server out of it entirely.
class _MockCore extends Mock implements CoreHandlerInterface {}

class _FixedProxySettings extends SpeedTestSettingsController {
  _FixedProxySettings(this.fixed);
  final SpeedTestSettings fixed;

  @override
  SpeedTestSettings build() => fixed;
}

void main() {
  setUpAll(() => registerFallbackValue(
    const ProxySpeedRequest(proxyName: '', service: ''),
  ));

  group('measurement against a fake server', () {
    test('the full run produces all four results in order', () async {
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(_deps()),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.done);
      expect(state.busy, isFalse);
      expect(state.downloadMbps, greaterThan(0));
      expect(state.uploadMbps, 123.5);
      expect(state.ping?.samples, 5);
      expect(state.observedIp, '203.0.113.7');
      // One warm-up ping plus five measured samples.
      expect(
        server.paths.where((path) => path == 'GET /ping'),
        hasLength(6),
      );
      expect(
        server.paths.where((path) => path == 'GET /download'),
        hasLength(1),
      );
      expect(
        server.paths.where((path) => path == 'POST /upload'),
        hasLength(1),
      );
      expect(
        server.paths.where((path) => path == 'GET /bootstrap'),
        hasLength(1),
      );
      // Bootstrap -> API check -> ping -> download -> upload.
      expect(server.paths.first, 'GET /bootstrap');
      expect(server.paths.last, 'POST /upload');
    });

    test('a server without a seal fails with tokenUnavailable', () async {
      final server = _FakeServer(bootstrapMissing: true);
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(_deps()),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.failed);
      expect(state.failure, VpnSpeedtestFailure.tokenUnavailable);
      // Only the bootstrap attempt happened; no measured request followed.
      expect(server.paths, ['GET /bootstrap']);
    });

    test('a seal under a foreign key fails the run as tampered', () async {
      // The header parses as base64url of the right length, but the tag
      // was made under a different key, so opening it must fail.
      final server = _FakeServer(wrongKeySeal: true);
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(_deps()),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.failed);
      expect(state.failure, VpnSpeedtestFailure.tokenUnavailable);
      expect(server.paths, ['GET /bootstrap']);
    });

    test('a closed VPN fails at the gate', () async {
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(_deps(vpnRunning: false)),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.failed);
      expect(state.failure, VpnSpeedtestFailure.vpnOff);
      expect(server.paths, isEmpty);
    });

    test('a rejected token surfaces as unauthorized', () async {
      // The server seals a token it does not honour anymore, as if it had
      // rotated between the seal and the request.
      final server = _FakeServer(sealToken: 'wrong-token');
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(_deps()),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.failed);
      expect(state.failure, VpnSpeedtestFailure.unauthorized);
    });

    test('a tunnel that does not change the exit stops before the server', () async {
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(
          _deps(
            check: const VpnOutboundCheck(
              directIp: '198.51.100.9',
              routedIp: '198.51.100.9',
            ),
          ),
        ),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.failed);
      expect(state.failure, VpnSpeedtestFailure.ipMismatch);
      expect(state.sharedOutboundIp, '198.51.100.9');
      // The check runs before any server request: not even the bootstrap.
      expect(server.paths, isEmpty);
    });

    test('differing exits let the run continue', () async {
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(
          _deps(
            check: const VpnOutboundCheck(
              directIp: '203.0.113.7',
              routedIp: '198.51.100.7',
            ),
          ),
        ),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      expect(
        container.read(vpnSpeedtestProvider).phase,
        VpnSpeedtestPhase.done,
      );
    });

    test('the direct verdict measures through the core Yandex run', () async {
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final core = _MockCore();
      ProxySpeedRequest? sent;
      when(() => core.speedTest(any())).thenAnswer((invocation) async {
        sent = invocation.positionalArguments.single as ProxySpeedRequest;
        return const ProxySpeedResult(download: 111, upload: 22.5);
      });
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        speedTestSettingsProvider.overrideWith(
          () => _FixedProxySettings(const SpeedTestSettings()),
        ),
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        vpnSpeedtestDepsProvider.overrideWithValue(
          _deps(
            check: const VpnOutboundCheck(
              directIp: '192.0.2.10',
              routedIp: '192.0.2.10',
              routedDirect: true,
            ),
          ),
        ),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.done);
      expect(state.downloadMbps, 111);
      expect(state.uploadMbps, 22.5);
      expect(sent?.proxyName, directOutbound);
      expect(sent?.service, 'yandex');
      // The user's server was never touched: no bootstrap, no bulk transfer.
      expect(server.paths, isEmpty);
    });

    test('a failed Yandex run surfaces as directFailed', () async {
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final core = _MockCore();
      when(() => core.speedTest(any())).thenAnswer(
        (_) async => const ProxySpeedResult(
          downloadError: 'discovery',
          uploadError: 'discovery',
        ),
      );
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        speedTestSettingsProvider.overrideWith(
          () => _FixedProxySettings(const SpeedTestSettings()),
        ),
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        vpnSpeedtestDepsProvider.overrideWithValue(
          _deps(
            check: const VpnOutboundCheck(
              directIp: '192.0.2.10',
              routedIp: '192.0.2.10',
              routedDirect: true,
            ),
          ),
        ),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.failed);
      expect(state.failure, VpnSpeedtestFailure.directFailed);
      expect(server.paths, isEmpty);
    });

    test('cancel stops a running measurement', () async {
      final server = _FakeServer(
        pingDelay: const Duration(milliseconds: 120),
      );
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url, pingCount: 40)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(_deps()),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      final controller = container.read(vpnSpeedtestProvider.notifier);
      final running = controller.start();
      // Wait until the measurement is actually in flight, then cancel.
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (!container.read(vpnSpeedtestProvider).busy &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 15));
      }
      expect(container.read(vpnSpeedtestProvider).busy, isTrue);
      controller.stop();
      await running;

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.cancelled);
      expect(state.busy, isFalse);
    });

    test('losing the core connection mid-run fails with vpnOff', () async {
      final server = _FakeServer(
        pingDelay: const Duration(milliseconds: 120),
      );
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url, pingCount: 40)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(_deps()),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      final controller = container.read(vpnSpeedtestProvider.notifier);
      final running = controller.start();
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (!container.read(vpnSpeedtestProvider).busy &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 15));
      }
      // Move the core status through a real change so the listener fires.
      container.read(coreStatusProvider.notifier).value =
          CoreStatus.connected;
      container.read(coreStatusProvider.notifier).value =
          CoreStatus.disconnected;
      await running;

      expect(
        container.read(vpnSpeedtestProvider).failure,
        VpnSpeedtestFailure.vpnOff,
      );
    });
  });
}
