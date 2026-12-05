import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/sidebar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

// The Windows desktop shape the reported case is about: the statistics footer
// is present, two destinations move into it, and the last destination is
// pinned below it. The row order the pane paints is what a click must follow.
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

const _glyphs = [
  AppGlyphs.dashboard,
  AppGlyphs.proxies,
  AppGlyphs.profiles,
  AppGlyphs.dashboard,
  AppGlyphs.proxies,
  AppGlyphs.profiles,
  AppGlyphs.dashboard,
  AppGlyphs.proxies,
];

const _footerDestinations = {4, 6};

Rect _inkAt(WidgetTester tester, int slot) =>
    tester.getRect(find.byType(AnimatedGlyph).nth(slot));

int _inkCount(WidgetTester tester) =>
    tester.findAll(find.byType(AnimatedGlyph)).length;

Widget _scene({
  required bool expanded,
  required int selectedIndex,
  required void onSelected(int index),
  VoidCallback? onToggle,
  bool reducedMotion = true,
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
                ).copyWith(padding: EdgeInsets.zero, disableAnimations: reducedMotion),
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
    'every left menu row selects the destination its ink was tapped on',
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

      // Rows the pane paints, in its own order: the two footer destinations
      // leave the list and the pinned last one stays at the bottom.
      const painted = [0, 1, 2, 3, 7];
      expect(_inkCount(tester), painted.length);

      for (var slot = 0; slot < painted.length; slot++) {
        final ink = _inkAt(tester, slot);
        debugPrint(
          'row ${painted[slot]} ink ${ink.top.toFixed(1)}-${ink.bottom.toFixed(1)} '
          'center ${ink.center.y.toFixed(1)}',
        );
        for (final dy in [0.0, -ink.height / 4, ink.height / 4]) {
          selected = -1;
          await tester.tapAt(Offset(ink.center.x, ink.center.y + dy));
          await tester.pump();
          expect(
            selected,
            painted[slot],
            reason:
                'tapping row ${painted[slot]} ink at dy $dy selected $selected',
          );
        }
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'the collapsed icon strip also selects the row its icon was tapped on',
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

      // Nothing is folded away while the pane is collapsed: every destination
      // except the pinned one keeps its place in the strip.
      const painted = [0, 1, 2, 3, 4, 5, 6];
      expect(_inkCount(tester), painted.length);

      for (var slot = 0; slot < painted.length; slot++) {
        final ink = _inkAt(tester, slot);
        selected = -1;
        await tester.tapAt(ink.center);
        await tester.pump();
        expect(
          selected,
          painted[slot],
          reason:
              'collapsed strip row ${painted[slot]} at ${ink.center} '
              'selected $selected',
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
}
