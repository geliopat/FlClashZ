import 'package:fl_clash/common/traffic_history.dart';
import 'package:fl_clash/providers/connection_statistics.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/sidebar_statistics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('statistics headings open their pages and the rows below stay inert', (
    tester,
  ) async {
    final history = TrafficHistory(persist: false);
    final selected = <String>[];
    await tester.pumpWidget(
      TestApp(
        wrapInProviderScope: true,
        overrides: [
          safeModeProvider.overrideWithValue(true),
          trafficHistoryProvider.overrideWithValue(history),
          connectionStatisticsProvider.overrideWith(
            (ref) => Stream<ConnectionStatisticsSample?>.value(null),
          ),
        ],
        child: Scaffold(
          body: SidebarStatistics(
            onResources: () => selected.add('resources'),
            onConnections: () => selected.add('connections'),
            onTraffic: () => selected.add('traffic'),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final chevrons = find.byWidgetPredicate(
      (widget) =>
          widget is GlyphIcon && widget.glyph == AppGlyphs.chevronForward,
    );
    expect(chevrons, findsNWidgets(3));
    expect(find.text('CPU'), findsOneWidget);
    expect(find.text('TCP'), findsOneWidget);

    // The statistics block is titled after the page it opens, the same key
    // DiagnosticsView titles itself with.
    await tester.tap(find.text('State'));
    await tester.pump();
    await tester.tap(find.text('Connections'));
    await tester.pump();
    await tester.tap(find.text('Traffic'));
    await tester.pump();

    expect(selected, ['resources', 'connections', 'traffic']);

    // Only the headings are buttons: a tap on a reported value must not
    // navigate, so the selection list stays exactly as the headings left it.
    await tester.tap(find.text('CPU'));
    await tester.pump();
    await tester.tap(find.text('TCP'));
    await tester.pump();
    expect(selected, ['resources', 'connections', 'traffic']);

    expect(chevrons, findsNWidgets(3));
    expect(find.text('CPU'), findsOneWidget);
    expect(find.text('TCP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
