import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/dashboard/dashboard.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/provider_mode.dart';
import 'package:fl_clash/views/dashboard/widget_registry.dart';
import 'package:fl_clash/views/dashboard/widgets/widgets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

class _IdleZapret extends ZapretController {
  @override
  ZapretState build() => const ZapretState();
}

void main() {
  test('adaptive dashboard fills available width across one to three columns', () {
    expect(adaptiveDashboardSize(available: 300, preferred: 400, gap: 16),
      (width: 300.0, columns: 1));
    expect(adaptiveDashboardSize(available: 815, preferred: 400, gap: 16),
      (width: 815.0, columns: 1));
    expect(adaptiveDashboardSize(available: 816, preferred: 400, gap: 16),
      (width: 400.0, columns: 2));
    expect(adaptiveDashboardSize(available: 1232, preferred: 400, gap: 16),
      (width: 400.0, columns: 3));
    expect(adaptiveDashboardSize(available: 2000, preferred: 400, gap: 16),
      (width: 656.0, columns: 3));
  });

  test('an aimed column count caps the choice while the window still caps it', () {
    // A narrow window keeps a single column no matter the aim.
    expect(adaptiveDashboardSize(available: 300, preferred: 400, gap: 16, aim: 3),
      (width: 300.0, columns: 1));
    // A wide window keeps the aim even though more columns would fit.
    expect(adaptiveDashboardSize(available: 2000, preferred: 400, gap: 16, aim: 2),
      (width: 992.0, columns: 2));
    expect(adaptiveDashboardSize(available: 1232, preferred: 400, gap: 16, aim: 3),
      (width: 400.0, columns: 3));
    // A single aim is honored on any width that fits one column.
    expect(adaptiveDashboardSize(available: 2000, preferred: 400, gap: 16, aim: 1),
      (width: 2000.0, columns: 1));
  });

  testWidgets('dashboard grid lays cards out in independently growing columns', (tester) async {
    const heights = [180.0, 40.0, 60.0, 50.0, 70.0, 90.0];
    final keys = List.generate(heights.length, (_) => GlobalKey());
    Widget frame(int columns) => MaterialApp(
      home: Center(
        child: DashboardGrid(
          width: 150,
          columns: columns,
          gap: 12,
          placements: List.filled(heights.length, const DashboardCardPlacement()),
          children: [
            for (var i = 0; i < heights.length; i++)
              SizedBox(key: keys[i], height: heights[i]),
          ],
        ),
      ),
    );
    Rect rect(int i) => tester.getRect(find.byKey(keys[i]));

    // Each automatic card takes the lowest column, so a short card stands
    // right under the card before it in its own column instead of waiting
    // for a tall neighbour's row.
    await tester.pumpWidget(frame(3));
    final elements = [for (final key in keys) key.currentContext];
    expect(rect(0).top, rect(1).top);
    expect(rect(1).top, rect(2).top);
    expect(rect(3).top, rect(1).bottom + 12);
    expect(rect(4).top, rect(2).bottom + 12);
    expect(rect(5).top, rect(3).bottom + 12);
    expect(rect(3).left, rect(1).left);
    expect(rect(5).left, rect(3).left);
    expect(tester.getSize(find.byType(DashboardGrid)).height, 204);

    // Two columns: the middle cards stack in the column that stays lowest
    // while the first one keeps its own, and the last card takes the column
    // the stack never touched.
    await tester.pumpWidget(frame(2));
    expect(rect(0).left, lessThan(rect(1).left));
    expect(rect(1).left, rect(2).left);
    expect(rect(2).left, rect(3).left);
    expect(rect(3).left, rect(4).left);
    for (var i = 2; i <= 4; i++) {
      expect(rect(i).top, rect(i - 1).bottom + 12);
    }
    expect(rect(5).left, rect(0).left);
    expect(rect(5).top, rect(0).bottom + 12);
    expect(tester.getSize(find.byType(DashboardGrid)).height, 282);

    // One column stacks everything, and the cards keep their state across
    // every column change.
    await tester.pumpWidget(frame(1));
    for (var i = 0; i < heights.length; i++) {
      expect(keys[i].currentContext, same(elements[i]));
      if (i > 0) expect(rect(i).top, rect(i - 1).bottom + 12);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('every card in one column stacks at full width', (tester) async {
    final keys = List.generate(3, (_) => GlobalKey());
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: DashboardGrid(
          width: 150,
          columns: 3,
          gap: 12,
          placements: List.filled(3, const DashboardCardPlacement(span: 3)),
          children: [
            for (var i = 0; i < 3; i++)
              SizedBox(key: keys[i], height: 40 + i * 10),
          ],
        ),
      ),
    ));
    Rect previous = Rect.zero;
    for (var i = 0; i < 3; i++) {
      final rect = tester.getRect(find.byKey(keys[i]));
      expect(rect.width, 3 * 150 + 2 * 12);
      if (i > 0) {
        expect(rect.top, previous.bottom + 12);
      }
      previous = rect;
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a pinned column leaves the columns before it empty', (tester) async {
    final keys = [GlobalKey(), GlobalKey()];
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: DashboardGrid(
          width: 150,
          columns: 3,
          gap: 12,
          placements: const [
            DashboardCardPlacement(column: 2),
            DashboardCardPlacement(),
          ],
          children: [
            SizedBox(key: keys[0], height: 40),
            SizedBox(key: keys[1], height: 60),
          ],
        ),
      ),
    ));
    final pinned = tester.getRect(find.byKey(keys[0]));
    final flowed = tester.getRect(find.byKey(keys[1]));
    expect(pinned.top, flowed.top);
    expect(flowed.left, lessThan(pinned.left));
    expect(pinned.left - flowed.left, 2 * (150 + 12));
    expect(tester.takeException(), isNull);
  });

  test('Windows normalizes duplicate cards and keeps the first group alias', () {
    const saved = [
      DashboardWidget.networkSpeed,
      DashboardWidget.currentOutbound,
      DashboardWidget.profiles,
      DashboardWidget.proxyGroups,
      DashboardWidget.networkSpeed,
    ];
    expect(windowsDashboardCards(saved), const [
      DashboardWidget.networkSpeed,
      DashboardWidget.currentOutbound,
      DashboardWidget.profiles,
    ]);
    expect(windowsDashboardCards(const [
      DashboardWidget.proxyGroups, DashboardWidget.currentOutbound,
    ]), const [DashboardWidget.proxyGroups]);
  });

  test('the window picks the density', () {
    DashboardDensity of(double width, double height) =>
        DashboardDensity.of(Size(width, height));

    expect(of(1220, 900), DashboardDensity.standard);
    expect(of(1220, 824), DashboardDensity.standard);
    expect(of(1220, 823), DashboardDensity.compact);
    expect(of(1220, 500), DashboardDensity.compact);
    expect(of(1039, 900), DashboardDensity.compact);
    expect(of(860, 900), DashboardDensity.compact);
    expect(of(859, 900), DashboardDensity.standard);
    expect(of(640, 900), DashboardDensity.standard);
    expect(of(640, 823), DashboardDensity.compact);
    expect(of(639, 900), DashboardDensity.mobile);
    expect(dashboardColumnsOf(860), 4);
    expect(dashboardColumnsOf(859), 2);
  });

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        zapretControllerProvider.overrideWith(_IdleZapret.new),
      ],
    );
    globalState.container = container;
    container.listen(groupsProvider, (_, _) {});
  });

  void seedGroups(int count) {
    container.read(groupsProvider.notifier).value = [
      for (var index = 0; index < count; index++)
        Group(
          type: GroupType.Selector,
          name: 'G$index',
          hidden: false,
          all: [Proxy(name: 'N$index', type: 'ss')],
        ),
    ];
  }

  tearDown(() => container.dispose());

  Future<void> pumpDashboard(
    WidgetTester tester,
    Size size, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    container.read(viewSizeProvider.notifier).value = size;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(child: const DashboardView()),
      ),
    );
    await tester.pump();
  }

  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  Rect rectOf(WidgetTester tester, Type type) =>
      tester.getRect(find.byType(type).first);

  testWidgets('Windows adaptive dashboard keeps common widths and card order on resize', (tester) async {
    seedGroups(2);
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(dashboardWidgets: const [
              DashboardWidget.currentOutbound,
              DashboardWidget.networkSpeed,
              DashboardWidget.outboundMode,
            ]));
    await pumpDashboard(tester, const Size(1440, 900));
    final status = rectOf(tester, CompactServerGroupsCard);
    final speed = rectOf(tester, NetworkSpeedCard);
    final mode = rectOf(tester, OutboundModeCard);
    void expectDashboardTopGap(Type firstContent) {
      final appBar = tester.getRect(find.byType(AppBar).first);
      final gap = tester.getRect(find.byType(firstContent)).top - appBar.bottom;
      expect(gap, greaterThanOrEqualTo(0));
      expect(
        gap,
        lessThanOrEqualTo(12),
        reason: 'Windows dashboard content must not repeat the app-bar inset',
      );
    }

    expect(find.byType(ProviderHeader), findsOneWidget);
    expectDashboardTopGap(ProviderHeader);
    expect(status.width, closeTo(speed.width, .01));
    expect(status.width, closeTo(mode.width, .01));
    expect(status.top, closeTo(speed.top, .01));
    expect(status.top, closeTo(mode.top, .01));
    expect(status.left, lessThan(speed.left));
    expect(speed.left, lessThan(mode.left));

    await pumpDashboard(tester, const Size(1320, 900));
    final mediumStatus = rectOf(tester, CompactServerGroupsCard);
    final mediumMode = rectOf(tester, OutboundModeCard);
    expect(mediumMode.top, greaterThan(mediumStatus.top));

    await pumpDashboard(tester, const Size(500, 900));
    final narrowStatus = rectOf(tester, CompactServerGroupsCard);
    final narrowSpeed = rectOf(tester, NetworkSpeedCard);
    expect(narrowStatus.left, closeTo(narrowSpeed.left, .01));
    expect(narrowStatus.top, lessThan(narrowSpeed.top));
    expect(tester.takeException(), isNull);
    await teardown(tester);
  });

  testWidgets('larger text grows the box of every line', (tester) async {
    container.listen(localIpProvider, (_, _) {});
    container.read(localIpProvider.notifier).value = '192.168.100.200';
    List<String> clipped() => [
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.byType(RichText),
      ))
        if (paragraph.getMaxIntrinsicHeight(paragraph.size.width) >
            paragraph.size.height + 0.5)
          paragraph.text.toPlainText(),
    ];
    for (final size in const [
      Size(1440, 900),
      Size(1000, 1000),
      Size(412, 915),
    ]) {
      for (final textScale in const [1.2, 1.4]) {
        await pumpDashboard(
          tester,
          size,
          textScale: textScale,
        );
        expect(clipped(), isEmpty, reason: '$size x$textScale');
        expect(tester.takeException(), isNull);
      }
    }

    await teardown(tester);
  });
}
