import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:material_ui/material_ui.dart';

const _minDesktopWidth = 640.0;
const _minFourColumnWidth = 860.0;
const _minStandardFourColumnWidth = 1040.0;
const _minStandardHeight = 824.0;
const _mobileMaxWidth = 560.0;

int dashboardColumnsOf(double width) => width < _minFourColumnWidth ? 2 : 4;

/// The mobile cards and their editor share one centered column.
double dashboardMobileSideOf(double width) =>
    math.max(16, (width - _mobileMaxWidth) / 2);

/// [compact] shrinks type, the start button and tiles, and drops subtitles.
enum DashboardDensity {
  standard,
  compact,
  mobile;

  bool get isDesktop => this != mobile;

  bool get isCompact => this == compact;

  static DashboardDensity of(Size size) {
    if (size.width < _minDesktopWidth) {
      return mobile;
    }
    final narrowColumns =
        dashboardColumnsOf(size.width) == 4 &&
        size.width < _minStandardFourColumnWidth;
    return narrowColumns || size.height < _minStandardHeight
        ? compact
        : standard;
  }
}

/// Every fixed height on the dashboard grows by [scale] so its text fits.
class DashboardDensityScope extends InheritedWidget {
  const DashboardDensityScope({
    super.key,
    required this.density,
    required this.scale,
    required super.child,
  });

  final DashboardDensity density;
  final double scale;

  static DashboardDensityScope? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DashboardDensityScope>();

  static DashboardDensity of(BuildContext context) =>
      _of(context)?.density ?? DashboardDensity.mobile;

  static double scaleOf(BuildContext context) => _of(context)?.scale ?? 1;

  @override
  bool updateShouldNotify(DashboardDensityScope oldWidget) =>
      density != oldWidget.density || scale != oldWidget.scale;
}


/// Fill the available content width with evenly sized columns.
/// [preferred] is the minimum useful width for deciding when another column
/// fits; it is not a maximum width for the cards. [aim] is the column count
/// the user aimed for; null keeps the adaptive choice of up to three. The
/// window caps either: a column that cannot hold [preferred] never appears,
/// so a narrow window stays on one.
({double width, int columns}) adaptiveDashboardSize({
  required double available,
  required double preferred,
  required double gap,
  int? aim,
}) {
  final room = math.max(0.0, available);
  final capacity = math.max(
    1,
    ((room + gap) / (preferred + gap)).floor(),
  );
  final target = aim == null
      ? dashboardColumnCountMax
      : aim.clamp(dashboardColumnCountMin, dashboardColumnCountMax);
  final columns = math.min(target, capacity);
  final width = math.max(0.0, (room - gap * (columns - 1)) / columns);
  return (width: width, columns: columns);
}

class AdaptiveDashboardScope extends InheritedWidget {
  const AdaptiveDashboardScope({super.key, required super.child});

  static bool of(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<AdaptiveDashboardScope>() != null;

  @override
  bool updateShouldNotify(AdaptiveDashboardScope oldWidget) => false;
}

/// Assign cards in their saved order, alternating columns at wide widths.
/// Each column advances by its own natural card heights, rather than the
/// tallest card in a shared Wrap run. A narrow window retains one column.
class AdaptiveDashboardColumns extends StatelessWidget {
  const AdaptiveDashboardColumns({
    super.key,
    required this.width,
    required this.columns,
    required this.gap,
    required this.children,
  }) : assert(columns >= 1 && columns <= 3);

  final double width;
  final int columns;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: gap,
      children: [
        for (var column = 0; column < columns; column++)
          SizedBox(
            width: width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: gap,
              children: [
                for (var index = column; index < children.length; index += columns)
                  SizedBox(width: width, child: children[index]),
              ],
            ),
          ),
      ],
    );
  }
}
