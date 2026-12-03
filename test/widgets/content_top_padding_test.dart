import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/metrics.dart';
import 'package:fl_clash/ui/scaffold.dart';
import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

Future<({double appBarInset, double contentTopPadding})>
_readPageInsets(
  WidgetTester tester, {
  required TargetPlatform platform,
  double statusBarInset = 0,
}) async {
  late double appBarInset;
  late double contentTopPadding;
  tester.view
    ..devicePixelRatio = 1
    ..padding = FakeViewPadding(top: statusBarInset);
  await tester.pumpWidget(
    TestApp(
      wrapInProviderScope: true,
      theme: ThemeData(platform: platform),
      child: Builder(
        builder: (context) {
          // Page widgets compute these before CommonScaffold provides its
          // inner FloatingBarScope.
          appBarInset = context.appBarInset;
          contentTopPadding = context.contentTopPadding;
          return const CommonScaffold(
            title: 'Page',
            body: SizedBox.expand(),
          );
        },
      ),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
  return (
    appBarInset: appBarInset,
    contentTopPadding: contentTopPadding,
  );
}

void main() {
  testWidgets(
    'Windows content starts below its non-floating app bar without a duplicate inset',
    (tester) async {
      addTearDown(tester.view.reset);

      final insets = await _readPageInsets(
        tester,
        platform: TargetPlatform.windows,
        statusBarInset: 24,
      );

      // SafeArea and Scaffold already place the body below the Windows bar.
      expect(insets.appBarInset, 0);
      expect(insets.contentTopPadding, 12);
      // Proxy tabs use contentTopPadding - appBarInset inside AppBarClearance.
      expect(insets.contentTopPadding - insets.appBarInset, 12);
    },
  );

  testWidgets('floating pages retain the status and app-bar insets', (
    tester,
  ) async {
    addTearDown(tester.view.reset);

    final insets = await _readPageInsets(
      tester,
      platform: TargetPlatform.linux,
      statusBarInset: 24,
    );

    expect(insets.appBarInset, 24 + pageToolbarHeight);
    expect(insets.contentTopPadding, 24 + pageToolbarHeight + 12);
    expect(insets.contentTopPadding - insets.appBarInset, 12);
  });
}
