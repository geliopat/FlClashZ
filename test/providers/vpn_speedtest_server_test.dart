import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/vpn_speedtest.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';

// This suite talks to a real loopback HttpServer with a real dart:io
// HttpClient, so it deliberately does NOT initialize TestWidgetsFlutterBinding:
// the binding replaces HttpClient with a fake that answers 400 to every
// request, which would make the whole suite meaningless.

/// A minimal stand-in for the real speedtest server: it answers /ping,
/// streams /download and counts /upload, all behind the same token gate.
class _FakeServer {
  _FakeServer({this.pingDelay = Duration.zero});

  final String token = 'test-token';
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

  void _handle(HttpRequest request) {
    paths.add('${request.method} ${request.uri.path}');
    Future<void> run() async {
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
      apiToken: 'test-token',
      downloadSizeMb: 10,
      uploadSizeMb: 10,
      pingCount: pingCount,
      timeoutSeconds: 10,
      streams: 1,
    );

VpnSpeedtestDeps _deps({
  bool vpnRunning = true,
  String? knownOutboundIp,
}) => VpnSpeedtestDeps(
  vpnRunning: () => vpnRunning,
  knownOutboundIp: () async => knownOutboundIp,
  createClient: () => HttpClient(),
);

void main() {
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
      // API check -> ping -> download -> upload.
      expect(server.paths.first, 'GET /ping');
      expect(server.paths.last, 'POST /upload');
    });

    test('a missing token fails before any request', () async {
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url).copyWith(apiToken: '')),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(_deps()),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.failed);
      expect(state.failure, VpnSpeedtestFailure.missingToken);
      expect(server.paths, isEmpty);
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
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(
            _settings(server.url).copyWith(apiToken: 'wrong-token'),
          ),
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

    test('an outbound mismatch stops before the bulk transfer', () async {
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(
          _deps(knownOutboundIp: '198.51.100.9'),
        ),
      ]);
      addTearDown(container.dispose);
      final keepAlive = container.listen(vpnSpeedtestProvider, (_, _) {});
      addTearDown(keepAlive.close);

      await container.read(vpnSpeedtestProvider.notifier).start();

      final state = container.read(vpnSpeedtestProvider);
      expect(state.phase, VpnSpeedtestPhase.failed);
      expect(state.failure, VpnSpeedtestFailure.ipMismatch);
      expect(state.observedIp, '203.0.113.7');
      expect(state.expectedOutboundIp, '198.51.100.9');
      // Only the warm-up ping happened; no download or upload.
      expect(server.paths, ['GET /ping']);
    });

    test('a matching outbound lets the run continue', () async {
      final server = _FakeServer();
      await server.start();
      addTearDown(server.stop);
      final container = ProviderContainer(overrides: [
        vpnSpeedtestSettingsProvider.overrideWith(
          () => _FixedSettings(_settings(server.url)),
        ),
        vpnSpeedtestDepsProvider.overrideWithValue(
          _deps(knownOutboundIp: '203.0.113.7'),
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
