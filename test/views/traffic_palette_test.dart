import 'package:fl_clash/common/traffic_history.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/scaffold.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/network_palette.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:fl_clash/views/dashboard/widgets/traffic.dart';
import 'package:fl_clash/views/traffic_statistics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/glyph_finders.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('traffic history clears only from the toolbar after confirmation',
      (tester) async {
    final history = TrafficHistory(persist: false);
    final container = ProviderContainer(overrides: [
      profilesProvider.overrideWith(TestProfiles.new),
      trafficHistoryProvider.overrideWithValue(history),
    ]);
    addTearDown(container.dispose);
    addTearDown(history.dispose);
    globalState.container = container;
    await history.load();
    final now = DateTime.now();
    history.window.resetBaseline();
    history.window.record(now, all: const Traffic(up: 100, down: 200));
    expect(history.window.daily(now), isNotEmpty);
    final session = container.read(totalTrafficProvider);
    const size = Size(1400, 1000);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    container.read(viewSizeProvider.notifier).value = size;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: TrafficStatisticsView(onBack: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Clear history'), findsNothing);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    final clear = find.byTooltip('Clear history');
    expect(clear, findsOneWidget);
    expect(find.text('Clear history'), findsNothing);
    expect(find.ancestor(
      of: clear, matching: find.byType(AppBarActionButton),
    ), findsOneWidget);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.text('Clear traffic history?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(history.window.daily(now), isNotEmpty);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(history.window.daily(now), isEmpty);
    expect(container.read(totalTrafficProvider), session);
    expect(find.text('Export CSV'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('traffic colours resolve inside their painted card and block',
      (tester) async {
    final history = TrafficHistory(persist: false);
    final container = ProviderContainer(overrides: [
      profilesProvider.overrideWith(TestProfiles.new),
      trafficHistoryProvider.overrideWithValue(history),
    ]);
    addTearDown(container.dispose);
    addTearDown(history.dispose);
    globalState.container = container;
    await history.load();
    const size = Size(1400, 1000);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    container.read(viewSizeProvider.notifier).value = size;

    const backdrop = Color(0xFF222124);
    final appearance = decodeMaterialAppearance({
      'card': {'effect': 'mica', 'opacity': 1.0, 'tint': 0.0},
    });
    final theme = ThemeData(
      colorScheme: const ColorScheme.light().copyWith(
        surfaceBright: Colors.white,
        surfaceContainer: Colors.white,
        surfaceContainerHigh: Colors.white,
        surfaceContainerHighest: Colors.white,
      ),
      extensions: [MaterialAppearanceTheme(appearance)],
    );

    Future<void> mount(Widget page) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            theme: theme,
            child: PaneBackdropEstimate(color: backdrop, child: page),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    Future<void> clear() async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }

    await mount(const Scaffold(body: Center(
      child: SizedBox(width: 440, child: DashboardDensityScope(
        density: DashboardDensity.standard, scale: 1,
        child: SpeedCard(direction: TrafficDirection.download),
      )),
    )));
    final desktop = find.byGlyph(AppGlyphs.arrowDown);
    expect(desktop, findsOneWidget);
    final desktopContext = tester.element(desktop);
    final card = PaneBackdropEstimate.maybeOf(desktopContext)!;
    expect(card, isNot(backdrop));
    expect(tester.widget<GlyphIcon>(desktop).color,
        NetworkTone.download.on(card));
    await clear();

    await mount(const Scaffold(body: Center(
      child: SizedBox(width: 440, child: DashboardDensityScope(
        density: DashboardDensity.mobile, scale: 1,
        child: NetworkSpeedCard(),
      )),
    )));
    for (final direction in TrafficDirection.values) {
      final glyph = find.byGlyph(direction.glyph);
      expect(glyph, findsOneWidget);
      final context = tester.element(glyph);
      final fill = DashboardColors.of(context).tone;
      final effective = Color.alphaBlend(fill, card);
      expect(PaneBackdropEstimate.maybeOf(context), effective);
      expect(tester.widget<GlyphIcon>(glyph).color, direction.colorOf(context));
    }
    await clear();

    await mount(TrafficStatisticsView(onBack: () {}));
    final speed = find.byWidgetPredicate(
      (widget) => widget is Text &&
          (widget.data?.startsWith('↓ ') ?? false) &&
          (widget.data?.endsWith('/s') ?? false),
    );
    expect(speed, findsOneWidget);
    final speedContext = tester.element(speed);
    final speedBackdrop = PaneBackdropEstimate.maybeOf(speedContext);
    expect(speedBackdrop, isNotNull);
    expect(speedBackdrop, isNot(backdrop));
    expect(tester.widget<Text>(speed).style!.color,
        NetworkTone.download.on(speedBackdrop!));
    expect(tester.takeException(), isNull);
    await clear();
  });
}
