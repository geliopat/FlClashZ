import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/card_surface.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/views/dashboard/dashboard.dart';
import 'package:fl_clash/views/dashboard/edit.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/widgets/widgets.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/idle_zapret.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        // The dashboard foot always carries the Zapret button now, and the
        // real controller polls on a timer the tests would have to drain.
        zapretControllerProvider.overrideWith(IdleZapret.new),
      ],
    );
    globalState.container = container;
  });

  tearDown(() => container.dispose());

  List<DashboardWidget> saved() =>
      container.read(appSettingProvider).dashboardWidgets;

  void seed(List<DashboardWidget> widgets) {
    container
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(dashboardWidgets: widgets));
  }

  // The cards sway for as long as they are edited, so nothing settles.
  Future<void> settle(WidgetTester tester) async {
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> pumpDashboard(
    WidgetTester tester, {
    Size size = const Size(412, 1400),
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    container.read(viewSizeProvider.notifier).value = size;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          theme: theme,
          child: const DashboardView(),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> edit(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Edit dashboard'));
    await settle(tester);
  }

  Future<void> pumpEditor(
    WidgetTester tester, {
    Size size = const Size(412, 1400),
    ThemeData? theme,
  }) async {
    await pumpDashboard(
      tester,
      size: size,
      theme: theme,
    );
    await edit(tester);
  }

  Future<void> teardown(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  double top(WidgetTester tester, Finder finder) =>
      tester.getTopLeft(finder).dy;

  // The presence fade is the outermost Opacity over the card: the drag
  // dim sits between the card and the fade, holding 1 while nothing is
  // dragged, so the fade is the last ancestor rather than the first.
  double opacityOf(WidgetTester tester, Finder card) => tester
      .widget<Opacity>(
        find.ancestor(of: card, matching: find.byType(Opacity)).last,
      )
      .opacity;

  ScrollPosition positionOf(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable).first).position;

  testWidgets('a panel that denies editing takes the edit button away', (
    tester,
  ) async {
    const profile = Profile(
      id: 1,
      autoUpdateDuration: Duration.zero,
      providerHeaders: {
        'flclashx-special': 'denywidgets',
        'flclashx-widgets': 'memoryInfo;proxyGroups',
      },
    );
    container.listen(profileHeadersActionProvider, (_, _) {});
    container.read(profilesProvider.notifier).put(profile);
    container.read(currentProfileIdProvider.notifier).value = profile.id;
    await pumpDashboard(tester);
    await tester.pump();

    expect(find.byTooltip('Edit dashboard'), findsNothing);
    expect(find.byType(ServerLocationCard), findsNothing);
    expect(find.byType(MemoryInfo), findsOneWidget);
    expect(find.byType(CompactServerGroupsCard), findsOneWidget);
    expect(find.byType(ProfilesCard), findsNothing);
    expect(
      top(tester, find.byType(MemoryInfo)),
      lessThan(top(tester, find.byType(CompactServerGroupsCard))),
    );
    expect(tester.takeException(), isNull);

    await teardown(tester);
  });

  testWidgets('the editor carries the dashboard column aim', (tester) async {
    await pumpEditor(tester);

    final row = find
        .ancestor(
          of: find.text('Dashboard columns'),
          matching: find.byType(Row),
        )
        .first;
    expect(row, findsOneWidget);

    // Tapping an aim saves it at once, the way every editor change does.
    await tester.tap(find.descendant(of: row, matching: find.text('2')));
    await settle(tester);
    expect(container.read(appSettingProvider).dashboardColumns, 2);

    // Auto goes back to letting the window decide.
    await tester.tap(find.descendant(of: row, matching: find.text('Auto')));
    await settle(tester);
    expect(container.read(appSettingProvider).dashboardColumns, 0);
    expect(tester.takeException(), isNull);

    await teardown(tester);
  });

  testWidgets('dashboard editor add buttons keep Stable 1.2.1 surfaces', (
    tester,
  ) async {
    final appearance = decodeMaterialAppearance({
      'card': {'effect': 'acrylic', 'opacity': 0, 'blur': 18, 'tint': .5},
      'button': {'effect': 'micaAlt', 'opacity': .35},
    });
    await pumpEditor(
      tester,
      theme: ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
    );

    final addButton = find.byTooltip('Add Memory info');
    expect(addButton, findsOneWidget);
    expect(
      find.ancestor(of: addButton, matching: find.byType(LocalMaterialPane)),
      findsNothing,
    );
    final addRowCard = find
        .ancestor(of: addButton, matching: find.byType(CardSurface))
        .first;
    expect(
      find.descendant(of: addRowCard, matching: find.byType(LocalMaterialPane)),
      findsNothing,
    );

    await tester.tap(addButton);
    await settle(tester);
    expect(saved(), contains(DashboardWidget.memoryInfo));
    expect(tester.takeException(), isNull);
    await teardown(tester);
  });

  testWidgets('edits the cards themselves, in order, above the ones to add', (
    tester,
  ) async {
    seed(const [
      DashboardWidget.currentOutbound,
      DashboardWidget.networkSpeed,
      DashboardWidget.profiles,
    ]);
    await pumpEditor(tester);

    expect(find.byType(DashboardEditor), findsOneWidget);
    final current = top(tester, find.byType(CompactServerGroupsCard));
    final speed = top(tester, find.byType(NetworkSpeedCard));
    final profiles = top(tester, find.byType(ProfilesCard));
    expect(current, lessThan(speed));
    expect(speed, lessThan(profiles));
    expect(profiles, lessThan(top(tester, find.text('Available to add'))));
    expect(find.byTooltip('Add Memory info'), findsOneWidget);
    expect(find.byType(SortHandle), findsNothing);
    // Every card but the announcement is addable now, the takeover card too.
    expect(find.byTooltip('Add Traffic takeover'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await teardown(tester);
  });

  testWidgets('every card but the announcement wears a remove badge', (
    tester,
  ) async {
    seed(const [
      DashboardWidget.currentOutbound,
      DashboardWidget.networkSpeed,
      DashboardWidget.profiles,
    ]);
    await pumpEditor(tester);

    final removeBadges = find.byWidgetPredicate(
      (widget) =>
          widget is Tooltip && (widget.message?.startsWith('Remove ') ?? false),
    );
    expect(removeBadges, findsNWidgets(3));
    expect(find.byTooltip('Remove Status'), findsOneWidget);
    expect(find.byTooltip('Remove Network speed'), findsOneWidget);
    expect(find.byTooltip('Remove Profile'), findsOneWidget);

    await teardown(tester);
  });

  testWidgets('a removed card saves at once, goes out before its room closes '
      'and can come back', (tester) async {
    seed(const [
      DashboardWidget.currentOutbound,
      DashboardWidget.networkSpeed,
      DashboardWidget.profiles,
    ]);
    await pumpEditor(tester);
    final profiles = top(tester, find.byType(ProfilesCard));

    await tester.tap(find.byTooltip('Remove Network speed'));
    await tester.pump();

    expect(saved(), const [
      DashboardWidget.currentOutbound,
      DashboardWidget.profiles,
    ]);
    expect(
      container.read(appSettingProvider).ownedSettings,
      contains(dashboardWidgetsSetting),
    );
    final speed = find.byType(NetworkSpeedCard);
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacityOf(tester, speed), inExclusiveRange(0, 1));
    expect(top(tester, find.byType(ProfilesCard)), closeTo(profiles, 4));

    await tester.pump(const Duration(milliseconds: 200));
    expect(opacityOf(tester, speed), 0);
    expect(top(tester, find.byType(ProfilesCard)), lessThan(profiles - 4));

    await settle(tester);
    expect(find.byType(NetworkSpeedCard), findsNothing);
    expect(
      top(tester, find.byTooltip('Add Network speed')),
      greaterThan(top(tester, find.text('Available to add'))),
    );

    await tester.tap(find.byTooltip('Add Network speed'));
    await settle(tester);

    expect(saved(), const [
      DashboardWidget.currentOutbound,
      DashboardWidget.profiles,
      DashboardWidget.networkSpeed,
    ]);
    expect(
      top(tester, find.byType(NetworkSpeedCard)),
      greaterThan(top(tester, find.byType(ProfilesCard))),
    );
    expect(find.byTooltip('Add Network speed'), findsNothing);

    await teardown(tester);
  });

  testWidgets('an added card first opens its room in view, then comes in', (
    tester,
  ) async {
    seed(const [
      DashboardWidget.currentOutbound,
      DashboardWidget.outboundMode,
      DashboardWidget.profiles,
      DashboardWidget.proxyGroups,
      DashboardWidget.serviceStatus,
    ]);
    await pumpEditor(tester, size: const Size(412, 700));
    final position = positionOf(tester);
    position.jumpTo(position.maxScrollExtent - 330);
    await tester.pump();
    final speed = find.byType(NetworkSpeedCard);

    await tester.tap(find.byTooltip('Add Network speed'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // The room opens before the card shows. In this window the new slot
    // stands within the view already, so the scroll holds still while the
    // room grows and the card stays invisible until it does.
    expect(opacityOf(tester, speed), 0);

    await settle(tester);

    expect(opacityOf(tester, speed), 1);
    final card = tester.getRect(find.byType(NetworkSpeedCard));
    expect(card.top, greaterThan(0));
    expect(card.bottom, lessThanOrEqualTo(700 - 16 + 1));
    expect(tester.takeException(), isNull);

    await teardown(tester);
  });

  testWidgets('a card held and dragged saves the new order and keeps its '
      'state', (tester) async {
    seed(const [
      DashboardWidget.currentOutbound,
      DashboardWidget.networkSpeed,
      DashboardWidget.memoryInfo,
    ]);
    await pumpEditor(tester);
    final memory = tester.state(find.byType(MemoryInfo));
    final card = find.byType(MemoryInfo);
    final rise =
        top(tester, card) - top(tester, find.byType(NetworkSpeedCard)) - 10;

    // The desktop listener starts the drag on press-and-move right away,
    // so the gesture moves as soon as the first frame lands.
    final gesture = await tester.startGesture(tester.getCenter(card));
    await tester.pump();
    for (var step = 0; step < 4; step++) {
      await gesture.moveBy(Offset(0, -rise / 4));
      await tester.pump(const Duration(milliseconds: 100));
    }
    // The lifted copy rides in the overlay beside the grid, so the card
    // type stands twice while the pointer is down; the grid keeps the
    // original, dimmed and with its state intact.
    final original = find.descendant(
      of: find.byType(DashboardGrid),
      matching: find.byType(MemoryInfo),
    );
    expect(original, findsOneWidget);
    expect(tester.state(original), same(memory));
    expect(find.byType(MemoryInfo), findsNWidgets(2));
    await gesture.up();
    await settle(tester);

    expect(saved(), const [
      DashboardWidget.currentOutbound,
      DashboardWidget.memoryInfo,
      DashboardWidget.networkSpeed,
    ]);
    expect(tester.state(find.byType(MemoryInfo)), same(memory));
    expect(tester.takeException(), isNull);

    await teardown(tester);
  });

  testWidgets('a short press neither drags nor opens a card', (tester) async {
    seed(const [
      DashboardWidget.currentOutbound,
      DashboardWidget.memoryInfo,
      DashboardWidget.profiles,
    ]);
    await pumpEditor(tester);

    await tester.tap(find.byType(MemoryInfo));
    await settle(tester);

    expect(find.byType(MemoryDetailSheet), findsNothing);
    expect(saved(), const [
      DashboardWidget.currentOutbound,
      DashboardWidget.memoryInfo,
      DashboardWidget.profiles,
    ]);

    await teardown(tester);
  });

  testWidgets('editing leaves done as the only way out in the bar', (
    tester,
  ) async {
    await pumpEditor(tester);

    expect(find.byTooltip('Done'), findsOneWidget);
    expect(find.byTooltip('Back'), findsNothing);

    await teardown(tester);
  });

  testWidgets('editing keeps the cards where they stood, state and all', (
    tester,
  ) async {
    seed(const [
      DashboardWidget.currentOutbound,
      DashboardWidget.networkSpeed,
      DashboardWidget.memoryInfo,
      DashboardWidget.profiles,
      DashboardWidget.proxyGroups,
    ]);
    await pumpDashboard(tester, size: const Size(412, 700));
    final position = positionOf(tester);
    position.jumpTo(position.maxScrollExtent / 2);
    await tester.pump();
    final offset = position.pixels;
    final memory = tester.state(find.byType(MemoryInfo, skipOffstage: false));

    await edit(tester);

    expect(find.byType(DashboardEditor), findsOneWidget);
    expect(positionOf(tester), same(position));
    expect(position.pixels, offset);
    expect(
      tester.state(find.byType(MemoryInfo, skipOffstage: false)),
      same(memory),
    );

    await tester.tap(find.byTooltip('Done'));
    await tester.pump();

    expect(find.byType(DashboardEditor), findsNothing);
    expect(find.byTooltip('Remove Network speed'), findsNothing);
    expect(find.byTooltip('Edit dashboard'), findsOneWidget);
    expect(position.pixels, offset);
    expect(
      tester.state(find.byType(MemoryInfo, skipOffstage: false)),
      same(memory),
    );

    await teardown(tester);
  });

  testWidgets('the scroll end holds still while the cards are edited', (
    tester,
  ) async {
    await pumpEditor(tester, size: const Size(412, 700));
    final position = positionOf(tester);
    final end = position.maxScrollExtent;
    expect(end, greaterThan(0));

    final gesture = await tester.startGesture(const Offset(200, 500));
    while (position.pixels < end) {
      await gesture.moveBy(const Offset(0, -40));
      await tester.pump(const Duration(milliseconds: 16));
      expect(position.maxScrollExtent, end);
    }
    await gesture.up();
    await tester.pump(const Duration(seconds: 2));
    expect(position.pixels, end);

    await teardown(tester);
  });

  testWidgets('a narrow desktop window edits its cards in the card column, '
      'held and dragged with a mouse too', (tester) async {
    seed(const [
      DashboardWidget.currentOutbound,
      DashboardWidget.networkTakeover,
      DashboardWidget.profiles,
    ]);
    await pumpEditor(
      tester,
      size: const Size(620, 1400),
    );

    expect(find.byType(DashboardEditor), findsOneWidget);
    final current = find.byType(CompactServerGroupsCard);
    expect(tester.getCenter(current).dx, closeTo(310, 0.01));

    final card = find.byType(ProfilesCard);
    final rise =
        top(tester, card) - top(tester, find.byType(NetworkTakeoverCard)) - 10;
    final gesture = await tester.startGesture(
      tester.getCenter(card),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    for (var step = 0; step < 4; step++) {
      await gesture.moveBy(Offset(0, -rise / 4));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await gesture.up();
    await settle(tester);

    expect(saved(), const [
      DashboardWidget.currentOutbound,
      DashboardWidget.profiles,
      DashboardWidget.networkTakeover,
    ]);

    await tester.tap(find.byTooltip('Remove Traffic takeover'));
    await settle(tester);

    expect(saved(), isNot(contains(DashboardWidget.networkTakeover)));
    expect(find.byTooltip('Add Traffic takeover'), findsOneWidget);

    await teardown(tester);
  });

  testWidgets('a landscape window shows the saved cards as it stands', (
    tester,
  ) async {
    seed(const [DashboardWidget.currentOutbound, DashboardWidget.profiles]);
    await pumpDashboard(tester, size: const Size(915, 412));

    expect(find.byTooltip('Edit dashboard'), findsOneWidget);
    expect(find.byType(DashboardEditor), findsNothing);
    expect(find.byType(CompactServerGroupsCard), findsOneWidget);
    expect(find.byType(ProfilesCard), findsOneWidget);

    await teardown(tester);
  });

  testWidgets('editing carries on across a resize', (
    tester,
  ) async {
    seed(const [DashboardWidget.currentOutbound, DashboardWidget.profiles]);
    await pumpEditor(tester);
    expect(find.byType(DashboardEditor), findsOneWidget);

    Future<void> resize(Size size) async {
      tester.view.physicalSize = size;
      container.read(viewSizeProvider.notifier).value = size;
      await settle(tester);
    }

    await resize(const Size(915, 412));
    expect(find.byType(DashboardEditor), findsOneWidget);
    await resize(const Size(412, 1400));
    expect(find.byType(DashboardEditor), findsOneWidget);

    await teardown(tester);
  });

  testWidgets('a panel picks the cards and can deny editing', (
    tester,
  ) async {
    const profile = Profile(
      id: 1,
      autoUpdateDuration: Duration.zero,
      providerHeaders: {
        'flclashx-widgets': 'proxyGroups;memoryInfo',
        'flclashx-special': 'denywidgets',
      },
    );
    container.listen(profileHeadersActionProvider, (_, _) {});
    container.read(profilesProvider.notifier).put(profile);
    container.read(currentProfileIdProvider.notifier).value = profile.id;
    await pumpDashboard(tester, size: const Size(1920, 1080));
    await tester.pump();

    expect(find.byTooltip('Edit dashboard'), findsNothing);
    expect(find.byType(ServerLocationCard), findsNothing);
    expect(find.byType(MemoryInfo), findsOneWidget);
    expect(find.byType(CompactServerGroupsCard), findsOneWidget);
    expect(find.byType(ProfilesCard), findsNothing);
    expect(find.byType(OutboundModeCard), findsNothing);
    expect(tester.takeException(), isNull);

    await teardown(tester);
  });
}
