import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/sidebar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

// The Windows desktop shape the report is about: the statistics footer is
// present, two destinations move into it, and the last destination is pinned
// below it. A click on a row must select that row, never its neighbour.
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

Finder _row(Glyph glyph) => find.byWidgetPredicate(
  (widget) => widget is AnimatedGlyph && widget.glyph == glyph,
);

Widget _scene({
  required bool expanded,
  required int selectedIndex,
  required void onSelected(int index),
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
    'expanded left menu rows select the destination their icon sits in',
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

      // The two footer destinations leave the list, and the pinned destination
      // is painted once more, after the statistics block: six rows in all.
      final painted = tester
          .widgetList<AnimatedGlyph>(find.byType(AnimatedGlyph))
          .toList();
      expect(painted.length, 6);
      expect(painted.map((row) => row.glyph), [
        AppGlyphs.dashboard,
        AppGlyphs.proxies,
        AppGlyphs.profiles,
        AppGlyphs.fileText,
        AppGlyphs.resources,
        AppGlyphs.target,
      ]);

      // Index of each destination that is still painted, in that painted order.
      const expected = [0, 1, 2, 3, 5, 7];
      for (var slot = 0; slot < painted.length; slot++) {
        final glyph = painted[slot].glyph;
        selected = -1;
        debugPrint(
          'expanded row ${expected[slot]} ink ${tester.getRect(_row(glyph))}',
        );
        await tester.tap(_row(glyph));
        await tester.pump();
        expect(
          selected,
          expected[slot],
          reason:
              'tapping the ${_labels[expected[slot]]} icon selected $selected',
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'collapsed left menu strip selects the destination its icon sits in',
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

      // Nothing folds away while the pane is collapsed: every destination keeps
      // its place, the pinned one still last, so the strip paints all eight.
      final painted = tester
          .widgetList<AnimatedGlyph>(find.byType(AnimatedGlyph))
          .toList();
      expect(painted.length, 8);
      for (var slot = 0; slot < painted.length; slot++) {
        final glyph = painted[slot].glyph;
        selected = -1;
        debugPrint(
          'collapsed row $slot ink ${tester.getRect(_row(glyph))}',
        );
        await tester.tap(_row(glyph));
        await tester.pump();
        expect(
          selected,
          slot,
          reason: 'tapping the ${_labels[slot]} icon selected $selected',
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
}
