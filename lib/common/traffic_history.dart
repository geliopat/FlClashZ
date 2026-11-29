import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

/// Rolling, UTC minute buckets. Keep independent counters for all traffic and
/// proxied traffic so changing the statistics preference cannot double-count.
class RollingTrafficWindow {
  static const minutes = 24 * 60;
  static const retentionMinutes = 30 * minutes;
  int? _lastPrunedMinute;
  final _buckets = <int, List<int>>{};
  final _previous = List<int?>.filled(4, null);

  static int minute(DateTime at) => at.millisecondsSinceEpoch ~/ 60000;

  void resetBaseline({bool confirmed = true}) {
    for (var i = 0; i < _previous.length; i++) {
      _previous[i] = confirmed ? 0 : null;
    }
  }

  void prune(DateTime at) {
    final now = minute(at);
    if (_lastPrunedMinute == now) return;
    _lastPrunedMinute = now;
    _buckets.removeWhere((key, _) => key <= now - retentionMinutes || key > now);
  }

  void record(DateTime at, {Traffic? all, Traffic? proxy}) {
    prune(at);
    final samples = [all?.up, all?.down, proxy?.up, proxy?.down];
    for (var i = 0; i < samples.length; i++) {
      final value = samples[i];
      if (value == null || !value.isFinite || value < 0) continue;
      final current = value.toInt();
      final previous = _previous[i];
      _previous[i] = current;
      if (previous == null) continue;
      final delta = current >= previous ? current - previous : current;
      if (delta == 0) continue;
      final bucket = _buckets.putIfAbsent(minute(at), () => List.filled(4, 0));
      bucket[i] += delta;
    }
  }

  Traffic total(DateTime at, {required bool onlyProxy, int days = 1}) {
    if (days < 1 || days > 30) throw ArgumentError.value(days, 'days');
    prune(at);
    final offset = onlyProxy ? 2 : 0;
    var up = 0;
    var down = 0;
    final cutoff = minute(at) - days * minutes;
    for (final entry in _buckets.entries) {
      if (entry.key <= cutoff) continue;
      up += entry.value[offset];
      down += entry.value[offset + 1];
    }
    return Traffic(up: up, down: down);
  }

  /// Local calendar-day totals from the retained minute buckets. Days with
  /// no recorded buckets are omitted, rather than invented as measurements.
  Map<DateTime, ({Traffic all, Traffic proxy})> daily(DateTime at) {
    prune(at);
    final sums = <DateTime, List<int>>{};
    for (final entry in _buckets.entries) {
      final local = DateTime.fromMillisecondsSinceEpoch(entry.key * 60000);
      final day = DateTime(local.year, local.month, local.day);
      final sum = sums.putIfAbsent(day, () => List.filled(4, 0));
      for (var i = 0; i < 4; i++) { sum[i] += entry.value[i]; }
    }
    return {
      for (final day in sums.keys.toList()..sort((a, b) => b.compareTo(a)))
        day: (all: Traffic(up: sums[day]![0], down: sums[day]![1]),
          proxy: Traffic(up: sums[day]![2], down: sums[day]![3])),
    };
  }

  void clear() {
    _buckets.clear();
    // Keep the latest cumulative baseline so the next poll cannot restore
    // erased traffic or count an entire running session again.
  }

  Map<String, Object> toJson() => {
    for (final entry in _buckets.entries) entry.key.toString(): entry.value,
  };

  void restore(Object? json, DateTime at) {
    if (json is! Map) return;
    final now = minute(at);
    for (final entry in json.entries) {
      final key = int.tryParse(entry.key.toString());
      final value = entry.value;
      if (key == null || key <= now - retentionMinutes || key > now ||
          value is! List || value.length != 4 ||
          value.any((element) => element is! int || element < 0)) {
        continue;
      }
      _buckets[key] = List<int>.from(value);
    }
  }
}

/// Aggregate per-flow cumulative event counters into bounded local calendar
/// days. No destinations, IPs, process paths or flow identifiers are persisted.
class CategorizedTrafficWindow {
  static const maxTracked = 32768;
  static const maxCategories = 512;
  final _flows = <String, ({String app, String proxy, int up, int down})>{};
  final _days = <String, Map<String, Map<String, Traffic>>>{};

  static String dayKey(DateTime at) => at.toLocal().toIso8601String().split('T').first;

  void prune(DateTime at) {
    final local = at.toLocal();
    final first = dayKey(DateTime(local.year, local.month, local.day - 29));
    final last = dayKey(local);
    _days.removeWhere((key, _) => key.compareTo(first) < 0 || key.compareTo(last) > 0);
  }

  void newCore() => _flows.clear();

  void clear() => _days.clear();

  bool opened(DateTime at, TrackerInfo item) {
    if (_flows.containsKey(item.id)) return false;
    if (_flows.length >= maxTracked) _flows.remove(_flows.keys.first);
    final process = item.metadata.process.trim();
    // Mihomo reports the leaf outbound first. Attribute to that exit only,
    // so chained proxies are not counted multiple times.
    _flows[item.id] = (
      app: process.isEmpty ? '' : process,
      proxy: item.chains.isEmpty ? '' : item.chains.first,
      up: 0, down: 0,
    );
    return update(at, {item.id: (upload: item.upload, download: item.download)});
  }

  bool update(DateTime at, Map<String, RequestTraffic> samples) {
    var changed = false;
    for (final entry in samples.entries) {
      final previous = _flows[entry.key];
      if (previous == null) continue;
      final up = entry.value.upload;
      final down = entry.value.download;
      // Stale or repeated cumulative reports must never add bytes twice.
      final nextUp = up > previous.up ? up : previous.up;
      final nextDown = down > previous.down ? down : previous.down;
      _flows.remove(entry.key);
      _flows[entry.key] = (app: previous.app, proxy: previous.proxy,
        up: nextUp, down: nextDown);
      final du = nextUp - previous.up;
      final dd = nextDown - previous.down;
      if (du == 0 && dd == 0) continue;
      if (!changed) prune(at);
      changed = true;
      final day = _days.putIfAbsent(dayKey(at), () => {});
      void add(String category, String name) {
        final group = day.putIfAbsent(category, () => {});
        if (!group.containsKey(name) && group.length >= maxCategories) name = '';
        final old = group[name] ?? const Traffic();
        group[name] = Traffic(up: old.up + du, down: old.down + dd);
      }
      add('apps', previous.app);
      add('proxies', previous.proxy);
    }
    return changed;
  }

  Map<String, Traffic> totals(DateTime at, String category, {int days = 30}) {
    if (days < 1 || days > 30) throw ArgumentError.value(days);
    prune(at);
    final local = at.toLocal();
    final cutoff = dayKey(DateTime(local.year, local.month, local.day - days + 1));
    final result = <String, Traffic>{};
    for (final entry in _days.entries) {
      if (entry.key.compareTo(cutoff) < 0) continue;
      for (final row in (entry.value[category] ?? const <String, Traffic>{}).entries) {
        final old = result[row.key] ?? const Traffic();
        result[row.key] = Traffic(up: old.up + row.value.up, down: old.down + row.value.down);
      }
    }
    return Map.fromEntries(result.entries.toList()..sort((a, b) =>
      (b.value.up + b.value.down).compareTo(a.value.up + a.value.down)));
  }

  Map<String, Object> toJson() => {
    for (final day in _days.entries) day.key: {
      for (final group in day.value.entries) group.key: {
        for (final row in group.value.entries) row.key: [row.value.up, row.value.down],
      },
    },
  };

  void restore(Object? raw, DateTime at) {
    if (raw is! Map) return;
    for (final day in raw.entries) {
      if (day.key is! String || DateTime.tryParse(day.key as String) == null || day.value is! Map) continue;
      final groups = <String, Map<String, Traffic>>{};
      for (final category in ['apps', 'proxies']) {
        final value = (day.value as Map)[category];
        if (value is! Map) continue;
        final rows = <String, Traffic>{};
        for (final row in value.entries.take(maxCategories + 1)) {
          final bytes = row.value;
          if (row.key is String && bytes is List && bytes.length == 2 &&
              bytes.every((v) => v is int && v >= 0)) {
            rows[row.key as String] = Traffic(up: bytes[0] as int, down: bytes[1] as int);
          }
        }
        groups[category] = rows;
      }
      _days[day.key as String] = groups;
    }
    prune(at);
  }
}

/// The history is independent of the sidebar lifecycle. It keeps recording
/// while the Windows window is in the tray and survives normal restarts.
class TrafficHistory {
  TrafficHistory({this.persist = true});

  final bool persist;
  final window = RollingTrafficWindow();
  final categories = CategorizedTrafficWindow();
  int _categoryEpoch = 0;
  final revision = ValueNotifier<int>(0);
  Future<void>? _loading;
  Future<void> _writes = Future.value();
  DateTime? _lastSave;
  int generation = 0;
  bool loaded = false;
  bool resetting = false;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    generation++;
    revision.dispose();
  }

  Future<File> _file() async =>
      File(p.join(await appPath.homeDirPath, 'traffic-history-v1.json'));

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      if (!persist) return;
      final file = await _file();
      if (await file.exists()) {
        final raw = jsonDecode(await file.readAsString());
        final now = DateTime.now();
        if (raw is Map && raw['schema'] == 2) {
          window.restore(raw['minutes'], now);
          categories.restore(raw['categories'], now);
        } else {
          window.restore(raw, now);
        }
      }
    } catch (error) {
      commonPrint.log('Traffic history read: ${compactError(error)}',
          logLevel: LogLevel.warning);
    } finally {
      loaded = true;
      if (!_disposed) revision.value++;
    }
  }

  Future<void> record({required int generation, Traffic? all, Traffic? proxy}) async {
    if (_disposed || resetting || generation != this.generation) return;
    await load();
    if (_disposed || resetting || generation != this.generation) return;
    final now = DateTime.now();
    window.record(now, all: all, proxy: proxy);
    revision.value++;
    _scheduleSave(now);
  }

  void _scheduleSave(DateTime now) {
    final last = _lastSave;
    if (last == null || now.difference(last).abs() >= const Duration(minutes: 1)) {
      _lastSave = now;
      unawaited(flush());
    }
  }

  void newCore() {
    _categoryEpoch++;
    categories.newCore();
  }

  Future<void> observeRequest(TrackerInfo item) async {
    final epoch = _categoryEpoch;
    await load();
    if (_disposed || epoch != _categoryEpoch) return;
    final now = DateTime.now();
    if (categories.opened(now, item)) {
      revision.value++;
      _scheduleSave(now);
    }
  }

  Future<void> observeRequestTraffic(Map<String, RequestTraffic> samples) async {
    final epoch = _categoryEpoch;
    await load();
    if (_disposed || epoch != _categoryEpoch) return;
    final now = DateTime.now();
    if (categories.update(now, samples)) {
      revision.value++;
      _scheduleSave(now);
    }
  }

  Future<void> clearHistory() async {
    await load();
    if (_disposed) return;
    window.clear();
    categories.clear();
    revision.value++;
    await flush();
  }

  int beginReset() {
    resetting = true;
    return ++generation;
  }

  void finishReset(int token, {required bool confirmed}) {
    if (_disposed || token != generation) return;
    window.resetBaseline(confirmed: confirmed);
    resetting = false;
    revision.value++;
    unawaited(flush());
  }

  Future<void> flush() {
    if (!persist) return Future<void>.value();
    return _writes = _writes.then((_) async {
      try {
        await load();
        window.prune(DateTime.now());
        final file = await _file();
        categories.prune(DateTime.now());
        await file.writeAsStringAtomically(jsonEncode({
          'schema': 2, 'minutes': window.toJson(), 'categories': categories.toJson(),
        }));
      } catch (error) {
        commonPrint.log('Traffic history save: ${compactError(error)}',
            logLevel: LogLevel.warning);
      }
    });
  }
}

final trafficHistoryProvider = Provider<TrafficHistory>((ref) {
  final history = TrafficHistory();
  ref.onDispose(history.dispose);
  return history;
});
