import 'package:fl_clash/providers/app_diagnostics.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/title_tabs.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/list.dart';
import 'package:fl_clash/ui/switch.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:fl_clash/views/zapret.dart';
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
    results: const {
      'Network': DiagnosticResult(DiagnosticTone.pass, 'Passed', '1.2.3'),
      'Helper / IPC': DiagnosticResult(DiagnosticTone.fail, 'Check failed'),
      'TUN': DiagnosticResult(DiagnosticTone.info, 'Not requested / VPN off'),
    },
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
      'Auto-restart Mihomo',
      'Auto-restart Zapret',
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

  testWidgets('result rows show a fitting mark instead of the status word', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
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

    // The word each check would have printed is replaced by a mark of its
    // tone; the data that travelled with the word stays as the row's subtitle.
    expect(find.text('Passed'), findsNothing);
    expect(find.text('Check failed'), findsNothing);
    expect(find.text('1.2.3'), findsOneWidget);

    final rows = tester.widgetList<ListItem>(find.byType(ListItem)).toList();
    ListItem? rowNamed(String name) {
      for (final row in rows) {
        final title = row.title;
        if (title is Text && title.data == name) return row;
      }
      return null;
    }

    GlyphIcon? markOf(String name) {
      final row = rowNamed(name);
      if (row == null) return null;
      final leading = row.leading;
      if (leading is! Tooltip) return null;
      final child = leading.child;
      if (child is! GlyphIcon) return null;
      return child;
    }

    expect(markOf('Network')?.glyph, AppGlyphs.check);
    expect(markOf('Helper / IPC')?.glyph, AppGlyphs.error);
    expect(markOf('TUN')?.glyph, AppGlyphs.info);

    // The marks are not painted with one shared ink: a pass, a failure and an
    // informational row have to be told apart by colour as well as by shape.
    final passing = markOf('Network')!.color!;
    final failing = markOf('Helper / IPC')!.color!;
    final informational = markOf('TUN')!.color!;
    expect(passing == failing, isFalse);
    expect(failing == informational, isFalse);
    expect(passing == informational, isFalse);

    // The meaning stays reachable for anyone who cannot read the shape.
    expect(find.byTooltip('Check failed'), findsOneWidget);
    expect(find.byTooltip('Passed'), findsOneWidget);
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
          // The full client shape under test, pinned explicitly: the
          // settings sections the simple client drops are part of what
          // this case asserts.
          simpleModeProvider.overrideWithValue(false),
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

  testWidgets('watchdog state rows carry the shared switch on the right', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'mihomo.watchdog': false});
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [zapretControllerProvider.overrideWith(IdleZapret.new)],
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

    Finder rowOf(String name) => find
        .ancestor(of: find.text(name), matching: find.byType(ListItem))
        .first;
    Finder switchOf(String name) => find.descendant(
      of: rowOf(name),
      matching: find.byType(CommonSwitch),
    );

    // The state lives in a switch on the right of the row, as on every other
    // state row in the app, and no longer in a leading glyph that only a tap
    // would have explained.
    for (final name in ['Auto-restart Mihomo', 'Auto-restart Zapret']) {
      expect(rowOf(name), findsOneWidget);
      expect(switchOf(name), findsOneWidget, reason: '$name carries no switch');
      final control = tester.widget<CommonSwitch>(switchOf(name));
      expect(control.onChanged, isNotNull, reason: '$name switch is dead');
      // The switch stands where the row ends, not among the row's labels.
      expect(
        tester.getTopLeft(switchOf(name)).dx,
        greaterThan(tester.getTopLeft(find.text(name)).dx),
      );
    }

    // The Mihomo switch writes the preference it stands for.
    expect(container.read(mihomoWatchdogProvider), isFalse);
    await tester.tap(switchOf('Auto-restart Mihomo'));
    await tester.pumpAndSettle();
    expect(container.read(mihomoWatchdogProvider), isTrue);

    expect(tester.takeException(), isNull);
  });
}

class _RunningZapret extends ZapretController {
  @override
  ZapretState build() => const ZapretState(available: true, running: true);

  @override
  Future<void> refresh() async {}
}
