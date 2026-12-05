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

      // The two footer destinations leave the list; the pinned last one stays.
      expect(find.byType(AnimatedGlyph), findsN(5));

      // Index of each destination that is still painted, in that painted order.
      const painted = {0: 0, 1: 1, 2: 2, 3: 3, 7: 7};
      for (final entry in painted.entries) {
        final glyph = _glyphs[entry.key];
        selected = -1;
        debugPrint(
          'expanded row ${entry.key} ink ${tester.getRect(_row(glyph))}',
        );
        await tester.tap(_row(glyph));
        await tester.pump();
        expect(
          selected,
          entry.value,
          reason: 'tapping the ${_labels[entry.key]} icon selected $selected',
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

      // Nothing folds away while the pane is collapsed: every destination
      // except the pinned one keeps its place in the strip.
      expect(find.byType(AnimatedGlyph), findsN(7));
      for (var index = 0; index < 7; index++) {
        selected = -1;
        debugPrint(
          'collapsed row $index ink ${tester.getRect(_row(_glyphs[index]))}',
        );
        await tester.tap(_row(_glyphs[index]));
        await tester.pump();
        expect(
          selected,
          index,
          reason: 'tapping the ${_labels[index]} icon selected $selected',
        );
      }
      expect(tester.takeException(), isNull);
    },
  );
}
