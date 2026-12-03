import 'dart:ui' show PointerDeviceKind;

import 'package:fl_clash/ui/hover_glow.dart';
import 'package:fl_clash/ui/material_appearance.dart' show LocalMaterialPane;
import 'package:fl_clash/ui/popup.dart';
import 'package:fl_clash/ui/segmented_control.dart';
import 'package:fl_clash/ui/title_tabs.dart';
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart' show Scrollable, ScrollableState;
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
}
