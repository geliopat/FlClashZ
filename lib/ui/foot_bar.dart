import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/inherited.dart';
import 'package:fl_clash/ui/navigation_dock.dart';
import 'package:fl_clash/ui/outer_shadow.dart';
import 'package:fl_clash/ui/shape.dart';
import 'package:fl_clash/ui/surface.dart';
import 'package:material_ui/material_ui.dart';

/// Floats [bar] over the foot of [body] as an opaque card and lets [body]
/// scroll clear of it.
class FloatingFootBar extends StatelessWidget {
  const FloatingFootBar({super.key, required this.bar, required this.body});

  final Widget bar;
  final Widget body;

  static const _margin = BottomInsetScope.dockedSearchMargin;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final level = SurfaceLevel.floatingOf(colorScheme);
    final content = SurfaceScope(
      level: level,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: BottomInsetScope.dockedSearchHeight,
        ),
        child: bar,
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        BottomInsetScope(
          inset:
              BottomInsetScope.of(context) + BottomInsetScope.dockedSearchInset,
          child: body,
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              _margin,
              0,
              _margin,
              _margin + context.bottomInset,
            ),
            child: CustomPaint(
              painter: SurfaceShadowPainter(
                corners: AppRadius.full,
                shadows: dockShadows(colorScheme),
              ),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: level.colorOf(colorScheme),
                  shape: AppShape.full,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
