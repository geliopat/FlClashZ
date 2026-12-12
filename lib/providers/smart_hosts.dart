import 'package:fl_clash/l10n/l10n.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/path.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/zapret.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

const smartHostSourceUrls = {
  'malw': 'https://raw.githubusercontent.com/ImMALWARE/dns.malw.link/master/hosts',
  'geohide': 'https://dns.geohide.ru:8443/static/hosts/ru/hosts',
  'youtube': 'https://raw.githubusercontent.com/mqclass/zapret2-gui/main/lists/youtube-bad-nodes.txt',
};
// Use only alternative delivery endpoints for the original lists.
const smartHostFallbackUrls = <String, List<String>>{
  'malw': [
    'https://api.github.com/repos/ImMALWARE/dns.malw.link/contents/hosts?ref=master',
  ],
  'geohide': [
    'https://raw.githubusercontent.com/Internet-Helper/GeoHideDNS/main/hosts/hosts',
    'https://api.github.com/repos/Internet-Helper/GeoHideDNS/contents/hosts/hosts?ref=main',
  ],
  'youtube': [
    'https://api.github.com/repos/mqclass/zapret2-gui/contents/lists/youtube-bad-nodes.txt?ref=main',
  ],
};
const smartHostsRetryInterval = Duration(minutes: 15);

bool smartHostUpdateDue({
  required DateTime now,
  required Duration interval,
  required DateTime? lastSuccess,
  required DateTime? lastFailure,
}) {
  if (lastFailure != null) {
    return now.difference(lastFailure) >= smartHostsRetryInterval;
  }
  return lastSuccess == null || now.difference(lastSuccess) >= interval;
}

Future<({String raw, bool fallback})> fetchSmartHostSource(
  String id,
  String url,
  Future<String> Function(String url) download,
) async {
  final failures = <String>[];
  final candidates = [url, ...?smartHostFallbackUrls[id]];
  for (var index = 0; index < candidates.length; index++) {
    try {
      var raw = await download(candidates[index])
          .timeout(const Duration(seconds: 90));
      // The GitHub contents API may return JSON instead of raw media.
      if (Uri.parse(candidates[index]).host == 'api.github.com' &&
          raw.trimLeft().startsWith('{')) {
        final data = jsonDecode(raw);
        if (data is! Map || data['encoding'] != 'base64' ||
            data['content'] is! String) {
          throw FormatException(AppLocalizations().forkInvalidGithubResponse);
        }
        raw = utf8.decode(base64Decode(
          (data['content'] as String).replaceAll(RegExp(r'\s'), ''),
        ));
      }
      final valid = id == 'youtube'
          ? parseYoutubeNodes(raw)
          : parseSmartHosts(raw, includeAdblock: true);
      if (valid.isEmpty) {
        throw StateError(AppLocalizations().forkInvalidSourceEntries);
      }
      return (raw: raw, fallback: index > 0);
    } catch (error) {
      failures.add('${index == 0 ? AppLocalizations().forkPrimarySource : '${AppLocalizations().forkBackupSource} $index'}: $error');
    }
  }
  throw StateError(failures.join('; '));
}

const _maxBytes = 10 * 1024 * 1024;
const _maxEntries = 60000;
final _domain = RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?(?:\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?)*$');
final _youtubeNode = RegExp(r'^rr\d+---sn-[a-z0-9-]+\.googlevideo\.com$');

Map<String, String> parseSmartHosts(String content, {bool includeAdblock = false}) {
  final result = <String, String>{};
  for (final raw in const LineSplitter().convert(content)) {
    final parts = raw.split('#').first.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) continue;
    final ip = InternetAddress.tryParse(parts.first);
    if (ip == null || (!includeAdblock && (ip.isLoopback || ip.rawAddress.every((byte) => byte == 0)))) continue;
    for (final value in parts.skip(1)) {
      final domain = value.toLowerCase();
      if (domain.length > 253 || !_domain.hasMatch(domain) ||
          domain == 'localhost' || domain == 'ip6-localhost') {
        continue;
      }
      result.putIfAbsent(domain, () => ip.address);
      if (result.length >= _maxEntries) return result;
    }
  }
  return result;
}

Map<String, String> parseYoutubeNodes(String content) {
  final result = <String, String>{};
  for (final raw in const LineSplitter().convert(content)) {
    final host = raw.split('#').first.trim().toLowerCase();
    if (host.length <= 253 && _youtubeNode.hasMatch(host)) {
      result[host] = '127.0.0.2';
    }
    if (result.length >= _maxEntries) break;
  }
  return result;
}

bool protectedHostMatches(String pattern, String host) {
  final key = pattern.toLowerCase().replaceFirst(RegExp(r'\.$'), '');
  final value = host.toLowerCase().replaceFirst(RegExp(r'\.$'), '');
  if (key == value) return true;
  if (key.startsWith('+.') || key.startsWith('*.') || key.startsWith('.')) {
    final suffix = key.startsWith('.') ? key.substring(1) : key.substring(2);
    if (value == suffix || value.endsWith('.$suffix')) return true;
  }
  if (key.contains('*') || key.contains('?')) {
    final escaped = RegExp.escape(key).replaceAll(r'\*', '.*').replaceAll(r'\?', '.');
    return RegExp('^$escaped' r'$').hasMatch(value);
  }
  return false;
}

Map<String, dynamic> mergeSmartHosts(
  Map<String, dynamic> config,
  Map<String, String> manual,
  Map<String, String> automatic,
) {
  if (automatic.isEmpty) return config;
  final raw = config['hosts'];
  if (raw != null && raw is! Map) return config;
  final hosts = raw == null ? <String, dynamic>{} : Map<String, dynamic>.from(raw as Map);
  final keys = [...hosts.keys, ...manual.keys];
  final exact = keys.map((key) => key.toLowerCase().replaceFirst(RegExp(r'\.$'), '')).toSet();
  final wildcard = keys.where((key) => key.contains('*') || key.contains('?') || key.startsWith('.') || key.startsWith('+.')).toList();
  for (final entry in automatic.entries) {
    if (exact.contains(entry.key) || wildcard.any((key) => protectedHostMatches(key, entry.key))) continue;
    hosts[entry.key] = entry.value;
  }
  return {...config, 'hosts': hosts};
}

String? youtubeCluster(String host) {
  if (!_youtubeNode.hasMatch(host)) return null;
  return host.substring(host.indexOf('---') + 3);
}

class CdnMeasurement {
  const CdnMeasurement(this.host, this.mbps, this.checkedAt, this.fast);
  final String host;
  final double mbps;
  final DateTime checkedAt;
  final bool fast;

  Map<String, dynamic> toJson() => {
    'host': host, 'mbps': mbps, 'checkedAt': checkedAt.millisecondsSinceEpoch, 'fast': fast,
  };

  factory CdnMeasurement.fromJson(Map value) => CdnMeasurement(
    value['host'] as String, (value['mbps'] as num).toDouble(),
    DateTime.fromMillisecondsSinceEpoch(value['checkedAt'] as int), value['fast'] == true,
  );
}

/// One pinned address the liveness probe could not confirm: the entry is
/// retired so the domain resolves through DNS, and a later probe that gets
/// an answer brings it back. Only failed verdicts are kept — an address
/// that answered needs no record, the absence of one is the answer — which
/// keeps the persisted map to the handful of dead pins. The address travels
/// with the verdict because a refreshed list may pin a different one, and a
/// different address is a fresh question.
class DeadHost {
  const DeadHost(this.ip, this.markedAt);
  final String ip;
  final DateTime markedAt;

  Map<String, dynamic> toJson() => {
    'ip': ip, 'markedAt': markedAt.millisecondsSinceEpoch,
  };

  factory DeadHost.fromJson(Map value) => DeadHost(
    value['ip'] as String,
    DateTime.fromMillisecondsSinceEpoch(value['markedAt'] as int),
  );
}

/// The liveness verdict for one pinned address: a real HTTP answer, even an
/// error status, keeps the entry; every failure retires it to DNS. The
/// question runs twice so one transient failure does not retire an address,
/// and any answer on either attempt wins.
Future<bool> probeHostLiveness(
  String domain,
  String ip, {
  Future<bool> Function(String domain, String ip)? attempt,
}) async {
  final probe = attempt ?? _tlsHostAlive;
  for (var attemptIndex = 0; attemptIndex < 2; attemptIndex++) {
    try {
      if (await probe(domain, ip)) return true;
    } catch (_) {
      // An error is an answer of its own: the entry retires to DNS.
    }
  }
  return false;
}

/// One TLS request to the pinned address with the domain in the Host header.
/// The certificate is accepted as it comes, because the question is whether
/// the address serves, not whether it serves as the domain claims to; the
/// request carries no domain SNI, and an address that serves TLS only to a
/// matching SNI reads as dead, which retires the entry to DNS — the safe
/// side of the same rule.
Future<bool> _tlsHostAlive(String domain, String ip) async {
  final client = HttpClient()
    ..badCertificateCallback = (_, _, _) => true;
  client.connectionTimeout = const Duration(seconds: 5);
  try {
    final host = ip.contains(':') ? '[$ip]' : ip;
    final request = await client
        .getUrl(Uri.parse('https://$host/'))
        .timeout(const Duration(seconds: 5));
    request.headers.set('Host', domain);
    request.headers.set('User-Agent', '$appName smart-hosts-liveness');
    final response = await request.close().timeout(const Duration(seconds: 5));
    return response.statusCode > 0;
  } catch (_) {
    return false;
  } finally {
    client.close(force: true);
  }
}

/// Null-route addresses are deliberate: the YouTube list pins 127.0.0.2 to
/// block, adblock pins 0.0.0.0, and neither is an endpoint to probe.
bool routableHostAddress(String ip) {
  final address = InternetAddress.tryParse(ip);
  return address != null &&
      !address.isLoopback &&
      !address.rawAddress.every((byte) => byte == 0);
}

/// The entries the core receives: an address a failed probe retired leaves
/// its entry to DNS, while an entry whose address changed since the verdict
/// stays in place for a fresh question.
Map<String, String> withoutRetiredHosts(
  Map<String, String> entries,
  Map<String, DeadHost> deadHosts,
) {
  if (deadHosts.isEmpty) return entries;
  return Map.fromEntries(entries.entries.where((entry) {
    final record = deadHosts[entry.key];
    return record == null || record.ip != entry.value;
  }));
}

/// The question list for one liveness run. Retired addresses whose verdict
/// has aged out get a second chance first — an address that came back to
/// life should return to the config quickly — then every applied routable
/// entry, rotated by [cursor]: a run the budget cut short leaves the cursor
/// past what it asked, so consecutive runs keep moving forward through the
/// list instead of re-asking the same head while the tail goes unprobed.
List<MapEntry<String, String>> livenessTargets(
  Map<String, String> entries,
  Map<String, DeadHost> deadHosts, {
  required bool Function(String domain) stillPinned,
  required DateTime now,
  int cursor = 0,
  Duration verdictTtl = const Duration(hours: 24),
}) {
  final pending = <MapEntry<String, String>>[
    for (final entry in deadHosts.entries)
      if (now.difference(entry.value.markedAt) >= verdictTtl &&
          stillPinned(entry.key))
        MapEntry(entry.key, entry.value.ip),
    for (final entry in entries.entries)
      if (routableHostAddress(entry.value)) entry,
  ];
  if (pending.isEmpty || cursor <= 0) return pending;
  final start = cursor % pending.length;
  return [...pending.skip(start), ...pending.take(start)];
}

/// Verdicts for every entry through a small worker pool: each worker pulls
/// the next entry, so one slow address holds one slot and not the run. The
/// budget only stops new questions — entries left unprobed keep what they
/// had, and a verdict only lands through [onVerdict].
Future<void> runHostLivenessCheck({
  required Map<String, String> entries,
  required Future<bool> Function(String domain, String ip) probe,
  required void Function(String domain, String ip, bool alive) onVerdict,
  int concurrency = 10,
  Duration budget = const Duration(minutes: 4),
  bool Function()? shouldContinue,
}) async {
  final list = entries.entries.toList();
  final started = DateTime.now();
  var next = 0;
  Future<void> worker() async {
    while (next < list.length) {
      if (DateTime.now().difference(started) >= budget) return;
      if (shouldContinue != null && !shouldContinue()) return;
      final entry = list[next++];
      onVerdict(entry.key, entry.value, await probe(entry.key, entry.value));
    }
  }
  await Future.wait([
    for (var workerIndex = 0; workerIndex < concurrency; workerIndex++)
      worker(),
  ]);
}

String smartHostLabel(String id) => switch (id) {
  'malw' => 'MALW.link',
  'geohide' => 'GeoHide',
  'youtube' => 'YouTube CDN',
  'cdn-measurement' => 'CDN test',
  _ => id,
};

String normalizedHostKey(String domain) =>
    domain.toLowerCase().replaceFirst(RegExp(r'\.$'), '');

String hostValueText(Object? value) =>
    value is List ? value.join(', ') : value.toString();

typedef HostCandidates = Map<String, Map<String, String>>;

HostCandidates collectHostCandidates(
  Object? profileHosts,
  Map<String, String> manual,
  HostCandidates automatic,
) {
  final result = <String, Map<String, String>>{};
  void add(String domain, String source, Object? value) {
    result.putIfAbsent(normalizedHostKey(domain), () => {})[source] =
        hostValueText(value);
  }
  if (profileHosts is Map) {
    for (final entry in profileHosts.entries) {
      if (entry.key is String) add(entry.key as String, 'profile', entry.value);
    }
  }
  for (final entry in manual.entries) {
    add(entry.key, 'manual', entry.value);
  }
  for (final entry in automatic.entries) {
    for (final candidate in entry.value.entries) {
      add(entry.key, candidate.key, candidate.value);
    }
  }
  return Map.unmodifiable(result.map((key, value) =>
    MapEntry(key, Map<String, String>.unmodifiable(value))));
}

class SmartHostsState {
  const SmartHostsState({
    this.enabled = false,
    this.sources = const {},
    this.includeAdblock = false,
    this.autoUpdate = true,
    this.intervalHours = 24,
    this.customSources = const {},
    this.exclusions = const {},
    this.entries = const {},
    this.candidates = const {},
    this.sourceCounts = const {},
    this.errors = const {},
    this.fallbackSources = const {},
    this.cachedSources = const {},
    this.lastUpdate,
    this.updating = false,
    this.revision = 0,
    this.blockSlowCdn = false,
    this.autoCdn = false,
    this.cdnThreshold = 1.5,
    this.cdnTtlDays = 7,
    this.cdnChecking = false,
    this.cdnMeasurements = const [],
    this.cdnMessage,
  });
  final bool enabled;
  final Set<String> sources;
  final bool includeAdblock;
  final bool autoUpdate;
  final int intervalHours;
  final Map<String, String> customSources;
  final Set<String> exclusions;
  final Map<String, String> entries;
  final HostCandidates candidates;
  final Map<String, int> sourceCounts;
  final Map<String, String> errors;
  final Set<String> fallbackSources;
  final Set<String> cachedSources;
  final DateTime? lastUpdate;
  final bool updating;
  final int revision;
  final bool blockSlowCdn;
  final bool autoCdn;
  final double cdnThreshold;
  final int cdnTtlDays;
  final bool cdnChecking;
  final List<CdnMeasurement> cdnMeasurements;
  final String? cdnMessage;
}

final smartHostsProvider = NotifierProvider<SmartHostsController, SmartHostsState>(SmartHostsController.new);

class SmartHostsController extends Notifier<SmartHostsState> {
  static const _key = 'zapret.smartHosts.settings';
  final _rawCache = <String, String>{};
  final _errors = <String, String>{};
  final _lastSuccess = <String, DateTime>{};
  final _lastFailure = <String, DateTime>{};
  final _fallbackSources = <String>{};
  final _client = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    followRedirects: false,
    responseType: ResponseType.stream,
  ));
  Timer? _timer;
  Timer? _retryTimer;
  bool _loaded = false;
  bool _updating = false;
  bool _enabled = false;
  bool _adblock = false;
  bool _auto = true;
  int _hours = 24;
  int _revision = 0;
  DateTime? _last;
  Set<String> _sources = {};
  Set<String> _exclusions = {};
  Map<String, String> _custom = {};
  bool _blockSlow = false;
  bool _autoCdn = false;
  double _threshold = 1.5;
  int _ttlDays = 7;
  bool _cdnChecking = false;
  DateTime? _lastCdn;
  String? _cdnMessage;
  final _cdnMeasurements = <String, CdnMeasurement>{};
  final _deadHosts = <String, DeadHost>{};
  bool _livenessChecking = false;
  bool _livenessQueued = false;
  int _livenessCursor = 0;

  @override
  SmartHostsState build() {
    ref.onDispose(() {
      _timer?.cancel();
      _retryTimer?.cancel();
      _client.close(force: true);
    });
    if (Platform.isWindows) {
      scheduleMicrotask(_load);
      _timer = Timer.periodic(const Duration(minutes: 15), (_) {
        _publish();
        unawaited(_checkCdnIfDue());
      });
      _retryTimer = Timer.periodic(const Duration(minutes: 1), (_) {
        unawaited(_refreshIfDue());
      });
    }
    return const SmartHostsState();
  }

  Map<String, String> get _urls => {...smartHostSourceUrls, ..._custom};

  Future<File> _cacheFile(String id) async {
    final directory = Directory(p.join(await appPath.homeDirPath, 'smart-hosts'));
    await directory.create(recursive: true);
    return File(p.join(directory.path, '${base64Url.encode(utf8.encode(id))}.txt'));
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = jsonDecode(prefs.getString(_key) ?? '{}') as Map;
      _enabled = json['enabled'] == true;
      _adblock = json['adblock'] == true;
      _auto = json['auto'] != false;
      _hours = [6, 12, 24, 48, 168].contains(json['hours']) ? json['hours'] as int : 24;
      _sources = (json['sources'] as List? ?? []).whereType<String>().toSet();
      _exclusions = (json['exclusions'] as List? ?? []).whereType<String>().toSet();
      _custom = Map<String, String>.from(json['custom'] as Map? ?? {});
      _blockSlow = json['blockSlowCdn'] == true;
      _autoCdn = json['autoCdn'] == true;
      _threshold = (json['cdnThreshold'] as num? ?? 1.5).toDouble().clamp(0.5, 5.0).toDouble();
      _ttlDays = (json['cdnTtlDays'] as int? ?? 7).clamp(1, 30).toInt();
      final lastCdn = json['lastCdn'];
      _lastCdn = lastCdn is int ? DateTime.fromMillisecondsSinceEpoch(lastCdn) : null;
      for (final item in json['cdnMeasurements'] as List? ?? []) {
        try {
          final record = CdnMeasurement.fromJson(item as Map);
          final cluster = youtubeCluster(record.host);
          if (cluster != null) _cdnMeasurements[cluster] = record;
        } catch (_) {}
      }
      final errors = json['sourceErrors'];
      if (errors is Map) {
        for (final entry in errors.entries) {
          if (entry.key is String && entry.value is String) {
            _errors[entry.key as String] = entry.value as String;
          }
        }
      }
      final dead = json['deadHosts'];
      if (dead is Map) {
        for (final entry in dead.entries) {
          try {
            if (entry.key is String && entry.value is Map) {
              _deadHosts[entry.key as String] = DeadHost.fromJson(entry.value as Map);
            }
          } catch (_) {}
        }
      }
      final cursor = json['livenessCursor'];
      if (cursor is int && cursor >= 0) _livenessCursor = cursor;
      for (final (key, target) in [
        ('sourceSuccess', _lastSuccess),
        ('sourceFailure', _lastFailure),
      ]) {
        final values = json[key];
        if (values is Map) {
          for (final entry in values.entries) {
            if (entry.key is String && entry.value is int) {
              target[entry.key as String] =
                  DateTime.fromMillisecondsSinceEpoch(entry.value as int);
            }
          }
        }
      }
      _fallbackSources.addAll(
        (json['fallbackSources'] as List? ?? []).whereType<String>(),
      );
      for (final id in _urls.keys) {
        final file = await _cacheFile(id);
        if (await file.exists() && await file.length() <= _maxBytes) {
          final raw = await file.readAsString();
          final valid = id == 'youtube' ? parseYoutubeNodes(raw) : parseSmartHosts(raw, includeAdblock: true);
          if (valid.isNotEmpty) _rawCache[id] = raw;
        }
        if (_rawCache.containsKey(id) && !_lastSuccess.containsKey(id)) {
          _lastSuccess[id] = await file.lastModified();
        }
        if (!_rawCache.containsKey(id)) _lastSuccess.remove(id);
      }
      for (final success in _lastSuccess.values) {
        if (_last == null || success.isAfter(_last!)) _last = success;
      }
    } catch (error) {
      _errors['cache'] = error.toString();
    }
    _loaded = true;
    if (ref.mounted) {
      _publish();
      unawaited(_refreshIfDue());
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode({
      'enabled': _enabled,
      'adblock': _adblock,
      'auto': _auto,
      'hours': _hours,
      'sources': _sources.toList(),
      'custom': _custom,
      'exclusions': _exclusions.toList(),
      'last': _last?.millisecondsSinceEpoch,
      'sourceSuccess': _lastSuccess.map((key, value) => MapEntry(key, value.millisecondsSinceEpoch)),
      'sourceFailure': _lastFailure.map((key, value) => MapEntry(key, value.millisecondsSinceEpoch)),
      'fallbackSources': _fallbackSources.toList(),
      'sourceErrors': {for (final entry in _errors.entries) if (_urls.containsKey(entry.key)) entry.key: entry.value},
      'deadHosts': {for (final entry in _deadHosts.entries) entry.key: entry.value.toJson()},
      'livenessCursor': _livenessCursor,
      'blockSlowCdn': _blockSlow,
      'autoCdn': _autoCdn,
      'cdnThreshold': _threshold,
      'cdnTtlDays': _ttlDays,
      'lastCdn': _lastCdn?.millisecondsSinceEpoch,
      'cdnMeasurements': _cdnMeasurements.values.map((record) => record.toJson()).toList(),
    }));
  }

  void _publish() {
    if (!ref.mounted) return;
    final entries = <String, String>{};
    final candidates = <String, Map<String, String>>{};
    final counts = <String, int>{};
    _cdnMeasurements.removeWhere((_, record) => DateTime.now().difference(record.checkedAt) >= Duration(days: _ttlDays));
    for (final id in _urls.keys) {
      final raw = _rawCache[id] ?? (id == 'youtube' ? _bundledYoutubeNodes : '');
      final parsed = id == 'youtube'
          ? parseYoutubeNodes(raw)
          : parseSmartHosts(raw, includeAdblock: _adblock);
      counts[id] = parsed.length;
      if (!_enabled || !_sources.contains(id)) continue;
      for (final entry in parsed.entries) {
        if (_exclusions.any((key) => protectedHostMatches(key, entry.key))) continue;
        if (id == 'youtube' && _cdnMeasurements[youtubeCluster(entry.key)]?.fast == true) continue;
        if (entries.length >= _maxEntries && !entries.containsKey(entry.key)) continue;
        candidates.putIfAbsent(entry.key, () => {})['auto:$id'] = entry.value;
        entries.putIfAbsent(entry.key, () => entry.value);
      }
    }
    if (_enabled && _blockSlow) {
      for (final entry in _cdnMeasurements.entries) {
        if (entry.value.fast) continue;
        for (final host in {entry.value.host, for (var rr = 1; rr <= 20; rr++) 'rr$rr---${entry.key}'}) {
          if (entries.length >= _maxEntries && !entries.containsKey(host)) continue;
          if (_exclusions.any((key) => protectedHostMatches(key, host))) continue;
          candidates.putIfAbsent(host, () => {})['auto:cdn-measurement'] = '127.0.0.2';
          entries.putIfAbsent(host, () => '127.0.0.2');
        }
      }
    }
    // Verdicts whose domain left the sources entirely go with them, so the
    // record never grows stale; a retired address stays recorded because the
    // domain is still pinned, just left to DNS until a probe answers again.
    // A disabled feature publishes nothing, so its verdicts survive to the
    // next time it is switched on rather than being wiped with the list.
    if (_enabled) {
      _deadHosts.removeWhere((domain, _) => !entries.containsKey(domain));
    }
    final applied = withoutRetiredHosts(entries, _deadHosts);
    if (applied.length != state.entries.length ||
        applied.entries.any((entry) => state.entries[entry.key] != entry.value)) {
      _revision++;
    }
    state = SmartHostsState(
      enabled: _enabled,
      sources: Set.unmodifiable(_sources),
      includeAdblock: _adblock,
      autoUpdate: _auto,
      intervalHours: _hours,
      customSources: Map.unmodifiable(_custom),
      exclusions: Set.unmodifiable(_exclusions),
      entries: Map.unmodifiable(applied),
      candidates: Map.unmodifiable(candidates.map((key, value) => MapEntry(key, Map<String, String>.unmodifiable(value)))),
      sourceCounts: Map.unmodifiable(counts),
      errors: Map.unmodifiable(_errors),
      fallbackSources: Set.unmodifiable(_fallbackSources.where(_rawCache.containsKey)),
      cachedSources: Set.unmodifiable(_urls.keys.where((id) => (_lastFailure.containsKey(id) && _rawCache.containsKey(id)) || (id == 'youtube' && !_rawCache.containsKey(id)))),
      lastUpdate: _last,
      updating: _updating,
      revision: _revision,
      blockSlowCdn: _blockSlow,
      autoCdn: _autoCdn,
      cdnThreshold: _threshold,
      cdnTtlDays: _ttlDays,
      cdnChecking: _cdnChecking,
      cdnMeasurements: List.unmodifiable(_cdnMeasurements.values),
      cdnMessage: _cdnMessage,
    );
  }

  Future<void> configure({
    bool? enabled,
    String? source,
    bool? sourceEnabled,
    bool? includeAdblock,
    bool? autoUpdate,
    int? intervalHours,
    Map<String, String>? customSources,
    Set<String>? exclusions,
    bool? blockSlowCdn,
    bool? autoCdn,
    double? cdnThreshold,
    int? cdnTtlDays,
  }) async {
    if (!_loaded || _updating || _cdnChecking) return;
    _blockSlow = blockSlowCdn ?? _blockSlow;
    _autoCdn = autoCdn ?? _autoCdn;
    if (cdnThreshold != null && cdnThreshold != _threshold) {
      _threshold = cdnThreshold;
      _cdnMeasurements.clear();
      _lastCdn = null;
    }
    _ttlDays = cdnTtlDays ?? _ttlDays;
    _enabled = enabled ?? _enabled;
    _adblock = includeAdblock ?? _adblock;
    _auto = autoUpdate ?? _auto;
    _hours = intervalHours ?? _hours;
    var sourceAdded = false;
    if (source != null && _urls.containsKey(source)) {
      if (sourceEnabled == true) {
        sourceAdded = !_sources.contains(source);
        _sources.add(source);
      } else {
        _sources.remove(source);
      }
    }
    if (customSources != null) {
      final validated = <String, String>{};
      for (final entry in customSources.entries) {
        final uri = Uri.tryParse(entry.value);
        if (entry.key.trim().isEmpty || entry.key.length > 100 ||
            smartHostSourceUrls.containsKey(entry.key) ||
            uri == null || uri.scheme != 'https' || uri.host.isEmpty ||
            uri.userInfo.isNotEmpty) {
          throw FormatException(AppLocalizations().forkCustomSourceValidation);
        }
        validated[entry.key] = entry.value;
      }
      for (final id in _custom.keys) {
        if (_custom[id] != validated[id]) {
          _rawCache.remove(id);
          _lastSuccess.remove(id);
          _lastFailure.remove(id);
          _fallbackSources.remove(id);
          _errors.remove(id);
          _sources.remove(id);
          final file = await _cacheFile(id);
          if (await file.exists()) await file.delete();
        }
      }
      _sources.addAll(validated.keys.where((id) => !_custom.containsKey(id) || _custom[id] != validated[id]));
      _custom = validated;
    }
    if (exclusions != null) _exclusions = exclusions;
    _publish();
    await _save();
    if (_enabled && _sources.any((id) => !_rawCache.containsKey(id))) {
      unawaited(refresh());
    }
    if (sourceAdded) unawaited(_checkHostLiveness());
    unawaited(_checkCdnIfDue());
  }

  Future<void> resetCdn() async {
    if (_cdnChecking) return;
    _cdnMeasurements.clear();
    _lastCdn = null;
    _cdnMessage = null;
    _publish();
    await _save();
  }

  Future<void> _checkCdnIfDue() async {
    if (!_loaded || !_enabled || !_autoCdn || _updating || _cdnChecking) return;
    if (_lastCdn == null || DateTime.now().difference(_lastCdn!) >= const Duration(hours: 24)) {
      await checkCdn();
    }
  }

  Future<void> checkCdn() async {
    final l = AppLocalizations();
    if (!_loaded || _cdnChecking || _updating || ref.read(zapretControllerProvider).busy) return;
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      _cdnMessage = l.forkCoreUnavailable;
      _publish();
      return;
    }
    _cdnChecking = true;
    _cdnMessage = 'DIRECT · ${l.forkChecking}';
    _publish();
    try {
      final pid = ref.read(zapretControllerProvider).pid;
      final results = await ref.read(coreHandlerProvider).zapretCdnCheck();
      if (!ref.mounted) return;
      if (ref.read(zapretControllerProvider).pid != pid || ref.read(zapretControllerProvider).busy) {
        _cdnMessage = l.forkCdnProcessChanged;
        return;
      }
      final measured = <CdnMeasurement>[];
      final diagnostics = <String, int>{};
      final now = DateTime.now();
      final reasons = {
        'check_busy': l.forkCdnCheckBusy,
        'probe_busy_or_timeout': l.forkCdnProbeBusy,
        'timeout': l.timeout,
        'network_error': l.unknownNetworkError,
        'direct_unconfirmed': l.forkDirectUnconfirmed,
        'watch_http': l.forkCdnWatchHttp,
        'no_stream_urls': l.forkCdnNoStreamUrls,
        'stream_urls_found': l.forkCdnStreamUrls,
        'local_hosts_mapping': l.forkCdnLocalMapping,
        'redirect_rejected': l.forkCdnRedirectRejected,
        'stream_http': l.forkCdnStreamHttp,
        'not_media': l.forkCdnNotMedia,
        'insufficient_sample': l.forkCdnInsufficientSample,
        'budget_exhausted': l.forkCdnBudgetExhausted,
      };
      for (final item in results) {
        final reason = reasons[item['reason']];
        if (reason != null) {
          final status = item['httpStatus'];
          final label = status is int && status >= 300 ? '$reason (HTTP $status)' : reason;
          diagnostics.update(label, (count) => count + 1, ifAbsent: () => 1);
        }
        final host = item['host'];
        final mbps = item['mbps'];
        if (host is! String || youtubeCluster(host) == null || mbps is! num ||
            !mbps.isFinite || mbps <= 0 || item['verdict'] != 'measured') {
          continue;
        }
        measured.add(CdnMeasurement(host, mbps.toDouble(), now, mbps >= _threshold));
      }
      final hasFast = measured.any((record) => record.fast);
      for (final record in measured) {
        if (!record.fast && !hasFast) continue;
        final cluster = youtubeCluster(record.host)!;
        final previous = _cdnMeasurements[cluster];
        if (previous != null && previous.checkedAt == now && previous.fast && !record.fast) continue;
        _cdnMeasurements[cluster] = record;
      }
      _lastCdn = now;
      _cdnMessage = measured.isEmpty
          ? l.forkCdnNoMeasurements
          : '${l.forkCdnMeasured}: ${measured.length}; ${l.forkCdnFast}: ${measured.where((record) => record.fast).length}';
      if (diagnostics.isNotEmpty) {
        _cdnMessage = '$_cdnMessage\n${diagnostics.entries.map((entry) => '${entry.key}: ${entry.value}').join('\n')}';
      }
      await _save();
    } catch (error) {
      _cdnMessage = '${l.forkCheckFailed}: $error';
    } finally {
      _cdnChecking = false;
      _publish();
    }
  }

  /// Asks in the background which pinned addresses actually answer. A probe
  /// that gets no answer retires the entry back to DNS; entries left
  /// unprobed (budget spent, run stopped) keep whatever verdict they had.
  /// A request arriving while a run is in flight is queued rather than
  /// dropped, so entries that landed mid-run still get asked.
  Future<void> _checkHostLiveness() async {
    if (!_loaded || !_enabled || _updating) return;
    if (_livenessChecking) {
      _livenessQueued = true;
      return;
    }
    do {
      _livenessQueued = false;
      await _runHostLivenessOnce();
    } while (_livenessQueued && ref.mounted && _enabled);
  }

  /// One run of the question list: retired addresses whose verdict aged out
  /// first, then the applied entries rotated by the persisted cursor. Only
  /// failed verdicts are kept, so the run's cost is bounded by the budget
  /// and its progress survives restarts.
  Future<void> _runHostLivenessOnce() async {
    if (!_loaded || !_enabled || _updating || _livenessChecking) return;
    final pending = livenessTargets(
      state.entries,
      _deadHosts,
      stillPinned: (domain) => state.candidates.containsKey(domain),
      now: DateTime.now(),
      cursor: _livenessCursor,
    );
    if (pending.isEmpty) return;
    _livenessChecking = true;
    var probed = 0;
    try {
      await runHostLivenessCheck(
        entries: {for (final entry in pending) entry.key: entry.value},
        probe: probeHostLiveness,
        shouldContinue: () => ref.mounted && _enabled,
        onVerdict: (domain, ip, alive) {
          probed++;
          if (!ref.mounted) return;
          if (alive) {
            _deadHosts.remove(domain);
          } else {
            _deadHosts[domain] = DeadHost(ip, DateTime.now());
            commonPrint.log(
              'Smart hosts: $domain -> $ip failed the liveness probe, retired to DNS',
              logLevel: LogLevel.warning,
            );
          }
        },
      );
      if (!ref.mounted) return;
      // The cursor moves past what this run asked, so the next run picks up
      // where it stopped; a run that covered everything wraps back to zero.
      _livenessCursor = (_livenessCursor + probed) % pending.length;
      _publish();
      await _save();
    } catch (error) {
      commonPrint.log(
        'Smart hosts liveness check stopped: $error',
        logLevel: LogLevel.warning,
      );
    } finally {
      _livenessChecking = false;
    }
  }

  Future<void> _refreshIfDue() async {
    if (!_loaded || !_enabled || !_auto || _updating) return;
    final now = DateTime.now();
    final due = _sources.where((id) => _urls.containsKey(id) &&
        smartHostUpdateDue(
          now: now,
          interval: Duration(hours: _hours),
          lastSuccess: _rawCache.containsKey(id) ? _lastSuccess[id] : null,
          lastFailure: _lastFailure[id],
        )).toSet();
    if (due.isNotEmpty) await _refreshSources(due);
  }

  Future<String> _download(String url) async {
    var uri = Uri.parse(url);
    for (var hop = 0; hop <= 5; hop++) {
      if (uri.scheme != 'https' || uri.userInfo.isNotEmpty) {
        throw FormatException(AppLocalizations().forkHttpsOnly);
      }
      final response = await _client.getUri<ResponseBody>(
        uri,
        options: Options(
          validateStatus: (_) => true,
          headers: uri.host == 'api.github.com'
              ? {'Accept': 'application/vnd.github.raw+json'}
              : null,
        ),
      );
      final body = response.data;
      if (body == null) throw FormatException(AppLocalizations().forkEmptyResponse);
      final code = response.statusCode ?? 0;
      if (code >= 300 && code < 400) {
        await body.stream.listen(null).cancel();
        final location = response.headers.value('location');
        if (location == null) throw FormatException(AppLocalizations().forkInvalidRedirect);
        uri = uri.resolve(location);
        continue;
      }
      if (code != 200) {
        await body.stream.listen(null).cancel();
        throw StateError('HTTP $code');
      }
      final bytes = <int>[];
      await for (final chunk in body.stream) {
        if (bytes.length + chunk.length > _maxBytes) {
          throw StateError(AppLocalizations().forkSourceTooLarge);
        }
        bytes.addAll(chunk);
      }
      return utf8.decode(bytes);
    }
    throw StateError(AppLocalizations().forkTooManyRedirects);
  }

  Future<void> refresh() => _refreshSources(Set.of(_sources));

  Future<void> _refreshSources(Set<String> wanted) async {
    if (!_loaded || !_enabled || _updating || _cdnChecking || wanted.isEmpty) return;
    _updating = true;
    _publish();
    try {
      for (final entry in _urls.entries) {
        if (!wanted.contains(entry.key) || !_sources.contains(entry.key)) continue;
        try {
          final result = await fetchSmartHostSource(entry.key, entry.value, _download);
          final file = await _cacheFile(entry.key);
          final temp = File('${file.path}.tmp');
          try {
            await temp.writeAsString(result.raw, flush: true);
            await temp.rename(file.path);
          } finally {
            if (await temp.exists()) await temp.delete();
          }
          _rawCache[entry.key] = result.raw;
          _lastSuccess[entry.key] = DateTime.now();
          _last = _lastSuccess[entry.key];
          _lastFailure.remove(entry.key);
          if (result.fallback) {
            _fallbackSources.add(entry.key);
          } else {
            _fallbackSources.remove(entry.key);
          }
          _errors.remove(entry.key);
        } catch (error) {
          _lastFailure[entry.key] = DateTime.now();
          _errors[entry.key] = error.toString();
        }
      }
      await _save();
    } finally {
      _updating = false;
      _publish();
    }
    // Freshly downloaded lists pin fresh addresses: ask the liveness probe
    // about whatever it has not answered yet, in the background.
    unawaited(_checkHostLiveness());
  }
}

const _bundledYoutubeNodes = '''
rr1---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr2---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr3---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr4---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr5---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr6---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr7---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr8---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr9---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr10---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr11---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr12---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr13---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr14---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr15---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr16---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr17---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr18---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr19---sn-gvnuxaxjvh-n8ml.googlevideo.com
rr20---sn-gvnuxaxjvh-n8ml.googlevideo.com
''';
