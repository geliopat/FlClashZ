import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/vpn_speedtest.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/vpn_speedtest.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

class _FixedSettings extends VpnSpeedtestSettingsController {
  _FixedSettings(this.fixed);
  final VpnSpeedtestSettings fixed;

  @override
  VpnSpeedtestSettings build() => fixed;
}

/// A measurement that already finished: the view reads its state only.
class _FixedRun extends VpnSpeedtestController {
  _FixedRun(this.fixed);
  final VpnSpeedtestState fixed;

  @override
  VpnSpeedtestState build() => fixed;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  Future<void> pumpView(
    WidgetTester tester, {
    VpnSpeedtestState? run,
    bool simple = false,
    List<Override> overrides = const [],
  }) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // The inherited settings controller persists edits; keep that write off
    // the real platform channel.
    SharedPreferences.setMockInitialValues({});

    container = ProviderContainer(overrides: [
      vpnSpeedtestSettingsProvider.overrideWith(
        () => _FixedSettings(
          const VpnSpeedtestSettings(
            serverUrl: 'https://speed.example.com',
          ),
        ),
      ),
      // The gate is closed, so Start fails before any client or request is
      // ever created; the widget test stays fully offline.
      vpnSpeedtestDepsProvider.overrideWithValue(
        VpnSpeedtestDeps(
          vpnRunning: () => false,
          checkOutboundIp: () async => const VpnOutboundCheck(),
          createClient: () => throw StateError('no network in widget tests'),
        ),
      ),
      // The results walk the exit-address policy, which walks the profiles.
      profilesProvider.overrideWith(TestProfiles.new),
      // Provider mode is pinned; the hidden tests run the simple client.
      simpleModeProvider.overrideWithValue(simple),
      if (run != null) vpnSpeedtestProvider.overrideWith(() => _FixedRun(run)),
      ...overrides,
    ]);
    addTearDown(container.dispose);
    globalState.container = container;
    container
        .read(viewSizeProvider.notifier)
        .update((_) => const Size(1200, 1000));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: SpeedtestView()),
      ),
    );
    await tester.pump();
  }

  testWidgets('the view renders the run card and the server settings', (
    tester,
  ) async {
    await pumpView(tester);

    expect(find.text('VPN speed test'), findsOne);
    expect(find.text('Ready to run'), findsOne);
    expect(find.widgetWithText(FilledButton, 'Start test'), findsOne);
    // The server section's first rows are on screen without scrolling.
    expect(find.text('Server address'), findsOne);
    // The manual token entry is gone: the token now arrives sealed from
    // the server, so no API token row may remain.
    expect(find.text('API token'), findsNothing);
  });

  testWidgets('starting with a closed VPN shows the localized failure', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Start test'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'The VPN is not running. Start the tunnel and repeat the test.',
      ),
      findsOne,
    );
    // The action flips back to Start once the run has failed.
    expect(find.widgetWithText(FilledButton, 'Start test'), findsOne);
  });

  testWidgets('the finished run reads its numbers and the seen address', (
    tester,
  ) async {
    await pumpView(
      tester,
      run: const VpnSpeedtestState(
        phase: VpnSpeedtestPhase.done,
        downloadMbps: 123.4,
        observedIp: '203.0.113.7',
      ),
    );

    expect(find.text('Download'), findsOne);
    expect(find.text('IP seen by the server'), findsOne);
    expect(find.text('203.0.113.7'), findsOne);
  });

  testWidgets('the hidden exit address leaves the IP row out', (
    tester,
  ) async {
    await pumpView(
      tester,
      run: const VpnSpeedtestState(
        phase: VpnSpeedtestPhase.done,
        downloadMbps: 123.4,
        observedIp: '203.0.113.7',
      ),
      simple: true,
    );

    // The numbers stay; only the address the server saw goes away.
    expect(find.text('Download'), findsOne);
    expect(find.text('IP seen by the server'), findsNothing);
    expect(find.text('203.0.113.7'), findsNothing);
  });

  testWidgets('the server address edit reaches the settings provider', (
    tester,
  ) async {
    await pumpView(tester);

    await tester.tap(find.text('Server address'));
    await tester.pumpAndSettle();
    // The input dialog is open with a single field; replace the URL.
    await tester.enterText(
      find.byType(TextFormField),
      'https://new.example.com',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Submit'));
    await tester.pumpAndSettle();

    expect(
      container.read(vpnSpeedtestSettingsProvider).serverUrl,
      'https://new.example.com',
    );
  });
}
