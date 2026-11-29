import 'package:fl_clash/models/profile_resource_refresh.dart';
import 'package:test/test.dart';

void main() {
  test('selection checks resources once even without a subscription request', () {
    final plan = ProfileResourceRefreshPlan();
    plan.accept(1, null);
    final work = plan.workFor(1)!;
    work.add('geoip');
    plan.finish(1, work);
    plan.accept(1, null);
    expect(plan.workFor(1), isNull);
    plan.accept(2, null);
    expect(plan.workFor(1), isNull);
    expect(plan.workFor(2), isEmpty);
    plan.accept(1, null);
    expect(plan.workFor(1), isEmpty);
  });

  test('every accepted subscription revision checks resources even for identical YAML', () {
    final plan = ProfileResourceRefreshPlan();
    plan.accept(1, null);
    plan.finish(1, plan.workFor(1)!);
    plan.request(1);
    final revision = plan.revisionOf(1);
    expect(plan.workFor(1), isNull);
    plan.accept(1, revision);
    expect(plan.workFor(1), isEmpty);
    plan.finish(1, plan.workFor(1)!);
    plan.request(1);
    expect(plan.revisionOf(1), isNot(revision));
    plan.accept(1, plan.revisionOf(1));
    expect(plan.workFor(1), isEmpty);
  });

  test('an old apply cannot consume a newer subscription refresh', () {
    final plan = ProfileResourceRefreshPlan();
    plan.accept(1, null);
    final old = plan.workFor(1)!;
    plan.request(1);
    final first = plan.revisionOf(1);
    plan.request(1);
    final second = plan.revisionOf(1);
    plan.accept(1, first);
    expect(plan.workFor(1), isNull);
    expect(plan.revisionOf(1), second);
    plan.accept(1, second);
    plan.finish(1, old);
    expect(plan.workFor(1), isEmpty);
  });

  test('reconnect starts a fresh pass and retains pending subscription revision', () {
    final plan = ProfileResourceRefreshPlan();
    plan.accept(1, null);
    plan.request(1);
    final revision = plan.revisionOf(1);
    plan.resetApplied();
    expect(plan.workFor(1), isNull);
    expect(plan.revisionOf(1), revision);
    plan.accept(1, revision);
    expect(plan.workFor(1), isEmpty);
    plan.remove(1);
    expect(plan.workFor(1), isNull);
    expect(plan.revisionOf(1), isNull);
  });

  test('same profile with changed applied config discards partial credits', () {
    final plan = ProfileResourceRefreshPlan();
    plan.accept(1, null, configDigest: 'old');
    final old = plan.workFor(1)!;
    old.add('geoip');
    plan.accept(1, null, configDigest: 'new');
    final current = plan.workFor(1)!;
    expect(current, isEmpty);
    expect(current, isNot(same(old)));
    plan.finish(1, old);
    expect(plan.workFor(1), same(current));
    plan.finish(1, current);
    plan.accept(1, null, configDigest: 'new');
    expect(plan.workFor(1), isNull);
  });

  test('admitting a superseded selection still invalidates previous selection', () {
    final plan = ProfileResourceRefreshPlan();
    plan.accept(1, null, configDigest: 'one');
    plan.finish(1, plan.workFor(1)!);
    plan.request(2);
    final revision = plan.revisionOf(2);
    plan.accept(2, null, configDigest: 'two-old');
    expect(plan.workFor(1), isNull);
    expect(plan.workFor(2), isNull);
    expect(plan.revisionOf(2), revision);
    plan.accept(1, null, configDigest: 'one');
    expect(plan.workFor(1), isEmpty);
    plan.accept(2, revision, configDigest: 'two-new');
    expect(plan.workFor(2), isEmpty);
  });

  test('partial success survives retry and manual update starts a fresh pass', () {
    final plan = ProfileResourceRefreshPlan();
    plan.accept(1, null);
    final work = plan.workFor(1)!;
    work.add('geoip');
    plan.accept(1, null);
    expect(plan.workFor(1), same(work));
    expect(plan.refreshNow(2), isFalse);
    expect(plan.refreshNow(1), isTrue);
    plan.finish(1, work);
    expect(plan.workFor(1), isEmpty);
  });
}
