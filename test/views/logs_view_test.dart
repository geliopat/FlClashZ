import 'dart:math';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/views.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/scrollbar.dart';
import '../helpers/test_app.dart';

void main() {
  const logCount = 200;

  late ProviderContainer container;

  List<Log> seedLogs() => List.generate(
    logCount,
    (i) => Log(payload: 'log $i', dateTime: '2024-01-01 12:00:$i'),
  );

  Future<void> pumpLogsView(
    WidgetTester tester, {
    List<Log>? initialLogs,
  }) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    // The view size the layout reads, not just the surface: the full window
    // is the only mode that paints the level tabs as a strip.
    container.read(viewSizeProvider.notifier).value = const Size(1400, 1000);
    final notifier = container.read(logsProvider.notifier);
    if (initialLogs != null) {
      // Synthetic UI snapshot; do not write fixtures to the disk journal.
      notifier.value = FixedList<Log>(initialLogs.length, list: initialLogs);
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: LogsView()),
      ),
    );
    if (initialLogs == null) {
      for (final log in seedLogs()) {
        notifier.add(log);
      }
    }
    await tester.pump(const Duration(milliseconds: 301));
    await tester.pumpAndSettle();
  }

  const hintKey = ValueKey('scrollbarHintPill');

  Finder hintFinder() => find.byKey(hintKey);

  testWidgets('holding the scrollbar thumb floats the time hint beside it', (
    tester,
  ) async {
    await pumpLogsView(tester);
    expect(hintFinder(), findsNothing);

    final thumb = await revealScrollbarThumb(tester);
    final gesture = await tester.startGesture(thumb);
    await gesture.moveBy(const Offset(0, -1));
    await tester.pump();

    expect(hintFinder(), findsOneWidget);
    final label = tester.widget<Text>(
      find.descendant(of: find.byKey(hintKey), matching: find.byType(Text)),
    );
    expect(seedLogs().map((log) => log.dateTime), contains(label.data));

    final scrollableRect = tester.getRect(find.byType(Scrollable).first);
    // The list runs under the bar, so the scrollbar track starts at the
    // bar's foot. The minimum thumb length is 48, so at the newest end the
    // thumb center rests 24 dp below the track's top edge.
    final trackTop = tester.getRect(find.byType(AppBar)).bottom;
    expect(tester.getCenter(find.byKey(hintKey)).dy, closeTo(trackTop + 24, 6));

    await gesture.moveBy(const Offset(0, 2000));
    await tester.pump();
    // Nothing floats over the foot, so the pill follows the thumb all the
    // way down and rests centred on it, the thumb being the track's share of
    // the content, both less the part under the bar.
    final position = tester
        .widget<Scrollable>(find.byType(Scrollable).first)
        .controller!
        .position;
    final underBar = trackTop - scrollableRect.top;
    final thumbExtent = max(
      48.0,
      (scrollableRect.bottom - trackTop) *
          (position.viewportDimension - underBar) /
          (position.maxScrollExtent + position.viewportDimension - underBar),
    );
    expect(
      tester.getCenter(find.byKey(hintKey)).dy,
      closeTo(scrollableRect.bottom - thumbExtent / 2, 2),
    );

    await gesture.up();
    // The pill outlives the gesture briefly so letting go and grabbing again
    // does not blink it.
    await tester.pump(const Duration(milliseconds: 100));
    expect(hintFinder(), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(hintFinder(), findsNothing);
  });

  testWidgets('auto scroll-to-end on new logs keeps the hint hidden', (
    tester,
  ) async {
    await pumpLogsView(tester);
    expect(hintFinder(), findsNothing);

    container
        .read(logsProvider.notifier)
        .add(const Log(payload: 'log new', dateTime: '2024-01-01 12:00:new'));
    await tester.pump(const Duration(milliseconds: 301));
    await tester.pumpAndSettle();

    expect(hintFinder(), findsNothing);
  });

  testWidgets('a one-line log is only as tall as its content', (tester) async {
    await tester.pumpWidget(
      const TestApp(
        child: Scaffold(
          body: Column(
            children: [
              LogItem(
                log: Log(payload: 'short', dateTime: '2024-01-01 12:00:00'),
              ),
            ],
          ),
        ),
      ),
    );

    final item = tester.getRect(find.byType(LogItem));
    final header = tester.getRect(find.byType(RecordHeader));
    final body = tester.getRect(find.byType(SelectableText));
    expect(header.top - item.top, 10);
    expect(item.bottom - body.bottom, 12);
  });

  testWidgets('tapping the level reports it for filtering', (tester) async {
    String? clicked;
    await tester.pumpWidget(
      TestApp(
        child: Scaffold(
          body: LogItem(
            log: const Log(
              logLevel: LogLevel.warning,
              payload:
                  '[TCP] dial Proxy 10.0.0.2:1 --> a.example:443 error: EOF',
              dateTime: '2024-01-01 12:00:00',
            ),
            onClick: (value) => clicked = value,
          ),
        ),
      ),
    );

    await tester.tap(find.text('warning'));

    expect(clicked, 'warning');
  });

  for (final count in [1000, 10000]) {
    testWidgets('Mihomo log page stays lazy with $count rows and updates', (
      tester,
    ) async {
      final logs = List.generate(
        count,
        (index) => Log(
          payload: 'log fixture $index',
          dateTime: DateTime.utc(2026, 1, 1)
              .add(Duration(seconds: index))
              .toString(),
        ),
      );
      await pumpLogsView(tester, initialLogs: logs);
      void expectLazy() {
        final built = find.byType(LogItem).evaluate().length;
        expect(built, greaterThan(0));
        expect(built, lessThan(200));
        expect(tester.takeException(), isNull);
      }

      expectLazy();
      final notifier = container.read(logsProvider.notifier);
      for (var index = 0; index < 5; index++) {
        notifier.value = notifier.value.append(
          Log(payload: 'refresh $index', dateTime: '2026-01-02 00:00:00'),
        );
        await tester.pump(const Duration(milliseconds: 301));
        await tester.pumpAndSettle();
        expectLazy();
      }
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await tester.pumpAndSettle();
      expectLazy();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  group('LogListController', () {
    final logs = seedLogs();

    test('keeps trimmed logs while auto scroll is off', () {
      final controller = LogListController();
      addTearDown(controller.dispose);
      controller.setLogs(logs.sublist(0, 100));
      controller.setAutoScrollToEnd(false);

      controller.setLogs(logs.sublist(10, 110));

      expect(controller.value.logs, logs.sublist(0, 110));
    });

    test('resume replaces the retained logs and follows the end', () {
      final controller = LogListController();
      addTearDown(controller.dispose);
      controller.setLogs(logs.sublist(0, 100));
      controller.setAutoScrollToEnd(false);
      controller.setLogs(logs.sublist(10, 110));

      final latest = logs.sublist(20, 120);
      controller.resumeAutoScrollToEnd(latest);

      expect(controller.value.autoScrollToEnd, isTrue);
      expect(controller.value.logs, latest);
      controller.setLogs(logs.sublist(30, 130));
      expect(controller.value.logs, logs.sublist(30, 130));
    });
  });

  Future<void> pumpShortWarningTab(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    // The layout reads the view size, not just the surface: the full window
    // is the only mode that paints the level tabs as a strip.
    container.read(viewSizeProvider.notifier).value = const Size(1400, 1000);
    container.read(logsProvider.notifier).value = FixedList<Log>(
      3,
      list: [
        for (var i = 0; i < 3; i++)
          Log(
            logLevel: LogLevel.warning,
            payload: '[TCP] dial Proxy 10.0.0.1:1 --> a.example:443 error: EOF',
            dateTime: '2024-01-01 12:00:0$i',
          ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: LogsView()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 301));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Warnings'));
    await tester.pump(const Duration(milliseconds: 301));
    await tester.pumpAndSettle();
  }

  testWidgets('a log list shorter than the viewport is anchored to the top', (
    tester,
  ) async {
    await pumpShortWarningTab(tester);

    final rows = find.byType(LogItem);
    expect(rows, findsNWidgets(3));

    final tab = tester.getRect(find.text('Warnings'));
    final bar = tester.getRect(find.byType(AppBar));
    var firstTop = double.maxFinite;
    for (var index = 0; index < 3; index = index + 1) {
      final rect = tester.getRect(rows.at(index));
      if (rect.top < firstTop) firstTop = rect.top;
      print('SHORT row' + '$index' + ' top=${rect.top} bottom=${rect.bottom}');
    }
    print(
      'SHORT tabBottom=${tab.bottom} barBottom=${bar.bottom} firstTop=$firstTop',
    );

    // Three rows fit the body, so the band of about 786 physical pixels measured
    // in the probe run must be gone: the list starts under the bar with only the
    // shared gap.
    expect(firstTop - bar.bottom, lessThanOrEqualTo(24));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a log list longer than the viewport still follows its end', (
    tester,
  ) async {
    await pumpLogsView(tester);

    final rows = find.byType(LogItem);
    final built = rows.evaluate().length;
    expect(built, greaterThan(0));

    final bar = tester.getRect(find.byType(AppBar));
    var firstTop = double.maxFinite;
    for (var index = 0; index < built; index = index + 1) {
      final rect = tester.getRect(rows.at(index));
      if (rect.top < firstTop) firstTop = rect.top;
    }
    print('LONG built=$built barBottom=${bar.bottom} firstTop=$firstTop');

    // 200 rows overflow the body, so end following is still what runs, and the
    // body stays filled rather than showing a band above the content.
    expect(firstTop - bar.bottom, lessThanOrEqualTo(24));
    expect(built, lessThan(logCount));
    expect(tester.takeException(), isNull);
  });
}
