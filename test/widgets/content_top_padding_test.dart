import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/metrics.dart';
import 'package:fl_clash/ui/scaffold.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

Future<double?> _readContentTopPadding(
  WidgetTester tester, {
  required TargetPlatform platform,
  double statusBarInset = 0,
}) async {
  double? value;
  tester.view
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: statusBarInset);
  await tester.pumpWidget(
    TestApp(
      theme: ThemeData(platform: platform),
      child: CommonScaffold(
        title: 'Page',
        body: Builder(
          builder: (context) {
            value = context.contentTopPadding;
            return const SizedBox.expand();
          },
        ),
      ),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
  return value;
}

void main() {
  testWidgets(
    'Windows content adds only the section gap below its non-floating app bar',
    (tester) async {
      addTearDown(tester.view.reset);

      final inset = await _readContentTopPadding(
        tester,
        platform: TargetPlatform.windows,
        statusBarInset: 24,
      );

      // SafeArea consumes the status-bar inset and Scaffold already places
      // the body below the 72px Windows app bar.
      expect(inset, 12);
    },
  );

  testWidgets('floating pages retain the status and app-bar insets', (
    tester,
  ) async {
    addTearDown(tester.view.reset);

    final inset = await _readContentTopPadding(
      tester,
      platform: TargetPlatform.linux,
      statusBarInset: 24,
    );

    expect(inset, 24 + pageToolbarHeight + 12);
  });
}
