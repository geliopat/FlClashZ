import 'package:fl_clash/common/traffic_history.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 11, 26, 12);
  test('disposal rejects a sample awaiting initialization without notifying', () async {
    final history = TrafficHistory(persist: false);
    final pending = history.record(generation: history.generation,
      all: const Traffic(up: 1, down: 2));
    history.dispose();
    await expectLater(pending, completes);
    await expectLater(history.record(generation: history.generation,
      all: const Traffic(up: 1, down: 2)), completes);
    history.dispose();
  });
  test('independent counters, resets, rolling expiration and restore', () {
    final history = RollingTrafficWindow();
    history.resetBaseline();
    history.record(start, all: const Traffic(up: 100, down: 400),
        proxy: const Traffic(up: 60, down: 200));
    history.record(start.add(const Duration(seconds: 5)),
        all: const Traffic(up: 150, down: 700),
        proxy: const Traffic(up: 80, down: 300));
    expect(history.total(start, onlyProxy: false), const Traffic(up: 150, down: 700));
    expect(history.total(start, onlyProxy: true), const Traffic(up: 80, down: 300));

    history.resetBaseline();
    final later = start.add(const Duration(hours: 1));
    history.record(later, all: const Traffic(up: 20, down: 40));
    final restored = RollingTrafficWindow()..restore(history.toJson(), later);
    expect(restored.total(later, onlyProxy: false), const Traffic(up: 170, down: 740));
    expect(restored.total(start.add(const Duration(hours: 24)), onlyProxy: false),
        const Traffic(up: 20, down: 40));
  });

  test('an expired minute is removed even without new traffic', () {
    final history = RollingTrafficWindow()..resetBaseline();
    history.record(start, all: const Traffic(up: 10, down: 30));
    expect(history.total(start.add(const Duration(hours: 24)), onlyProxy: false), const Traffic());
  });

  test('unconfirmed reset must not count the previous session twice', () {
    final history = RollingTrafficWindow()..resetBaseline();
    history.record(start, all: const Traffic(up: 500, down: 900));
    history.resetBaseline(confirmed: false);
    history.record(start, all: const Traffic(up: 500, down: 900));
    history.record(start, all: const Traffic(up: 510, down: 920));
    expect(history.total(start, onlyProxy: false),
        const Traffic(up: 510, down: 920));
  });

  test('extended retention preserves 24h semantics and 7/30 day totals', () {
    final history = RollingTrafficWindow()..resetBaseline();
    history.record(start, all: const Traffic(up: 10, down: 20),
        proxy: const Traffic(up: 4, down: 8));
    final later = start.add(const Duration(days: 8));
    history.record(later, all: const Traffic(up: 30, down: 60),
        proxy: const Traffic(up: 10, down: 20));
    expect(history.total(later, onlyProxy: false, days: 1), const Traffic(up: 20, down: 40));
    expect(history.total(later, onlyProxy: false, days: 7), const Traffic(up: 20, down: 40));
    expect(history.total(later, onlyProxy: false, days: 30), const Traffic(up: 30, down: 60));
    final restored = RollingTrafficWindow()..restore(history.toJson(), later);
    expect(restored.daily(later).length, 2);
    expect(restored.total(later, onlyProxy: true, days: 30), const Traffic(up: 10, down: 20));
    expect(restored.total(start.add(const Duration(days: 30)), onlyProxy: false, days: 30),
        const Traffic(up: 20, down: 40));
  });

  test('clearing history retains the cumulative baseline', () {
    final history = RollingTrafficWindow()..resetBaseline();
    history.record(start, all: const Traffic(up: 100, down: 200));
    history.clear();
    history.record(start, all: const Traffic(up: 101, down: 203));
    expect(history.total(start, onlyProxy: false), const Traffic(up: 1, down: 3));
  });

  test('category totals accumulate deltas, survive restore and reject duplicates', () {
    final window = CategorizedTrafficWindow();
    final item = TrackerInfo(id: 'flow', start: start,
      metadata: const Metadata(process: 'app.exe'), chains: const ['server', 'group'],
      rule: '', rulePayload: '');
    window.opened(start, item);
    window.update(start, {'flow': (upload: 10, download: 20)});
    window.update(start, {'flow': (upload: 10, download: 20)});
    window.update(start, {'flow': (upload: 5, download: 10)});
    window.update(start, {'flow': (upload: 15, download: 30)});
    expect(window.totals(start, 'apps')['app.exe'], const Traffic(up: 15, down: 30));
    expect(window.totals(start, 'proxies')['server'], const Traffic(up: 15, down: 30));
    expect(window.totals(start, 'proxies').containsKey('group'), isFalse);
    final restored = CategorizedTrafficWindow()..restore(window.toJson(), start);
    expect(restored.totals(start, 'apps'), window.totals(start, 'apps'));
    window.clear();
    window.update(start, {'flow': (upload: 17, download: 33)});
    expect(window.totals(start, 'apps')['app.exe'], const Traffic(up: 2, down: 3));
    window.newCore();
    window.update(start, {'flow': (upload: 99, download: 99)});
    expect(window.totals(start, 'apps')['app.exe'], const Traffic(up: 2, down: 3));
  });

  test('first sample after reconnect establishes a baseline', () {
    final history = RollingTrafficWindow();
    history.record(start, all: const Traffic(up: 500, down: 900));
    history.record(start, all: const Traffic(up: 510, down: 920));
    expect(history.total(start, onlyProxy: false), const Traffic(up: 10, down: 20));
  });
}
