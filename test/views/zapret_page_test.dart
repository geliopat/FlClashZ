import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/zapret_diagnostics.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/list.dart';
import 'package:fl_clash/ui/switch.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart';
import 'package:fl_clash/views/dashboard/widgets/zapret_diagnostics.dart';
import 'package:fl_clash/views/zapret.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/idle_zapret.dart';
import '../helpers/test_app.dart';

/// A Zapret service that never reaches for the Helper: the standalone page
/// loads its settings sections on first paint, which asks the controller to
/// refresh.
class _QuietZapret extends IdleZapret {
  @override
  Future<void> refresh() async {}
}

/// Reports a finished probe for every monitored target and counts the times
/// the dashboard card asks for a new measurement.
class _MeasuredProbes extends ZapretDiagnosticsController {
  final requested = <int>[];

  @override
  ZapretDiagnosticsState build() => ZapretDiagnosticsState({
    for (final target in ZapretProbeTarget.values)
      target: ZapretProbeResult(
        status: ZapretProbeStatus.operational,
        latencyMs: 120,
        httpStatus: 204,
        accepted: true,
      ),
  });

  @override
  Future<void> refresh() async {
    requested.add(1);
  }
}

/// A running service with the engineering details the simple client drops.
class _RunningZapret extends IdleZapret {
  @override
  ZapretState build() => const ZapretState(
        available: true,
        running: true,
        activeEngine: 'winws',
        pid: 4242,
        winDivertFilters: ['filter-a'],
        processingLists: ['list-a'],
        error: 'boom',
      );

  @override
  Future<void> refresh() async {}
}

/// A Zapret service that is available but stopped, records the enable flips
/// instead of reaching for the Helper, and never refreshes.
class _SwitchableZapret extends IdleZapret {
  final enabled = <bool>[];

  @override
  ZapretState build() => const ZapretState(available: true);

  @override
  Future<void> setEnabled(bool enable, {String reason = 'manual'}) async {
    enabled.add(enable);
  }

  @override
  Future<void> refresh() async {}
}

void main() {
  testWidgets('the Zapret status row carries the shared switch on the right', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final controller = _SwitchableZapret();
    final container = ProviderContainer(overrides: [
      zapretControllerProvider.overrideWith(() => controller),
      zapretDiagnosticsProvider.overrideWith(_MeasuredProbes.new),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          locale: const Locale('en'),
          child: const ZapretView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The fork-state row shows the engine state in its subtitle and flips
    // it with the shared switch on the right, not with a bare tap whose
    // state is only a leading glyph.
    final row = find
        .ancestor(of: find.text('Zapret'), matching: find.byType(ListItem))
        .first;
    expect(row, findsOneWidget);
    final switchFinder = find.descendant(
      of: row,
      matching: find.byType(CommonSwitch),
    );
    expect(switchFinder, findsOneWidget);
    expect(tester.widget<CommonSwitch>(switchFinder).value, isFalse);
    expect(tester.widget<CommonSwitch>(switchFinder).onChanged, isNotNull);

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();
    expect(controller.enabled, [true]);
  });

  testWidgets('the standalone Zapret page does not repeat the probe rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(overrides: [
      zapretControllerProvider.overrideWith(_QuietZapret.new),
      zapretDiagnosticsProvider.overrideWith(_MeasuredProbes.new),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ZapretView()),
      ),
    );
    await tester.pumpAndSettle();

    // Positive control: the page itself still renders its own service
    // controls, so the empty results below are not a rendering failure.
    expect(find.text('Refresh status'), findsAtLeastNWidgets(1));
    expect(find.text('Strategy auto-tuning'), findsAtLeastNWidgets(1));

    // The duplicated network-check section is gone even though the probe
    // provider holds fresh measurements: no section title, no probe rows,
    // no dashboard probe card.
    expect(find.text('Network checks'), findsNothing);
    for (final target in ZapretProbeTarget.values) {
      expect(find.text(target.label), findsNothing);
    }
    expect(find.byType(ZapretDiagnosticsCard), findsNothing);
  });

  testWidgets('the dashboard keeps every probe row and its Check now action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(overrides: [
      // The probe rows and the check action belong to the running service.
      zapretControllerProvider.overrideWith(_RunningZapret.new),
      zapretDiagnosticsProvider.overrideWith(_MeasuredProbes.new),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;
    final probes = container.read(zapretDiagnosticsProvider.notifier)
        as _MeasuredProbes;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SizedBox(
          width: 560,
          height: 420,
          child: TestApp(child: ZapretDiagnosticsCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Zapret status'), findsOneWidget);
    for (final target in ZapretProbeTarget.values) {
      expect(find.text(target.label), findsOneWidget);
    }

    final checkNow = find.byWidgetPredicate(
      (widget) =>
          widget is DashboardIconButton &&
          widget.tooltip == 'Check now' &&
          widget.glyph == AppGlyphs.latency,
    );
    expect(checkNow, findsOneWidget);

    await tester.tap(checkNow);
    await tester.pumpAndSettle();
    expect(probes.requested, hasLength(1));
  });

  testWidgets('the dashboard card offers to turn zapret on while it is off', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(overrides: [
      zapretControllerProvider.overrideWith(_SwitchableZapret.new),
      zapretDiagnosticsProvider.overrideWith(_MeasuredProbes.new),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SizedBox(
          width: 560,
          height: 420,
          child: TestApp(child: ZapretDiagnosticsCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The offer replaces the whole measurement body: no probe rows, no
    // strategy pane, no header actions.
    expect(find.text('Zapret is off — turn it on'), findsOneWidget);
    for (final target in ZapretProbeTarget.values) {
      expect(find.text(target.label), findsNothing);
    }
    expect(find.text('Active strategy'), findsNothing);
    expect(find.text('Check now'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the simple Zapret page keeps the core controls only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(overrides: [
      zapretControllerProvider.overrideWith(_QuietZapret.new),
      zapretDiagnosticsProvider.overrideWith(_MeasuredProbes.new),
      // The simple client shape under test, pinned explicitly.
      simpleModeProvider.overrideWithValue(true),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ZapretView()),
      ),
    );
    await tester.pumpAndSettle();

    // The controls the minimal user needs stay: the switch, start with
    // Mihomo, the strategy sheet, the refresh action and the auto-tuning
    // start row.
    for (final kept in [
      'Zapret',
      'Start Zapret with Mihomo',
      'Strategy',
      'Refresh status',
      'Strategy auto-tuning',
      'Start auto-tuning',
    ]) {
      expect(find.text(kept), findsWidgets, reason: kept);
    }

    // The engineering extras leave the page: the QUIC override, the
    // protection and lists sections, and the tuning history and knobs.
    for (final hidden in [
      'Force TCP instead of QUIC',
      'Mihomo connection protection',
      'Zapret lists',
      'Auto-tuning history',
      'Automatic fallback strategy',
      'Auto-tune when no confirmed results exist',
      'Repeat auto-tuning on failure',
      'Auto-tuning mode',
    ]) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the simple Zapret page hides the running engine details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(overrides: [
      zapretControllerProvider.overrideWith(_RunningZapret.new),
      zapretDiagnosticsProvider.overrideWith(_MeasuredProbes.new),
      simpleModeProvider.overrideWithValue(true),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ZapretView()),
      ),
    );
    await tester.pumpAndSettle();

    // The restart row and the error row stay — they are part of the core
    // controls the minimal user keeps even while the service runs.
    expect(find.text('Restart Zapret'), findsOneWidget);
    expect(find.text('Helper error'), findsOneWidget);
    expect(find.text('boom'), findsOneWidget);

    // The process, filter and list details the running service reports
    // leave the simple page.
    for (final hidden in [
      'Engine and process',
      'WinDivert filters',
      'Traffic processing lists',
    ]) {
      expect(find.text(hidden), findsNothing, reason: hidden);
    }
    expect(tester.takeException(), isNull);
  });
}
