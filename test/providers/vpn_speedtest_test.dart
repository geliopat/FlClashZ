import 'package:fl_clash/providers/vpn_speedtest.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('pure measurement math', () {
    test('Mbps follows bytes * 8 / seconds / 1e6', () {
      expect(vpnSpeedtestMbps(12500000, const Duration(seconds: 1)), 100);
      expect(
        vpnSpeedtestMbps(1250000, const Duration(milliseconds: 100)),
        100,
      );
      expect(vpnSpeedtestMbps(0, const Duration(seconds: 5)), 0);
      expect(vpnSpeedtestMbps(1000, Duration.zero), 0);
    });

    test('ping stats derive min, avg, max and jitter', () {
      final stats = VpnPingStats.tryCompute([10, 20, 30, 40])!;
      expect(stats.minMs, 10);
      expect(stats.maxMs, 40);
      expect(stats.avgMs, 25);
      expect(stats.jitterMs, 10);
      expect(stats.samples, 4);
      expect(VpnPingStats.tryCompute([]), isNull);
      final single = VpnPingStats.tryCompute([7])!;
      expect(single.jitterMs, 0);
      expect(single.avgMs, 7);
    });

    test('stream count shrinks until each request clears the minimum', () {
      expect(
        vpnSpeedtestEffectiveStreams(streams: 4, totalBytes: 100000000),
        4,
      );
      expect(
        vpnSpeedtestEffectiveStreams(streams: 8, totalBytes: 50000000),
        5,
      );
      expect(
        vpnSpeedtestEffectiveStreams(streams: 4, totalBytes: 10000000),
        1,
      );
      expect(vpnSpeedtestEffectiveStreams(streams: 0, totalBytes: 1000000), 1);
    });
  });

  group('the two-channel outbound verdict', () {
    test('differing addresses prove the tunnel changes the exit', () {
      expect(
        vpnSpeedtestVerdict(
          const VpnOutboundCheck(
            directIp: '203.0.113.7',
            routedIp: '198.51.100.7',
          ),
        ),
        VpnOutboundVerdict.measure,
      );
    });

    test('a silent channel on either side skips the check', () {
      expect(
        vpnSpeedtestVerdict(const VpnOutboundCheck(routedIp: '198.51.100.7')),
        VpnOutboundVerdict.measure,
      );
      expect(
        vpnSpeedtestVerdict(const VpnOutboundCheck(directIp: '203.0.113.7')),
        VpnOutboundVerdict.measure,
      );
      expect(
        vpnSpeedtestVerdict(const VpnOutboundCheck()),
        VpnOutboundVerdict.measure,
      );
    });

    test('matching addresses through a proxy route block the run', () {
      expect(
        vpnSpeedtestVerdict(
          const VpnOutboundCheck(
            directIp: '192.0.2.10',
            routedIp: '192.0.2.10',
          ),
        ),
        VpnOutboundVerdict.blocked,
      );
    });

    test('matching addresses through the DIRECT route measure the direct line', () {
      expect(
        vpnSpeedtestVerdict(
          const VpnOutboundCheck(
            directIp: '192.0.2.10',
            routedIp: '192.0.2.10',
            routedDirect: true,
          ),
        ),
        VpnOutboundVerdict.measureDirect,
      );
    });
  });

  group('settings persistence', () {
    test('defaults load and edits persist to preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(vpnSpeedtestSettingsProvider.notifier);
      await controller.ready;
      final loaded = container.read(vpnSpeedtestSettingsProvider);
      expect(loaded.serverUrl, vpnSpeedtestDefaultServer);
      expect(loaded.downloadSizeMb, 100);
      expect(loaded.uploadSizeMb, 100);
      expect(loaded.pingCount, 10);
      expect(loaded.timeoutSeconds, 30);
      expect(loaded.streams, 4);
      await controller.update(
        (current) => current.copyWith(
          serverUrl: 'https://speed.example.com',
          pingCount: 5,
        ),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('vpnSpeedtest.serverUrl'),
        'https://speed.example.com',
      );
      expect(prefs.getInt('vpnSpeedtest.pingCount'), 5);
    });

    test('a leftover manual token is removed on load', () async {
      // The token used to be typed in and stored in preferences; the
      // sealed /bootstrap flow replaced it, so the secret must not
      // survive an upgrade.
      SharedPreferences.setMockInitialValues({
        'vpnSpeedtest.apiToken': 'secret-from-an-old-build',
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(vpnSpeedtestSettingsProvider.notifier);
      await controller.ready;
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('vpnSpeedtest.apiToken'), isNull);
    });

    test('an invalid saved URL falls back to the default', () async {
      SharedPreferences.setMockInitialValues({
        'vpnSpeedtest.serverUrl': 'not a url',
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(vpnSpeedtestSettingsProvider.notifier);
      await controller.ready;
      expect(
        container.read(vpnSpeedtestSettingsProvider).serverUrl,
        vpnSpeedtestDefaultServer,
      );
    });

    test('a bad edit never reaches the state or the disk', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(vpnSpeedtestSettingsProvider.notifier);
      await controller.ready;
      await controller.set(
        const VpnSpeedtestSettings().copyWith(serverUrl: 'ftp://nope'),
      );
      expect(
        container.read(vpnSpeedtestSettingsProvider).serverUrl,
        vpnSpeedtestDefaultServer,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('vpnSpeedtest.serverUrl'), isNull);
    });
  });
}
