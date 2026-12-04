import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/zapret_diagnostics.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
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

void main() {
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
      zapretControllerProvider.overrideWith(_QuietZapret.new),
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
}
