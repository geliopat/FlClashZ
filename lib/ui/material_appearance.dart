import 'package:fl_clash/ui/color.dart';
import 'package:material_ui/material_ui.dart';

/// Surfaces the appearance settings govern. The menu surface keeps its plain
/// theme colour: its material setting retired with the rest.
enum AppearanceSurface { window, card, button, menu }

/// How a governed surface paints: the owner walks its tone toward light or
/// dark, then leans it toward the accent by the effect level. No transparency
/// survives the retirement of the materials.
typedef PaneAppearance = ({double lighten, double effect});

/// The window carries its own colour beside these panes, in the theme
/// settings, so it is not a pane here.
typedef MaterialAppearance = ({
  PaneAppearance? card,
  PaneAppearance? button,
});

const MaterialAppearance defaultMaterialAppearance = (card: null, button: null);

const PaneAppearance defaultPaneAppearance = (lighten: 0.0, effect: 0.0);

/// The accent a governed surface leans toward when no theme provides one:
/// the app's default primary colour, so a stray pane paints a sensible blue
/// rather than an arbitrary hue.
const Color defaultPaneAccent = Color(0xFF03A9F4);

/// The tone distance a full lighten or darken walks a surface. The surface
/// family's own steps stay within twice this, so the levels keep their order
/// at every setting.
const double paneToneShift = 14;

/// A pane paints its surface differently from the plain colour only when a
/// control moved; with both at rest the surface keeps its layer colour.
bool paneGoverns(PaneAppearance pane) => pane.lighten != 0 || pane.effect > 0;

double appearanceNumber(Object? raw, double fallback, double min, double max) =>
    raw is num && raw.isFinite ? raw.toDouble().clamp(min, max).toDouble() : fallback;

/// The stored shape is read leniently. A pane of the retired material model
/// carries its opacity and tint: the tint now drives the effect level and the
/// opacity is ignored, because the materials are gone. A pane marked `none`
/// stays plain, and the retired window tint simply drops away.
PaneAppearance? decodePane(Object? raw) {
  if (raw is! Map) return null;
  if (raw['effect'] == 'none') return defaultPaneAppearance;
  final legacy = raw.containsKey('opacity') || raw.containsKey('tint');
  return (
    lighten: legacy ? 0.0 : appearanceNumber(raw['lighten'], 0, -1, 1),
    effect: appearanceNumber(raw[legacy ? 'tint' : 'effect'], 0, 0, 1),
  );
}

MaterialAppearance decodeMaterialAppearance(Map<String, Object?> raw) => (
  card: decodePane(raw['card']),
  button: decodePane(raw['button']),
);

Map<String, Object?> encodeMaterialAppearance(MaterialAppearance value) {
  Object? pane(PaneAppearance? p) =>
      p == null ? null : {'lighten': p.lighten, 'effect': p.effect};
  return {'card': pane(value.card), 'button': pane(value.button)};
}

/// The colour a governed surface takes: its tone walks toward light or dark
/// by the lighten control, then the accent leans in by the effect level
/// across its full range, so an effect of one paints exactly the accent the
/// owner picked. The result stays opaque.
Color paneColor(Color base, Color accent, PaneAppearance appearance) {
  final shifted = appearance.lighten == 0
      ? base
      : base.shiftTone(appearance.lighten * paneToneShift);
  return appearance.effect > 0
      ? Color.lerp(shifted, accent, appearance.effect)!
      : shifted;
}

class MaterialAppearanceTheme extends ThemeExtension<MaterialAppearanceTheme> {
  /// [accent] is the colour the owner picked in the theme settings: the
  /// panes lean toward it by their effect level. It defaults to the app's
  /// primary colour so a theme built without one still paints a sensible
  /// surface.
  const MaterialAppearanceTheme(this.settings, [this.accent = defaultPaneAccent]);
  final MaterialAppearance settings;
  final Color accent;

  static MaterialAppearanceTheme? of(BuildContext context) =>
      Theme.of(context).extension<MaterialAppearanceTheme>();

  /// The window surface paints through the colour scheme, and the menu keeps
  /// its plain colour; only the cards and the buttons carry panes.
  PaneAppearance? pane(AppearanceSurface surface) => switch (surface) {
    AppearanceSurface.card => settings.card,
    AppearanceSurface.button => settings.button,
    _ => null,
  };

  @override
  MaterialAppearanceTheme copyWith({
    MaterialAppearance? settings,
    Color? accent,
  }) => MaterialAppearanceTheme(settings ?? this.settings, accent ?? this.accent);

  @override
  MaterialAppearanceTheme lerp(MaterialAppearanceTheme? other, double t) =>
      other == null || t < .5 ? this : other;

  @override
  bool operator ==(Object other) =>
      other is MaterialAppearanceTheme &&
      settings == other.settings &&
      accent == other.accent;

  @override
  int get hashCode => Object.hash(settings, accent);
}

/// Use the same contrast calculation for semantic text and local material
/// estimates. Native DWM pixels are not available to Flutter.
double foregroundContrast(Color foreground, Color background) {
  final a = Color.alphaBlend(foreground, background).computeLuminance();
  final b = background.computeLuminance();
  return a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05);
}

/// Preserve the preferred hue when possible, moving only toward the
/// higher-contrast neutral endpoint. Intended for enabled text, not disabled
/// controls whose dimming is a separate semantic state.
Color readableForeground(Color preferred, Color background) {
  if (foregroundContrast(preferred, background) >= 4.5) return preferred;
  final target = foregroundContrast(Colors.white, background) >=
      foregroundContrast(Colors.black, background) ? Colors.white : Colors.black;
  var lo = 0.0;
  var hi = 1.0;
  for (var i = 0; i < 16; i++) {
    final mid = (lo + hi) / 2;
    if (foregroundContrast(Color.lerp(preferred, target, mid)!, background) >= 4.5) {
      hi = mid;
    } else {
      lo = mid;
    }
  }
  final result = Color.lerp(preferred, target, hi)!;
  return foregroundContrast(result, background) >= 4.5 ? result : target;
}

Color estimatedBackdrop(ColorScheme scheme, Color surface) =>
    Color.alphaBlend(surface, scheme.brightness == Brightness.dark
        ? const Color(0xFF181818) : const Color(0xFFF5F5F5));

/// The fill a surface of this class takes when the appearance setting governs
/// it: the colour the settings sample shows for that class, sampled rather
/// than a pane of its own, because these surfaces sit on a surface the setting
/// already tints and a pane inside that pane is the retired behaviour. With no
/// governing pane the surface keeps its plain layer colour, as in the approved
/// Stable 1.2.1 rollback, so an equivalent row in any menu agrees with the
/// card on the Theme page either way.
Color governedFill(
  BuildContext context,
  Color base, {
  required AppearanceSurface surface,
}) {
  final theme = MaterialAppearanceTheme.of(context);
  if (theme == null) return base;
  final pane = theme.pane(surface);
  if (pane == null || !paneGoverns(pane)) return base;
  return paneColor(base, theme.accent, pane);
}

/// Estimated effective pane color for semantic labels. DWM pixels are
/// deliberately not represented as measured values.
class PaneBackdropEstimate extends InheritedWidget {
  const PaneBackdropEstimate({super.key, required this.color, required super.child});
  final Color color;

  static Color? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PaneBackdropEstimate>()?.color;

  @override
  bool updateShouldNotify(PaneBackdropEstimate oldWidget) => oldWidget.color != color;
}

/// Estimate the composed surface using the same parent pane for both paint
/// and foreground selection. This remains a theme estimate, not DWM sampling.
Color composedPaneBackdrop(BuildContext context, Color fill) {
  final scheme = Theme.of(context).colorScheme;
  final behind = PaneBackdropEstimate.maybeOf(context) ??
      estimatedBackdrop(scheme, scheme.surface);
  return Color.alphaBlend(fill, behind);
}

/// Paints a governed surface: the mixed colour, the shape, and the backdrop
/// estimate the text underneath picks its contrast from.
class LocalMaterialPane extends StatelessWidget {
  const LocalMaterialPane({
    super.key, required this.appearance, required this.color,
    required this.shape, required this.child,
  });

  final PaneAppearance appearance;
  final Color color;
  final OutlinedBorder shape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final fill = paneColor(
      color,
      MaterialAppearanceTheme.of(context)?.accent ?? defaultPaneAccent,
      appearance,
    );
    return DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: shape),
      child: PaneBackdropEstimate(
        color: composedPaneBackdrop(context, fill),
        child: child,
      ),
    );
  }
}