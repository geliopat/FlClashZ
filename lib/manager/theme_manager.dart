import 'dart:math';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/appearance.dart';
import 'package:fl_clash/providers/material_appearance.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/hover_glow.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/state.dart';

const _pageTransitionsTheme = PageTransitionsTheme(
  builders: <TargetPlatform, PageTransitionsBuilder>{
    TargetPlatform.android: commonSharedXPageTransitions,
    TargetPlatform.windows: commonSharedXPageTransitions,
    TargetPlatform.linux: commonSharedXPageTransitions,
    TargetPlatform.macOS: commonSharedXPageTransitions,
  },
);

const _actionIconTheme = ActionIconThemeData(
  backButtonIconBuilder: _backButtonIcon,
  closeButtonIconBuilder: _closeButtonIcon,
);

Widget _backButtonIcon(BuildContext context) =>
    GlyphIcon(AppGlyphs.backFor(Theme.of(context).platform));

Widget _closeButtonIcon(BuildContext context) =>
    const GlyphIcon(AppGlyphs.close);

/// A rebuilt ThemeData never equals the last, and ThemeCrossFade fades on that.
final _appThemes = <Brightness, ({Object inputs, ThemeData theme})>{};

ThemeData watchAppTheme(WidgetRef ref, Brightness brightness) {
  final locale = ref.watch(appSettingProvider.select((state) => state.locale));
  final fontFamily = ref.watch(
    themeSettingProvider.select((state) => state.fontFamily),
  );
  final baseScheme = ref.watch(genColorSchemeProvider(brightness));
  final glowIntensity = ref.watch(glowIntensityProvider);
  final pureBlack = ref.watch(
    themeSettingProvider.select((state) => state.pureBlack),
  );
  final primaryColor = ref.watch(
    themeSettingProvider.select((state) => state.primaryColor),
  );
  final dynamicColor = ref.watch(dynamicColorProvider);
  final windows = system.isWindows && !safeModeBuild;
  final appearance = windows
      ? ref.watch(materialAppearanceProvider)
      : defaultMaterialAppearance;
  // The accent the owner picked drives every tint: the window's own colour
  // and the card and button panes lean toward it across the tint's full
  // range, so a tint of one paints exactly the picked colour.
  final accent = primaryColor != null
      ? Color(primaryColor)
      : dynamicColor.seedOf(brightness);
  ColorScheme colorScheme = baseScheme;
  if (windows) {
    // The window, the cards and the buttons are built from one neutral base
    // per mode: white by day, a near-black by night, true black on the pure
    // black preset.
    final base = switch ((brightness, pureBlack)) {
      (Brightness.light, _) => const Color(0xFFFFFFFF),
      (Brightness.dark, true) => const Color(0xFF000000),
      (Brightness.dark, false) => const Color(0xFF161616),
    };
    colorScheme = neutralSurfaceFamily(baseScheme, base);
    if (appearance.windowTint > 0) {
      // The window leans toward the accent by its tint alone; the cards and
      // the buttons carry their own panes on top of their levels.
      Color windowFill(Color level) => paneColor(
        level,
        accent,
        (opacity: 1.0, tint: appearance.windowTint),
      );
      colorScheme = brightness == Brightness.dark
          ? colorScheme.copyWith(surface: windowFill(colorScheme.surface))
          : colorScheme.copyWith(
              surfaceContainer: windowFill(colorScheme.surfaceContainer),
            );
    }
    // A tint strong enough to flip the window's light keeps the text
    // readable: readableForeground leaves an ink alone while it still
    // passes the contrast over the level it paints on, and walks it toward
    // the readable end when the tint turns the window dark (or light).
    final page = brightness == Brightness.dark
        ? colorScheme.surface
        : colorScheme.surfaceContainer;
    colorScheme = colorScheme.copyWith(
      onSurface: readableForeground(colorScheme.onSurface, page),
      onSurfaceVariant: readableForeground(colorScheme.onSurfaceVariant, page),
      onBackground: readableForeground(colorScheme.onBackground, page),
    );
  }
  final locales = [
    ?getLocaleForString(locale),
    ...WidgetsBinding.instance.platformDispatcher.locales,
  ];
  final inputs = (
    platform: defaultTargetPlatform,
    fontFamily: fontFamily,
    colorScheme: colorScheme,
    glowIntensity: glowIntensity,
    appearance: appearance,
    accent: accent,
    locales: locales.join(','),
  );
  if (_appThemes[brightness] case (
    inputs: final cached,
    :final theme,
  ) when cached == inputs) {
    return theme;
  }
  final theme = ThemeData(
    useMaterial3: true,
    pageTransitionsTheme: _pageTransitionsTheme,
    actionIconTheme: _actionIconTheme,
    colorScheme: colorScheme,
    fontFamily: fontFamily,
    fontFamilyFallback: appFontFamilyFallback(
      platform: defaultTargetPlatform,
      locales: locales,
      fontFamily: fontFamily,
    ),
    extensions: [
      HoverGlowTheme(glowIntensity),
      if (windows) MaterialAppearanceTheme(appearance, accent),
      if (brightness == Brightness.dark)
        ElevatedColorScheme(colorScheme.elevated),
    ],
  ).withAppShapes.withAppSurfaces.withAppTypography.withPointerCursor;
  _appThemes[brightness] = (inputs: inputs, theme: theme);
  return theme;
}

class ThemeManager extends ConsumerWidget {
  final Widget child;

  const ThemeManager({super.key, required this.child});

  @override
  Widget build(BuildContext context, ref) {
    final textScale = ref.read(
      themeSettingProvider.select((state) => state.textScale),
    );
    final double textScaleFactor = max(
      min(
        textScale.enable ? textScale.scale : systemTextScaleOf(context),
        maxTextScale,
      ),
      minTextScale,
    );

    final measure = Measure.of(context, textScaleFactor);
    globalState.measure = measure;
    return MeasureScope(
      measure: measure,
      child: AppViewScope(
        child: _AppMediaQuery(
          textScaler: TextScaler.linear(textScaleFactor),
          child: LayoutBuilder(
              builder: (_, constraints) {
                ref
                    .read(themeActionProvider.notifier)
                    .updateViewSize(
                      Size(constraints.maxWidth, constraints.maxHeight),
                    );
                return _PanelBackdrop(child: child);
              },
          ),
        ),
      ),
    );
  }
}

class _PanelBackdrop extends ConsumerWidget {
  const _PanelBackdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final background = ref.watch(panelBackgroundProvider);
    final backdrop = ref.watch(panelBackdropImageProvider).value;
    final still =
        backdrop != null &&
        backdrop.animated &&
        (context.disableAnimations || ref.watch(backdropFrozenProvider));
    final image = still ? FirstFrameImage(backdrop.image) : backdrop?.image;
    return PageBackdropScope(
      image: background == null ? null : image,
      visibility: background?.visibility ?? defaultBackdropVisibility,
      child: child,
    );
  }
}

class AppViewScope extends ConsumerWidget {
  const AppViewScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobile = ref.watch(isMobileViewProvider);
    // Only the full desktop window paints title tabs as a strip; the laptop
    // range and the compact window collapse them into their menu button.
    final fullWindow = ref.watch(viewModeProvider) == ViewMode.desktop;
    return ViewScope(isMobile: isMobile, fullWindow: fullWindow, child: child);
  }
}

class _AppMediaQuery extends StatelessWidget {
  const _AppMediaQuery({required this.textScaler, required this.child});

  final TextScaler textScaler;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    final padding = data.padding;
    return MediaQuery(
      data: data.copyWith(
        textScaler: textScaler,
        padding: padding.copyWith(
          top: padding.top > data.size.height * 0.3 ? 20.0 : padding.top,
        ),
      ),
      child: child,
    );
  }
}
