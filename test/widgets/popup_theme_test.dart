import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart' show BackdropFilter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

ThemeData _theme(
  Brightness brightness, {
  MaterialAppearance? materialAppearance,
  TargetPlatform platform = TargetPlatform.macOS,
}) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: brightness,
  );
  return ThemeData(
    platform: platform,
    colorScheme: colorScheme,
    extensions: [
      if (brightness == Brightness.dark)
        ElevatedColorScheme(colorScheme.elevated),
      if (materialAppearance != null)
        MaterialAppearanceTheme(materialAppearance),
    ],
  );
}

Color _floatingFill(ColorScheme colorScheme) =>
    SurfaceLevel.floatingOf(colorScheme).colorOf(colorScheme);

Future<ValueNotifier<ThemeMode>> _pumpPage(
  WidgetTester tester, {
  required WidgetBuilder body,
  MaterialAppearance? materialAppearance,
  TargetPlatform platform = TargetPlatform.macOS,
}) async {
  const size = Size(400, 800);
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
          theme: _theme(
            Brightness.light,
            materialAppearance: materialAppearance,
            platform: platform,
          ),
          darkTheme: _theme(
            Brightness.dark,
            materialAppearance: materialAppearance,
            platform: platform,
          ),
          themeMode: themeMode,
          child: CommonScaffold(
            title: 'Page',
            body: Builder(builder: body),
          ),
        ),
      ),
    ),
  );
  return mode;
}

void main() {
  testWidgets('Windows menus match the workspace color in both themes', (tester) async {
    for (final brightness in Brightness.values) {
      final scheme = ColorScheme.fromSeed(seedColor: Colors.blue, brightness: brightness);
      late Color fill;
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(platform: TargetPlatform.windows, colorScheme: scheme),
        home: Builder(builder: (context) {
          fill = popupSurfaceOf(context);
          return const SizedBox.shrink();
        }),
      ));
      expect(fill, panelSurfaceOf(scheme));
      expect(fill.a, 1);
    }
  });

  late PopupOpen open;
  final popupBox = CommonPopupBox(
    targetBuilder: (value) {
      open = value;
      return const SizedBox(width: 40, height: 40);
    },
    popupBuilder: (_) =>
        const CommonPopupMenu(items: [CommonPopupMenuItem(label: 'item')]),
  );

  Color fillOf(WidgetTester tester) =>
      tester.widget<PopupMenuCard>(find.byType(PopupMenuCard)).fill;

  final light = _theme(Brightness.light);
  final dark = _theme(Brightness.dark);

  testWidgets('an open popup takes a new app theme', (tester) async {
    final mode = await _pumpPage(tester, body: (_) => Center(child: popupBox));
    open();
    await tester.pumpAndSettle();
    expect(fillOf(tester), _floatingFill(light.colorScheme));

    mode.value = ThemeMode.dark;
    await tester.pumpAndSettle();

    expect(fillOf(tester), _floatingFill(dark.colorScheme));
  });

  testWidgets('popup menus use the independent menu material settings', (
    tester,
  ) async {
    final appearance = decodeMaterialAppearance({
      'card': {'effect': 'mica', 'opacity': .65},
      'menu': {
        'effect': 'acrylic',
        'opacity': 0,
        'blur': 18,
        'tint': .7,
      },
    });
    await _pumpPage(
      tester,
      body: (_) => Center(child: popupBox),
      materialAppearance: appearance,
      platform: TargetPlatform.windows,
    );
    open();
    await tester.pumpAndSettle();

    final card = tester.widget<PopupMenuCard>(
      find.byType(PopupMenuCard).first,
    );
    expect(card.fill, Colors.transparent);
    final pane = tester.widget<LocalMaterialPane>(
      find.byWidgetPredicate(
        (widget) =>
            widget is LocalMaterialPane &&
            widget.appearance == appearance.menu,
      ),
    );
    expect(pane.appearance, isNot(appearance.card));
    expect(pane.appearance.opacity, 0);
    expect(pane.appearance.blur, 18);
    expect(pane.color, panelSurfaceOf(_theme(Brightness.light).colorScheme));
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('a popup opened in a sheet keeps its lift in a new app theme', (
    tester,
  ) async {
    final mode = await _pumpPage(
      tester,
      body: (context) => TextButton(
        onPressed: () => showSheet<void>(
          context: context,
          builder: (_) => Center(child: popupBox),
        ),
        child: const Text('open'),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    open();
    await tester.pumpAndSettle();
    expect(fillOf(tester), _floatingFill(light.colorScheme));

    mode.value = ThemeMode.dark;
    await tester.pumpAndSettle();

    final elevated = dark.extension<ElevatedColorScheme>()!.colorScheme;
    expect(_floatingFill(elevated), isNot(_floatingFill(dark.colorScheme)));
    expect(fillOf(tester), _floatingFill(elevated));
  });
}
