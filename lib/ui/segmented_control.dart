import 'dart:math' as math;

import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/hover_glow.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/shape.dart';
import 'package:fl_clash/ui/surface.dart';
import 'package:fl_clash/ui/typography.dart';
import 'package:material_ui/material_ui.dart';

class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
  });

  static const double _height = 44;
  static const double _inset = 4;
  static const double _minSegmentWidth = 84;
  static const double _labelHorizontalInset = 12;

  final List<(T, String)> segments;
  final T value;
  final ValueChanged<T> onChanged;

  double _requiredWidth(
    BuildContext context,
    String label,
    TextStyle style,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: style),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return math.max(
      _minSegmentWidth,
      width + 2 * _labelHorizontalInset,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final windows = Theme.of(context).platform == TargetPlatform.windows;
    final count = segments.length;
    final index = segments.indexWhere((segment) => segment.$1 == value);
    final background = context.raisedSurfaceLevel.colorOf(colorScheme);
    final appearance = MaterialAppearanceTheme.of(context)
        ?.pane(AppearanceSurface.button);
    final usesMaterial = appearance != null &&
        appearance.effect != MaterialEffect.none;
    final paneBackdrop = usesMaterial
        ? composedPaneBackdrop(
            context,
            paneColor(background, colorScheme, appearance!),
          )
        : null;
    final unselectedForeground = paneBackdrop == null
        ? colorScheme.onSurfaceVariant
        : readableForeground(colorScheme.onSurfaceVariant, paneBackdrop);
    if (count == 0) return const SizedBox(height: _height);

    final textStyle = AppTextStyle.subheadline.of(
      context,
      emphasized: true,
    );
    final requiredWidths = [
      for (final (_, label) in segments)
        _requiredWidth(context, label, textStyle),
    ];
    final requiredInnerWidth = requiredWidths.fold<double>(
      0,
      (total, width) => total + width,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded = constraints.maxWidth.isFinite;
        final minimumControlWidth = requiredInnerWidth + 2 * _inset;
        final scrollable = bounded &&
            minimumControlWidth > constraints.maxWidth;
        final controlWidth = scrollable || !bounded
            ? minimumControlWidth
            : constraints.maxWidth;
        final extraWidth = scrollable
            ? 0.0
            : math.max(
                0.0,
                (controlWidth - 2 * _inset - requiredInnerWidth) / count,
              );
        final widths = [
          for (final width in requiredWidths) width + extraWidth,
        ];
        final starts = <double>[];
        var start = 0.0;
        for (final width in widths) {
          starts.add(start);
          start += width;
        }

        final control = Container(
          width: controlWidth,
          height: _height,
          padding: const EdgeInsets.all(_inset),
          decoration: ShapeDecoration(
            color: usesMaterial ? Colors.transparent : background,
            shape: AppShape.full,
          ),
          child: Stack(
            children: [
              if (index >= 0)
                AnimatedAlign(
                  duration: context.motionDuration(
                    const Duration(milliseconds: 250),
                  ),
                  curve: Curves.easeOutCubic,
                  alignment: AlignmentDirectional(
                    controlWidth - 2 * _inset <= widths[index]
                        ? 0
                        : starts[index] * 2 /
                                (controlWidth - 2 * _inset - widths[index]) -
                            1,
                    0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor:
                        widths[index] / (controlWidth - 2 * _inset),
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: colorScheme.primary,
                        shape: AppShape.full,
                      ),
                    ),
                  ),
                ),
              Row(
                children: [
                  for (final (segmentIndex, segment) in segments.indexed)
                    SizedBox(
                      width: widths[segmentIndex],
                      child: Semantics(
                        selected: segment.$1 == value,
                        button: true,
                        child: FocusRing(
                          shape: AppShape.full,
                          standsOff: segment.$1 == value,
                          child: Material(
                            type: MaterialType.transparency,
                            shape: AppShape.full,
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              customBorder: AppShape.full,
                              mouseCursor: segment.$1 == value
                                  ? SystemMouseCursors.basic
                                  : null,
                              splashFactory: windows || segment.$1 == value
                                  ? NoSplash.splashFactory
                                  : null,
                              overlayColor: windows
                                  ? const WidgetStatePropertyAll(
                                      Colors.transparent,
                                    )
                                  : null,
                              // A null onTap would unfocus the selected segment.
                              onTap: segment.$1 == value
                                  ? () {}
                                  : () => onChanged(segment.$1),
                              child: AnimatedDefaultTextStyle(
                                duration: context.motionDuration(
                                  const Duration(milliseconds: 200),
                                ),
                                style: AppTextStyle.subheadline
                                    .of(
                                      context,
                                      emphasized: segment.$1 == value,
                                    )
                                    .copyWith(
                                      color: segment.$1 == value
                                          ? colorScheme.onPrimary
                                          : unselectedForeground,
                                    ),
                                child: HoverGlowRegion(
                                  enabled: windows,
                                  child: Center(
                                    child: Text(
                                      segment.$2,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
        final content = scrollable
            ? SingleChildScrollView(
                primary: false,
                scrollDirection: Axis.horizontal,
                child: control,
              )
            : control;
        if (appearance == null || appearance.effect == MaterialEffect.none) {
          return content;
        }
        return LocalMaterialPane(
          appearance: appearance,
          color: background,
          shape: AppShape.full,
          child: content,
        );
      },
    );
  }
}
