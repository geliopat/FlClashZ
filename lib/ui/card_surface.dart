import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/outer_shadow.dart';
import 'package:fl_clash/ui/shape.dart';
import 'package:fl_clash/ui/surface.dart';
import 'package:material_ui/material_ui.dart';

/// A shared card surface with the app's shape, configured material and shadow.
class CardSurface extends StatelessWidget {
  const CardSurface({
    super.key,
    required this.color,
    required this.radius,
    this.shadows = const [],
    this.clipBehavior = Clip.none,
    this.shape,
    required this.child,
  });

  final Color color;
  final BorderRadius radius;
  final List<BoxShadow> shadows;
  final Clip clipBehavior;
  final OutlinedBorder? shape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shape = this.shape ??
        RoundedSuperellipseBorder(borderRadius: radius);
    final appearance = MaterialAppearanceTheme.of(context)
        ?.pane(AppearanceSurface.card);
    final materialActive =
        appearance != null && appearance.effect != MaterialEffect.none;
    final opaque = materialActive ? appearance.opacity == 1 : color.a == 1;
    // Keep ink and ListTile backgrounds above the painted card decoration.
    final content = Material(
      type: MaterialType.transparency,
      shape: shape,
      child: child,
    );
    final Widget surface;
    if (appearance == null || appearance.effect == MaterialEffect.none) {
      surface = Container(
        clipBehavior: clipBehavior,
        decoration: ShapeDecoration(
          color: color,
          shape: shape,
        ),
        child: PaneBackdropEstimate(
          color: composedPaneBackdrop(context, color),
          child: content,
        ),
      );
    } else {
      final pane = LocalMaterialPane(
        appearance: appearance!,
        color: color,
        shape: shape,
        child: content,
      );
      final clippedPane = clipBehavior == Clip.none
          ? pane
          : ClipPath(
              clipper: ShapeBorderClipper(
                shape: shape,
                textDirection: Directionality.of(context),
              ),
              clipBehavior: clipBehavior,
              child: pane,
            );
      surface = clippedPane;
    }
    if (shadows.isEmpty) {
      return surface;
    }
    if (!opaque) {
      return CustomPaint(
        painter: ShapeOuterShadowPainter(
          shape: shape,
          textDirection: Directionality.of(context),
          shadows: shadows,
        ),
        child: surface,
      );
    }
    if (this.shape != null) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: Colors.transparent,
          shape: shape,
          shadows: shadows,
        ),
        child: surface,
      );
    }
    return CustomPaint(
      painter: SurfaceShadowPainter(corners: radius, shadows: shadows),
      child: surface,
    );
  }
}

/// A page or modal surface, opaque by default with an optional local material.
class CardSheet extends StatelessWidget {
  const CardSheet({
    super.key,
    required this.color,
    this.radius = BorderRadius.zero,
    this.materialSurface,
    required this.child,
  });

  final Color color;
  final BorderRadius radius;
  final AppearanceSurface? materialSurface;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final clip = radius == BorderRadius.zero ? Clip.none : Clip.antiAlias;
    final shape = RoundedSuperellipseBorder(borderRadius: radius);
    final appearance = materialSurface == null
        ? null
        : MaterialAppearanceTheme.of(context)?.pane(materialSurface!);
    final themedChild = Theme(
      data: Theme.of(context).copyWith(scaffoldBackgroundColor: Colors.transparent),
      child: child,
    );
    final materialActive = appearance != null &&
        appearance.effect != MaterialEffect.none;
    return Material(
      color: materialActive ? Colors.transparent : color.withValues(alpha: 1),
      shape: shape,
      clipBehavior: clip,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      child: materialActive
          ? LocalMaterialPane(
              appearance: appearance,
              color: color,
              shape: shape,
              child: themedChild,
            )
          : PaneBackdropEstimate(
              color: color.withValues(alpha: 1),
              child: themedChild,
            ),
    );
  }
}

/// Rows in a section share one card and one configured card material.
class CardGroup extends StatelessWidget {
  const CardGroup({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CardSurface(
      color: context.raisedSurfaceLevel.colorOf(context.colorScheme),
      radius: AppRadius.all(AppCorner.xl),
      child: child,
    );
  }
}
