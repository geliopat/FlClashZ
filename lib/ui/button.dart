import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/hover_glow.dart';
import 'dart:math' as math;

import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/inherited.dart';
import 'package:fl_clash/ui/metrics.dart';
import 'package:fl_clash/ui/shape.dart';
import 'package:fl_clash/ui/surface.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import 'card.dart';
import 'goo.dart';
import 'navigation_dock.dart';

class MoreActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final Widget? trailing;

  const MoreActionButton({
    super.key,
    this.onPressed,
    required this.label,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: CommonCard(
        radius: AppCorner.xl,
        onPressed: onPressed,
        child: ListTile(
          minTileHeight: listRowMinHeight,
          minVerticalPadding: listRowVerticalPadding,
          titleTextStyle: context.listTitleStyle,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          title: Text(label),
          trailing:
              trailing ?? const GlyphIcon(AppGlyphs.chevronForward, size: 18),
        ),
      ),
    );
  }
}

/// Limits the new button-material layer to modal dialog actions. Ordinary
/// buttons retain the Stable 1.2.1 appearance.
class ModalButtonMaterialScope extends InheritedWidget {
  const ModalButtonMaterialScope({super.key, required super.child});

  static bool isEnabledOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ModalButtonMaterialScope>() != null;

  @override
  bool updateShouldNotify(ModalButtonMaterialScope oldWidget) => false;
}

/// Keeps the ordinary button's semantic fill and interaction unchanged;
/// modal dialog actions opt in through [ModalButtonMaterialScope].
class ButtonMaterialSurface extends StatelessWidget {
  const ButtonMaterialSurface({
    super.key,
    required this.color,
    required this.shape,
    required this.child,
  });

  final Color color;
  final OutlinedBorder shape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return buttonMaterialBackgroundOf(
      context,
      color: color,
      shape: shape,
      child: child,
    );
  }
}

/// Builds the shared button-material layer for controls whose background
/// changes with WidgetState (for example, dialog actions).
Widget buttonMaterialBackgroundOf(
  BuildContext context, {
  required Color color,
  required OutlinedBorder shape,
  Widget? child,
}) {
  if (!ModalButtonMaterialScope.isEnabledOf(context)) {
    return child ?? const SizedBox.shrink();
  }
  final appearance = MaterialAppearanceTheme.of(context)
      ?.pane(AppearanceSurface.button);
  if (appearance == null || !paneGoverns(appearance)) {
    return child ?? const SizedBox.shrink();
  }
  return LocalMaterialPane(
    appearance: appearance,
    color: color,
    shape: shape,
    child: child ?? const SizedBox.shrink(),
  );
}

ButtonStyle buttonMaterialStyleOf(
  BuildContext context,
  ButtonStyle style, {
  required Color surfaceColor,
}) {
  if (!ModalButtonMaterialScope.isEnabledOf(context)) return style;
  final materialTheme = MaterialAppearanceTheme.of(context);
  final appearance = materialTheme?.pane(AppearanceSurface.button);
  if (appearance == null || !paneGoverns(appearance)) {
    return style;
  }
  final scheme = Theme.of(context).colorScheme;
  final background = composedPaneBackdrop(
    context,
    paneColor(surfaceColor, materialTheme?.accent ?? defaultPaneAccent, appearance),
  );
  return style.copyWith(
    backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
    foregroundColor: WidgetStateProperty.resolveWith((states) {
      final disabled = states.contains(WidgetState.disabled);
      final preferred = style.foregroundColor?.resolve(states) ??
          (disabled
              ? scheme.onSurface.withValues(alpha: .38)
              : scheme.onPrimary);
      return disabled ? preferred : readableForeground(preferred, background);
    }),
  );
}

enum TonalButtonSize {
  bar(button: 44, icon: 24),
  docked(button: BottomInsetScope.dockedSearchHeight, icon: 24),
  section(button: 36, icon: 20),
  compact(button: 32, icon: 20);

  const TonalButtonSize({required this.button, required this.icon});

  final double button;
  final double icon;
}

// iOS 27 on iPad marks the button of a group under a pointer with a capsule
// 4 pt inside the group, sliding to the next on this spring and fading in
// place as the pointer comes and goes; the group does not swell.
const _markAlpha = 0.08;
const _markInsets = EdgeInsets.symmetric(horizontal: 2, vertical: 4);
final _markSlide = SpringDescription.withDampingRatio(
  mass: 1,
  stiffness: 2350,
  ratio: 0.95,
);
final _markFade = SpringDescription.withDurationAndBounce(
  duration: const Duration(milliseconds: 380),
);

/// Buttons sharing one filled card, which answers a press on any of them as a
/// single button does and marks the one under a pointer.
class TonalButtonGroup extends StatefulWidget {
  const TonalButtonGroup({
    super.key,
    this.size = TonalButtonSize.bar,
    required this.children,
  });

  final TonalButtonSize size;
  final List<Widget> children;

  @override
  State<TonalButtonGroup> createState() => _TonalButtonGroupState();
}

class _TonalButtonGroupState extends State<TonalButtonGroup>
    with TickerProviderStateMixin {
  _HoverMark? _mark;

  @override
  void dispose() {
    _mark?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final row = Row(mainAxisSize: MainAxisSize.min, children: widget.children);
    final windows = Theme.of(context).platform == TargetPlatform.windows;
    final mark = !windows && widget.children.length > 1
        ? _mark ??= _HoverMark(this) : null;
    final buttons = TonalButtonTheme(
      grouped: true,
      size: widget.size,
      child: mark == null
          ? row
          : _HoverMarkScope(mark: mark, child: mark.build(context, row)),
    );
    final appearance = MaterialAppearanceTheme.of(context)
        ?.pane(AppearanceSurface.button);
    if (appearance != null && paneGoverns(appearance)) {
      return ElasticPress(
        child: LocalMaterialPane(
          appearance: appearance,
          color: context.raisedSurfaceLevel.colorOf(colorScheme),
          shape: AppShape.full,
          child: buttons,
        ),
      );
    }
    if (GooSurface.of(context)) {
      return ElasticPress(child: GooPane(child: buttons));
    }
    return ElasticPress(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(colorScheme),
          shape: AppShape.full,
        ),
        child: buttons,
      ),
    );
  }
}

class _HoverMark {
  _HoverMark(TickerProvider vsync)
    : _travel = AnimationController.unbounded(vsync: vsync, value: 1),
      _shown = AnimationController.unbounded(vsync: vsync);

  final AnimationController _travel;
  final AnimationController _shown;
  late final Listenable _motion = Listenable.merge([_travel, _shown]);
  final _area = GlobalKey();
  Object? _slot;
  RenderBox? _box;
  Rect? _from;
  Rect? _painted;

  bool get _hidden => _shown.value < 0.01;

  void enter(Object slot, RenderBox box) {
    _slot = slot;
    _box = box;
    _from = _hidden ? null : _painted;
    if (_from == null) {
      _travel.value = 1;
    } else {
      _travel.value = 0;
      _springTo(_travel, 1, _markSlide);
    }
    _springTo(_shown, 1, _markFade);
  }

  void leave(Object slot) {
    if (_slot == slot) {
      _slot = null;
      _box = null;
      _from = _painted;
      _springTo(_shown, 0, _markFade);
    }
  }

  static void _springTo(
    AnimationController controller,
    double target,
    SpringDescription spring,
  ) {
    controller.animateWith(
      SpringSimulation(spring, controller.value, target, controller.velocity),
    );
  }

  /// Where the button under the pointer shows in the area now, cut by the
  /// clips between them, as a bar's search narrows its slot.
  Rect? _slotRect() {
    final box = _box;
    final area = _area.currentContext?.findRenderObject();
    if (box == null || !box.attached || area is! RenderBox) {
      return null;
    }
    var rect = MatrixUtils.transformRect(
      box.getTransformTo(area),
      Offset.zero & box.size,
    );
    RenderObject child = box;
    for (var node = box.parent; node != null && node != area;) {
      final clip = node.describeApproximatePaintClip(child);
      if (clip != null) {
        rect = rect.intersect(
          MatrixUtils.transformRect(node.getTransformTo(area), clip),
        );
      }
      child = node;
      node = node.parent;
    }
    return _markInsets.deflateRect(rect);
  }

  Rect? _rect() {
    if (_hidden) {
      return _painted = null;
    }
    final slot = _slotRect();
    final from = _from;
    final rect = slot == null
        ? from
        : from == null
        ? slot
        : Rect.lerp(from, slot, _travel.value);
    return _painted = rect;
  }

  Widget build(BuildContext context, Widget row) {
    return Stack(
      key: _area,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _HoverMarkPainter(
              mark: this,
              color: context.colorScheme.onSurface,
            ),
          ),
        ),
        row,
      ],
    );
  }

  void dispose() {
    _travel.dispose();
    _shown.dispose();
  }
}

class _HoverMarkPainter extends CustomPainter {
  _HoverMarkPainter({required this.mark, required this.color})
    : super(repaint: mark._motion);

  final _HoverMark mark;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = mark._rect();
    if (rect == null || rect.width <= 0 || rect.height <= 0) {
      return;
    }
    canvas.drawPath(
      AppShape.full.getOuterPath(rect),
      Paint()
        ..color = color.withValues(
          alpha: _markAlpha * math.min(mark._shown.value, 1),
        ),
    );
  }

  @override
  bool shouldRepaint(_HoverMarkPainter oldDelegate) =>
      mark != oldDelegate.mark || color != oldDelegate.color;
}

class _HoverMarkScope extends InheritedWidget {
  const _HoverMarkScope({required this.mark, required super.child});

  final _HoverMark mark;

  static _HoverMark? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HoverMarkScope>()?.mark;

  @override
  bool updateShouldNotify(_HoverMarkScope oldWidget) => mark != oldWidget.mark;
}

class _HoverSlot extends StatefulWidget {
  const _HoverSlot({
    required this.mark,
    required this.enabled,
    required this.child,
  });

  final _HoverMark mark;
  final bool enabled;
  final Widget child;

  @override
  State<_HoverSlot> createState() => _HoverSlotState();
}

class _HoverSlotState extends State<_HoverSlot> {
  void _handleEnter(PointerEnterEvent event) {
    if (widget.enabled && event.kind != PointerDeviceKind.touch) {
      widget.mark.enter(this, context.findRenderObject()! as RenderBox);
    }
  }

  void _handleExit(PointerExitEvent event) => widget.mark.leave(this);

  @override
  void didUpdateWidget(_HoverSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled || widget.mark != oldWidget.mark) {
      oldWidget.mark.leave(this);
    }
  }

  @override
  void dispose() {
    widget.mark.leave(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      opaque: false,
      onEnter: _handleEnter,
      onExit: _handleExit,
      child: widget.child,
    );
  }
}

/// A labelled button on the fill of a [TonalButtonGroup], for an action that
/// is not the one a screen is for.
class TonalButton extends StatelessWidget {
  const TonalButton({
    super.key,
    this.size = TonalButtonSize.section,
    this.glyph,
    required this.label,
    required this.onPressed,
  });

  final TonalButtonSize size;
  final Glyph? glyph;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final glyph = this.glyph;
    final label = Text(this.label);
    final color = context.raisedSurfaceLevel.colorOf(context.colorScheme);
    final appearance = MaterialAppearanceTheme.of(context)
        ?.pane(AppearanceSurface.button);
    final content = TonalButtonTheme(
      grouped: true,
      size: size,
      child: glyph == null
          ? FilledButton(onPressed: onPressed, child: label)
          : FilledButton.icon(
              onPressed: onPressed,
              icon: GlyphIcon(glyph, fill: 1),
              label: label,
            ),
    );
    return ElasticPress(
      enabled: onPressed != null,
      child: appearance == null || !paneGoverns(appearance)
          ? DecoratedBox(
              decoration: ShapeDecoration(color: color, shape: AppShape.full),
              child: content,
            )
          : LocalMaterialPane(
              appearance: appearance,
              color: color,
              shape: AppShape.full,
              child: content,
            ),
    );
  }
}

/// Fills every button below and leaves a press to the swell of [ElasticPress];
/// inside a [TonalButtonGroup] the shared card is filled. Native material
/// appearance is used only when explicitly configured for the surface.
class TonalButtonTheme extends StatelessWidget {
  const TonalButtonTheme({
    super.key,
    this.grouped = false,
    this.size = TonalButtonSize.bar,
    required this.child,
  });

  final bool grouped;
  final TonalButtonSize size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final materialTheme = MaterialAppearanceTheme.of(context);
    final configuredAppearance = materialTheme?.pane(AppearanceSurface.button);
    // A pane only paints when the settings govern it: a tint above rest or a
    // transparency below solid. At rest the button keeps its plain fill.
    final governed = configuredAppearance != null &&
            paneGoverns(configuredAppearance)
        ? configuredAppearance
        : null;
    final appearance = grouped ? null : governed;
    final goo = appearance == null && !grouped && GooSurface.of(context);
    final fill = grouped || goo || appearance != null
        ? Colors.transparent
        : context.raisedSurfaceLevel.colorOf(colorScheme);
    final foreground = colorScheme.onSurface;
    final disabledForeground = foreground.withValues(alpha: 0.38);
    final baseSurface = context.raisedSurfaceLevel.colorOf(colorScheme);
    final groupBackdrop = grouped && governed != null
        ? PaneBackdropEstimate.maybeOf(context)
        : null;
    final activeMaterial = appearance != null;
    WidgetStateProperty<Color?>? materialForeground({
      required Color preferred,
      required bool Function(Set<WidgetState>) tinted,
    }) {
      if (!activeMaterial && groupBackdrop == null) return null;
      final accent = materialTheme?.accent ?? defaultPaneAccent;
      final normalBackdrop = groupBackdrop ?? composedPaneBackdrop(
        context,
        paneColor(baseSurface, accent, appearance!),
      );
      final tintedBackdrop = groupBackdrop ?? composedPaneBackdrop(
        context,
        paneColor(colorScheme.primaryContainer, accent, appearance!),
      );
      final normal = readableForeground(preferred, normalBackdrop);
      final highlighted = readableForeground(preferred, tintedBackdrop);
      return WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return disabledForeground;
        return tinted(states) ? highlighted : normal;
      });
    }

    ButtonStyle? paneOf(bool Function(Set<WidgetState> states) tinted) {
      if (appearance != null) {
        return ButtonStyle(
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundBuilder: (context, states, child) => LocalMaterialPane(
            appearance: appearance,
            color: tinted(states) ? colorScheme.primaryContainer
                : context.raisedSurfaceLevel.colorOf(colorScheme),
            shape: AppShape.full,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      }
      return null;
    }

    ButtonStyle feedback(ButtonStyle? pane, {required bool standsOff}) {
      final behind = pane?.backgroundBuilder;
      return ButtonStyle(
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        backgroundColor: pane?.backgroundColor,
        backgroundBuilder: (context, states, child) {
          final foreground = hoverGlowForeground(context,
            child ?? const SizedBox.shrink(),
            hovered: states.contains(WidgetState.hovered) &&
                !states.contains(WidgetState.disabled),
          );
          final content = behind == null
              ? foreground
              : behind(context, states, foreground);
          final mark = _HoverMarkScope.maybeOf(context);
          return mark == null
              ? ElasticHover(child: content)
              : _HoverSlot(
                  mark: mark,
                  enabled: !states.contains(WidgetState.disabled),
                  child: content,
                );
        },
      ).merge(focusRingStyle(colorScheme, standsOff: standsOff));
    }

    bool iconTinted(Set<WidgetState> states) =>
        states.contains(WidgetState.selected);
    bool filledTinted(Set<WidgetState> states) =>
        !states.contains(WidgetState.disabled);
    final iconPane = goo ? GooSurface.buttonStyle : paneOf(iconTinted);
    final filledPane = paneOf(filledTinted);
    final filledFeedback = feedback(filledPane, standsOff: !grouped);
    final themed = IconButtonTheme(
      data: IconButtonThemeData(
        style: feedback(iconPane, standsOff: false).merge(
          IconButton.styleFrom(
            backgroundColor: fill,
            foregroundColor: foreground,
            disabledBackgroundColor: fill,
            disabledForegroundColor: disabledForeground,
            fixedSize: Size.square(size.button),
            minimumSize: Size.square(size.button),
            padding: EdgeInsets.zero,
            iconSize: size.icon,
            visualDensity: VisualDensity.standard,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ).copyWith(
          foregroundColor: materialForeground(
            preferred: foreground,
            tinted: iconTinted,
          ),
        ),
      ),
      child: FilledButtonTheme(
        data: FilledButtonThemeData(
          style: filledFeedback.merge(
            FilledButton.styleFrom(
              backgroundColor: grouped || appearance != null ? fill : null,
              foregroundColor: grouped
                  ? foreground
                  : appearance != null
                  ? colorScheme.onPrimaryContainer
                  : null,
              disabledBackgroundColor: grouped || appearance != null ? fill : null,
              disabledForegroundColor: grouped || appearance != null ? disabledForeground : null,
              minimumSize: Size.square(size.button),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: AppShape.full,
              visualDensity: VisualDensity.standard,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ).copyWith(
            foregroundColor: materialForeground(
              preferred: grouped ? foreground : colorScheme.onPrimaryContainer,
              tinted: filledTinted,
            ),
          ),
        ),
        child: IconTheme.merge(
          data: const IconThemeData(fill: 1),
          child: child,
        ),
      ),
    );
    return themed;
  }
}

