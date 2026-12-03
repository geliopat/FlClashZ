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

  final List<(T, String)> segments;
  final T value;
  final ValueChanged<T> onChanged;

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
    final control = Container(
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
              duration: context.motionDuration(const Duration(milliseconds: 250)),
              curve: Curves.easeOutCubic,
              alignment: AlignmentDirectional(
                count == 1 ? 0 : index * 2 / (count - 1) - 1,
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / count,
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
              for (final (option, label) in segments)
                Expanded(
                  child: Semantics(
                    selected: option == value,
                    button: true,
                    child: FocusRing(
                      shape: AppShape.full,
                      standsOff: option == value,
                      child: Material(
                        type: MaterialType.transparency,
                        shape: AppShape.full,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          customBorder: AppShape.full,
                          mouseCursor: option == value
                              ? SystemMouseCursors.basic
                              : null,
                          splashFactory: windows || option == value
                              ? NoSplash.splashFactory
                              : null,
                          overlayColor: windows
                              ? const WidgetStatePropertyAll(Colors.transparent)
                              : null,
                          // A null onTap would unfocus the selected segment.
                          onTap: option == value
                              ? () {}
                              : () => onChanged(option),
                          child: AnimatedDefaultTextStyle(
                            duration: context.motionDuration(
                              const Duration(milliseconds: 200),
                            ),
                            style: AppTextStyle.subheadline
                                .of(context, emphasized: option == value)
                                .copyWith(
                                  color: option == value
                                      ? colorScheme.onPrimary
                                      : unselectedForeground,
                                ),
                            child: HoverGlowRegion(
                              enabled: windows,
                              child: Center(
                                child: Text(
                                  label,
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
    if (appearance == null || appearance.effect == MaterialEffect.none) {
      return control;
    }
    return LocalMaterialPane(
      appearance: appearance,
      color: background,
      shape: AppShape.full,
      child: control,
    );
  }
}
