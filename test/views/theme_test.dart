import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/constant.dart';
import 'package:flutter/gestures.dart';
import 'package:fl_clash/common/system_fonts.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/appearance.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/material_appearance.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/font_family.dart';
import 'package:fl_clash/ui/button.dart';
import 'package:fl_clash/ui/card_surface.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:fl_clash/views/theme_preview.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(TestProfiles.new)],
    );
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(1400, 2400);
  });

  tearDown(() => container.dispose());

  Future<void> pumpThemeView(
    WidgetTester tester, {
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(1400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(theme: theme, child: const ThemeView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  ThemeProps readTheme() => container.read(themeSettingProvider);

  Finder section(String key) => find.byKey(ValueKey(key));
  Finder inSection(String key, Finder matching) =>
      find.descendant(of: section(key), matching: matching);
  Future<void> revealSection(WidgetTester tester, String key) async {
    await tester.scrollUntilVisible(
      section(key), 400, scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(section(key));
    await tester.pumpAndSettle();
  }

  testWidgets('Windows appearance settings have separate material cards', (
    tester,
  ) async {
    await pumpThemeView(tester);
    const keys = [
      'theme-window-material-card',
      'theme-card-material-card',
      'theme-button-material-card',
      'theme-menu-material-card',
      'theme-glow-card',
      'theme-material-preview',
    ];
    if (!Platform.isWindows || safeModeBuild) {
      expect(section(keys.first), findsNothing);
      return;
    }
    for (final key in keys) {
      await revealSection(tester, key);
      expect(inSection(key, find.byType(LocalMaterialPane)), findsWidgets);
    }
    await revealSection(tester, keys.first);
    final window = tester.getRect(section(keys.first));
    expect(window.left, greaterThanOrEqualTo(0));
    expect(window.right, lessThanOrEqualTo(1400));
    await revealSection(tester, keys[1]);
    expect(
      inSection(keys[1], find.byTooltip('Reset')),
      findsOneWidget,
    );
    await revealSection(tester, keys[3]);
    expect(inSection(keys[3], find.text('Menu material')), findsOneWidget);
    expect(
      inSection(keys[3], find.byTooltip('Reset')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('material preview follows all four surfaces and hover intensity', (
    tester,
  ) async {
    if (!Platform.isWindows || safeModeBuild) return;
    SharedPreferences.setMockInitialValues({
      'theme.windowMaterial': 'acrylic',
    });
    final initial = decodeMaterialAppearance({
      'card': {'effect': 'mica', 'opacity': .6, 'tint': .2},
      'button': {'effect': 'micaAlt', 'opacity': .5, 'tint': .3},
      'menu': {'effect': 'acrylic', 'opacity': .35, 'blur': 14, 'tint': .7},
    });
    container.read(materialAppearanceProvider.notifier).preview(initial);
    container.read(glowIntensityProvider.notifier).preview(.4);
    await pumpThemeView(tester);
    await revealSection(tester, 'theme-material-preview');

    for (final label in ['Window', 'Card', 'Button', 'Menu']) {
      expect(inSection('theme-material-preview', find.text(label)), findsOneWidget);
    }
    PaneAppearance previewAppearance(String key) => tester
        .widget<LocalMaterialPane>(
          find.descendant(
            of: find.byKey(ValueKey(key)),
            matching: find.byType(LocalMaterialPane),
          ),
        )
        .appearance;
    expect(previewAppearance('theme-preview-window').effect, MaterialEffect.acrylic);
    expect(previewAppearance('theme-preview-card'), initial.card);
    expect(previewAppearance('theme-preview-button'), initial.button);
    expect(previewAppearance('theme-preview-menu'), initial.menu);

    final restart = find.text('Restart core');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(restart));
    await mouse.moveTo(tester.getCenter(restart));
    await tester.pump();
    expect(tester.widget<Text>(restart).style?.shadows, isNotEmpty);
    await mouse.moveTo(tester.getCenter(find.text('Material preview')));
    await tester.pump();
    expect(tester.widget<Text>(restart).style?.shadows, isEmpty);
    await mouse.removePointer();
    expect(tester.takeException(), isNull);
  });

  testWidgets('resetting glow restores the saved default without changing materials', (
    tester,
  ) async {
    if (!Platform.isWindows || safeModeBuild) return;
    SharedPreferences.setMockInitialValues({
      glowIntensityPreferenceKey: 0.0,
    });
    final initial = decodeMaterialAppearance({
      'card': {'effect': 'mica', 'opacity': .6},
      'button': {'effect': 'acrylic', 'opacity': .4, 'blur': 10},
      'menu': {'effect': 'micaAlt', 'opacity': .3},
    });
    container.read(materialAppearanceProvider.notifier).preview(initial);
    container.read(glowIntensityProvider.notifier).preview(0);
    await pumpThemeView(tester);
    await revealSection(tester, 'theme-glow-card');
    expect(inSection('theme-glow-card', find.text('0%')), findsOneWidget);

    await tester.tap(inSection('theme-glow-card', find.byTooltip('Reset')));
    await tester.pumpAndSettle();

    expect(container.read(glowIntensityProvider), 1.0);
    expect(inSection('theme-glow-card', find.text('100%')), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getDouble(glowIntensityPreferenceKey), 1.0);
    expect(container.read(materialAppearanceProvider), initial);
    expect(tester.takeException(), isNull);
  });

  testWidgets('resetting menu material leaves card and button settings intact', (
    tester,
  ) async {
    if (!Platform.isWindows || safeModeBuild) return;
    SharedPreferences.setMockInitialValues({});
    final initial = decodeMaterialAppearance({
      'card': {'effect': 'mica', 'opacity': .6},
      'button': {'effect': 'acrylic', 'opacity': .4, 'blur': 10},
      'menu': {'effect': 'micaAlt', 'opacity': .3, 'tint': .7},
    });
    container.read(materialAppearanceProvider.notifier).preview(initial);
    await pumpThemeView(tester);
    await revealSection(tester, 'theme-menu-material-card');
    await tester.tap(
      inSection('theme-menu-material-card', find.byTooltip('Reset')),
    );
    await tester.pumpAndSettle();

    final updated = container.read(materialAppearanceProvider);
    expect(updated.menu, isNull);
    expect(updated.card, initial.card);
    expect(updated.button, initial.button);
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme panels use independent card and button materials', (
    tester,
  ) async {
    if (!Platform.isWindows || safeModeBuild) return;
    final initial = decodeMaterialAppearance({
      'card': {'effect': 'acrylic', 'opacity': 0, 'blur': 18, 'tint': .6},
      'button': {'effect': 'mica', 'opacity': .55, 'tint': .7},
    });
    container.read(materialAppearanceProvider.notifier).preview(initial);
    await pumpThemeView(
      tester,
      theme: ThemeData.light().copyWith(
        extensions: [MaterialAppearanceTheme(initial)],
      ),
    );

    await revealSection(tester, 'theme-primary-color');
    void expectCardMaterial(String sectionKey) {
      final cards = inSection(sectionKey, find.byType(CardSurface));
      expect(cards, findsWidgets);
      for (final card in cards.evaluate()) {
        final panes = find.descendant(
          of: find.byWidget(card.widget),
          matching: find.byType(LocalMaterialPane),
        );
        expect(panes, findsWidgets);
        // A card can contain nested button panes; its own pane is the first
        // descendant and must use the independent card setting.
        expect(
          tester.widget<LocalMaterialPane>(panes.first).appearance,
          initial.card,
        );
      }
    }

    expectCardMaterial('theme-primary-color');

    final addButton = inSection(
      'theme-primary-color',
      find.byType(ButtonMaterialSurface),
    );
    expect(addButton, findsOneWidget);
    final addPane = tester.widget<LocalMaterialPane>(
      find.descendant(
        of: addButton,
        matching: find.byType(LocalMaterialPane),
      ),
    );
    expect(addPane.appearance, initial.button);

    await revealSection(tester, 'theme-text-scale');
    expectCardMaterial('theme-text-scale');

    await revealSection(tester, 'theme-font-family');
    expectCardMaterial('theme-font-family');
    expect(tester.takeException(), isNull);
  });

  group('theme mode', () {
    testWidgets('defaults to following the system', (tester) async {
      await pumpThemeView(tester);

      expect(readTheme().themeMode, ThemeMode.system);
    });

    testWidgets('switches to light and back to dark', (tester) async {
      await pumpThemeView(tester);

      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(readTheme().themeMode, ThemeMode.light);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(readTheme().themeMode, ThemeMode.dark);

      await tester.tap(find.text('Auto'));
      await tester.pumpAndSettle();
      expect(readTheme().themeMode, ThemeMode.system);
    });
  });

  group('primary color', () {
    Finder swatch(int color) => find.byWidgetPredicate(
      (widget) =>
          widget is Semantics && widget.properties.label == Color(color).hex,
    );

    testWidgets('starts on blue among the system colors', (tester) async {
      container
          .read(themeSettingProvider.notifier)
          .update((_) => defaultThemeProps);
      await pumpThemeView(tester);

      expect(readTheme().primaryColor, defaultPrimaryColor);
      for (final color in defaultPrimaryColors) {
        expect(swatch(color), findsOneWidget);
      }
      expect(inSection('theme-primary-color', find.byTooltip('Reset')), findsNothing);
    });

    testWidgets('picks a color and the style of its scheme', (tester) async {
      await pumpThemeView(tester);

      await tester.tap(swatch(0xFFCB30E0));
      await tester.pumpAndSettle();
      expect(readTheme().primaryColor, 0xFFCB30E0);

      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.label == 'Follow system',
        ),
      );
      await tester.pumpAndSettle();
      expect(readTheme().primaryColor, isNull);

      await tester.tap(find.text('Color style'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Soft').last);
      await tester.pumpAndSettle();
      expect(readTheme().colorStyle, ColorStyle.soft);
    });

    testWidgets('color style menu hands the color setting back to provider', (
      tester,
    ) async {
      container.dispose();
      container = ProviderContainer(
        overrides: [
          profilesProvider.overrideWith(TestProfiles.new),
          managedSettingsProvider.overrideWithValue({'view.app.color'}),
        ],
      );
      globalState.container = container;
      container.read(viewSizeProvider.notifier).value = const Size(1400, 2400);
      container.read(appSettingProvider.notifier).update(
        (state) => state.copyWith(ownedSettings: {'view.app.color'}),
      );

      await pumpThemeView(tester);
      await tester.tap(find.text('Color style'));
      await tester.pumpAndSettle();
      expect(find.text('Hand back to provider'), findsOneWidget);
      await tester.tap(find.text('Hand back to provider'));
      await tester.pumpAndSettle();
      expect(container.read(appSettingProvider).ownedSettings, isEmpty);
    });

    testWidgets('deletes a color from its context menu', (tester) async {
      await pumpThemeView(tester);
      await tester.tap(swatch(0xFFFF8D28));
      await tester.pumpAndSettle();

      await tester.longPress(swatch(0xFFFF8D28));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(readTheme().primaryColors, isNot(contains(0xFFFF8D28)));
      expect(readTheme().primaryColor, defaultPrimaryColor);
      expect(swatch(0xFFFF8D28), findsNothing);
    });

    Future<void> editColor(WidgetTester tester, int color, String hex) async {
      await tester.longPress(swatch(color));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(HexColorField),
          matching: find.byType(TextField),
        ),
        hex,
      );
      await tester.pump();
      await tester.tap(find.byTooltip('Confirm'));
      await tester.pumpAndSettle();
    }

    testWidgets('edits a color in place from its context menu', (tester) async {
      await pumpThemeView(tester);
      await tester.tap(swatch(0xFFFF8D28));
      await tester.pumpAndSettle();
      final index = readTheme().primaryColors.indexOf(0xFFFF8D28);

      await editColor(tester, 0xFFFF8D28, '123456');

      expect(readTheme().primaryColors, isNot(contains(0xFFFF8D28)));
      expect(readTheme().primaryColors[index], 0xFF123456);
      expect(readTheme().primaryColor, 0xFF123456);
      expect(swatch(0xFF123456), findsOneWidget);
    });

    testWidgets('merges a color edited into one already listed', (
      tester,
    ) async {
      await pumpThemeView(tester);
      await tester.tap(swatch(0xFF007AFF));
      await tester.pumpAndSettle();
      final count = readTheme().primaryColors.length;

      await editColor(tester, 0xFFCB30E0, '007AFF');

      expect(readTheme().primaryColors, hasLength(count - 1));
      expect(readTheme().primaryColors, isNot(contains(0xFFCB30E0)));
      expect(readTheme().primaryColor, 0xFF007AFF);
      expect(swatch(0xFF007AFF), findsOneWidget);
    });

    testWidgets('adds a custom color once and selects it', (tester) async {
      await pumpThemeView(tester);
      final count = readTheme().primaryColors.length;

      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byTooltip('Add'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.descendant(
            of: find.byType(HexColorField),
            matching: find.byType(TextField),
          ),
          '123456',
        );
        await tester.pump();
        await tester.tap(find.byTooltip('Confirm'));
        await tester.pumpAndSettle();
      }

      expect(readTheme().primaryColors, hasLength(count + 1));
      expect(readTheme().primaryColors.last, 0xFF123456);
      expect(readTheme().primaryColor, 0xFF123456);
      expect(swatch(0xFF123456), findsOneWidget);
    });

    testWidgets('keeps the custom color palette clear of the edge back '
        'swipe', (tester) async {
      const size = Size(400, 860);
      container.read(viewSizeProvider.notifier).value = size;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.view.systemGestureInsets = const FakeViewPadding(
        left: 30,
        right: 30,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const TestApp(child: ThemeView()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byTooltip('Add'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.byTooltip('Add'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add'));
      await tester.pumpAndSettle();

      final pad = tester.getRect(
        find.descendant(
          of: find.byType(Palette),
          matching: find.byType(AspectRatio),
        ),
      );
      expect(pad.left, 30);
      expect(pad.right, size.width - 30);
    });
  });

  group('removed materials', () {
    testWidgets('does not expose the removed Liquid Glass setting', (
      tester,
    ) async {
      await pumpThemeView(tester);
      expect(find.text('Liquid Glass'), findsNothing);
      expect(
        find.byKey(const ValueKey('theme-choice-liquidGlass')),
        findsNothing,
      );
    });
  });

  group('pure black', () {
    testWidgets('switches both ways', (tester) async {
      await pumpThemeView(tester);

      expect(readTheme().pureBlack, isFalse);

      await tester.tap(find.text('Pure black'));
      await tester.pumpAndSettle();
      expect(readTheme().pureBlack, isTrue);

      await tester.tap(inSection('theme-choice-pureBlack', find.text('Standard')));
      await tester.pumpAndSettle();
      expect(readTheme().pureBlack, isFalse);
    });
  });

  group('home navigation', () {
    AppSettingProps readSetting() => container.read(appSettingProvider);

    testWidgets('picks a floating or docked bottom bar', (tester) async {
      await pumpThemeView(tester);

      expect(readSetting().floatingNavigationBar, isTrue);

      await tester.tap(find.text('Docked'));
      await tester.pumpAndSettle();
      expect(readSetting().floatingNavigationBar, isFalse);

      await tester.tap(find.text('Floating'));
      await tester.pumpAndSettle();
      expect(readSetting().floatingNavigationBar, isTrue);
    });

    testWidgets('picks a sliding or fading tab switch', (tester) async {
      await pumpThemeView(tester);

      expect(readSetting().tabAnimation, TabAnimation.fade);

      await tester.tap(find.text('Slide'));
      await tester.pumpAndSettle();
      expect(readSetting().tabAnimation, TabAnimation.slide);

      await tester.tap(find.text('Fade'));
      await tester.pumpAndSettle();
      expect(readSetting().tabAnimation, TabAnimation.fade);
    });

    testWidgets('theme page contains no demonstration previews', (tester) async {
      await pumpThemeView(tester);
      expect(find.byType(ThemeLivePreview), findsNothing);
      expect(find.byType(MiniScreen), findsNothing);
      expect(find.byType(MiniScreenThumb), findsNothing);
      expect(find.byKey(const ValueKey('theme-material-preview-card')), findsNothing);
    });
  });

  group('font family', () {
    setUp(() {
      final reader = systemFontFamiliesReader;
      addTearDown(() => systemFontFamiliesReader = reader);
      systemFontFamiliesReader = () async => ['Alpha Sans', 'Beta Serif'];
    });

    Finder inPage(String text) => find.descendant(
      of: find.byType(FontFamilyView),
      matching: find.text(text),
    );

    final fontsIllustration = find.descendant(
      of: find.byType(FontFamilyView),
      matching: find.byKey(const ValueKey(NullStatusIllustration.fonts)),
    );

    String? previewFamilyOf(WidgetTester tester, String text) =>
        DefaultTextStyle.of(tester.element(inPage(text))).style.fontFamily;

    Future<void> pumpSettled(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    Future<void> openFonts(WidgetTester tester) async {
      await tester.tap(section('theme-font-selection'));
      await tester.pumpAndSettle();
      await pumpSettled(tester);
    }

    testWidgets('picks an installed font on its page and back to default', (
      tester,
    ) async {
      await pumpThemeView(tester);
      await revealSection(tester, 'theme-font-family');

      expect(readTheme().fontFamily, isNull);
      expect(inSection('theme-font-family', find.text('Default')), findsOneWidget);

      await openFonts(tester);
      expect(
        SheetProvider.of(tester.element(find.byType(FontFamilyView)))?.type,
        SheetType.sideSheet,
      );
      expect(inPage('Installed fonts'), findsOneWidget);
      expect(previewFamilyOf(tester, 'Beta Serif'), 'Beta Serif');

      await tester.tap(inPage('Beta Serif'));
      await tester.pumpAndSettle();
      expect(readTheme().fontFamily, 'Beta Serif');
      expect(find.byType(FontFamilyView), findsOneWidget);

      await tester.tap(inPage('Default'));
      await tester.pumpAndSettle();
      expect(readTheme().fontFamily, isNull);
    });

    testWidgets('lists the fonts as the sheet opens and gives the names '
        'their fonts once it has stopped', (tester) async {
      var reads = 0;
      systemFontFamiliesReader = () async {
        reads++;
        return ['Arrival Sans'];
      };
      await pumpThemeView(tester);
      await revealSection(tester, 'theme-font-family');

      await tester.tap(section('theme-font-selection'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 16));
      expect(reads, 1);
      expect(fontsIllustration, findsNothing);
      expect(inPage('Arrival Sans'), findsOneWidget);
      expect(
        isRouteMoving(tester.element(find.byType(FontFamilyView))),
        isTrue,
      );
      expect(previewFamilyOf(tester, 'Arrival Sans'), isNot('Arrival Sans'));

      await pumpSettled(tester);
      expect(previewFamilyOf(tester, 'Arrival Sans'), 'Arrival Sans');
    });

    testWidgets('shows the loading illustration while the fonts take long', (
      tester,
    ) async {
      final families = Completer<List<String>>();
      systemFontFamiliesReader = () => families.future;
      await pumpThemeView(tester);
      await revealSection(tester, 'theme-font-family');

      await tester.tap(section('theme-font-selection'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(fontsIllustration, findsNothing);

      await tester.pump(const Duration(milliseconds: 300));
      expect(fontsIllustration, findsOneWidget);
      expect(inPage('Default'), findsNothing);

      families.complete(['Alpha Sans']);
      await pumpSettled(tester);
      expect(inPage('Alpha Sans'), findsOneWidget);
      expect(fontsIllustration, findsNothing);
    });

    testWidgets('shows the chosen font name without a sample', (tester) async {
      container
          .read(themeSettingProvider.notifier)
          .update((state) => state.copyWith(fontFamily: 'Beta Serif'));
      await pumpThemeView(tester);
      await revealSection(tester, 'theme-font-family');

      expect(
        tester.widget<Text>(inSection('theme-font-family', find.text('Beta Serif'))).style?.fontFamily,
        'Beta Serif',
      );
      expect(inSection('theme-font-family', find.text('Aa')), findsNothing);
    });

    testWidgets('gives each name its own font one per frame', (tester) async {
      const families = ['Preview One', 'Preview Two', 'Preview Three'];
      var loaded = false;
      systemFontFamiliesReader = () async {
        loaded = true;
        return families;
      };
      await pumpThemeView(tester);
      await revealSection(tester, 'theme-font-family');
      await tester.tap(section('theme-font-selection'));
      for (var i = 0; i < 20 && !loaded; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(seconds: 1));

      int shown() => families
          .where(
            (family) =>
                inPage(family).evaluate().isNotEmpty &&
                previewFamilyOf(tester, family) == family,
          )
          .length;
      final counts = [shown()];
      while (counts.last < families.length && counts.length < 10) {
        await tester.pump();
        counts.add(shown());
      }

      expect(counts.first, lessThan(families.length));
      expect(counts.last, families.length);
      for (var i = 1; i < counts.length; i++) {
        expect(counts[i] - counts[i - 1], lessThanOrEqualTo(1));
      }
    });

    testWidgets('still offers the default when no font can be listed', (
      tester,
    ) async {
      systemFontFamiliesReader = () async => throw const OSError('fc', 1);
      await pumpThemeView(tester);
      await revealSection(tester, 'theme-font-family');

      await openFonts(tester);

      expect(inPage('Default'), findsOneWidget);
      expect(inPage('Installed fonts'), findsNothing);
      expect(fontsIllustration, findsNothing);
    });
  });

  group('text scale', () {
    testWidgets('follows the system until custom is picked', (tester) async {
      await pumpThemeView(tester);
      await revealSection(tester, 'theme-text-scale');

      expect(readTheme().textScale.enable, isFalse);
      expect(tester.widget<Slider>(inSection('theme-text-scale', find.byType(Slider))).onChanged, isNull);

      await tester.tap(inSection('theme-text-scale', find.text('Custom')));
      await tester.pumpAndSettle();

      expect(readTheme().textScale.enable, isTrue);
      expect(tester.widget<Slider>(inSection('theme-text-scale', find.byType(Slider))).onChanged, isNotNull);

      await tester.tap(inSection('theme-text-scale', find.text('Follow system')));
      await tester.pumpAndSettle();

      expect(readTheme().textScale.enable, isFalse);
    });

    testWidgets('writes the scale only when the drag ends', (tester) async {
      await pumpThemeView(tester);
      await revealSection(tester, 'theme-text-scale');
      await tester.tap(inSection('theme-text-scale', find.text('Custom')));
      await tester.pumpAndSettle();
      final before = readTheme().textScale.scale;

      final slider = inSection('theme-text-scale', find.byType(Slider));
      await tester.ensureVisible(slider);
      await tester.pumpAndSettle();
      final gesture = await tester.startGesture(tester.getCenter(slider));
      await gesture.moveBy(const Offset(120, 0));
      await tester.pump();
      expect(readTheme().textScale.scale, before);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(readTheme().textScale.scale, isNot(before));
    });

    testWidgets('resets a custom scale to 100%', (tester) async {
      container
          .read(themeSettingProvider.notifier)
          .update(
            (state) => state.copyWith.textScale(enable: true, scale: 1.2),
          );

      await pumpThemeView(tester);
      await revealSection(tester, 'theme-text-scale');

      expect(inSection('theme-text-scale', find.text('120%')), findsOneWidget);

      await tester.tap(inSection('theme-text-scale', find.byTooltip('Reset')));
      await tester.pumpAndSettle();

      expect(readTheme().textScale.scale, 1);
      expect(inSection('theme-text-scale', find.text('100%')), findsOneWidget);
    });
  });
}
