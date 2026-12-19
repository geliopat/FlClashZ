import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart'
    show directOutbound, fetchOutboundIp, routedOutbound;
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/network_probe_settings.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The built-in VPN speed test measurement: a Dart-side client for the
/// user's own streaming speedtest server (see Speedtest_Server_Ubuntu.txt).
///
/// The server is NOT a VPN server. Every request leaves through the running
/// core's mixed port with the same routing rules, DNS and split tunneling
/// as the rest of the app, so the numbers show what the tunnel really
/// delivers. The order is fixed: outbound check -> token bootstrap ->
/// API check -> ping -> download -> upload.
///
/// The API token never lives in the client's settings: the server seals it
/// with the embedded AES-256-GCM seal key on /bootstrap, and the controller
/// opens it here for the duration of one run.
///
/// Before the measurement the controller checks the route itself: the same
/// IP sources the app's IP checks use are asked through the Core twice —
/// pinned DIRECT and through the current route. Different addresses prove
/// the tunnel changes the exit, and the run measures the user's server as
/// usual. When the current route leaves through DIRECT there is nothing to
/// compare, so the run measures the direct line through the Go core's
/// Yandex Internetometer — the very path the server page uses for its
/// DIRECT row.

const vpnSpeedtestDefaultServer = 'https://speed.sweetyyoba.com';

/// The server refuses a /download smaller than this, so parallel streams
/// are clamped until every request still satisfies the minimum.
const vpnSpeedtestMinStreamBytes = 10000000;

/// Upload blocks follow the server's 256 KiB transfer granularity.
const _uploadChunkBytes = 256 * 1024;

/// How often the live speed readout refreshes during a transfer.
const vpnSpeedtestLiveTick = Duration(milliseconds: 400);

class VpnSpeedtestSettings {
  const VpnSpeedtestSettings({
    this.serverUrl = vpnSpeedtestDefaultServer,
    this.downloadSizeMb = 100,
    this.uploadSizeMb = 100,
    this.pingCount = 10,
    this.timeoutSeconds = 30,
    this.streams = 4,
  });

  final String serverUrl;
  final int downloadSizeMb, uploadSizeMb;
  final int pingCount, timeoutSeconds, streams;

  static const sizeOptions = [10, 50, 100, 200, 500, 1000];
  static const pingOptions = [5, 10, 20];
  static const timeoutOptions = [10, 20, 30, 60];
  static const streamOptions = [1, 2, 4, 8];

  VpnSpeedtestSettings copyWith({
    String? serverUrl,
    int? downloadSizeMb,
    int? uploadSizeMb,
    int? pingCount,
    int? timeoutSeconds,
    int? streams,
  }) => VpnSpeedtestSettings(
    serverUrl: serverUrl ?? this.serverUrl,
    downloadSizeMb: downloadSizeMb ?? this.downloadSizeMb,
    uploadSizeMb: uploadSizeMb ?? this.uploadSizeMb,
    pingCount: pingCount ?? this.pingCount,
    timeoutSeconds: timeoutSeconds ?? this.timeoutSeconds,
    streams: streams ?? this.streams,
  );
}

final vpnSpeedtestSettingsProvider =
    NotifierProvider<VpnSpeedtestSettingsController, VpnSpeedtestSettings>(
      VpnSpeedtestSettingsController.new,
    );

class VpnSpeedtestSettingsController extends Notifier<VpnSpeedtestSettings> {
  int _revision = 0;
  Future<void> _initialLoad = Future.value();
  Future<void> get ready => _initialLoad;
  Future<void> _writes = Future.value();

  @override
  VpnSpeedtestSettings build() {
    _initialLoad = _load();
    return const VpnSpeedtestSettings();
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

      int option(String key, List<int> allowed, int fallback) {
        final value = read<int>(key);
        return value != null && allowed.contains(value) ? value : fallback;
      }

      String serverUrl(String key, String fallback) {
        final value = read<String>(key);
        return value != null && validTestEndpoint(value) ? value : fallback;
      }

      // Migration: the API token used to be typed in by hand and stored
      // here. It now arrives sealed from the server's /bootstrap, so any
      // leftover secret is dropped instead of carried forward.
      await prefs.remove('vpnSpeedtest.apiToken');

      state = VpnSpeedtestSettings(
        serverUrl: serverUrl(
          'vpnSpeedtest.serverUrl',
          vpnSpeedtestDefaultServer,
        ),
        downloadSizeMb: option(
          'vpnSpeedtest.downloadMb',
          VpnSpeedtestSettings.sizeOptions,
          100,
        ),
        uploadSizeMb: option(
          'vpnSpeedtest.uploadMb',
          VpnSpeedtestSettings.sizeOptions,
          100,
        ),
        pingCount: option(
          'vpnSpeedtest.pingCount',
          VpnSpeedtestSettings.pingOptions,
          10,
        ),
        timeoutSeconds: option(
          'vpnSpeedtest.timeoutSeconds',
          VpnSpeedtestSettings.timeoutOptions,
          30,
        ),
        streams: option(
          'vpnSpeedtest.streams',
          VpnSpeedtestSettings.streamOptions,
          4,
        ),
      );
    } catch (_) {
      // Keep session defaults if preferences are temporarily unavailable.
    }
  }

  /// Merge a single UI edit with the loaded, current settings rather than
  /// saving the snapshot captured when a popup was opened.
  Future<void> update(
    VpnSpeedtestSettings Function(VpnSpeedtestSettings) change,
  ) async {
    await _initialLoad;
    if (!ref.mounted) return;
    await set(change(state));
  }

  Future<void> set(VpnSpeedtestSettings settings) async {
    if (!validTestEndpoint(settings.serverUrl)) {
      return;
    }
    _revision++;
    state = settings;
    final latest = state;
    _writes = _writes.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('vpnSpeedtest.serverUrl', latest.serverUrl);
        await prefs.setInt('vpnSpeedtest.downloadMb', latest.downloadSizeMb);
        await prefs.setInt('vpnSpeedtest.uploadMb', latest.uploadSizeMb);
        await prefs.setInt('vpnSpeedtest.pingCount', latest.pingCount);
        await prefs.setInt('vpnSpeedtest.timeoutSeconds', latest.timeoutSeconds);
        await prefs.setInt('vpnSpeedtest.streams', latest.streams);
      } catch (_) {}
    });
    await _writes;
  }
}

/// The one speed formula every phase uses: Mbps = bytes * 8 / seconds / 1e6.
double vpnSpeedtestMbps(int bytes, Duration elapsed) {
  final seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
  return seconds <= 0 ? 0 : bytes * 8 / seconds / 1000000;
}

/// Sequential HTTP RTT samples: min, average, max and jitter, in milliseconds.
class VpnPingStats {
  const VpnPingStats({
    required this.minMs,
    required this.avgMs,
    required this.maxMs,
    required this.jitterMs,
    required this.samples,
  });

  final double minMs, avgMs, maxMs, jitterMs;
  final int samples;

  /// [samplesMs] arrive in measurement order; jitter is the mean absolute
  /// difference between two consecutive samples, the RFC 3550 flavour.
  static VpnPingStats? tryCompute(List<double> samplesMs) {
    if (samplesMs.isEmpty) return null;
    var sum = 0.0;
    var jitter = 0.0;
    var min = samplesMs.first;
    var max = samplesMs.first;
    for (var index = 0; index < samplesMs.length; index++) {
      final value = samplesMs[index];
      sum += value;
      if (value < min) min = value;
      if (value > max) max = value;
      if (index > 0) jitter += (value - samplesMs[index - 1]).abs();
    }
    return VpnPingStats(
      minMs: min,
      avgMs: sum / samplesMs.length,
      maxMs: max,
      jitterMs: samplesMs.length > 1
          ? jitter / (samplesMs.length - 1)
          : 0,
      samples: samplesMs.length,
    );
  }
}

/// How many parallel download requests the server may receive without any
/// of them dropping below its minimum size.
int vpnSpeedtestEffectiveStreams({
  required int streams,
  required int totalBytes,
}) {
  var effective = streams < 1 ? 1 : streams;
  while (effective > 1 &&
      totalBytes ~/ effective < vpnSpeedtestMinStreamBytes) {
    effective--;
  }
  return effective;
}

/// The raw answer of the two-channel outbound check: the address the pinned
/// DIRECT lookup saw, the address the current route's lookup saw, and whether
/// the routed lookup left through the DIRECT adapter.
class VpnOutboundCheck {
  const VpnOutboundCheck({
    this.directIp,
    this.routedIp,
    this.routedDirect = false,
  });

  final String? directIp;
  final String? routedIp;

  /// The routed lookup's chain starts at DIRECT, so the request never
  /// entered the tunnel and both addresses describe the same line.
  final bool routedDirect;
}

/// What the two-channel check decided the run should do.
enum VpnOutboundVerdict {
  /// The tunnel changes the exit — or a channel stayed silent, leaving the
  /// check best-effort: measure through the user's speedtest server.
  measure,

  /// Both channels agree and the route leaves through DIRECT: measure the
  /// direct line through the core's Yandex Internetometer run instead.
  measureDirect,

  /// Both channels agree through a proxy route: the tunnel does not change
  /// the exit, and a big measurement would only prove that.
  blocked,
}

/// The owner's rule, one branch each: a silent channel skips the check,
/// differing addresses prove the tunnel, matching ones measure the direct
/// line only when the route itself is direct.
VpnOutboundVerdict vpnSpeedtestVerdict(VpnOutboundCheck check) {
  final direct = check.directIp;
  final routed = check.routedIp;
  if (direct == null || routed == null) return VpnOutboundVerdict.measure;
  if (direct != routed) return VpnOutboundVerdict.measure;
  return check.routedDirect
      ? VpnOutboundVerdict.measureDirect
      : VpnOutboundVerdict.blocked;
}

/// The outside world the controller needs: the VPN gate, the two-channel
/// outbound check and the HTTP client factory. The defaults read the live
/// providers; tests override the pieces they care about.
class VpnSpeedtestDeps {
  const VpnSpeedtestDeps({
    required this.vpnRunning,
    required this.checkOutboundIp,
    required this.createClient,
  });

  final bool Function() vpnRunning;
  final Future<VpnOutboundCheck> Function() checkOutboundIp;
  final HttpClient Function() createClient;
}

final vpnSpeedtestDepsProvider = Provider<VpnSpeedtestDeps>((ref) {
  return VpnSpeedtestDeps(
    vpnRunning: () {
      final isStart = ref.read(isStartProvider);
      final connected = ref.read(coreStatusProvider) == CoreStatus.connected;
      final port = ref.read(
        patchClashConfigProvider.select(
          (state) => state.mixedPort != 0 ? state.mixedPort : state.port,
        ),
      );
      return isStart && connected && port != 0;
    },
    checkOutboundIp: () async {
      final proxied = ref.read(routeTrackerProvider).proxied;
      final core = ref.read(coreHandlerProvider);
      final settings = ref.read(networkProbeSettingsProvider);
      Future<({String? ip, bool direct})> channel(String proxyName) async {
        try {
          final fetched = await fetchOutboundIp(
            core,
            proxyName,
            selectedUrl: settings.selectedIpUrl,
            customUrl: settings.customIpUrl,
            fallback: settings.ipFallback,
            timeout: Duration(seconds: settings.ipTimeout),
          );
          return (
            ip: fetched.info?.ip,
            // The Core stamps every answer with the chain it left through;
            // a DIRECT leaf means the request never entered the tunnel.
            direct: fetched.result?.chains.firstOrNull == directOutbound,
          );
        } catch (_) {
          // A channel that cannot answer simply stays silent.
          return (ip: null, direct: false);
        }
      }

      // Both channels race the same sources at once. While the route is
      // suspended the "routed" lookup pins DIRECT too — the same mapping the
      // outbound IP probe uses for a route that is not proxied.
      final answers = await Future.wait([
        channel(directOutbound),
        channel(proxied ? routedOutbound : directOutbound),
      ]);
      return VpnOutboundCheck(
        directIp: answers[0].ip,
        routedIp: answers[1].ip,
        routedDirect: answers[1].direct,
      );
    },
    createClient: () {
      final client = HttpClient();
      // The same routing as every other dart:io client in the app: through
      // the core's mixed port, so the tunnel's rules and DNS decide the
      // exit for the speedtest host.
      client.findProxy = (uri) =>
          FlClashHttpOverrides.findProxyForReader(ref.read, uri);
      return client;
    },
  );
});

enum VpnSpeedtestPhase {
  idle,
  checking,

  /// The direct line is being measured through the core's Yandex
  /// Internetometer run; no bytes flow through the app's own client.
  direct,
  ping,
  download,
  upload,
  done,
  failed,
  cancelled,
}

enum VpnSpeedtestFailure {
  vpnOff,
  tokenUnavailable,
  unauthorized,
  unreachable,
  ipMismatch,

  /// The Yandex Internetometer run for the direct line produced nothing.
  directFailed,
  timeout,
  server,
  cancelled,
}

class VpnSpeedtestState {
  const VpnSpeedtestState({
    this.phase = VpnSpeedtestPhase.idle,
    this.liveMbps = 0,
    this.transferredBytes = 0,
    this.plannedBytes = 0,
    this.downloadMbps,
    this.uploadMbps,
    this.ping,
    this.observedIp,
    this.sharedOutboundIp,
    this.failure,
    this.failureDetail,
    this.busy = false,
  });

  final VpnSpeedtestPhase phase;

  /// Live rate of the transfer in flight, refreshed a few times per second;
  /// zero outside download and upload.
  final double liveMbps;
  final int transferredBytes, plannedBytes;
  final double? downloadMbps, uploadMbps;
  final VpnPingStats? ping;

  /// The address the speedtest server saw, and the address both outbound
  /// channels agreed on when the check stopped the run because the tunnel
  /// does not change the exit.
  final String? observedIp, sharedOutboundIp;
  final VpnSpeedtestFailure? failure;
  final String? failureDetail;
  final bool busy;

  VpnSpeedtestState copyWith({
    VpnSpeedtestPhase? phase,
    double? liveMbps,
    int? transferredBytes,
    int? plannedBytes,
    double? downloadMbps,
    double? uploadMbps,
    VpnPingStats? ping,
    String? observedIp,
    String? sharedOutboundIp,
    VpnSpeedtestFailure? failure,
    String? failureDetail,
    bool? busy,
  }) => VpnSpeedtestState(
    phase: phase ?? this.phase,
    liveMbps: liveMbps ?? this.liveMbps,
    transferredBytes: transferredBytes ?? this.transferredBytes,
    plannedBytes: plannedBytes ?? this.plannedBytes,
    downloadMbps: downloadMbps ?? this.downloadMbps,
    uploadMbps: uploadMbps ?? this.uploadMbps,
    ping: ping ?? this.ping,
    observedIp: observedIp ?? this.observedIp,
    sharedOutboundIp: sharedOutboundIp ?? this.sharedOutboundIp,
    failure: failure ?? this.failure,
    failureDetail: failureDetail ?? this.failureDetail,
    busy: busy ?? this.busy,
  );
}

final vpnSpeedtestProvider =
    NotifierProvider.autoDispose<VpnSpeedtestController, VpnSpeedtestState>(
      VpnSpeedtestController.new,
    );

class _Unauthorized implements Exception {
  const _Unauthorized();
}

class _ServerFailure implements Exception {
  const _ServerFailure(this.status);
  final int status;
}

class VpnSpeedtestController extends Notifier<VpnSpeedtestState> {
  int _generation = 0;
  HttpClient? _client;

  /// The API token opened from the server's sealed /bootstrap answer for
  /// the run in flight; empty outside a run.
  String _token = '';

  /// The id of a Yandex measurement running inside the core, so Cancel and
  /// teardown can stop it too. Null when the core cannot cancel or no
  /// direct measurement is in flight.
  String? _speedtestRequestId;
  final _streams = <StreamSubscription<void>>[];
  Timer? _liveTimer;

  @override
  VpnSpeedtestState build() {
    // Leaving the page ends the measurement, same as pressing Cancel.
    ref.onDispose(() {
      _generation++;
      _teardown();
    });
    ref.listen(isStartProvider, (_, next) {
      if (state.busy && !next) _fail(VpnSpeedtestFailure.vpnOff);
    });
    ref.listen(coreStatusProvider, (_, status) {
      if (state.busy && status != CoreStatus.connected) {
        _fail(VpnSpeedtestFailure.vpnOff);
      }
    });
    ref.listen(vpnSpeedtestSettingsProvider, (_, _) {
      if (state.busy) _cancel();
    });
    return const VpnSpeedtestState();
  }

  bool _current(int generation) => ref.mounted && generation == _generation;

  /// Run the whole measurement: bootstrap, API check, ping, download,
  /// upload.
  Future<void> start() async {
    if (state.busy) return;
    await ref.read(vpnSpeedtestSettingsProvider.notifier).ready;
    if (!ref.mounted) return;
    final settings = ref.read(vpnSpeedtestSettingsProvider);
    final deps = ref.read(vpnSpeedtestDepsProvider);
    if (!deps.vpnRunning()) {
      state = const VpnSpeedtestState(
        phase: VpnSpeedtestPhase.failed,
        failure: VpnSpeedtestFailure.vpnOff,
      );
      return;
    }

    final generation = ++_generation;
    state = const VpnSpeedtestState(
      phase: VpnSpeedtestPhase.checking,
      busy: true,
    );
    try {
      // 0. The two-channel outbound check runs first: it needs no client,
      //    and its verdict decides whether the run measures through the
      //    user's server at all. The direct verdict measures through the
      //    core's Yandex run instead, so the server is never touched.
      final check = await deps.checkOutboundIp();
      if (!_current(generation)) return;
      switch (vpnSpeedtestVerdict(check)) {
        case VpnOutboundVerdict.blocked:
          state = state.copyWith(
            phase: VpnSpeedtestPhase.failed,
            failure: VpnSpeedtestFailure.ipMismatch,
            sharedOutboundIp: check.routedIp ?? check.directIp,
            busy: false,
          );
          return;
        case VpnOutboundVerdict.measureDirect:
          await _measureDirect(generation);
          return;
        case VpnOutboundVerdict.measure:
          break;
      }

      final client = deps.createClient()
        ..connectionTimeout = Duration(seconds: settings.timeoutSeconds)
        ..autoUncompress = false;
      _client = client;
      _token = '';

      // 1. Bootstrap: the server seals its API token with the embedded
      //    seal key; open it once here so no later step has to know
      //    where the token came from.
      _token = await openSpeedtestToken(
        client,
        settings.serverUrl,
        timeout: Duration(seconds: settings.timeoutSeconds),
      );
      if (!_current(generation)) return;

      // 2. The API check warms the connection, proves the token and
      //    reveals the address the server saw — before any bulk data.
      final first = await _ping(client, settings);
      if (!_current(generation)) return;
      state = state.copyWith(observedIp: first.observedIp);

      // 3. Ping: the measured samples, one request at a time. The first
      //    request already warmed the connection, so these carry the RTT
      //    the user actually feels.
      final samples = <double>[];
      for (var index = 0; index < settings.pingCount; index++) {
        state = state.copyWith(
          phase: VpnSpeedtestPhase.ping,
          transferredBytes: index,
          plannedBytes: settings.pingCount,
          liveMbps: 0,
        );
        final sample = await _ping(client, settings);
        if (!_current(generation)) return;
        samples.add(sample.rttMs);
      }
      if (!_current(generation)) return;
      final ping = VpnPingStats.tryCompute(samples);
      state = state.copyWith(ping: ping);

      // 4. Download, then 5. upload. Each finished phase keeps its result
      //    so a cancel still leaves the numbers measured so far.
      final download = await _download(client, settings, generation);
      if (!_current(generation)) return;
      state = state.copyWith(downloadMbps: download);
      final upload = await _upload(client, settings, generation);
      if (!_current(generation)) return;

      _teardown();
      state = state.copyWith(
        phase: VpnSpeedtestPhase.done,
        uploadMbps: upload,
        liveMbps: 0,
        transferredBytes: 0,
        plannedBytes: 0,
        busy: false,
      );
    } catch (error) {
      if (!_current(generation)) return;
      final failure = _classify(error);
      final detail = switch (failure) {
        VpnSpeedtestFailure.server =>
          error is _ServerFailure ? '${error.status}' : compactError(error),
        VpnSpeedtestFailure.tokenUnavailable ||
        VpnSpeedtestFailure.unauthorized ||
        VpnSpeedtestFailure.timeout ||
        VpnSpeedtestFailure.cancelled =>
          null,
        _ => compactError(error),
      };
      _fail(failure, detail: detail);
    }
  }

  /// The current route leaves through DIRECT: measure the direct line
  /// through the Go core's Yandex Internetometer run — the very path the
  /// server page uses for its DIRECT row — instead of the user's speedtest
  /// server. The measurement parameters are the server page's own, so both
  /// surfaces speak the same numbers for the same line.
  Future<void> _measureDirect(int generation) async {
    await ref.read(speedTestSettingsProvider.notifier).ready;
    if (!ref.mounted || !_current(generation)) return;
    final settings = ref.read(speedTestSettingsProvider);
    final supportsCancel = ref
        .read(coreActionProvider.notifier)
        .supportsSpeedTestCancel;
    final requestId = supportsCancel ? generateRandomSecret(32) : '';
    _speedtestRequestId = supportsCancel ? requestId : null;
    state = state.copyWith(phase: VpnSpeedtestPhase.direct);
    ProxySpeedResult? result;
    try {
      result = await ref.read(coreHandlerProvider).speedTest(
        ProxySpeedRequest(
          proxyName: directOutbound,
          requestId: requestId,
          // The core forces Yandex for a DIRECT route no matter what is
          // asked; naming it keeps the intent visible on the wire.
          service: 'yandex',
          streams: settings.streams,
          seconds: settings.seconds,
          maxMB: settings.maxMB,
          direction: settings.direction,
        ),
      );
    } catch (_) {
      // A transport failure reads like any other measurement failure.
      result = null;
    } finally {
      // Only clear the id this run set: a cancelled successor may already
      // hold the slot.
      if (_speedtestRequestId == requestId) _speedtestRequestId = null;
    }
    if (!ref.mounted || !_current(generation)) return;
    final download = result?.download;
    final upload = result?.upload;
    if (download == null && upload == null) {
      _fail(VpnSpeedtestFailure.directFailed);
      return;
    }
    _teardown();
    state = state.copyWith(
      phase: VpnSpeedtestPhase.done,
      downloadMbps: download,
      uploadMbps: upload,
      liveMbps: 0,
      busy: false,
    );
  }

  /// The user pressed Cancel (or the page went away): stop everything and
  /// keep whatever was already measured.
  void stop() {
    if (!state.busy) return;
    _cancel();
  }

  void _cancel() {
    _generation++;
    _teardown();
    state = state.copyWith(
      phase: VpnSpeedtestPhase.cancelled,
      failure: VpnSpeedtestFailure.cancelled,
      liveMbps: 0,
      busy: false,
    );
  }

  void _fail(VpnSpeedtestFailure failure, {String? detail}) {
    _generation++;
    _teardown();
    state = state.copyWith(
      phase: VpnSpeedtestPhase.failed,
      failure: failure,
      failureDetail: detail,
      liveMbps: 0,
      busy: false,
    );
  }

  void _teardown() {
    _liveTimer?.cancel();
    _liveTimer = null;
    for (final stream in _streams) {
      stream.cancel();
    }
    _streams.clear();
    // A Yandex measurement runs inside the core: stop it too, unless the
    // core is already gone. The pending call still lands on a stale
    // generation and is discarded there.
    final requestId = _speedtestRequestId;
    _speedtestRequestId = null;
    if (requestId != null &&
        ref.mounted &&
        ref.read(coreStatusProvider) == CoreStatus.connected) {
      unawaited(
        ref
            .read(coreHandlerProvider)
            .cancelSpeedTest(requestId)
            .catchError((_) => false),
      );
    }
    final client = _client;
    _client = null;
    client?.close(force: true);
  }

  VpnSpeedtestFailure _classify(Object error) => switch (error) {
    _Unauthorized() => VpnSpeedtestFailure.unauthorized,
    SpeedtestTokenException() => VpnSpeedtestFailure.tokenUnavailable,
    _ServerFailure() => VpnSpeedtestFailure.server,
    TimeoutException() => VpnSpeedtestFailure.timeout,
    SocketException() || HttpException() => VpnSpeedtestFailure.unreachable,
    _ => VpnSpeedtestFailure.server,
  };

  Future<({double rttMs, String? observedIp})> _ping(
    HttpClient client,
    VpnSpeedtestSettings settings,
  ) async {
    final timeout = Duration(seconds: settings.timeoutSeconds);
    final watch = Stopwatch()..start();
    final request = await client
        .getUrl(_endpoint(settings, 'ping'))
        .timeout(timeout);
    _authorize(request, settings);
    final response = await request.close().timeout(timeout);
    final body = await response
        .transform(const Utf8Decoder(allowMalformed: true))
        .join()
        .timeout(timeout);
    watch.stop();
    _checkStatus(response.statusCode);
    String? observed;
    try {
      final json = jsonDecode(body);
      if (json is Map && json['client_ip'] is String) {
        observed = json['client_ip'] as String;
      }
    } catch (_) {
      // A body that is not JSON still proves the round trip; keep going.
    }
    return (
      rttMs: watch.elapsedMicroseconds / 1000.0,
      observedIp: observed,
    );
  }

  Future<double> _download(
    HttpClient client,
    VpnSpeedtestSettings settings,
    int generation,
  ) async {
    final total = settings.downloadSizeMb * 1000000;
    final streams = vpnSpeedtestEffectiveStreams(
      streams: settings.streams,
      totalBytes: total,
    );
    final perStream = total ~/ streams;
    state = state.copyWith(
      phase: VpnSpeedtestPhase.download,
      liveMbps: 0,
      transferredBytes: 0,
      plannedBytes: perStream * streams,
    );
    final watch = Stopwatch()..start();
    var received = 0;
    _startLive(watch, generation, () => received);
    // Every stream reports its own failure through the outcome list, so a
    // cancelled or stalled sibling can never leave an unhandled error.
    final outcomes = await Future.wait<({Object error, StackTrace stack})?>([
      for (var index = 0; index < streams; index++)
        _downloadStream(client, settings, perStream, (bytes) {
          received += bytes;
        }).then<({Object error, StackTrace stack})?>(
          (_) => null,
          onError: (Object error, StackTrace stack) => (
            error: error,
            stack: stack,
          ),
        ),
    ]);
    if (!_current(generation)) return 0;
    for (final outcome in outcomes) {
      if (outcome != null) {
        Error.throwWithStackTrace(outcome.error, outcome.stack);
      }
    }
    watch.stop();
    return vpnSpeedtestMbps(received, watch.elapsed);
  }

  Future<void> _downloadStream(
    HttpClient client,
    VpnSpeedtestSettings settings,
    int size,
    void Function(int bytes) onBytes,
  ) async {
    final timeout = Duration(seconds: settings.timeoutSeconds);
    final uri = _endpoint(settings, 'download')
        .replace(queryParameters: {'size': '$size'});
    final request = await client.getUrl(uri).timeout(timeout);
    _authorize(request, settings);
    final response = await request.close().timeout(timeout);
    _checkStatus(response.statusCode);
    final completer = Completer<void>();
    Timer? watchdog;
    void touch() {
      watchdog?.cancel();
      watchdog = Timer(timeout, () {
        if (!completer.isCompleted) {
          completer.completeError(TimeoutException('download stalled', timeout));
        }
      });
    }
    late final StreamSubscription<List<int>> subscription;
    subscription = response.listen(
      (chunk) {
        onBytes(chunk.length);
        touch();
      },
      onDone: () {
        watchdog?.cancel();
        if (!completer.isCompleted) completer.complete();
      },
      onError: (Object error, StackTrace stack) {
        watchdog?.cancel();
        if (!completer.isCompleted) completer.completeError(error, stack);
      },
    );
    _streams.add(subscription);
    // Start the inactivity clock now, so a server that sends headers but
    // then stalls before the first body byte is caught too.
    touch();
    try {
      await completer.future;
    } finally {
      watchdog?.cancel();
      _streams.remove(subscription);
    }
  }

  Future<double> _upload(
    HttpClient client,
    VpnSpeedtestSettings settings,
    int generation,
  ) async {
    final total = settings.uploadSizeMb * 1000000;
    final timeout = Duration(seconds: settings.timeoutSeconds);
    state = state.copyWith(
      phase: VpnSpeedtestPhase.upload,
      liveMbps: 0,
      transferredBytes: 0,
      plannedBytes: total,
    );
    final request = await client
        .openUrl('POST', _endpoint(settings, 'upload'))
        .timeout(timeout);
    _authorize(request, settings);
    request.headers.set(
      HttpHeaders.contentTypeHeader,
      'application/octet-stream',
    );
    request.contentLength = total;
    final watch = Stopwatch()..start();
    var sent = 0;
    _startLive(watch, generation, () => sent);
    // The send is paced by socket backpressure; a mid-send stall surfaces
    // when the response never arrives, which the close timeout catches.
    await request.addStream(_payload(total, (bytes) => sent += bytes));
    final response = await request.close().timeout(timeout);
    final body = await response
        .transform(const Utf8Decoder(allowMalformed: true))
        .join()
        .timeout(timeout);
    watch.stop();
    _checkStatus(response.statusCode);
    var mbps = vpnSpeedtestMbps(sent, watch.elapsed);
    // The server counts what it actually received; trust that number when
    // it answers with one — it is the cleaner measurement of the uplink.
    try {
      final json = jsonDecode(body);
      if (json is Map && json['upload_mbps'] is num) {
        final reported = (json['upload_mbps'] as num).toDouble();
        if (reported > 0) mbps = reported;
      }
    } catch (_) {
      // Keep the client-measured rate.
    }
    return mbps;
  }

  /// Random upload blocks, generated only as fast as the socket accepts
  /// them. The 32-bit word fill keeps the generator ahead of any realistic
  /// link; the tail bytes of a short final block are filled individually.
  Stream<List<int>> _payload(int total, void Function(int bytes) onChunk) async* {
    final random = Random();
    var remaining = total;
    while (remaining > 0) {
      final size = min(_uploadChunkBytes, remaining);
      final block = Uint8List(size);
      final wordCount = size ~/ 4;
      // Uint32List.view counts elements, not bytes: wordCount uint32s cover
      // exactly wordCount * 4 bytes of the block.
      final words = Uint32List.view(block.buffer, 0, wordCount);
      for (var index = 0; index < wordCount; index++) {
        words[index] = random.nextInt(0x100000000);
      }
      var offset = wordCount * 4;
      while (offset < size) {
        block[offset++] = random.nextInt(256);
      }
      remaining -= size;
      onChunk(size);
      yield block;
    }
  }

  void _startLive(Stopwatch watch, int generation, int Function() bytes) {
    _liveTimer?.cancel();
    _liveTimer = Timer.periodic(vpnSpeedtestLiveTick, (_) {
      if (!_current(generation)) return;
      final value = bytes();
      state = state.copyWith(
        transferredBytes: value,
        liveMbps: vpnSpeedtestMbps(value, watch.elapsed),
      );
    });
  }

  void _authorize(HttpClientRequest request, VpnSpeedtestSettings settings) {
    // The token was opened from the sealed /bootstrap answer at the start
    // of the run; it is never read from settings.
    request.headers.set('X-API-Token', _token);
  }

  void _checkStatus(int status) {
    if (status == 401) throw const _Unauthorized();
    if (status < 200 || status >= 300) throw _ServerFailure(status);
  }

  Uri _endpoint(VpnSpeedtestSettings settings, String name) =>
      speedtestEndpoint(settings.serverUrl, name);
}
