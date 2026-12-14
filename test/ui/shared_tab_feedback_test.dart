import 'dart:ui' show PointerDeviceKind;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/hover_glow.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/material_appearance.dart' show LocalMaterialPane;
import 'package:fl_clash/ui/models.dart';
import 'package:fl_clash/ui/popup.dart';
import 'package:fl_clash/ui/scaffold.dart';
import 'package:fl_clash/ui/segmented_control.dart';
import 'package:fl_clash/ui/title_tabs.dart';
import 'package:fl_clash/ui/view_scope.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart' show Row, Scrollable, ScrollableState;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Windows segments use shared hover glow and reduced motion',
      (tester) async {
    var selected = 'one';
    Widget scene(double glow) => MaterialApp(
      theme: ThemeData(
        platform: TargetPlatform.windows,
        extensions: [
          HoverGlowTheme(glow),
        ],
      ),
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Center(
            child: SizedBox(
              width: 300,
              child: StatefulBuilder(
                builder: (context, setState) => SegmentedControl<String>(
                  segments: const [('one', 'One'), ('two', 'Two')],
                  value: selected,
                  onChanged: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    List<Shadow> shadows(String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style.shadows ??
        const [];
    await tester.pumpWidget(scene(1));
    expect(tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).duration,
        Duration.zero);
    expect(shadows('Two'), isEmpty);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('Two')));
    await tester.pump();
    expect(shadows('Two'), isNotEmpty);
    expect(shadows('One'), isEmpty);
    final ink = tester.widget<InkWell>(find.ancestor(
      of: find.text('Two'), matching: find.byType(InkWell),
    ).first);
    expect(ink.overlayColor!.resolve({WidgetState.hovered}), Colors.transparent);
    await tester.pumpWidget(scene(0));
    await tester.pumpAndSettle();
    expect(shadows('Two'), isEmpty);
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, 'two');
    expect(tester.widget<AnimatedAlign>(find.byType(AnimatedAlign)).alignment,
        const AlignmentDirectional(1, 0));
    // Ordinary segmented controls keep the Stable 1.2.1 solid surface.
    expect(find.byType(LocalMaterialPane), findsNothing);
    await mouse.removePointer();
    expect(tester.takeException(), isNull);
  });

  testWidgets('title tabs retain selected accent and shared hover glow',
      (tester) async {
    var selected = 0;
    Widget scene(double glow) => MaterialApp(
      theme: ThemeData(
        platform: TargetPlatform.windows,
        extensions: [HoverGlowTheme(glow)],
      ),
      home: Scaffold(
        body: Center(
          child: StatefulBuilder(
            builder: (context, setState) => PageTitleTabs(
              labels: const ['Overview', 'History'],
              selectedIndex: selected,
              onSelected: (value) => setState(() => selected = value),
            ),
          ),
        ),
      ),
    );
    TextStyle style(String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style;
    await tester.pumpWidget(scene(1));
    final scheme = Theme.of(tester.element(find.text('Overview'))).colorScheme;
    expect(style('Overview').color, scheme.primary);
    expect(style('History').color, scheme.onSurfaceVariant);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.text('History')));
    await tester.pumpAndSettle();
    expect(style('History').shadows, isNotEmpty);
    await tester.pumpWidget(scene(0));
    await tester.pumpAndSettle();
    expect(style('History').shadows ?? const [], isEmpty);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(selected, 1);
    expect(style('History').color, scheme.primary);
    await mouse.removePointer();
    expect(tester.takeException(), isNull);
  });

  testWidgets('narrow title tabs expose overflow and reveal the selected label',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final selected = ValueNotifier<int>(0);
    addTearDown(selected.dispose);
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: [HoverGlowTheme(0)]),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 240,
            child: ValueListenableBuilder<int>(
              valueListenable: selected,
              builder: (context, index, _) => PageTitleTabs(
                labels: const [
                  'Все события',
                  'Информация',
                  'Ошибки',
                  'Вывод stderr',
                  'Отладка',
                ],
                selectedIndex: index,
                onSelected: (value) => selected.value = value,
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final more = find.byTooltip('More tabs');
    expect(more, findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(more);
    await tester.pumpAndSettle();
    final menuLabel = find.descendant(
      of: find.byType(CommonPopupMenu),
      matching: find.text('Отладка'),
    );
    expect(menuLabel, findsOneWidget);
    await tester.tap(menuLabel);
    await tester.pumpAndSettle();

    final viewport = tester.getRect(find.byType(SingleChildScrollView));
    final selectedLabel = tester.getRect(find.text('Отладка'));
    expect(selected.value, 4);
    expect(selectedLabel.left, greaterThanOrEqualTo(viewport.left - 1));
    expect(selectedLabel.right, lessThanOrEqualTo(viewport.right + 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('outside the full window the title tabs collapse into the menu button alone', (
    tester,
  ) async {
    var selected = 2;
    Widget scene({required bool fullWindow}) => MaterialApp(
      theme: ThemeData(extensions: [HoverGlowTheme(0)]),
      home: Scaffold(
        body: ViewScope(
          isMobile: !fullWindow,
          fullWindow: fullWindow,
          child: Center(
            child: SizedBox(
              width: 600,
              child: StatefulBuilder(
                builder: (context, setState) => PageTitleTabs(
                  labels: const ['One', 'Two', 'Three'],
                  selectedIndex: selected,
                  onSelected: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Narrow mode never paints the strip: the labels are gone and the menu
    // button is the whole control, so nothing can be squeezed into the
    // title slot the way a narrow strip was.
    await tester.pumpWidget(scene(fullWindow: false));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsNothing);
    expect(find.text('Two'), findsNothing);
    expect(find.text('Three'), findsNothing);
    final more = find.byTooltip('More tabs');
    expect(more, findsOneWidget);

    // The menu still carries every tab and marks the selected one.
    await tester.tap(more);
    await tester.pumpAndSettle();
    final menu = tester.widget<CommonPopupMenu>(find.byType(CommonPopupMenu));
    expect(menu.items.map((item) => item.checked), <bool?>[false, false, true]);
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, 1);

    // The full window keeps the strip exactly as it was.
    await tester.pumpWidget(scene(fullWindow: true));
    await tester.pumpAndSettle();
    expect(find.text('One'), findsOneWidget);
    expect(find.text('Two'), findsOneWidget);
    expect(find.byTooltip('More tabs'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the compact window minimum keeps the menu-only tab button full size', (
    tester,
  ) async {
    // The title slot's budget: the back button, the menu-only tabs button,
    // the page's actions and the caption clearance. At the compact minimum
    // the slot must still leave the button its whole 40-pixel square — the
    // window minimum is pinned to this by the toolbar measurements, so
    // lowering it below the layout threshold fails here too.
    final width = compactWindowMinimumSize.width;
    tester.view.physicalSize = Size(width, compactWindowMinimumSize.height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        AppUiLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.delegate.supportedLocales,
      builder: (context, child) => ViewScope(
        isMobile: true,
        fullWindow: false,
        child: IntegratedWindowHeaderScope(
          clearance: integratedCaptionWidth(32),
          child: child!,
        ),
      ),
      home: Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => CommonScaffold(
              title: 'Journal',
              backAction: () {},
              titleWidget: PageTitleTabs(
                labels: const ['One', 'Two', 'Three'],
                selectedIndex: 0,
                onSelected: (_) {},
              ),
              iconActions: [
                IconButtonData(
                  glyph: AppGlyphs.refresh,
                  tooltip: 'Update',
                  onPressed: () {},
                ),
                IconButtonData(
                  glyph: AppGlyphs.clearAll,
                  tooltip: 'Clear',
                  onPressed: () {},
                ),
                IconButtonData(
                  glyph: AppGlyphs.openExternal,
                  tooltip: 'Folder',
                  onPressed: () {},
                ),
                IconButtonData(
                  glyph: AppGlyphs.copy,
                  tooltip: 'Copy',
                  onPressed: () {},
                ),
              ],
              groupActions: true,
              searchState: AppBarSearchState(onSearch: (_) {}),
              body: const SizedBox.expand(),
            ),
          )),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final more = find.byTooltip('More tabs');
    expect(more, findsOneWidget);
    expect(tester.getSize(more), const Size(40, 40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('long segmented labels scroll at narrow widths without truncation',
      (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    var selected = 'system';
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: [HoverGlowTheme(0)]),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 360,
              child: SegmentedControl<String>(
                segments: const [
                  ('system', 'Следовать системным настройкам'),
                  ('custom', 'Пользовательский режим'),
                ],
                value: selected,
                onChanged: (value) => setState(() => selected = value),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();

    final scrollView = find.byType(SingleChildScrollView);
    expect(scrollView, findsOneWidget);
    expect(tester.takeException(), isNull);
    final viewport = tester.getRect(scrollView);
    expect(viewport.width, 360);
    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: scrollView, matching: find.byType(Scrollable)),
    );
    final position = scrollable.position;
    final scrollRange =
        (position.maxScrollExtent - position.minScrollExtent).abs();
    expect(scrollRange, greaterThan(0));
    // Horizontal scroll extents can be negative for a reversed axis. Move to
    // the farther endpoint so the final segment is visible in either direction.
    final minDistance = (position.pixels - position.minScrollExtent).abs();
    final maxDistance = (position.pixels - position.maxScrollExtent).abs();
    position.jumpTo(
      minDistance > maxDistance
          ? position.minScrollExtent
          : position.maxScrollExtent,
    );
    await tester.pumpAndSettle();

    final finalLabel = find.text('Пользовательский режим');
    final labelRect = tester.getRect(finalLabel);
    expect(
      tester.renderObject<RenderParagraph>(finalLabel).didExceedMaxLines,
      isFalse,
    );
    // A single long label can be wider than the narrow scroll viewport, so no
    // scroll offset can fit its whole box inside the viewport. What the shared
    // control must guarantee at the trailing edge is that the segment is
    // reachable and the text is not truncated: the label's trailing edge
    // lands inside the viewport and its centre stays inside the clickable
    // viewport instead of being pushed past the clipped edge.
    expect(labelRect.right, lessThanOrEqualTo(viewport.right + 1));
    final labelCenterX = (labelRect.left + labelRect.right) / 2;
    expect(
      labelCenterX,
      allOf(
        greaterThanOrEqualTo(viewport.left),
        lessThanOrEqualTo(viewport.right),
      ),
    );

    await tester.tap(finalLabel);
    await tester.pumpAndSettle();
    expect(selected, 'custom');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'title tabs reclaim the pinned action inset before offering the submenu',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const labels = ['Overview', 'Requests', 'Transport', 'Protocols'];
    final selected = ValueNotifier<int>(0);
    addTearDown(selected.dispose);
    const inset = 20.0;
    Widget scene(double width, double reserved) => MaterialApp(
      theme: ThemeData(extensions: [HoverGlowTheme(0)]),
      home: Scaffold(
        body: SizedBox(
          width: width,
          child: ValueListenableBuilder<int>(
            valueListenable: selected,
            builder: (context, index, _) => AppBarTitleInsetScope(
              inset: reserved,
              child: PageTitleTabs(
                labels: labels,
                selectedIndex: index,
                onSelected: (value) => selected.value = value,
              ),
            ),
          ),
        ),
      ),
    );
    final strip = find.descendant(
      of: find.byType(SingleChildScrollView),
      matching: find.byType(Row),
    );

    // Measure the tabs' own width where nothing constrains them.
    await tester.pumpWidget(scene(1600, inset));
    await tester.pumpAndSettle();
    final natural = tester.getSize(strip).width;
    expect(natural, greaterThan(inset * 4));

    // A row wider than the width left for it, but not wider than that width
    // plus the inset the pinned buttons reserve: the submenu stays away and
    // the scroll viewport is the reclaimed one, so the tabs run under where
    // those buttons sit.
    final tight = natural - inset / 2;
    await tester.pumpWidget(scene(tight, inset));
    await tester.pumpAndSettle();
    expect(find.byTooltip('More tabs'), findsNothing);
    var viewport = tester.getRect(find.byType(SingleChildScrollView));
    expect(viewport.width, closeTo(tight + inset, 1));
    expect(tester.takeException(), isNull);

    // The same width with nothing reserved for the buttons still overflows, so
    // what disappeared above is the reclaimed inset rather than a new rule.
    await tester.pumpWidget(scene(tight, 0));
    await tester.pumpAndSettle();
    expect(find.byTooltip('More tabs'), findsOneWidget);

    // A row that cannot fit even with the inset reclaimed gets the submenu
    // back, the button keeps the trailing edge of the row the bar left for
    // it rather than moving under the pinned buttons, and the tab row now
    // stops at the submenu's leading edge: the button owns the trailing
    // strip, so no tab paints under it or past it into the actions' space.
    await tester.pumpWidget(scene(natural - inset * 6, inset));
    await tester.pumpAndSettle();
    final more = find.byTooltip('More tabs');
    expect(more, findsOneWidget);
    viewport = tester.getRect(find.byType(SingleChildScrollView));
    final menu = tester.getRect(more);
    final box = tester.getRect(find.byType(PageTitleTabs));
    expect(menu.right, closeTo(box.right, 1));
    expect(viewport.right, closeTo(menu.left, 1));
    expect(tester.takeException(), isNull);
  });
}
