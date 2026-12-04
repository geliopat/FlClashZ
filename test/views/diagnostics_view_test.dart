import 'package:fl_clash/providers/app_diagnostics.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/title_tabs.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:fl_clash/views/zapret.dart';
import 'package:fl_clash/providers/zapret.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/idle_zapret.dart';
import '../helpers/test_app.dart';

class _SeededDiagnostics extends AppDiagnosticsController {
  @override
  AppDiagnosticsState build() => AppDiagnosticsState(
    observedAt: DateTime(2026, 1, 1, 12),
    results: const {'Network': 'ok'},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('diagnostics has direct toolbar actions and ordered controls above results', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    // Tall enough that both sections are laid out, so section order can be
    // compared in one scroll position instead of across scrolls.
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        zapretControllerProvider.overrideWith(IdleZapret.new),
        appDiagnosticsProvider.overrideWith(_SeededDiagnostics.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          locale: const Locale('en'),
          theme: ThemeData(platform: TargetPlatform.windows),
          child: const DiagnosticsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PageTitleTabs), findsNothing);

    // Only the shared diagnostics actions stay in the toolbar, in this order.
    final toolbarLabels = [
      'Run diagnostics',
      'Copy report',
      'Open logs folder',
    ];
    final toolbarRects = [
      for (final label in toolbarLabels)
        tester.getRect(find.byTooltip(label)),
    ];
    expect(toolbarRects, hasLength(3));
    for (var index = 1; index < toolbarRects.length; index++) {
      expect(toolbarRects[index].top, closeTo(toolbarRects.first.top, 2));
      expect(
        toolbarRects[index].left,
        greaterThan(toolbarRects[index - 1].left),
      );
    }
    expect(
      toolbarRects.last.right,
      lessThanOrEqualTo(
        tester.view.physicalSize.width / tester.view.devicePixelRatio,
      ),
    );

    final results = tester.getTopLeft(find.text('Results'));
    expect(results.dy, greaterThan(toolbarRects.first.bottom));

    // The service controls are full rows in the list above the results, not
    // compact toolbar icons, and they keep one label per control.
    final listControls = [
      'Watchdog Mihomo',
      'Watchdog Zapret',
      'Reinstall Helper',
      'Save diagnostic report',
    ];
    for (final control in listControls) {
      expect(find.text(control), findsOneWidget);
      expect(tester.getTopLeft(find.text(control)).dy, lessThan(results.dy));
      expect(find.byTooltip(control), findsNothing);
    }

    // The retired duplicate rows are gone: the log folder and the report copy
    // exist only once, in the toolbar.
    expect(find.text('Application journal'), findsNothing);
    expect(find.text('Copy report'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'the main Zapret page owns its settings and places autostart after Restart',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          zapretControllerProvider.overrideWith(_RunningZapret.new),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            locale: const Locale('en'),
            theme: ThemeData(platform: TargetPlatform.windows),
            child: const ZapretView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Restart Zapret'), findsOneWidget);
      expect(find.text('Start Zapret with Mihomo'), findsOneWidget);
      expect(find.text('Excluded IPs and subnets'), findsOneWidget);
      expect(find.text('Excluded domains'), findsOneWidget);
      expect(find.text('Zapret lists'), findsOneWidget);

      final restart = tester.getTopLeft(find.text('Restart Zapret'));
      final autostart = tester.getTopLeft(find.text('Start Zapret with Mihomo'));
      expect(autostart.dy, greaterThan(restart.dy));
      expect(tester.takeException(), isNull);
    },
  );
}

class _RunningZapret extends ZapretController {
  @override
  ZapretState build() => const ZapretState(available: true, running: true);

  @override
  Future<void> refresh() async {}
}
