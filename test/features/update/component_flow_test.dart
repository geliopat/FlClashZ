import 'dart:async';

import 'package:fl_clash/features/update/component_flow.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
            if (core != null) core,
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
}
