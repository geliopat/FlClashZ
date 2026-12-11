import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/vpn_speedtest.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SpeedTestService { cloudflare, yandex, custom, cachefly }

// The old Yandex selection is migrated for VPN tests only. DIRECT is fixed
// to Internetometer independently, including at the Go IPC boundary.
SpeedTestService vpnSpeedService(SpeedTestService service) =>
    service == SpeedTestService.yandex ? SpeedTestService.cloudflare : service;

const speedTestDefaultDownload = 'https://speed.cloudflare.com/__down?bytes=16777216';
const speedTestDefaultUpload = 'https://speed.cloudflare.com/__up';

const delayTestPresets = <String, String>{
  'Google': defaultTestUrl,
  'Cloudflare': 'https://cp.cloudflare.com/generate_204',
  'Microsoft': 'https://www.msftconnecttest.com/connecttest.txt',
  'Apple': 'https://captive.apple.com/hotspot-detect.html',
  'Firefox': 'https://detectportal.firefox.com/success.txt',
  'Ubuntu': 'http://connectivity-check.ubuntu.com/',
  'Yandex': 'https://yandex.ru/',
  'YouTube': 'https://www.youtube.com/generate_204',
  'GitHub': 'https://github.com/',
};

bool validTestEndpoint(String text) {
  final uri = Uri.tryParse(text);
  return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty && uri.userInfo.isEmpty && !uri.hasFragment;
}

class SpeedTestSettings {
  const SpeedTestSettings({
    this.service = SpeedTestService.cloudflare,
    this.downloadUrl = speedTestDefaultDownload,
    this.uploadUrl = speedTestDefaultUpload,
    this.streams = 4,
    this.seconds = 8,
    this.maxMB = 100,
    this.direction = 'both',
  });
  final SpeedTestService service;
  final String downloadUrl;
  final String uploadUrl;
  final int streams, seconds, maxMB;
  final String direction;
  static const streamOptions = [1, 2, 4, 6, 8];
  static const timeOptions = [3, 5, 8, 10, 15, 20, 25];
  static const volumeOptions = [10, 25, 50, 100, 200, 500];
  SpeedTestSettings copyWith({
    SpeedTestService? service, String? downloadUrl, String? uploadUrl,
    int? streams, int? seconds, int? maxMB, String? direction,
  }) => SpeedTestSettings(
    service: service ?? this.service,
    downloadUrl: downloadUrl ?? this.downloadUrl,
    uploadUrl: uploadUrl ?? this.uploadUrl,
    streams: streams ?? this.streams,
    seconds: seconds ?? this.seconds,
    maxMB: maxMB ?? this.maxMB,
    direction: direction ?? this.direction,
  );
}

final speedTestSettingsProvider =
    NotifierProvider<SpeedTestSettingsController, SpeedTestSettings>(
      SpeedTestSettingsController.new,
    );

class SpeedTestSettingsController extends Notifier<SpeedTestSettings> {
  int _revision = 0;
  Future<void> _initialLoad = Future.value();
  Future<void> get ready => _initialLoad;
  Future<void> _writes = Future.value();
  @override
  SpeedTestSettings build() {
    _initialLoad = _load();
    return const SpeedTestSettings();
  }

  Future<void> _load() async {
    final revision = _revision;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!ref.mounted || revision != _revision) return;
      T? read<T>(String key) {
        final value = prefs.get(key);
        return value is T ? value : null;
      }

      String endpoint(String key, String fallback) {
        final value = read<String>(key);
        return value != null && validTestEndpoint(value) ? value : fallback;
      }

      int option(String key, List<int> allowed, int fallback) {
        final value = read<int>(key);
        return value != null && allowed.contains(value) ? value : fallback;
      }

      final direction = read<String>('speedTest.direction');
      state = SpeedTestSettings(
        service: vpnSpeedService(SpeedTestService.values.asNameMap()[
          read<String>('speedTest.service')
        ] ?? SpeedTestService.cloudflare),
        downloadUrl: endpoint('speedTest.download', speedTestDefaultDownload),
        uploadUrl: endpoint('speedTest.upload', speedTestDefaultUpload),
        streams: option('speedTest.streams', SpeedTestSettings.streamOptions, 4),
        seconds: option('speedTest.seconds', SpeedTestSettings.timeOptions, 8),
        maxMB: option('speedTest.maxMB', SpeedTestSettings.volumeOptions, 100),
        direction: const ['both', 'download', 'upload'].contains(direction)
            ? direction! : 'both',
      );
    } catch (_) {
      // Keep session defaults if preferences are temporarily unavailable.
    }
  }

  /// Merge a single UI edit with the loaded, current settings rather than
  /// saving the snapshot captured when a popup was opened.
  Future<void> update(SpeedTestSettings Function(SpeedTestSettings) change) async {
    await _initialLoad;
    if (!ref.mounted) return;
    await set(change(state));
  }

  Future<void> set(SpeedTestSettings settings) async {
    if (!validTestEndpoint(settings.downloadUrl) ||
        !validTestEndpoint(settings.uploadUrl)) {
      return;
    }
    _revision++;
    state = settings.copyWith(service: vpnSpeedService(settings.service));
    final latest = state;
    _writes = _writes.then((_) async {
      try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('speedTest.service', latest.service.name);
    await prefs.setString('speedTest.download', latest.downloadUrl);
    await prefs.setString('speedTest.upload', latest.uploadUrl);
    await prefs.setInt('speedTest.streams', latest.streams);
    await prefs.setInt('speedTest.seconds', latest.seconds);
    await prefs.setInt('speedTest.maxMB', latest.maxMB);
    await prefs.setString('speedTest.direction', latest.direction);
      } catch (_) {}
    });
    await _writes;
  }
}

bool speedTestableProxy(Proxy proxy) =>
    GroupTypeExtension.getGroupType(proxy.type) == null &&
    !GroupType.values.any((group) => group.value == proxy.type.toLowerCase()) &&
    proxy.name.isNotEmpty &&
    (proxy.name == 'DIRECT' ||
      !{'DIRECT', 'REJECT', 'REJECT-DROP', 'PASS', 'COMPATIBLE'}
          .contains(proxy.name.toUpperCase())) &&
    (proxy.name == 'DIRECT' || proxy.type.toLowerCase() != 'direct');

Set<String> speedTestTargets(List<Group> groups) {
  final groupNames = groups.map((group) => group.name).toSet();
  return {
    for (final group in groups) if (group.name.isNotEmpty) group.name,
    for (final group in groups)
      for (final proxy in group.all)
        if (!groupNames.contains(proxy.name) && speedTestableProxy(proxy))
          proxy.name,
    'DIRECT',
  };
}

class SpeedTestState {
  const SpeedTestState({this.pending = const {}, this.running,
    this.results = const {}, this.busy = false, this.stopping = false});
  final Set<String> pending;
  final String? running;
  final Map<String, ProxySpeedResult> results;
  final bool busy;
  final bool stopping;
}

final speedTestProvider = NotifierProvider<SpeedTestController, SpeedTestState>(
  SpeedTestController.new,
);

class SpeedTestController extends Notifier<SpeedTestState> {
  int _generation = 0;
  String? _activeRequestId;
  bool _awaitingSettings = false;
  @override
  SpeedTestState build() {
    ref.listen(currentProfileIdProvider, (_, _) => _invalidate());
    ref.listen(coreStatusProvider, (_, status) {
      if (status != CoreStatus.connected) _invalidate();
    });
    ref.listen(speedTestSettingsProvider, (_, _) {
      // Before dispatch, take the loaded/current settings instead of
      // cancelling the very first measurement as preferences arrive.
      if (!_awaitingSettings) stop();
    });
    // The native core also cancels the in-flight transfer on listener
    // transitions. Stop the remaining queue and discard the old route data.
    ref.listen(isStartProvider, (previous, next) {
      if (previous != next) _invalidate();
    });
    return const SpeedTestState();
  }

  void _invalidate() {
    stop();
    state = SpeedTestState(busy: state.busy, stopping: state.stopping);
  }

  void stop() {
    if (!state.busy || state.stopping) return;
    _generation++;
    final id = _activeRequestId;
    state = SpeedTestState(running: state.running, results: state.results,
        busy: true, stopping: true);
    if (id != null && ref.read(coreStatusProvider) == CoreStatus.connected) {
      unawaited(_cancelActive(id));
    }
  }

  Future<void> _cancelActive(String id) async {
    try {
      await ref.read(coreHandlerProvider).cancelSpeedTest(id);
    } catch (_) {
      // Transport failure does not release the in-flight slot. The queue
      // remains stopped until the outstanding measurement returns.
    }
  }

  Future<void> testAll() => _run(speedTestTargets(ref.read(groupsProvider)));

  Future<void> testProxy(Proxy proxy) async {
    final group = ref.read(groupsProvider).getGroup(proxy.name);
    if (!speedTestableProxy(proxy) && group == null) return;
    await _run({proxy.name});
  }

  Future<void> testGroup(String name) async {
    if (ref.read(groupsProvider).getGroup(name) == null) return;
    await _run({name});
  }

  Future<void> testGroupMembers(String name) async {
    final groups = ref.read(groupsProvider);
    final visited = <String>{};
    final targets = <String>{};
    void walk(String groupName) {
      if (!visited.add(groupName)) return;
      final group = groups.getGroup(groupName);
      if (group == null) return;
      for (final p in group.all) {
        if (groups.getGroup(p.name) != null) { walk(p.name); }
        else if (speedTestableProxy(p)) { targets.add(p.name); }
      }
    }
    walk(name);
    await _run(targets);
  }

  Future<void> _run(Set<String> targets) async {
    if (targets.isEmpty || state.busy ||
        ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    final generation = ++_generation;
    final pending = {...targets};
    final results = {...state.results};
    _awaitingSettings = true;
    state = SpeedTestState(pending: {...pending}, results: {...results}, busy: true);
    try {
      await ref.read(speedTestSettingsProvider.notifier).ready;
      await ref.read(vpnSpeedtestSettingsProvider.notifier).ready;
      _awaitingSettings = false;
      if (!ref.mounted || generation != _generation) return;
      final settings = ref.read(speedTestSettingsProvider);
      // One bootstrap per run: the sealed token from the user's speedtest
      // server, handed to the Go core for every non-DIRECT target. An
      // unreachable server or a missing seal falls back to the legacy
      // service settings instead of failing the whole queue.
      final speedtestServer = ref.read(vpnSpeedtestSettingsProvider).serverUrl;
      final serverToken = targets.any((name) => name != 'DIRECT')
          ? await _bootstrapServerToken(speedtestServer)
          : '';
      if (!ref.mounted || generation != _generation) return;
      for (final name in targets) {
        if (!ref.mounted || generation != _generation) break;
        state = SpeedTestState(pending: {...pending}, running: name,
            results: {...results}, busy: true);
        // A synchronous listener can stop or invalidate on the running-state
        // notification. Never dispatch a new request for a stopped generation.
        if (!ref.mounted || generation != _generation) break;
        ProxySpeedResult? result;
        final supportsCancel = ref.read(coreActionProvider.notifier)
            .supportsSpeedTestCancel;
        final id = supportsCancel ? generateRandomSecret(32) : '';
        _activeRequestId = supportsCancel ? id : null;
        final direct = name == 'DIRECT';
        final useServer = !direct && serverToken.isNotEmpty;
        try {
          result = await ref.read(coreHandlerProvider).speedTest(
            ProxySpeedRequest(
              proxyName: name,
              requestId: id,
              service: direct
                  ? 'yandex'
                  : useServer
                      ? 'custom'
                      : vpnSpeedService(settings.service).name,
              downloadUrl: useServer
                  ? speedtestEndpoint(speedtestServer, 'download').toString()
                  : settings.downloadUrl,
              uploadUrl: useServer
                  ? speedtestEndpoint(speedtestServer, 'upload').toString()
                  : settings.uploadUrl,
              streams: settings.streams,
              seconds: settings.seconds,
              maxMB: settings.maxMB,
              direction: settings.direction,
              token: useServer ? serverToken : '',
            ),
          );
        } catch (_) {
          result = null;
        } finally {
          _activeRequestId = null;
        }
        if (!ref.mounted || generation != _generation) break;
        pending.remove(name);
        results[name] = result ?? const ProxySpeedResult(
          downloadError: 'failed', uploadError: 'failed',
        );
        state = SpeedTestState(pending: {...pending}, results: {...results}, busy: true);
      }
    } finally {
      _awaitingSettings = false;
      if (ref.mounted) state = SpeedTestState(results: state.results);
    }
  }

  /// Opens the server's sealed /bootstrap token through the running
  /// core's mixed port. Any failure yields an empty token, which sends
  /// the run back to the legacy service settings.
  Future<String> _bootstrapServerToken(String serverUrl) async {
    final client = ref.read(vpnSpeedtestDepsProvider).createClient();
    try {
      return await openSpeedtestToken(
        client,
        serverUrl,
        timeout: const Duration(seconds: 10),
      );
    } catch (_) {
      return '';
    } finally {
      client.close(force: true);
    }
  }
}


/// Keep the custom URL independently of the currently active preset. The
/// actual probe still reads AppSettingProps.testUrl, so profile-specific
/// health-check URLs and existing routing semantics are not changed.
final customDelayUrlProvider = NotifierProvider<CustomDelayUrlController, String>(
  CustomDelayUrlController.new,
);
class CustomDelayUrlController extends Notifier<String> {
  int _revision = 0;
  int _choiceRevision = 0;
  late Future<void> _initialLoad;
  Future<void> _writes = Future.value();
  static const _key = 'networkTests.customDelayUrl';

  @override
  String build() {
    final current = ref.read(appSettingProvider).testUrl;
    final initial = validTestEndpoint(current) && !delayTestPresets.containsValue(current)
        ? current : 'https://connectivitycheck.gstatic.com/generate_204';
    _initialLoad = _load(initial);
    return initial;
  }

  Future<void> _load(String initial) async {
    final revision = _revision;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!ref.mounted || revision != _revision) return;
      final current = ref.read(appSettingProvider).testUrl;
      final saved = prefs.getString(_key);
      // A restored legacy config containing a custom URL wins over stale prefs.
      state = validTestEndpoint(current) && !delayTestPresets.containsValue(current)
          ? current : saved != null && validTestEndpoint(saved) ? saved : initial;
    } catch (_) {
      // Keep the in-memory value if preferences are temporarily unavailable.
    }
  }

  Future<void> remember(String url) async {
    if (!validTestEndpoint(url)) return;
    _revision++;
    _choiceRevision++;
    state = url;
    _writes = _writes.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_key, url);
      } catch (_) {
        // Keep the current session's custom URL.
      }
    });
    await _writes;
  }

  Future<void> choose(String choice) async {
    final choiceRevision = ++_choiceRevision;
    final current = ref.read(appSettingProvider).testUrl;
    if (choice == 'custom') {
      // A quick click must not overwrite a saved custom URL with the
      // temporary initial value before preferences finish loading.
      await _initialLoad;
      if (!ref.mounted || choiceRevision != _choiceRevision ||
          ref.read(appSettingProvider).testUrl != current) return;
    } else if (!delayTestPresets.containsValue(current)) {
      unawaited(remember(current));
    }
    final url = choice == 'custom' ? state : delayTestPresets[choice];
    if (url != null && validTestEndpoint(url)) {
      ref.read(appSettingProvider.notifier).update((s) => s.copyWith(testUrl: url));
    }
  }
}
