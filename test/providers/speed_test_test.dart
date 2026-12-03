import 'dart:async';

import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod/riverpod.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/speed_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_clash/views/proxies/common.dart';

class _SpeedCore extends Mock implements CoreHandlerInterface {}

class _SpeedCoreAction extends CoreAction {
  _SpeedCoreAction(this.canCancel);
  final bool canCancel;

  @override
  bool get supportsSpeedTestCancel => canCancel;
}

class _FixedSpeedSettings extends SpeedTestSettingsController {
  @override
  SpeedTestSettings build() => const SpeedTestSettings();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() {
    registerFallbackValue(const ProxySpeedRequest(proxyName: 'test', service: 'custom'));
  });

  for (final canCancel in [false, true]) {
    test('stop queue and hold active slot; native cancellation=$canCancel', () async {
      final core = _SpeedCore();
      final started = Completer<ProxySpeedRequest>();
      final held = Completer<ProxySpeedResult?>();
      final cancelled = <String>[];
      when(() => core.speedTest(any())).thenAnswer((call) {
        final request = call.positionalArguments.single as ProxySpeedRequest;
        if (!started.isCompleted) started.complete(request);
        return held.future;
      });
      when(() => core.cancelSpeedTest(any())).thenAnswer((call) async {
        cancelled.add(call.positionalArguments.single as String);
        return true;
      });
      final container = ProviderContainer(overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        coreActionProvider.overrideWith(() => _SpeedCoreAction(canCancel)),
        speedTestSettingsProvider.overrideWith(_FixedSpeedSettings.new),
        currentProfileIdProvider.overrideWithBuild((_, _) => null),
      ]);
      addTearDown(container.dispose);
      container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
      container.read(groupsProvider.notifier).value = const [
        Group(name: 'Group', type: GroupType.Selector, all: [
          Proxy(name: 'Node', type: 'Vless'),
        ]),
      ];
      final controller = container.read(speedTestProvider.notifier);
      final operation = controller.testAll();
      try {
        final request = await started.future.timeout(const Duration(seconds: 5));
        expect(request.requestId.isNotEmpty, canCancel);
        controller.stop();
        controller.stop();
        expect(container.read(speedTestProvider).stopping, isTrue);
        expect(container.read(speedTestProvider).busy, isTrue);
        expect(container.read(speedTestProvider).pending, isEmpty);
        await controller.testAll();
        expect(cancelled, canCancel ? [request.requestId] : isEmpty);
      } finally {
        held.complete(const ProxySpeedResult(download: 1));
        await operation;
      }
      expect(container.read(speedTestProvider).busy, isFalse);
      expect(container.read(speedTestProvider).stopping, isFalse);
      expect(container.read(speedTestProvider).results, isEmpty);
      verify(() => core.speedTest(any())).called(1);
    });
  }
  test('synchronous stop on running notification never dispatches IPC', () async {
    final core = _SpeedCore();
    when(() => core.speedTest(any())).thenAnswer((_) async =>
      const ProxySpeedResult(download: 1));
    final container = ProviderContainer(overrides: [
      coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
      coreActionProvider.overrideWith(() => _SpeedCoreAction(true)),
      speedTestSettingsProvider.overrideWith(_FixedSpeedSettings.new),
      currentProfileIdProvider.overrideWithBuild((_, _) => null),
    ]);
    addTearDown(container.dispose);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final controller = container.read(speedTestProvider.notifier);
    final subscription = container.listen(speedTestProvider, (_, next) {
      if (next.running != null && !next.stopping) controller.stop();
    });
    addTearDown(subscription.close);
    await controller.testProxy(const Proxy(name: 'DIRECT', type: 'Direct'));
    verifyNever(() => core.speedTest(any()));
    expect(container.read(speedTestProvider).busy, isFalse);
    expect(container.read(speedTestProvider).pending, isEmpty);
    expect(container.read(speedTestProvider).results, isEmpty);
  });

  test('first speed test waits for persisted settings without cancelling itself', () async {
    SharedPreferences.setMockInitialValues({
      'speedTest.service': 'cachefly',
      'speedTest.streams': 8,
      'speedTest.seconds': 15,
      'speedTest.maxMB': 50,
      'speedTest.direction': 'download',
    });
    final core = _SpeedCore();
    final requests = <ProxySpeedRequest>[];
    when(() => core.speedTest(any())).thenAnswer((call) async {
      requests.add(call.positionalArguments.single as ProxySpeedRequest);
      return const ProxySpeedResult(download: 1);
    });
    final container = ProviderContainer(overrides: [
      coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
      coreActionProvider.overrideWith(() => _SpeedCoreAction(false)),
      currentProfileIdProvider.overrideWithBuild((_, _) => null),
    ]);
    addTearDown(container.dispose);
    container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    final controller = container.read(speedTestProvider.notifier);
    await controller.testProxy(const Proxy(name: 'Node', type: 'Vless'));
    expect(requests, hasLength(1));
    expect(requests.single.toJson(), containsPair('service', 'cachefly'));
    expect(requests.single.toJson(), containsPair('streams', 8));
    expect(requests.single.toJson(), containsPair('seconds', 15));
    expect(requests.single.toJson(), containsPair('max-mb', 50));
    expect(requests.single.toJson(), containsPair('direction', 'download'));
    expect(container.read(speedTestProvider).results['Node']?.download, 1);
    expect(container.read(speedTestProvider).busy, isFalse);
  });

  test('speed options are transmitted to core without changing route name', () {
    const request = ProxySpeedRequest(proxyName: 'Balance', service: 'cachefly',
      streams: 8, seconds: 15, maxMB: 50, direction: 'download');
    expect(request.toJson()['proxy-name'], 'Balance');
    expect(request.toJson()['streams'], 8);
    expect(request.toJson()['max-mb'], 50);
    expect(request.toJson()['direction'], 'download');
    final result = ProxySpeedResult.fromJson({'download': 15.2, 'download-bytes': 1000000});
    expect(result.downloadBytes, 1000000);
    expect(result.upload, isNull);
  });
  test('invalid stored speed settings recover without blocking valid edits', () async {
    SharedPreferences.setMockInitialValues({
      'speedTest.service': 'cachefly',
      'speedTest.download': 'file:///invalid',
      'speedTest.upload': 'https://example.com/custom-upload',
      'speedTest.streams': 8,
      'speedTest.seconds': 'invalid-type',
      'speedTest.maxMB': 50,
      'speedTest.direction': 'upload',
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final loaded = Completer<SpeedTestSettings>();
    final subscription = container.listen(speedTestSettingsProvider, (_, next) {
      if (next.service == SpeedTestService.cachefly && !loaded.isCompleted) {
        loaded.complete(next);
      }
    });
    addTearDown(subscription.close);
    final settings = await loaded.future.timeout(const Duration(seconds: 5));
    expect(settings.downloadUrl, speedTestDefaultDownload);
    expect(settings.uploadUrl, 'https://example.com/custom-upload');
    expect(settings.streams, 8);
    expect(settings.seconds, 8);
    expect(settings.maxMB, 50);
    expect(settings.direction, 'upload');

    await container.read(speedTestSettingsProvider.notifier)
        .set(settings.copyWith(seconds: 15));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('speedTest.seconds'), 15);
    expect(prefs.getString('speedTest.download'), speedTestDefaultDownload);
    expect(prefs.getString('speedTest.upload'), settings.uploadUrl);
    expect(container.read(speedTestSettingsProvider).seconds, 15);
  });

  test('early speed edits preserve loaded preferences and each other', () async {
    SharedPreferences.setMockInitialValues({
      'speedTest.service': 'cachefly',
      'speedTest.download': 'https://example.com/custom-download',
      'speedTest.upload': 'https://example.com/custom-upload',
      'speedTest.streams': 8,
      'speedTest.maxMB': 50,
      'speedTest.direction': 'upload',
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(speedTestSettingsProvider.notifier);
    await Future.wait([
      controller.update((s) => s.copyWith(seconds: 15)),
      controller.update((s) => s.copyWith(streams: 6)),
    ]);
    final settings = container.read(speedTestSettingsProvider);
    expect(settings.service, SpeedTestService.cachefly);
    expect(settings.downloadUrl, 'https://example.com/custom-download');
    expect(settings.uploadUrl, 'https://example.com/custom-upload');
    expect(settings.seconds, 15);
    expect(settings.streams, 6);
    expect(settings.maxMB, 50);
    expect(settings.direction, 'upload');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('speedTest.seconds'), 15);
    expect(prefs.getInt('speedTest.streams'), 6);
    expect(prefs.getInt('speedTest.maxMB'), 50);
  });

  test('custom delay selection waits for saved URL without overriding a newer choice', () async {
    const saved = 'https://example.com/saved-latency';
    SharedPreferences.setMockInitialValues({
      'networkTests.customDelayUrl': saved,
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final app = container.read(appSettingProvider.notifier);
    app.update((s) => s.copyWith(testUrl: delayTestPresets['Google']!));
    final controller = container.read(customDelayUrlProvider.notifier);
    await controller.choose('custom');
    expect(container.read(appSettingProvider).testUrl, saved);

    await controller.choose('Google');
    final pending = controller.choose('custom');
    await controller.choose('Cloudflare');
    await pending;
    expect(container.read(appSettingProvider).testUrl, delayTestPresets['Cloudflare']);
    expect(container.read(customDelayUrlProvider), saved);
    await controller.choose('custom');
    expect(container.read(appSettingProvider).testUrl, saved);

    await Future.wait([
      controller.remember('https://example.com/first'),
      controller.remember('https://example.com/last'),
    ]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('networkTests.customDelayUrl'), 'https://example.com/last');
  });

  test('legacy Yandex VPN selection migrates to Cloudflare', () {
    expect(vpnSpeedService(SpeedTestService.yandex), SpeedTestService.cloudflare);
    expect(vpnSpeedService(SpeedTestService.custom), SpeedTestService.custom);
  });
  test('dense layout never shows speed measurements', () {
    expect(showProxySpeedMetrics(ProxiesLayout.tight, isWindows: true), isFalse);
    expect(showProxySpeedMetrics(ProxiesLayout.standard, isWindows: true), isTrue);
    expect(showProxySpeedMetrics(ProxiesLayout.loose, isWindows: true), isTrue);
    expect(showProxySpeedMetrics(ProxiesLayout.standard, isWindows: false), isFalse);
  });
  test('global speed target list contains every group, each node once and DIRECT', () {
    const a = Proxy(name: 'A', type: 'Vless');
    const b = Proxy(name: 'B', type: 'Vless');
    const balance = Proxy(name: 'Balance', type: 'LoadBalance');
    const groups = [
      Group(name: 'First', type: GroupType.Selector, all: [a, balance]),
      Group(name: 'Balance', type: GroupType.LoadBalance, all: [a, b]),
      Group(name: 'Second', type: GroupType.Selector, all: [a, b, Proxy(name: 'DIRECT', type: 'Direct')]),
    ];
    expect(speedTestTargets(groups), {'First', 'Balance', 'Second', 'A', 'B', 'DIRECT'});
    expect(speedTestableProxy(balance), isFalse);
  });
  test('custom endpoints require HTTP(S) and no credentials', () {
    expect(validTestEndpoint('https://example.com/up'), isTrue);
    expect(validTestEndpoint('https://a:b@example.com/up'), isFalse);
    expect(validTestEndpoint('file:///tmp/test'), isFalse);
  });
}
