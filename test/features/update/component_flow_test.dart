import 'dart:async';

import 'package:fl_clash/features/update/component_flow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('manual check joins automatic check and upgrades feedback', () async {
    final gate = ComponentUpdateGate();
    final held = Completer<bool>();
    var calls = 0;
    Future<bool> check() {
      calls++;
      return held.future;
    }
    final automatic = gate.run(check);
    expect(gate.manual, isFalse);
    final manual = gate.run(check, manual: true);
    expect(manual, same(automatic));
    expect(gate.manual, isTrue);
    expect(calls, 1);
    held.complete(true);
    expect(await automatic, isTrue);
    expect(await manual, isTrue);
    expect(gate.manual, isFalse);
    expect(await gate.run(() async { calls++; return false; }), isFalse);
    expect(calls, 2);
  });

  test('the gate owns synchronous reentry before the first await', () async {
    final gate = ComponentUpdateGate();
    late Future<bool> joined;
    final first = gate.run(() {
      joined = gate.run(() async => throw StateError('duplicate'), manual: true);
      expect(gate.manual, isTrue);
      return Future.value(true);
    });
    expect(joined, same(first));
    expect(await first, isTrue);
  });

  test('failed operation releases the gate for a later retry', () async {
    final gate = ComponentUpdateGate();
    final failure = StateError('check failed');
    await expectLater(gate.run(() async => throw failure, manual: true),
      throwsA(same(failure)));
    expect(gate.manual, isFalse);
    expect(await gate.run(() async => true), isTrue);
  });

  test('independent check distinguishes no offer from failure', () async {
    final error = StateError('unavailable');
    final results = await Future.wait([
      checkComponent<String>(() async => 'client'),
      checkComponent<String>(() async => throw error),
      checkComponent<String>(() async => null),
    ]);
    expect(results[0].offer, 'client');
    expect(results[0].error, isNull);
    expect(results[1].offer, isNull);
    expect(results[1].error, same(error));
    expect(results[2].offer, isNull);
    expect(results[2].error, isNull);
  });

  for (final client in <String?>[null, 'client']) {
    for (final core in <String?>[null, 'core']) {
      for (final outcome in CoreUpdateOutcome.values) {
        test('approved components: client=$client core=$core outcome=$outcome', () async {
          final calls = <String>[];
          await installApprovedComponents(client: client, core: core,
            current: () => true,
            installCore: (value) async { calls.add(value); return outcome; },
            installClient: (value) async { calls.add(value); });
          expect(calls, [
            ?core,
            if (client != null && (core == null || outcome != CoreUpdateOutcome.cancelled)) client,
          ]);
        });
      }
    }
  }

  test('waits for core completion, and rechecks source before installer', () async {
    var current = true;
    final held = Completer<CoreUpdateOutcome>();
    final calls = <String>[];
    final operation = installApprovedComponents(client: 'client', core: 'core',
      current: () => current,
      installCore: (value) { calls.add(value); return held.future; },
      installClient: (value) async { calls.add(value); });
    expect(calls, ['core']);
    current = false;
    held.complete(CoreUpdateOutcome.applied);
    await operation;
    expect(calls, ['core']);
  });

  test('invalidated approval starts neither component', () async {
    await installApprovedComponents(client: 'client', core: 'core',
      current: () => false,
      installCore: (_) async => throw StateError('unexpected core'),
      installClient: (_) async => throw StateError('unexpected client'));
  });

  group('preferClientUpdate', () {
    test('a client offer supersedes the core offer', () {
      final offers = preferClientUpdate(client: 'client', core: 'core');
      expect(offers.client, 'client');
      expect(offers.core, isNull);
    });

    test('a lone client offer passes through', () {
      final offers = preferClientUpdate(client: 'client', core: null);
      expect(offers.client, 'client');
      expect(offers.core, isNull);
    });

    test('a lone core offer passes through', () {
      final offers = preferClientUpdate(client: null, core: 'core');
      expect(offers.client, isNull);
      expect(offers.core, 'core');
    });

    test('no offers stay absent', () {
      final offers = preferClientUpdate(client: null, core: null);
      expect(offers.client, isNull);
      expect(offers.core, isNull);
    });

    test('the superseded core is never activated when the client updates',
        () async {
      final offers = preferClientUpdate(client: 'client', core: 'core');
      final calls = <String>[];
      await installApprovedComponents(client: offers.client, core: offers.core,
        current: () => true,
        installCore: (value) async {
          calls.add(value);
          return CoreUpdateOutcome.applied;
        },
        installClient: (value) async { calls.add(value); });
      expect(calls, ['client']);
    });
  });
}
