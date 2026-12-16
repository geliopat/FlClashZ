import 'package:fl_clash/manager/theme_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_color_utilities/material_color_utilities.dart'
    show Hct;
import 'package:material_ui/material_ui.dart';

import '../helpers/test_profiles.dart';

void main() {
  testWidgets('following the system picks up a font scale changed while the '
      'app runs', (tester) async {
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    double? scaled;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [profilesProvider.overrideWith(TestProfiles.new)],
        child: MaterialApp(
          home: ThemeManager(
            child: Builder(
              builder: (context) {
                scaled = MediaQuery.textScalerOf(context).scale(10);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );

    expect(scaled, 10);

    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    await tester.pump();

    expect(scaled, closeTo(13, 1e-9));
  });

  testWidgets('the window color mixes over the mode base', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final schemes = <ColorScheme>[];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (_, ref, _) {
            schemes.add(watchAppTheme(ref, Brightness.dark).colorScheme);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    bool near(Color a, Color b) =>
        (a.r - b.r).abs() < 0.02 &&
        (a.g - b.g).abs() < 0.02 &&
        (a.b - b.b).abs() < 0.02;

    // Without a window color the dark base keeps its near-black.
    expect(near(schemes.last.surface, const Color(0xFF0E0B0D)), isTrue);

    // A picked color at full intensity paints the window exactly that
    // color; zero intensity walks back to the mode base.
    final notifier = container.read(themeSettingProvider.notifier);
    notifier.value = notifier.value.copyWith(windowColor: 0xFFFF0000);
    await tester.pump();
    expect(near(schemes.last.surface, const Color(0xFFFF0000)), isTrue);

    notifier.value = notifier.value.copyWith(windowColorIntensity: 0.0);
    await tester.pump();
    expect(near(schemes.last.surface, const Color(0xFF0E0B0D)), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the text ink stays neutral across accent changes', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final schemes = <ColorScheme>[];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (_, ref, _) {
            schemes.add(watchAppTheme(ref, Brightness.dark).colorScheme);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    // The seeded scheme tints the ink toward the accent's hue; the neutral
    // surface family must strip that tint so the text never follows the
    // accent around the palette.
    final notifier = container.read(themeSettingProvider.notifier);
    for (final accent in [0xFFE53935, 0xFF43A047, 0xFF1E88E5]) {
      notifier.value = notifier.value.copyWith(primaryColor: accent);
      await tester.pump();
    }

    List<int> inkOf(ColorScheme scheme) => [
      scheme.onSurface.toARGB32(),
      scheme.onSurfaceVariant.toARGB32(),
      scheme.onBackground.toARGB32(),
    ];
    expect(
      schemes.map((scheme) => inkOf(scheme).join(',')).toSet(),
      hasLength(1),
    );
    for (final value in inkOf(schemes.first)) {
      // A neutral ink: rounding an HCT grey to sRGB leaves a hair of
      // chroma, but far below any accent's own.
      final hct = Hct.fromInt(value);
      expect(hct.chroma, lessThan(5));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a theme setting the theme does not read keeps the same theme', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final themes = <ThemeData>[];
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (_, ref, _) {
            ref.watch(themeSettingProvider);
            themes.add(watchAppTheme(ref, Brightness.dark));
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    void update(ThemeProps Function(ThemeProps props) change) {
      final notifier = container.read(themeSettingProvider.notifier);
      notifier.value = change(notifier.value);
    }

    update((props) => props.copyWith(primaryColors: [...props.primaryColors, 0xFF123456]));
    await tester.pump();
    update((props) => props.copyWith(pureBlack: !props.pureBlack));
    await tester.pump();

    expect(themes, hasLength(3));
    expect(themes[1], same(themes[0]));
    expect(themes[2], isNot(same(themes[1])));
  });
}
