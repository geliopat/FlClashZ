import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/sheet.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

ThemeData _theme(Brightness brightness, {MaterialAppearance? appearance}) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: brightness,
  ),
  extensions: [
    if (appearance != null) MaterialAppearanceTheme(appearance),
  ],
);

Future<ValueNotifier<ThemeMode>> _openFromPage(
  WidgetTester tester, {
  required Size size,
  required void Function(BuildContext context) open,
  MaterialAppearance? appearance,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final mode = ValueNotifier(ThemeMode.light);
  addTearDown(mode.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [viewSizeProvider.overrideWithBuild((_, _) => size)],
      child: ValueListenableBuilder(
        valueListenable: mode,
        builder: (_, themeMode, _) => TestApp(
          theme: _theme(Brightness.light, appearance: appearance),
          darkTheme: _theme(Brightness.dark, appearance: appearance),
          themeMode: themeMode,
          child: CommonScaffold(
            title: 'Page',
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => open(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return mode;
}

Color? _sheetColor(WidgetTester tester) => tester
    .widget<Material>(
      find
          .ancestor(of: find.text('sheet'), matching: find.byType(Material))
          .first,
    )
    .color;

void main() {
  final darkSheetColor = SurfaceLevel.page.colorOf(
    _theme(Brightness.dark).colorScheme,
  );

  testWidgets('a side sheet keeps its plain surface now that the menu pane '
      'is retired', (tester) async {
    final appearance = decodeMaterialAppearance({
      'card': {'opacity': .7, 'tint': .4},
      'button': {'opacity': .5, 'tint': .2},
    });
    await _openFromPage(
      tester,
      size: const Size(1200, 800),
      appearance: appearance,
      open: (context) => showSheet<void>(
        context: context,
        // The default desktop side-sheet surface used to follow the retired
        // menu pane; it now stays on the plain theme colour.
        builder: (_) => const Text('menu content'),
      ),
    );

    expect(find.byType(LocalMaterialPane), findsNothing);
  });

  testWidgets('extend side sheets keep their plain surface', (
    tester,
  ) async {
    final appearance = decodeMaterialAppearance({
      'card': {'opacity': .4, 'tint': .6},
    });
    await _openFromPage(
      tester,
      size: const Size(1200, 800),
      appearance: appearance,
      open: (context) => showExtend<void>(
        context,
        builder: (_) => const Text('sheet'),
      ),
    );
    expect(find.byType(LocalMaterialPane), findsNothing);
  });

  testWidgets('desktop snap sheets keep their plain surface', (
    tester,
  ) async {
    final appearance = decodeMaterialAppearance({
      'button': {'opacity': .3, 'tint': .7},
    });
    await _openFromPage(
      tester,
      size: const Size(1200, 800),
      appearance: appearance,
      open: (context) => showSnapSheet<void>(
        context,
        builder: (_, _) => const Text('sheet'),
      ),
    );
    expect(find.byType(LocalMaterialPane), findsNothing);
  });

  testWidgets('a side sheet can explicitly keep its opaque surface', (
    tester,
  ) async {
    final appearance = decodeMaterialAppearance({
      'menu': {'effect': 'acrylic', 'opacity': .35, 'blur': 16, 'tint': .6},
    });
    await _openFromPage(
      tester,
      size: const Size(1200, 800),
      appearance: appearance,
      open: (context) => showSheet<void>(
        context: context,
        props: const SheetProps(materialSurface: null),
        builder: (_) => const Text('sheet'),
      ),
    );
    expect(find.byType(LocalMaterialPane), findsNothing);
  });

  testWidgets('mobile bottom sheets keep their existing surface', (
    tester,
  ) async {
    final appearance = decodeMaterialAppearance({
      'menu': {'effect': 'acrylic', 'opacity': .35, 'blur': 16, 'tint': .6},
    });
    await _openFromPage(
      tester,
      size: const Size(400, 800),
      appearance: appearance,
      open: (context) => showSheet<void>(
        context: context,
        builder: (_) => const Text('sheet'),
      ),
    );
    expect(find.byType(LocalMaterialPane), findsNothing);
  });

  testWidgets('form sheets do not inherit menu material', (tester) async {
    final appearance = decodeMaterialAppearance({
      'menu': {'effect': 'acrylic', 'opacity': .35, 'blur': 16, 'tint': .6},
    });
    await _openFromPage(
      tester,
      size: const Size(1200, 800),
      appearance: appearance,
      open: (context) => showFormSheet<void>(
        context: context,
        builder: (_) => const Text('sheet'),
      ),
    );
    expect(find.byType(LocalMaterialPane), findsNothing);
  });

  for (final (kind, size, type, show) in [
    ('bottom sheet', const Size(400, 800), SheetType.bottomSheet, showSheet),
    ('side sheet', const Size(1200, 800), SheetType.sideSheet, showSheet),
    ('form sheet', const Size(1200, 800), SheetType.formSheet, showFormSheet),
  ]) {
    testWidgets('an open $kind takes a new app theme', (tester) async {
      final mode = await _openFromPage(
        tester,
        size: size,
        open: (context) =>
            show<void>(context: context, builder: (_) => const Text('sheet')),
      );
      expect(SheetProvider.of(tester.element(find.text('sheet')))?.type, type);
      expect(_sheetColor(tester), isNot(darkSheetColor));

      mode.value = ThemeMode.dark;
      await tester.pumpAndSettle();

      expect(_sheetColor(tester), darkSheetColor);
    });
  }
}
