import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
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

/// One card's resolved cell in the grid: the row band it shares, the column
/// it starts at and the columns it spans.
typedef DashboardCell = ({int row, int column, int span});

int _firstFreeRun(List<bool> row, int span) {
  var run = 0;
  for (var i = 0; i < row.length; i++) {
    run = row[i] ? 0 : run + 1;
    if (run == span) {
      return i - span + 1;
    }
  }
  return -1;
}

bool _fits(List<bool> row, int start, int span) =>
    start >= 0 &&
    start + span <= row.length &&
    row.sublist(start, start + span).every((taken) => !taken);

/// Packs the placements into rows of [columns] columns, in list order: a
/// card pinned to a column takes the first row whose columns at that column
/// are free, an automatic one the first free run wide enough for its span,
/// and a card that fits nowhere opens a new row. The span and the pinned
/// column clamp to the columns the grid actually has, so a narrower window
/// keeps every card visible. With no placements at all this is the plain
/// row-major flow the round-robin column assignment used to produce.
List<DashboardCell> packDashboardCards(
  List<DashboardCardPlacement> placements,
  int columns,
) {
  final count = math.max(1, columns);
  final rows = <List<bool>>[];
  final cells = <DashboardCell>[];
  for (final placement in placements) {
    final span = math.min(placement.span, count).clamp(1, count);
    final pinned = placement.column?.clamp(0, count - 1);
    final width = pinned == null ? span : math.min(span, count - pinned);
    var placed = false;
    for (var row = 0; row < rows.length; row++) {
      final start = pinned ?? _firstFreeRun(rows[row], width);
      if (_fits(rows[row], start, width)) {
        for (var i = start; i < start + width; i++) {
          rows[row][i] = true;
        }
        cells.add((row: row, column: start, span: width));
        placed = true;
        break;
      }
    }
    if (!placed) {
      final row = List<bool>.filled(count, false);
      final start = pinned ?? 0;
      for (var i = start; i < start + width; i++) {
        row[i] = true;
      }
      rows.add(row);
      cells.add((row: rows.length - 1, column: start, span: width));
    }
  }
  return cells;
}

/// The grid after a drop: over another card the two trade places and column
/// pins while keeping their spans; over empty space the dragged card pins to
/// [column] and slides to the order position that packs it into the row
/// closest to [row]. Returns the new order and placements.
({List<DashboardWidget> order, Map<String, DashboardCardPlacement> placements})
dropDashboardCard({
  required List<DashboardWidget> order,
  required Map<String, DashboardCardPlacement> placements,
  required DashboardWidget dragged,
  required int columns,
  DashboardWidget? over,
  int? column,
  int row = 0,
}) {
  final nextOrder = [...order];
  final nextPlacements = {...placements};
  DashboardCardPlacement placementOf(DashboardWidget widget) =>
      nextPlacements[widget.name] ?? const DashboardCardPlacement();
  if (over == dragged) {
    return (order: nextOrder, placements: nextPlacements);
  }
  if (over != null) {
    final from = nextOrder.indexOf(dragged);
    final to = nextOrder.indexOf(over);
    if (from == -1 || to == -1) {
      return (order: nextOrder, placements: nextPlacements);
    }
    nextOrder[from] = over;
    nextOrder[to] = dragged;
    final moved = placementOf(dragged);
    final met = placementOf(over);
    nextPlacements[dragged.name] = moved.copyWith(column: met.column);
    nextPlacements[over.name] = met.copyWith(column: moved.column);
    return (order: nextOrder, placements: nextPlacements);
  }
  nextPlacements[dragged.name] = placementOf(dragged).copyWith(column: column);
  final rest = [...order]..remove(dragged);
  var best = rest.length;
  var bestDistance = 1 << 30;
  for (var at = 0; at <= rest.length; at++) {
    final candidate = [...rest]..insert(at, dragged);
    final cells = packDashboardCards(
      [
        for (final widget in candidate) placementOf(widget),
      ],
      columns,
    );
    final distance =
        (cells[candidate.indexOf(dragged)].row - row).abs();
    if (distance < bestDistance) {
      bestDistance = distance;
      best = at;
    }
  }
  nextOrder
    ..remove(dragged)
    ..insert(best, dragged);
  return (order: nextOrder, placements: nextPlacements);
}

/// The width one card takes with [span] columns, gaps included.
double dashboardCardWidthOf({
  required double width,
  required double gap,
  required int span,
}) => span * width + (span - 1) * gap;

/// Lays the dashboard cards out in rows: every card takes its span of the
/// columns and its pinned column or the first free run, and a row is as tall
/// as its tallest card. [placements] runs parallel to [children], one entry
/// per card in the children's order.
class DashboardGrid extends StatelessWidget {
  const DashboardGrid({
    super.key,
    required this.width,
    required this.columns,
    required this.gap,
    required this.placements,
    required this.children,
  }) : assert(columns >= 1 && children.length == placements.length);

  final double width;
  final int columns;
  final double gap;
  final List<DashboardCardPlacement> placements;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cells = packDashboardCards(placements, columns);
    var rowCount = 0;
    for (final cell in cells) {
      rowCount = math.max(rowCount, cell.row + 1);
    }
    final rows = List.generate(
      rowCount,
      (_) => <({int column, int span, int index})>[],
    );
    for (var index = 0; index < cells.length; index++) {
      final cell = cells[index];
      rows[cell.row].add((
        column: cell.column,
        span: cell.span,
        index: index,
      ));
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        for (final row in rows)
          _GridRow(width: width, gap: gap, cells: row, children: children),
      ],
    );
  }
}

/// One row band: the cards sit at their columns, spacers fill the gaps a
/// pinned column leaves, and the band is as tall as its tallest card.
class _GridRow extends StatelessWidget {
  const _GridRow({
    required this.width,
    required this.gap,
    required this.cells,
    required this.children,
  });

  final double width;
  final double gap;
  final List<({int column, int span, int index})> cells;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ordered = [...cells]..sort((a, b) => a.column.compareTo(b.column));
    final widgets = <Widget>[];
    var left = 0.0;
    for (final cell in ordered) {
      final start = cell.column * (width + gap);
      if (start > left) {
        widgets.add(SizedBox(width: start - left));
      }
      final cardWidth = dashboardCardWidthOf(
        width: width,
        gap: gap,
        span: cell.span,
      );
      widgets.add(
        SizedBox(width: cardWidth, child: children[cell.index]),
      );
      left = start + cardWidth;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}
