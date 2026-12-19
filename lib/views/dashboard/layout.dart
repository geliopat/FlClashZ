import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/rendering.dart';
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

/// The columns a placement covers: its span clamped to the grid, with the
/// pinned column clamping the span so the card stays inside the edge.
int coveredDashboardColumns(DashboardCardPlacement placement, int count) {
  final span = math.min(placement.span, count).clamp(1, count);
  final pinned = placement.column?.clamp(0, count - 1);
  return pinned == null ? span : math.min(span, count - pinned);
}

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
    final width = coveredDashboardColumns(placement, count);
    final pinned = placement.column?.clamp(0, count - 1);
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

/// One card's resolved masonry cell: the column it starts at, the columns it
/// spans, the top it stands at and the height it was packed around.
typedef DashboardMasonryCell = ({
  int column,
  int span,
  double top,
  double height,
});

/// Packs the placements into independently growing columns, in list order: a
/// card pinned to a column stands on the deepest cursor its covered columns
/// carry, an automatic one the run of columns whose lowest cursor wins — the
/// leftmost run on a tie — and every covered cursor then moves past the
/// card's height plus [gap]. A short card therefore stands right under the
/// cards before it in its own columns, never waiting for a tall neighbour's
/// row the way the row packing does. [heights] runs parallel to [placements],
/// one measured card height per entry; the span and the pinned column clamp
/// to the columns the grid actually has, so a narrower window keeps every
/// card visible.
List<DashboardMasonryCell> packDashboardMasonry(
  List<DashboardCardPlacement> placements,
  List<double> heights,
  int columns, {
  double gap = 0,
}) {
  final count = math.max(1, columns);
  final cursors = List<double>.filled(count, 0);
  final cells = <DashboardMasonryCell>[];
  for (var index = 0; index < placements.length; index++) {
    final placement = placements[index];
    final height = math.max(
      0.0,
      index < heights.length ? heights[index] : 0.0,
    );
    final width = coveredDashboardColumns(placement, count);
    var start = placement.column?.clamp(0, count - 1);
    if (start == null) {
      var bestTop = double.infinity;
      for (var at = 0; at + width <= count; at++) {
        var top = 0.0;
        for (var column = at; column < at + width; column++) {
          top = math.max(top, cursors[column]);
        }
        if (top < bestTop) {
          bestTop = top;
          start = at;
        }
      }
      start ??= 0;
    }
    var top = 0.0;
    for (var column = start; column < start + width; column++) {
      top = math.max(top, cursors[column]);
    }
    cells.add((column: start, span: width, top: top, height: height));
    for (var column = start; column < start + width; column++) {
      cursors[column] = top + height + gap;
    }
  }
  return cells;
}

/// The width one card takes with [span] columns, gaps included.
double dashboardCardWidthOf({
  required double width,
  required double gap,
  required int span,
}) => span * width + (span - 1) * gap;

/// Lays the dashboard cards out in independently growing columns: every card
/// takes its span of the columns and stands on the lowest cursor of its
/// pinned column or of the lowest run of columns, so a short card fills the
/// space a tall neighbour's row would otherwise leave empty. [placements]
/// runs parallel to [children], one entry per card in the children's order;
/// the card heights are measured as the grid lays them out.
class DashboardGrid extends MultiChildRenderObjectWidget {
  const DashboardGrid({
    super.key,
    required this.width,
    required this.columns,
    required this.gap,
    required this.placements,
    required super.children,
  }) : assert(columns >= 1 && children.length == placements.length);

  final double width;
  final int columns;
  final double gap;
  final List<DashboardCardPlacement> placements;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderDashboardGrid(
        width: width,
        columns: columns,
        gap: gap,
        placements: placements,
      );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final grid = renderObject as _RenderDashboardGrid;
    grid
      ..width = width
      ..columns = columns
      ..gap = gap
      ..placements = placements;
  }
}

class _DashboardGridParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderDashboardGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _DashboardGridParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _DashboardGridParentData> {
  _RenderDashboardGrid({
    required double width,
    required int columns,
    required double gap,
    required List<DashboardCardPlacement> placements,
  }) : _width = width,
       _columns = math.max(1, columns),
       _gap = gap,
       _placements = placements;

  double _width;
  double get width => _width;
  set width(double value) {
    if (_width == value) {
      return;
    }
    _width = value;
    markNeedsLayout();
  }

  int _columns;
  int get columns => _columns;
  set columns(int value) {
    value = math.max(1, value);
    if (_columns == value) {
      return;
    }
    _columns = value;
    markNeedsLayout();
  }

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (_gap == value) {
      return;
    }
    _gap = value;
    markNeedsLayout();
  }

  List<DashboardCardPlacement> _placements;
  List<DashboardCardPlacement> get placements => _placements;
  set placements(List<DashboardCardPlacement> value) {
    if (_placements == value) {
      return;
    }
    _placements = value;
    markNeedsLayout();
  }

  double get _totalWidth => _width * _columns + _gap * (_columns - 1);

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _DashboardGridParentData) {
      child.parentData = _DashboardGridParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => _totalWidth;

  @override
  double computeMaxIntrinsicWidth(double height) => _totalWidth;

  @override
  double computeMinIntrinsicHeight(double width) {
    var result = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      result = math.max(result, child.getMinIntrinsicHeight(width));
      child = (child.parentData! as _DashboardGridParentData).nextSibling;
    }
    return result;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    var result = 0.0;
    RenderBox? child = firstChild;
    while (child != null) {
      result = math.max(result, child.getMaxIntrinsicHeight(width));
      child = (child.parentData! as _DashboardGridParentData).nextSibling;
    }
    return result;
  }

  @override
  void performLayout() {
    final count = _columns;
    final placements = _placements;
    // Measure every card at the width its placement covers, then pack the
    // columns around the measured heights.
    final heights = <double>[];
    var child = firstChild;
    while (child != null) {
      final covered = heights.length < placements.length
          ? coveredDashboardColumns(placements[heights.length], count)
          : 1;
      final cardWidth = dashboardCardWidthOf(
        width: _width,
        gap: _gap,
        span: covered,
      );
      child.layout(
        BoxConstraints(minWidth: cardWidth, maxWidth: cardWidth),
        parentUsesSize: true,
      );
      heights.add(child.size.height);
      child = (child.parentData! as _DashboardGridParentData).nextSibling;
    }
    final cells = packDashboardMasonry(placements, heights, count, gap: _gap);
    var bottom = 0.0;
    var index = 0;
    child = firstChild;
    while (child != null) {
      final parentData = child.parentData! as _DashboardGridParentData;
      if (index < cells.length) {
        final cell = cells[index];
        parentData.offset = Offset(cell.column * (_width + _gap), cell.top);
        bottom = math.max(bottom, cell.top + cell.height);
      }
      child = parentData.nextSibling;
      index++;
    }
    size = Size(_totalWidth, bottom);
  }

  @override
  bool hitTestSelf(Offset position) => false;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
