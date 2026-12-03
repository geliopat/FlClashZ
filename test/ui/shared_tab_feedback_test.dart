import 'dart:ui' show PointerDeviceKind;

import 'package:fl_clash/ui/hover_glow.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/segmented_control.dart';
import 'package:fl_clash/ui/title_tabs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Windows segments use shared hover glow and reduced motion',
      (tester) async {
    var selected = 'one';
    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'acrylic', 'opacity': .4, 'blur': 8},
    });
    Widget scene(double glow) => MaterialApp(
      theme: ThemeData(
        platform: TargetPlatform.windows,
        extensions: [
          HoverGlowTheme(glow),
          MaterialAppearanceTheme(appearance),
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
    expect(find.byType(LocalMaterialPane), findsOneWidget);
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
}
