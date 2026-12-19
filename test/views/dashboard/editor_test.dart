import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/dashboard/dashboard.dart';
import 'package:fl_clash/views/dashboard/edit.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/widgets/widgets.dart';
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

  tearDown(() => container.dispose());

  Future<void> pumpDashboard(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    container.read(viewSizeProvider.notifier).value = size;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(child: const DashboardView()),
      ),
    );
    await tester.pump();
  }

  Future<void> seedThree(WidgetTester tester) async {
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(dashboardWidgets: const [
              DashboardWidget.networkSpeed,
              DashboardWidget.outboundMode,
              DashboardWidget.memoryInfo,
            ]));
    await pumpDashboard(tester, const Size(1440, 900));
  }

  /// The sway repeats forever, so the editor tests pump discrete frames and
  /// never settle.
  Future<void> enterEditing(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Edit dashboard'));
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('editing decorates the very grid instead of a separate list', (
    tester,
  ) async {
    await seedThree(tester);
    expect(find.byType(DashboardGrid), findsOneWidget);

    await enterEditing(tester);

    expect(find.byType(DashboardEditor), findsOneWidget);
    // The cards stay in the grid: editing is a layer over the real layout,
    // not a screen of its own.
    expect(find.byType(DashboardGrid), findsOneWidget);
    expect(find.byType(NetworkSpeedCard), findsOneWidget);
    expect(find.byType(OutboundModeCard), findsOneWidget);
    expect(find.byType(MemoryInfo), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the width chip cycles the span and saves the placement', (
    tester,
  ) async {
    await seedThree(tester);
    await enterEditing(tester);

    expect(
      container.read(appSettingProvider).dashboardCardPlacements,
      isEmpty,
    );

    await tester.tap(find.byTooltip('Card width').first);
    await tester.pump();

    final saved = container.read(appSettingProvider).dashboardCardPlacements;
    expect(saved['networkSpeed']!.span, 2);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('1/3'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the column chip pins the card to its column', (tester) async {
    await seedThree(tester);
    await enterEditing(tester);

    // auto → 1 → 2 → 3: the card leaves the flow and stands in the last
    // column while the others keep the first two. Each pin renames its own
    // tooltip, so every tap targets the very card being placed.
    await tester.tap(find.byTooltip('Card column').first);
    await tester.pump();
    await tester.tap(find.byTooltip('Card column 1'));
    await tester.pump();
    await tester.tap(find.byTooltip('Card column 2'));
    await tester.pump();

    final saved = container.read(appSettingProvider).dashboardCardPlacements;
    expect(saved['networkSpeed']!.column, 2);
    expect(find.byTooltip('Card column 3'), findsOneWidget);

    final pinned = tester.getRect(find.byType(NetworkSpeedCard));
    final first = tester.getRect(find.byType(OutboundModeCard));
    final second = tester.getRect(find.byType(MemoryInfo));
    expect(pinned.left, greaterThan(first.left));
    expect(first.left, lessThan(second.left));
    // The sway animation shifts each card by a pixel or two, so the row
    // tops agree within its range rather than exactly.
    expect(first.top, closeTo(second.top, 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a dragged card trades places with the card it lands on', (
    tester,
  ) async {
    await seedThree(tester);
    await enterEditing(tester);

    final speed = tester.getRect(find.byType(NetworkSpeedCard));
    final memory = tester.getRect(find.byType(MemoryInfo));
    final gesture = await tester.startGesture(speed.center);
    await tester.pump();
    await gesture.moveBy(const Offset(24, 0));
    await tester.pump();
    await gesture.moveTo(memory.center);
    await tester.pump();
    await gesture.up();
    await tester.pump();

    expect(container.read(appSettingProvider).dashboardWidgets, [
      DashboardWidget.memoryInfo,
      DashboardWidget.outboundMode,
      DashboardWidget.networkSpeed,
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a card removed in editing leaves the saved list', (
    tester,
  ) async {
    await seedThree(tester);
    await enterEditing(tester);

    await tester.tap(find.byTooltip('Remove Outbound mode'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(container.read(appSettingProvider).dashboardWidgets, [
      DashboardWidget.networkSpeed,
      DashboardWidget.memoryInfo,
    ]);
    expect(tester.takeException(), isNull);
  });
}