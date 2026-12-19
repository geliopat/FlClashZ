import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('packDashboardCards', () {
    test('automatic cards flow row-major one column each', () {
      final cells = packDashboardCards(
        List.filled(5, const DashboardCardPlacement()),
        3,
      );
      expect(cells, [
        (row: 0, column: 0, span: 1),
        (row: 0, column: 1, span: 1),
        (row: 0, column: 2, span: 1),
        (row: 1, column: 0, span: 1),
        (row: 1, column: 1, span: 1),
      ]);
    });

    test('a wide card takes its span and the next one fits beside it', () {
      final cells = packDashboardCards(const [
        DashboardCardPlacement(span: 2),
        DashboardCardPlacement(),
        DashboardCardPlacement(),
      ], 3);
      expect(cells, [
        (row: 0, column: 0, span: 2),
        (row: 0, column: 2, span: 1),
        (row: 1, column: 0, span: 1),
      ]);
    });

    test('a pinned column keeps its place regardless of the others', () {
      // The pinned card stands in its column even though the columns before
      // it are still empty: its position is independent of the rest.
      final cells = packDashboardCards(const [
        DashboardCardPlacement(column: 2),
        DashboardCardPlacement(),
        DashboardCardPlacement(),
      ], 3);
      expect(cells, [
        (row: 0, column: 2, span: 1),
        (row: 0, column: 0, span: 1),
        (row: 0, column: 1, span: 1),
      ]);
    });

    test('a pinned card waits for a row where its column is free', () {
      final cells = packDashboardCards(const [
        DashboardCardPlacement(),
        DashboardCardPlacement(column: 0),
        DashboardCardPlacement(),
      ], 2);
      expect(cells, [
        (row: 0, column: 0, span: 1),
        (row: 1, column: 0, span: 1),
        (row: 0, column: 1, span: 1),
      ]);
    });

    test('spans and columns clamp to a narrow window', () {
      final cells = packDashboardCards(const [
        DashboardCardPlacement(span: 3),
        DashboardCardPlacement(column: 5),
      ], 2);
      expect(cells, [
        (row: 0, column: 0, span: 2),
        (row: 1, column: 1, span: 1),
      ]);
    });

    test('a pinned span never crosses the grid edge', () {
      final cells = packDashboardCards(const [
        DashboardCardPlacement(column: 1, span: 3),
      ], 3);
      expect(cells, [(row: 0, column: 1, span: 2)]);
    });

    test('a broken span still leaves one usable column', () {
      final cells = packDashboardCards(
        const [DashboardCardPlacement(span: 0)],
        3,
      );
      expect(cells, [(row: 0, column: 0, span: 1)]);
    });
  });

  group('dropDashboardCard', () {
    const order = [
      DashboardWidget.networkSpeed,
      DashboardWidget.outboundMode,
      DashboardWidget.memoryInfo,
    ];

    test('a drop over another card trades places and column pins', () {
      final result = dropDashboardCard(
        order: order,
        placements: const {
          'networkSpeed': DashboardCardPlacement(column: 1),
          'outboundMode': DashboardCardPlacement(column: 0),
        },
        dragged: DashboardWidget.networkSpeed,
        over: DashboardWidget.outboundMode,
        columns: 3,
      );
      expect(result.order, [
        DashboardWidget.outboundMode,
        DashboardWidget.networkSpeed,
        DashboardWidget.memoryInfo,
      ]);
      expect(result.placements['networkSpeed']!.column, 0);
      expect(result.placements['outboundMode']!.column, 1);
    });

    test('a drop over itself changes nothing', () {
      final result = dropDashboardCard(
        order: const [DashboardWidget.networkSpeed],
        placements: const {},
        dragged: DashboardWidget.networkSpeed,
        over: DashboardWidget.networkSpeed,
        columns: 2,
      );
      expect(result.order, [DashboardWidget.networkSpeed]);
      expect(result.placements, isEmpty);
    });

    test('a drop over empty space pins the column and lands in the row', () {
      // Six cards fill two rows of three; the dragged one aims at row 1,
      // column 2 and must end up standing there.
      final result = dropDashboardCard(
        order: const [
          DashboardWidget.networkSpeed,
          DashboardWidget.outboundMode,
          DashboardWidget.memoryInfo,
          DashboardWidget.intranetIp,
          DashboardWidget.connectionStats,
          DashboardWidget.profiles,
        ],
        placements: const {},
        dragged: DashboardWidget.profiles,
        column: 2,
        row: 1,
        columns: 3,
      );
      expect(result.order, [
        DashboardWidget.networkSpeed,
        DashboardWidget.outboundMode,
        DashboardWidget.memoryInfo,
        DashboardWidget.profiles,
        DashboardWidget.intranetIp,
        DashboardWidget.connectionStats,
      ]);
      expect(result.placements['profiles']!.column, 2);
      final cells = packDashboardCards(
        [
          for (final widget in result.order)
            result.placements[widget.name] ?? const DashboardCardPlacement(),
        ],
        3,
      );
      final placed = cells[result.order.indexOf(DashboardWidget.profiles)];
      expect(placed.row, 1);
      expect(placed.column, 2);
    });

    test('a drop over empty space keeps the span of the dragged card', () {
      final result = dropDashboardCard(
        order: const [
          DashboardWidget.networkSpeed,
          DashboardWidget.outboundMode,
        ],
        placements: const {
          'networkSpeed': DashboardCardPlacement(span: 2),
        },
        dragged: DashboardWidget.networkSpeed,
        column: 1,
        row: 1,
        columns: 3,
      );
      expect(result.placements['networkSpeed']!.span, 2);
      expect(result.placements['networkSpeed']!.column, 1);
    });
  });
}