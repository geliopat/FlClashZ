import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/card_surface.dart';
import 'package:fl_clash/ui/inherited.dart';
import 'package:fl_clash/ui/l10n.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/surface.dart';
import 'package:fl_clash/ui/scaffold.dart';
import 'package:fl_clash/views/proxies/card.dart';
import 'package:fl_clash/views/proxies/list.dart';
import 'package:fl_clash/views/proxies/proxies.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/idle_zapret.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _providerOrder = ['Entry', 'Fast', 'Leaf'];

void main() {
  testWidgets('large proxy group unfolds into the full lazy grid', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const size = Size(420, 700);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profile = Profile.normal().copyWith(unfoldSet: <String>{});
    final group = Group(
      name: 'Entry',
      type: GroupType.Selector,
      now: 'Server 0',
      all: [
        for (var index = 0; index < 201; index++)
          Proxy(name: 'Server $index', type: 'Shadowsocks'),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        zapretControllerProvider.overrideWith(IdleZapret.new),
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        groupsProvider.overrideWithValue([group]),
        currentGroupsStateProvider.overrideWithValue(GroupsState(value: [group])),
        proxiesListStateProvider.overrideWith((ref) => ProxiesListState(
          groups: [group],
          currentUnfoldSet: ref.watch(unfoldSetProvider),
          proxyCardType: ProxyCardType.normal,
        )),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).update((_) => size);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: const CommonScaffold(
            title: 'Proxies',
            body: ProxiesListView(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListHeader), findsOneWidget);
    final header = tester.widget<ListHeader>(find.byType(ListHeader));
    expect(header.isExpand, isFalse);
    header.onChange(group.name);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.widgetList<ProxyCard>(find.byType(ProxyCard)).length,
        lessThan(group.all.length));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final scroll = tester.widget<CustomScrollView>(
      find.byType(CustomScrollView).first,
    ).controller!;
    expect(scroll.position.maxScrollExtent, greaterThan(0));
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate((widget) =>
        widget is ProxyCard && widget.proxy.name == 'Server 200'),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('proxy group headers take the sampled fill of the card '
      'material, never a pane or a CardSurface of their own', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    const size = Size(1000, 700);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profile = Profile.normal();
    final group = Group(
      name: 'Entry',
      type: GroupType.Selector,
      now: 'DIRECT',
      all: const [Proxy(name: 'DIRECT', type: 'Direct')],
    );
    final appearance = decodeMaterialAppearance({
      'card': {'effect': 'acrylic', 'opacity': .85, 'blur': 18},
    });
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF255F7D),
      brightness: Brightness.light,
    );
    final theme = ThemeData(
      platform: TargetPlatform.windows,
      colorScheme: scheme,
      extensions: [MaterialAppearanceTheme(appearance)],
    );
    final container = ProviderContainer(
      overrides: [
        zapretControllerProvider.overrideWith(IdleZapret.new),
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        groupsProvider.overrideWithValue([group]),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).update((_) => size);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          theme: theme,
          child: ListHeader(
            group: group,
            onChange: (_) {},
            isExpand: false,
            unfolded: false,
            enterAnimated: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final header = find.byType(ListHeader);
    expect(
      find.descendant(of: header, matching: find.byType(CardSurface)),
      findsNothing,
    );
    final cover = tester.widget<DecoratedBox>(
      find.descendant(of: header, matching: find.byType(DecoratedBox)).first,
    );
    final context = tester.element(header);
    final builtScheme = Theme.of(context).colorScheme;
    expect(
      (cover.decoration as ShapeDecoration).color,
      paneColor(
        SurfaceLevel.card.colorOf(builtScheme),
        builtScheme,
        appearance.card!,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the group header action row spaces every button evenly and '
      'carries no extra gap before the expand button', (tester) async {
    SharedPreferences.setMockInitialValues({});
    const size = Size(1000, 700);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final profile = Profile.normal();
    const group = Group(
      name: 'Entry',
      type: GroupType.Selector,
      now: 'DIRECT',
      all: [Proxy(name: 'DIRECT', type: 'Direct')],
    );
    final container = ProviderContainer(
      overrides: [
        zapretControllerProvider.overrideWith(IdleZapret.new),
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        groupsProvider.overrideWithValue([group]),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).update((_) => size);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: ListHeader(
            group: group,
            onChange: (_) {},
            isExpand: false,
            unfolded: false,
            enterAnimated: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final header = find.byType(ListHeader);
    // The action row is the single row that sets its own spacing: every gap
    // between the test buttons and the expand button comes from that one
    // spacing, so the row reads as one evenly spaced group on any host.
    expect(
      find.descendant(
        of: header,
        matching: find.byWidgetPredicate(
          (widget) => widget is Row && widget.spacing == 6,
        ),
      ),
      findsOneWidget,
    );
    // The old extra SizedBox that opened a wider gap before the expand
    // button is gone for good.
    expect(
      find.descendant(
        of: header,
        matching: find.byWidgetPredicate(
          (widget) => widget is SizedBox && widget.width == 6,
        ),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  for (final (brightness, size, opacity) in [
    (Brightness.light, const Size(1000, 700), 1.0),
    (Brightness.dark, const Size(380, 420), .22),
  ]) {
    testWidgets('group order drag stays in its ${brightness.name} dialog', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final profile = Profile.normal();
      final groups = [
        for (final name in ['Entry', 'Hidden', 'Fast', 'Leaf'])
          Group(
            name: name,
            type: GroupType.Selector,
            hidden: name == 'Hidden',
            now: 'DIRECT',
            all: const [Proxy(name: 'DIRECT', type: 'Direct')],
          ),
      ];
      final scheme = ColorScheme.fromSeed(
        seedColor: const Color(0xFF255F7D),
        brightness: brightness,
      );
      final theme = ThemeData(
        platform: TargetPlatform.windows,
        colorScheme: scheme.copyWith(
          surface: scheme.surface.withValues(alpha: opacity),
        ),
      );

      Future<ProviderContainer> mountProxies() async {
        final container = ProviderContainer(
          overrides: [
            zapretControllerProvider.overrideWith(IdleZapret.new),
            profilesProvider.overrideWith(() => TestProfiles([profile])),
            currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
            groupsProvider.overrideWithValue(groups),
          ],
        );
        addTearDown(container.dispose);
        globalState.container = container;
        container.read(viewSizeProvider.notifier).update((_) => size);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(
              theme: theme,
              child: const ProxiesView(platform: SupportPlatform.Windows),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return container;
      }

      Future<void> openOrderDialog() async {
        final more = UiLocalizations.of(
          tester.element(find.byType(AppBar)),
        ).more;
        await tester.tap(find.byTooltip(more));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Group order'));
        await tester.pumpAndSettle();
      }

      Iterable<String> visibleOrder(ProviderContainer container) => container
          .read(currentGroupsStateProvider)
          .value
          .map((group) => group.name);

      final original = await mountProxies();
      expect(visibleOrder(original), _providerOrder);
      await openOrderDialog();

      final dialog = find.byType(AlertDialog);
      final first = find.descendant(
        of: dialog,
        matching: find.widgetWithText(ListTile, _providerOrder.first),
      );
      final rowSize = tester.getSize(first);
      final handle = find.descendant(
        of: first,
        matching: find.byType(ReorderableDragStartListener),
      );
      // Capture the handle before starting the drag: once the row is lifted,
      // its original handle may be reparented into the drag overlay.
      final handleCenter = tester.getCenter(handle);
      final gesture = await tester.startGesture(
        handleCenter,
        kind: PointerDeviceKind.mouse,
      );
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      final scrollable = find.descendant(
        of: find.byType(ReorderableListView),
        matching: find.byType(Scrollable),
      ).first;
      final viewport = tester.getRect(scrollable);
      // Keep the pointer inside the actual list viewport's bottom edge. Moving
      // several row heights can put it outside the scrollable, where edge
      // auto-scroll no longer models a real pointer hovering at the edge.
      await gesture.moveTo(
        Offset(handleCenter.dx, viewport.bottom - 8),
      );
      // The edge auto-scroller schedules successive short animations; hold
      // the pointer there across frames, as during a real drag.
      for (var frame = 0; frame < 60; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      final dragProxy = find.byType(ProxyDecoratorProvider);
      final surface = find.descendant(
        of: dragProxy,
        matching: find.byType(Material),
      );
      expect(surface, findsOneWidget);
      final proxyMaterial = tester.widget<Material>(surface);
      expect(proxyMaterial.color, panelSurfaceOf(theme.colorScheme));
      expect(proxyMaterial.clipBehavior, Clip.antiAlias);
      final dragRect = tester.getRect(surface);
      final contentRect = tester.getRect(find.byType(DragBoundary));
      expect(dragRect.height, closeTo(rowSize.height, rowSize.height * .03));
      expect(dragRect.width, closeTo(rowSize.width, rowSize.width * .03));
      expect(dragRect.top, greaterThanOrEqualTo(contentRect.top - 2));
      expect(dragRect.bottom, lessThanOrEqualTo(contentRect.bottom + 2));
      expect(tester.takeException(), isNull);

      await gesture.up();
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Confirm'));
      await tester.pumpAndSettle();
      const saved = ['Fast', 'Leaf', 'Entry'];
      expect(visibleOrder(original), saved);

      await tester.pumpWidget(const SizedBox.shrink());
      final restarted = await mountProxies();
      expect(visibleOrder(restarted), saved);
      await openOrderDialog();
      await tester.tap(find.widgetWithText(TextButton, 'Provider order'));
      await tester.pumpAndSettle();
      expect(visibleOrder(restarted), _providerOrder);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(visibleOrder(await mountProxies()), _providerOrder);
      expect(tester.takeException(), isNull);
    });
  }
}
