import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/vpn_speedtest.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/dashboard/widgets/vpn_speedtest.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/misc.dart' show Override;

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

/// A measurement that never touches the network: the card drives the very
/// provider the tools page uses, so the tests swap the controller and count
/// the actions the card asks for.
class _CountingSpeedtest extends VpnSpeedtestController {
  _CountingSpeedtest(this._initial);

  final VpnSpeedtestState _initial;
  var starts = 0;
  var stops = 0;

  @override
  VpnSpeedtestState build() => _initial;

  @override
  Future<void> start() async => starts++;

  @override
  void stop() => stops++;
}

Future<(ProviderContainer, _CountingSpeedtest)> pumpCard(
  WidgetTester tester,
  VpnSpeedtestState state, {
  bool simple = false,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(900, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final fake = _CountingSpeedtest(state);
  final container = ProviderContainer(overrides: [
    vpnSpeedtestProvider.overrideWith(() => fake),
    // The card now reads the exit-address policy, which walks the profiles.
    profilesProvider.overrideWith(TestProfiles.new),
    // Provider mode is pinned; the hidden tests run the simple client.
    simpleModeProvider.overrideWithValue(simple),
    ...overrides,
  ]);
  addTearDown(container.dispose);
  globalState.container = container;

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const SizedBox(
        width: 560,
        height: 500,
        child: TestApp(child: VpnSpeedtestCard()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (container, fake);
}

void main() {
  testWidgets('the idle card offers the single start action', (tester) async {
    final (_, fake) = await pumpCard(tester, const VpnSpeedtestState());

    expect(find.text('VPN speed test'), findsOneWidget);
    expect(find.text('Ready to run'), findsOneWidget);
    expect(find.text('Start test'), findsOneWidget);
    // The settings button carries the full page one tap away.
    expect(find.byTooltip('Test settings'), findsOneWidget);

    await tester.tap(find.text('Start test'));
    await tester.pumpAndSettle();
    expect(fake.starts, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a busy card reads the phase and cancels on demand', (
    tester,
  ) async {
    final (_, fake) = await pumpCard(
      tester,
      const VpnSpeedtestState(
        phase: VpnSpeedtestPhase.download,
        busy: true,
        liveMbps: 42,
        transferredBytes: 50 * 1024 * 1024,
        plannedBytes: 100 * 1024 * 1024,
      ),
    );

    expect(find.text('Downloading...'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(fake.stops, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a finished run reads its numbers and offers a repeat', (
    tester,
  ) async {
    final (_, fake) = await pumpCard(
      tester,
      const VpnSpeedtestState(
        phase: VpnSpeedtestPhase.done,
        downloadMbps: 123.4,
        uploadMbps: 45.6,
        ping: VpnPingStats(
          minMs: 10,
          avgMs: 12.5,
          maxMs: 15,
          jitterMs: 1.25,
          samples: 10,
        ),
        observedIp: '203.0.113.7',
      ),
    );

    expect(find.text('Download'), findsOneWidget);
    expect(find.text('Upload'), findsOneWidget);
    expect(find.text('12.5 ms'), findsOneWidget);
    expect(find.text('1.3 ms'), findsOneWidget);
    expect(find.text('203.0.113.7'), findsOneWidget);

    await tester.tap(find.text('Run again'));
    await tester.pumpAndSettle();
    expect(fake.starts, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the hidden exit address leaves the IP row out', (
    tester,
  ) async {
    await pumpCard(
      tester,
      const VpnSpeedtestState(
        phase: VpnSpeedtestPhase.done,
        downloadMbps: 123.4,
        uploadMbps: 45.6,
        observedIp: '203.0.113.7',
      ),
      simple: true,
    );

    // The numbers stay; only the address the server saw goes away.
    expect(find.text('Download'), findsOneWidget);
    expect(find.text('Upload'), findsOneWidget);
    expect(find.text('IP seen by the server'), findsNothing);
    expect(find.text('203.0.113.7'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed run keeps its sentence under the card body', (
    tester,
  ) async {
    await pumpCard(
      tester,
      const VpnSpeedtestState(
        phase: VpnSpeedtestPhase.failed,
        failure: VpnSpeedtestFailure.vpnOff,
      ),
    );

    expect(
      find.text(
        'The VPN is not running. Start the tunnel and repeat the test.',
      ),
      findsOneWidget,
    );
    // With no numbers yet the card still offers to run the test.
    expect(find.text('Start test'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}