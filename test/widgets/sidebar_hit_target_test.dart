import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/sidebar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

// The Windows desktop shape the report is about: the statistics footer is
// present, the last destination is pinned below it, and the block reports some
// of the same destinations the list carries. A click anywhere on a row must
// select that row, and the same destination must keep the same place whether
// or not the pane is expanded, which is what "the one below got chosen" looks
// like when it does not.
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

// The row pitch the pane measures: ink at 66-90, 110-134, so a 40-pixel box on
// a 44-pixel pitch. 19 pixels from the ink centre is still inside that row.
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
    'every point of a left menu row selects that destination, expanded or not',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1400, 1000);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var selected = -1;
      final expandedTops = <String, double>{};
      final compactTops = <String, double>{};

      for (final expanded in [true, false]) {
        await tester.pumpWidget(
          _scene(
            expanded: expanded,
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
        // The statistics block reports destinations without removing their
        // rows, and the pinned destination is painted once more at the bottom.
        expect(painted.length, 8);
        for (var index = 0; index < painted.length; index++) {
          final ink = tester.getRect(_row(painted[index].glyph));
          debugPrint('${expanded ? 'expanded' : 'collapsed'} row $index ink $ink');
          if (expanded) {
            expandedTops[_labels[index]] = ink.top;
          } else {
            compactTops[_labels[index]] = ink.top;
          }

          // The point above the first destination belongs to the pane's expand
          // control, so that probe is left out for the first row only.
          final offsets = index == 0
              ? [0.0, _insideRow]
              : [-_insideRow, 0.0, _insideRow];
          for (final dy in offsets) {
            selected = -1;
            await tester.tapAt(ink.center + Offset(0, dy));
            await tester.pump();
            expect(
              selected,
              index,
              reason:
                  '${expanded ? 'expanded' : 'collapsed'} row $index tapped at '
                  'dy $dy on ink $ink selected $selected',
            );
          }
        }

        // The 4-pixel pitch between two boxes is recorded, not asserted:
        // whether it answers at all belongs to the shape of the complaint.
        final first = tester.getRect(_row(painted[0].glyph));
        for (final dy in [-_gapOfRow, _gapOfRow]) {
          selected = -1;
          await tester.tapAt(first.center + Offset(0, dy));
          await tester.pump();
          debugPrint(
            '${expanded ? 'expanded' : 'collapsed'} gap tap dy $dy '
            'selected $selected',
          );
        }
      }

      // Same destination, same place: expanding the pane must not slide a row
      // into the position another row was aimed at, which is the shape the
      // reported misfire has.
      expect(expandedTops.length, 8);
      expect(compactTops.length, 8);
      for (final entry in compactTops.entries) {
        // The pinned destination is painted after the statistics block, so it
        // legitimately sits lower while the block is shown: only the rows of
        // the scrolling list must hold their place.
        if (entry.key == 'Tools') {
          debugPrint(
            'pinned destination tops expanded ${expandedTops[entry.key]} '
            'collapsed ${entry.value}',
          );
          continue;
        }
        expect(
          expandedTops[entry.key],
          entry.value,
          reason: '${entry.key} sits at a different height once the pane is '
              'expanded: expanded ${expandedTops[entry.key]} against '
              'collapsed ${entry.value}',
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
}
