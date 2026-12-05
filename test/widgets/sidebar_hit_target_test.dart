import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/sidebar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

// The Windows desktop shape the report is about: the statistics footer is
// present, two destinations move into it, and the last destination is pinned
// below it. A click anywhere on a row must select that row, never its
// neighbour, which is what "the one below got chosen" would look like.
const _glyphs = [
  AppGlyphs.dashboard,
  AppGlyphs.proxies,
  AppGlyphs.profiles,
  AppGlyphs.fileText,
  AppGlyphs.connections,
  AppGlyphs.resources,
  AppGlyphs.logs,
  AppGlyphs.target,
];

const _labels = [
  'Dashboard',
  'Proxies',
  'Profiles',
  'Rules',
  'Connections',
  'Resources',
  'Mihomo Logs',
  'Tools',
];

const _footerDestinations = {4, 6};

// The row pitch the pane measures, from the printed run: ink at 66-90, 110-134,
// so the tappable box is 40 tall over a 44 pitch. A quarter of the box inside
// its own row is 19 px from the ink centre.
const _insideRow = 19.0;
const _gapOfRow = 23.0;

Finder _row(Glyph glyph) => find.byWidgetPredicate(
  (widget) => widget is AnimatedGlyph && widget.glyph == glyph,
);

Widget _scene({
  required bool expanded,
  required int selectedIndex,
  required void Function(int index) onSelected,
  VoidCallback? onToggle,
}) {
  return TestApp(
    theme: ThemeData(platform: TargetPlatform.windows),
    child: Scaffold(
      body: Row(
        children: [
          SizedBox(
            height: 620,
            child: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(padding: EdgeInsets.zero, disableAnimations: true),
                child: NavigationSidebar(
                  destinations: [
                    for (var i = 0; i < _labels.length; i++)
                      SidebarDestination(glyph: _glyphs[i], label: _labels[i]),
                  ],
                  selectedIndex: selectedIndex,
                  expanded: expanded,
                  onSelected: onSelected,
                  onToggle: onToggle,
                  pinLastDestination: true,
                  footer: const Text('statistics'),
                  footerDestinations: _footerDestinations,
                ),
              ),
            ),
          ),
          const Expanded(child: SizedBox()),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets(
    'every point of a left menu row selects that destination',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1400, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var selected = -1;
      await tester.pumpWidget(
        _scene(
          expanded: true,
          selectedIndex: 0,
          onSelected: (index) => selected = index,
          onToggle: () {},
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      // The two footer destinations leave the list and the pinned destination
      // is painted once more after the statistics block: six rows in all.
      final painted = tester
          .widgetList<AnimatedGlyph>(find.byType(AnimatedGlyph))
          .toList();
      expect(painted.length, 6);
      const expected = [0, 1, 2, 3, 5, 7];

      for (var slot = 0; slot < painted.length; slot++) {
        final glyph = painted[slot].glyph;
        final ink = tester.getRect(_row(glyph));
        debugPrint('expanded row ${expected[slot]} ink $ink');
        // The point above the first destination belongs to the pane's expand
        // control rather than to another destination, so that probe is left out
        // for the first row.
        final offsets = slot == 0
            ? [0.0, _insideRow]
            : [-_insideRow, 0.0, _insideRow];
        for (final dy in offsets) {
          selected = -1;
          await tester.tapAt(ink.center + Offset(0, dy));
          await tester.pump();
          expect(
            selected,
            expected[slot],
            reason:
                'expanded row ${expected[slot]} tapped at dy $dy on ink $ink '
                'selected $selected',
          );
        }
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'the collapsed strip selects the destination under every point of its row',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1400, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var selected = -1;
      await tester.pumpWidget(
        _scene(
          expanded: false,
          selectedIndex: 0,
          onSelected: (index) => selected = index,
          onToggle: () {},
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final painted = tester
          .widgetList<AnimatedGlyph>(find.byType(AnimatedGlyph))
          .toList();
      // Nothing folds away while the pane is collapsed: all eight destinations
      // keep their place, the pinned one still last.
      expect(painted.length, 8);

      for (var slot = 0; slot < painted.length; slot++) {
        final glyph = painted[slot].glyph;
        final ink = tester.getRect(_row(glyph));
        debugPrint('collapsed row $slot ink $ink');
        // Same guard as above: the point over the first destination belongs to
        // the pane's expand control, not to another destination.
        final offsets = slot == 0
            ? [0.0, _insideRow]
            : [-_insideRow, 0.0, _insideRow];
        for (final dy in offsets) {
          selected = -1;
          await tester.tapAt(ink.center + Offset(0, dy));
          await tester.pump();
          expect(
            selected,
            slot,
            reason: 'collapsed row $slot tapped at dy $dy selected $selected',
          );
        }
      }

      // The 4 px pitch left between two boxes is recorded rather than asserted:
      // whether it answers at all is part of the reported complaint's shape.
      final first = tester.getRect(_row(painted[0].glyph));
      debugPrint('collapsed row 1 ink ${tester.getRect(_row(painted[1].glyph))}');
      for (final dy in [-_gapOfRow, _gapOfRow]) {
        selected = -1;
        await tester.tapAt(first.center + Offset(0, dy));
        await tester.pump();
        debugPrint(
          'gap tap dy $dy between rows 0 and 1 selected $selected',
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
}
