import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:fl_clash/ui/button.dart';
import 'package:fl_clash/ui/dialog.dart';
import 'package:fl_clash/ui/card_surface.dart';
import 'package:fl_clash/ui/card.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/chip.dart';
import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/input.dart';
import 'package:fl_clash/ui/list.dart';
import 'package:fl_clash/ui/segmented_control.dart';
import 'package:fl_clash/ui/surface.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/widgets/record.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('ordinary card surfaces ignore later card material changes', (tester) async {
    const boundaryKey = ValueKey('shadow-sample');
    for (final shape in <OutlinedBorder?>[null, const StadiumBorder()]) {
      final theme = ThemeData(extensions: [
        MaterialAppearanceTheme(decodeMaterialAppearance({
          'card': {'effect': 'mica', 'opacity': 0, 'tint': 0},
        })),
      ]);
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: Center(
          child: RepaintBoundary(
            key: boundaryKey,
            child: ColoredBox(
              color: Colors.white,
              child: SizedBox(
                width: 120,
                height: 100,
                child: Center(
                  child: CardSurface(
                    color: Colors.blue,
                    radius: BorderRadius.circular(12),
                    shape: shape,
                    shadows: const [
                      BoxShadow(
                        color: Colors.black,
                        offset: Offset(0, 8),
                        blurRadius: 4,
                        spreadRadius: 4,
                      ),
                    ],
                    child: const SizedBox(width: 64, height: 40),
                  ),
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      final pixels = (await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        try {
          return await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        } finally {
          image.dispose();
        }
      }))!;
      int redAt(int x, int y) => pixels.getUint8((y * 120 + x) * 4);
      int greenAt(int x, int y) => pixels.getUint8((y * 120 + x) * 4 + 1);
      int blueAt(int x, int y) => pixels.getUint8((y * 120 + x) * 4 + 2);
      expect(
        ui.Color.fromARGB(
          255,
          redAt(60, 50),
          greenAt(60, 50),
          blueAt(60, 50),
        ),
        Colors.blue.shade500,
      );
      expect(redAt(5, 5), 255);
      expect(redAt(60, 75), lessThan(240));
      expect(tester.takeException(), isNull);
    }
  });

  test('legacy defaults preserve the original window overlay', () {
    expect(windowOverlayOpacity(MaterialEffect.mica, defaultMaterialAppearance), .2);
    expect(windowOverlayOpacity(MaterialEffect.acrylic, defaultMaterialAppearance), .32);
    expect(windowOverlayOpacity(MaterialEffect.none, defaultMaterialAppearance), 1);
    expect(defaultMaterialAppearance.card, isNull);
    expect(defaultMaterialAppearance.menu, isNull);
  });
  test('separate panes persist independently and invalid input is bounded', () {
    final value = decodeMaterialAppearance({
      'windowOpacity': 0, 'windowTint': 2,
      'card': {'effect': 'micaAlt', 'opacity': .4},
      'button': {'effect': 'acrylic', 'blur': 99, 'tint': -2},
      'menu': {'effect': 'mica', 'opacity': .3, 'blur': 18, 'tint': .7},
    });
    expect(value.windowOpacity, 0);
    expect(value.windowTint, 1);
    expect(value.card!.effect, MaterialEffect.micaAlt);
    expect(value.button!.effect, MaterialEffect.acrylic);
    expect(value.button!.blur, 24);
    expect(value.button!.tint, 0);
    expect(value.menu!.effect, MaterialEffect.mica);
    expect(value.menu!.opacity, .3);
    expect(value.menu!.blur, 18);
    expect(value.menu!.tint, .7);
    final theme = MaterialAppearanceTheme(value);
    expect(theme.pane(AppearanceSurface.menu), value.menu);
    expect(theme.pane(AppearanceSurface.card), value.card);
    expect(decodeMaterialAppearance(encodeMaterialAppearance(value)), value);
  });
  testWidgets('local pane supplies a composited estimate to labels', (tester) async {
    Color? estimate;
    await tester.pumpWidget(MaterialApp(
      home: LocalMaterialPane(
        appearance: decodePane({'effect': 'mica', 'opacity': .5, 'tint': 0})!,
        color: const Color(0xFFFFFFFF),
        shape: const RoundedRectangleBorder(),
        child: Builder(builder: (context) {
          estimate = PaneBackdropEstimate.maybeOf(context);
          return const SizedBox(width: 20, height: 20);
        }),
      ),
    ));
    expect(estimate, isNotNull);
    expect(estimate!.a, 1);
  });
  testWidgets('menu sheets use their independent material settings', (tester) async {
    final appearance = decodeMaterialAppearance({
      'card': {'effect': 'mica', 'opacity': .65},
      'menu': {'effect': 'acrylic', 'opacity': .35, 'blur': 14, 'tint': .7},
    });
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
      home: CardSheet(
        color: Colors.black,
        materialSurface: AppearanceSurface.menu,
        child: const Text('Menu sheet'),
      ),
    ));

    final pane = tester.widget<LocalMaterialPane>(
      find.byType(LocalMaterialPane),
    );
    expect(pane.appearance, appearance.menu);
    expect(pane.appearance, isNot(appearance.card));
    expect(pane.color, Colors.black);
  });

  testWidgets('ordinary card sheets remain opaque by default', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: CardSheet(
        color: Colors.black,
        child: const Text('Ordinary sheet'),
      ),
    ));
    expect(find.byType(LocalMaterialPane), findsNothing);
    expect(
      tester.widget<Material>(
        find.ancestor(of: find.text('Ordinary sheet'), matching: find.byType(Material)).first,
      ).color,
      Colors.black,
    );
  });

  testWidgets('solid cards and sheets replace the outer backdrop estimate', (tester) async {
    const outer = Color(0xFF151515);
    const fill = Colors.white;
    final theme = ThemeData(
      colorScheme: const ColorScheme.light(),
      extensions: [MaterialAppearanceTheme(decodeMaterialAppearance({
        'button': {'effect': 'acrylic', 'opacity': 0, 'blur': 0},
      }))],
    );
    Widget nestedButton() => Builder(builder: (context) => ButtonMaterialSurface(
      color: fill,
      shape: const StadiumBorder(),
      child: FilledButton(
        style: buttonMaterialStyleOf(context,
          FilledButton.styleFrom(foregroundColor: Colors.white),
          surfaceColor: fill),
        onPressed: () {},
        child: const Text('Nested action'),
      ),
    ));
    for (final makeSurface in <Widget Function(Widget)>[
      (child) => CardSurface(
        color: fill, radius: BorderRadius.circular(12), child: child),
      (child) => CardSheet(color: fill, child: child),
      (child) => CommonCard(inert: true, backgroundColor: fill, child: child),
    ]) {
      await tester.pumpWidget(MaterialApp(
        theme: theme,
        home: Scaffold(body: PaneBackdropEstimate(
          color: outer,
          child: Center(child: makeSurface(nestedButton())),
        )),
      ));
      await tester.pumpAndSettle();
      final context = tester.element(find.text('Nested action'));
      expect(PaneBackdropEstimate.maybeOf(context), fill);
      final button = tester.widget<FilledButton>(
        find.ancestor(of: find.text('Nested action'), matching: find.byType(FilledButton)).first,
      );
      final foreground = button.style!.foregroundColor!.resolve({})!;
      final buttonScheme = Theme.of(context).colorScheme;
      expect(foregroundContrast(foreground, buttonScheme.primary), greaterThanOrEqualTo(4.5));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('acrylic blur at zero opacity stays clipped to its pane', (tester) async {
    Widget app(double opacity) => MaterialApp(
      home: Scaffold(
        body: LocalMaterialPane(
          appearance: (
            effect: MaterialEffect.acrylic,
            opacity: opacity,
            blur: 8,
            tint: .2,
          ),
          color: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: const SizedBox(width: 120, height: 56),
        ),
      ),
    );

    await tester.pumpWidget(app(0));
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.byType(ClipPath), findsOneWidget);

    await tester.pumpWidget(app(1));
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(ClipPath), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('button material applies to a group and a labelled action',
      (tester) async {
    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'mica', 'opacity': .45},
    });
    var taps = 0;
    Widget build(MaterialAppearance settings) => MaterialApp(
      theme: ThemeData(extensions: [MaterialAppearanceTheme(settings)]),
      home: Scaffold(
        body: Column(
          children: [
            TonalButtonGroup(
              children: [
                IconButton(onPressed: () => taps++, icon: const Icon(Icons.add)),
                IconButton(onPressed: () {}, icon: const Icon(Icons.remove)),
              ],
            ),
            TonalButton(label: 'Action', onPressed: () => taps++),
          ],
        ),
      ),
    );
    await tester.pumpWidget(build(appearance));
    expect(find.byType(LocalMaterialPane), findsNWidgets(2));
    for (final pane in tester.widgetList<LocalMaterialPane>(
      find.byType(LocalMaterialPane),
    )) {
      expect(pane.appearance, appearance.button);
    }
    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.text('Action'));
    expect(taps, 2);

    await tester.pumpWidget(build(defaultMaterialAppearance));
    await tester.pumpAndSettle();
    expect(find.byType(LocalMaterialPane), findsNothing);
  });

  testWidgets('transparent tonal buttons resolve foreground against their pane', (tester) async {
    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'mica', 'opacity': 0},
    });
    final scheme = const ColorScheme.light();
    var taps = 0;
    for (final backdrop in [Colors.black, Colors.white]) {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(
          colorScheme: scheme,
          extensions: [MaterialAppearanceTheme(appearance)],
        ),
        home: Scaffold(
          body: PaneBackdropEstimate(
            color: backdrop,
            child: Column(
              children: [
                TonalButtonGroup(
                  children: [
                    IconButton(onPressed: () => taps++, icon: const Icon(Icons.add)),
                  ],
                ),
                TonalButton(label: 'Grouped action', onPressed: () => taps++),
                TonalButtonTheme(
                  child: IconButton(
                    isSelected: true,
                    onPressed: () => taps++,
                    icon: const Icon(Icons.check),
                  ),
                ),
                TonalButtonTheme(
                  child: FilledButton(
                    onPressed: () => taps++,
                    child: const Text('Standalone action'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      for (final icon in [Icons.add, Icons.check]) {
        final finder = find.ancestor(
          of: find.byIcon(icon),
          matching: find.byType(IconButton),
        ).first;
        final style = IconButtonTheme.of(tester.element(finder)).style!;
        for (final states in <Set<WidgetState>>[{}, {WidgetState.selected}]) {
          final foreground = style.foregroundColor!.resolve(states)!;
          expect(foregroundContrast(foreground, backdrop), greaterThanOrEqualTo(4.5));
        }
        expect(style.foregroundColor!.resolve({WidgetState.disabled})!.a,
            closeTo(.38, .01));
      }
      for (final label in ['Grouped action', 'Standalone action']) {
        final finder = find.ancestor(
          of: find.text(label),
          matching: find.byType(FilledButton),
        ).first;
        final style = FilledButtonTheme.of(tester.element(finder)).style!;
        expect(foregroundContrast(style.foregroundColor!.resolve({})!, backdrop),
            greaterThanOrEqualTo(4.5));
        await tester.tap(find.text(label));
      }
      await tester.tap(find.byIcon(Icons.add));
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();
    }
    expect(taps, 8);
    expect(tester.takeException(), isNull);
  });

  // Governance of the card-classified surfaces samples the card pane colour;
  // it must never stack a pane or a backdrop filter inside the surface the
  // window material already frosts, and the rows must stay tappable.
  testWidgets('settings groups and diagnostic records never stack a material pane', (tester) async {
    var taps = 0;
    Widget app(MaterialAppearance appearance) => MaterialApp(
      theme: ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
      home: Scaffold(
        body: ListView(
          children: [
            CardGroup(
              child: ListTile(title: const Text('Setting row'), onTap: () => taps++),
            ),
            RecordListItem(
              header: const Text('Log record'),
              body: const Text('Details'),
              onTap: () => taps++,
            ),
          ],
        ),
      ),
    );

    for (final appearance in [
      decodeMaterialAppearance({'card': {'effect': 'mica', 'opacity': .4}}),
      decodeMaterialAppearance({'card': {'effect': 'acrylic', 'opacity': 0, 'blur': 8}}),
    ]) {
      await tester.pumpWidget(app(appearance));
      expect(find.byType(LocalMaterialPane), findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);
      await tester.tap(find.text('Setting row'));
      await tester.tap(find.text('Log record'));
    }
    expect(taps, 4);
    expect(tester.takeException(), isNull);
  });

  // The classification the user supplied on 2026-12-07: the rows of a settings
  // section and the record cards of a journal are cards, so the card material
  // setting has to answer for them the way it answers for the dashboard cards.
  // They take the sampled colour of the card pane, and with no material they
  // keep the plain layer colour of the approved Stable 1.2.1 rollback.
  testWidgets('card-classified row and record surfaces follow the card material', (tester) async {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
    final appearance = decodeMaterialAppearance({
      'card': {'effect': 'mica', 'opacity': .65, 'blur': 10, 'tint': .5},
    });

    Widget app(MaterialAppearance? settings) => MaterialApp(
      theme: ThemeData(
        colorScheme: scheme,
        extensions: [
          if (settings != null) MaterialAppearanceTheme(settings),
        ],
      ),
      home: Scaffold(
        body: ListView(
          children: [
            generateSection(
              items: const [ListItem(title: Text('Setting row'))],
            ),
            const RecordListItem(
              header: Text('Log record'),
              body: Text('Details'),
            ),
          ],
        ),
      ),
    );

    // The row card fill is the colour CommonCard paints into its button; the
    // record fill is the colour its CardSurface resolves.
    Color rowFill() => tester.widget<FilledButton>(
      find.descendant(
        of: find.byType(DecorationListItem),
        matching: find.byType(FilledButton),
      ).first,
    ).style!.backgroundColor!.resolve({})!;
    Color recordFill() => tester.widget<CardSurface>(
      find.descendant(
        of: find.byType(RecordListItem),
        matching: find.byType(CardSurface),
      ),
    ).color;

    await tester.pumpWidget(app(null));
    await tester.pumpAndSettle();
    final plainRow = rowFill();
    final plainRecord = recordFill();
    expect(plainRow, plainRecord, reason: 'both start on the same layer colour');

    await tester.pumpWidget(app(appearance));
    await tester.pumpAndSettle();
    final expected = paneColor(plainRow, scheme, appearance.card!);
    expect(expected, isNot(plainRow), reason: 'the test material must move the fill');
    expect(rowFill(), expected, reason: 'the row card ignores the card material setting');
    expect(recordFill(), expected, reason: 'the record card ignores the card material setting');
    expect(find.byType(LocalMaterialPane), findsNothing,
        reason: 'a governed row must not stack a pane inside the menu pane');
    expect(tester.takeException(), isNull);
  });

  testWidgets('ordinary standalone controls keep Stable 1.2.1 button styling', (tester) async {
    var taps = 0;
    Widget app(MaterialAppearance appearance) => MaterialApp(
      theme: ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
      home: Scaffold(
        body: Builder(
          builder: (context) => Column(
            children: [
              ButtonMaterialSurface(
                color: Theme.of(context).colorScheme.primary,
                shape: const CircleBorder(),
                child: IconButton.filled(
                  tooltip: 'Status',
                  style: buttonMaterialStyleOf(context, const ButtonStyle(),
                    surfaceColor: Theme.of(context).colorScheme.primary),
                  onPressed: () => taps++,
                  icon: const Icon(Icons.check),
                ),
              ),
              ButtonMaterialSurface(
                color: Theme.of(context).colorScheme.primary,
                shape: const StadiumBorder(),
                child: FilledButton(
                  key: const ValueKey('enabled-button'),
                  style: buttonMaterialStyleOf(context, const ButtonStyle(),
                    surfaceColor: Theme.of(context).colorScheme.primary),
                  onPressed: () => taps++,
                  child: const Text('Restart'),
                ),
              ),
              ButtonMaterialSurface(
                color: Color.alphaBlend(
                  Theme.of(context).colorScheme.onSurface.withValues(alpha: .12),
                  Theme.of(context).colorScheme.surface,
                ),
                shape: const StadiumBorder(),
                child: FilledButton(
                  key: const ValueKey('disabled-button'),
                  style: buttonMaterialStyleOf(context, const ButtonStyle(),
                    surfaceColor: Color.alphaBlend(
                      Theme.of(context).colorScheme.onSurface.withValues(alpha: .12),
                      Theme.of(context).colorScheme.surface,
                    )),
                  onPressed: null,
                  child: const Text('Disabled'),
                ),
              ),
              ButtonMaterialSurface(
                color: Theme.of(context).colorScheme.surface,
                shape: const StadiumBorder(),
                child: OutlinedButton(
                  style: buttonMaterialStyleOf(context,
                    OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                    ),
                    surfaceColor: Theme.of(context).colorScheme.surface),
                  onPressed: () => taps++,
                  child: const Text('Leave'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'micaAlt', 'opacity': .35},
    });
    await tester.pumpWidget(app(appearance));
    expect(find.byType(LocalMaterialPane), findsNothing);
    final filled = tester.widget<FilledButton>(find.byKey(const ValueKey('enabled-button')));
    expect(filled.style!.backgroundColor, isNull);
    expect(filled.style!.foregroundColor, isNull);
    await tester.tap(find.byTooltip('Status'));
    await tester.tap(find.text('Restart'));
    await tester.tap(find.text('Disabled'));
    await tester.tap(find.text('Leave'));
    expect(taps, 3);

    await tester.pumpWidget(app(defaultMaterialAppearance));
    await tester.pumpAndSettle();
    expect(find.byType(LocalMaterialPane), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('interactive dashboard blocks keep their Stable 1.2.1 fill', (tester) async {
    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'micaAlt', 'opacity': .35},
    });
    var taps = 0;
    Widget app({required bool interactive}) => MaterialApp(
      theme: ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
      home: Scaffold(
        body: Center(
          child: DashboardBlock(
            radius: 16,
            color: const Color(0xFF404040),
            onTap: interactive ? () => taps++ : null,
            child: const Text('Block'),
          ),
        ),
      ),
    );

    await tester.pumpWidget(app(interactive: true));
    expect(find.byType(LocalMaterialPane), findsNothing);
    await tester.tap(find.text('Block'));
    expect(taps, 1);
    await tester.pumpWidget(app(interactive: false));
    expect(find.byType(LocalMaterialPane), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dialog actions use button material and preserve state semantics', (tester) async {
    var taps = 0;
    Widget app(MaterialAppearance settings) => MaterialApp(
      theme: ThemeData(extensions: [MaterialAppearanceTheme(settings)]),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: AlertActions(actions: [
              TextButton(
                onPressed: null,
                child: const Text('Disabled action'),
              ),
              TextButton(
                onPressed: () => taps++,
                child: const Text('Cancel action'),
              ),
              TextButton(
                onPressed: () => taps++,
                child: const Text('Confirm action'),
              ),
            ]),
          ),
        ),
      ),
    );

    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'mica', 'opacity': .45},
    });
    await tester.pumpWidget(app(appearance));
    await tester.pumpAndSettle();

    final panes = tester.widgetList<LocalMaterialPane>(
      find.byType(LocalMaterialPane),
    ).toList();
    expect(panes, hasLength(3));
    expect(panes[0].appearance, appearance.button);
    expect(panes[1].appearance, appearance.button);
    expect(panes[2].appearance, appearance.button);
    expect(panes[0].color, panes[1].color);
    final scheme = Theme.of(tester.element(find.text('Confirm action'))).colorScheme;
    expect(panes[2].color, scheme.primary);

    final confirmStyle = TextButtonTheme.of(
      tester.element(find.text('Confirm action')),
    ).style!;
    final confirmForeground = confirmStyle.foregroundColor!.resolve({});
    expect(confirmForeground, isNotNull);
    final confirmBackground = PaneBackdropEstimate.maybeOf(
      tester.element(find.text('Confirm action')),
    )!;
    expect(
      foregroundContrast(confirmForeground!, confirmBackground),
      greaterThanOrEqualTo(4.5),
    );

    final disabledStyle = TextButtonTheme.of(
      tester.element(find.text('Disabled action')),
    ).style!;
    expect(
      disabledStyle.foregroundColor!.resolve({WidgetState.disabled}),
      scheme.onSurface.withValues(alpha: .38),
    );
    final pressedLayer = confirmStyle.backgroundBuilder!(
      tester.element(find.text('Confirm action')),
      {WidgetState.pressed},
      const SizedBox.shrink(),
    ) as LocalMaterialPane;
    expect(pressedLayer.color, isNot(scheme.primary));
    final disabledLayer = disabledStyle.backgroundBuilder!(
      tester.element(find.text('Disabled action')),
      {WidgetState.disabled},
      const SizedBox.shrink(),
    ) as LocalMaterialPane;
    expect(disabledLayer.color, panes[0].color);

    await tester.tap(find.text('Disabled action'));
    await tester.tap(find.text('Cancel action'));
    await tester.tap(find.text('Confirm action'));
    expect(taps, 2);

    await tester.pumpWidget(app(defaultMaterialAppearance));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(LocalMaterialPane), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('segmented controls keep their Stable 1.2.1 solid surface', (tester) async {
    var selected = 'one';
    Widget app(MaterialAppearance appearance) => MaterialApp(
      theme: ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => SegmentedControl<String>(
            segments: const [('one', 'One'), ('two', 'Two')],
            value: selected,
            onChanged: (value) => setState(() => selected = value),
          ),
        ),
      ),
    );

    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'acrylic', 'opacity': .3, 'blur': 8},
    });
    await tester.pumpWidget(app(appearance));
    expect(find.byType(LocalMaterialPane), findsNothing);
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, 'two');
    expect(find.byType(LocalMaterialPane), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('segmented controls ignore later button material settings', (tester) async {
    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'mica', 'opacity': 0},
    });
    final scheme = const ColorScheme.light();
    var selected = 'one';
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(
        colorScheme: scheme,
        extensions: [MaterialAppearanceTheme(appearance)],
      ),
      home: Scaffold(
        body: PaneBackdropEstimate(
          color: Colors.black,
          child: StatefulBuilder(
            builder: (context, setState) => SegmentedControl<String>(
              segments: const [('one', 'One'), ('two', 'Two')],
              value: selected,
              onChanged: (value) => setState(() => selected = value),
            ),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(LocalMaterialPane), findsNothing);
    Color? labelColor(String label) =>
        DefaultTextStyle.of(tester.element(find.text(label))).style.color;
    expect(labelColor('One'), scheme.onPrimary);
    expect(labelColor('Two'), scheme.onSurfaceVariant);
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, 'two');
    expect(labelColor('Two'), scheme.onPrimary);
    expect(labelColor('One'), scheme.onSurfaceVariant);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ordinary nested buttons ignore later button material settings', (tester) async {
    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'acrylic', 'opacity': 0, 'blur': 8},
    });
    final scheme = const ColorScheme.light().copyWith(
      surface: Colors.white,
      onPrimary: Colors.white,
    );
    var taps = 0;
    Widget scene(Color parent) => MaterialApp(
      theme: ThemeData(
        colorScheme: scheme,
        extensions: [MaterialAppearanceTheme(appearance)],
      ),
      home: Scaffold(
        body: PaneBackdropEstimate(
          color: parent,
          child: Builder(
            builder: (context) => ButtonMaterialSurface(
              color: scheme.primary,
              shape: const StadiumBorder(),
              child: FilledButton(
                style: buttonMaterialStyleOf(
                  context,
                  FilledButton.styleFrom(foregroundColor: Colors.white),
                  surfaceColor: scheme.primary,
                ),
                onPressed: () => taps++,
                child: const Text('Nested button'),
              ),
            ),
          ),
        ),
      ),
    );
    for (final parent in [const Color(0xFF151515), Colors.white]) {
      await tester.pumpWidget(scene(parent));
      await tester.pumpAndSettle();
      final label = find.text('Nested button');
      final background = PaneBackdropEstimate.maybeOf(tester.element(label))!;
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      final foreground = button.style!.foregroundColor!.resolve({})!;
      expect(find.byType(LocalMaterialPane), findsNothing);
      expect(background, parent);
      expect(foreground, Colors.white);
      expect(foregroundContrast(foreground, scheme.primary), greaterThanOrEqualTo(4.5));
      await tester.tap(label);
    }
    expect(taps, 2);
    expect(tester.takeException(), isNull);
  });

  test('enabled text meets estimated AA on tinted local surfaces', () {
    for (final brightness in Brightness.values) {
      for (final seed in [Colors.blue, Colors.red, Colors.green]) {
        final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
        for (final effect in MaterialEffect.values) {
          for (final opacity in [0.0, .25, .5, 1.0]) {
            final fill = paneColor(scheme.surface, scheme,
                (effect: effect, opacity: opacity, blur: 12.0, tint: 1.0));
            final background = estimatedBackdrop(scheme, fill);
            for (final preferred in [scheme.onSurface, scheme.onSurfaceVariant, scheme.primary]) {
              final foreground = readableForeground(preferred, background);
              expect(foregroundContrast(foreground, background), greaterThanOrEqualTo(4.5));
            }
          }
        }
      }
    }
  });

  test('opaque stays opaque and acrylic respects local opacity', () {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.blue);
    final opaque = paneColor(scheme.surface, scheme, defaultPaneAppearance);
    expect(opaque.a, 1);
    final pane = decodePane({'effect': 'acrylic', 'opacity': .4})!;
    expect(paneColor(scheme.surface, scheme, pane).a, closeTo(.4, .0001));
  });

  // The row and field controls the settings menus carry are one surface class,
  // so the material setting has to answer for them the way it answers for the
  // card on the Theme page. They take the sampled colour of that class instead
  // of a pane of their own: they already sit on a surface the material frosts,
  // and a pane inside that pane is the retired behaviour.
  testWidgets(
    'menu row and field controls follow the card material setting',
    (tester) async {
      final scheme = ColorScheme.fromSeed(seedColor: Colors.indigo);
      final appearance = decodeMaterialAppearance({
        'card': {'effect': 'mica', 'opacity': .65, 'blur': 10, 'tint': .5},
      });
      Color? base;
      Color? fieldFill;

      Future<Map<String, Color>> fillsFor(
        MaterialAppearance? settings,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: scheme,
              extensions: [
                if (settings != null) MaterialAppearanceTheme(settings),
              ],
            ),
            home: Scaffold(
              body: Center(
                child: Column(
                  children: [
                    const CommonChip(label: 'Row chip'),
                    const MetaChip(label: 'Meta'),
                    SegmentedControl<String>(
                      segments: const [('one', 'One'), ('two', 'Two')],
                      value: 'one',
                      onChanged: (_) {},
                    ),
                    FilledInputTheme(
                      child: Builder(
                        builder: (context) {
                          fieldFill = InputDecorationTheme.of(context).fillColor;
                          return const SizedBox();
                        },
                      ),
                    ),
                    Builder(
                      builder: (context) {
                        base = context.raisedSurfaceLevel.colorOf(
                          context.colorScheme,
                        );
                        return const SizedBox();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final chip = tester.widget<Material>(
          find.descendant(
            of: find.byType(CommonChip),
            matching: find.byType(Material),
          ),
        ).color!;
        final meta = (tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(MetaChip),
            matching: find.byType(DecoratedBox),
          ).first,
        ).decoration as ShapeDecoration).color;
        final control = (tester.widget<DecoratedBox>(
          find.descendant(
            of: find.byType(SegmentedControl<String>),
            matching: find.byType(DecoratedBox),
          ).first,
        ).decoration as ShapeDecoration).color;
        return {
          'base': base!,
          'chip': chip,
          'meta': meta!,
          'control': control!,
          'field': fieldFill!,
        };
      }

      final plain = await fillsFor(null);
      debugPrint('no material: $plain');
      expect(base, isNotNull);
      for (final key in ['chip', 'meta', 'control', 'field']) {
        expect(
          plain[key]!,
          plain['base']!,
          reason: '$key does not start on its layer colour',
        );
      }

      final governed = await fillsFor(appearance);
      debugPrint('card material: $governed');
      debugPrint('expected: ${paneColor(plain['base']!, scheme, appearance.card!)}');
      final expected = paneColor(plain['base']!, scheme, appearance.card!);
      expect(expected, isNot(plain['base']!));
      for (final key in ['chip', 'meta', 'control', 'field']) {
        expect(
          governed[key]!,
          expected,
          reason: '$key ignores the card material setting',
        );
      }
      expect(
        governed['base']!,
        plain['base']!,
        reason: 'the class must still be measured from the same layer',
      );
      expect(
        find.byType(LocalMaterialPane),
        findsNothing,
        reason: 'a governed row must not stack a pane inside the menu pane',
      );
      expect(tester.takeException(), isNull);
    },
  );
}
