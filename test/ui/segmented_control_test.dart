import 'package:fl_clash/ui/segmented_control.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('long segmented labels scroll instead of being clipped', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var selected = 'system';
    await tester.pumpWidget(
      TestApp(
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: StatefulBuilder(
              builder: (context, setState) => SizedBox(
                width: 180,
                child: SegmentedControl<String>(
                  segments: const [
                    ('system', 'Follow the system appearance'),
                    ('custom', 'Use a custom appearance'),
                  ],
                  value: selected,
                  onChanged: (value) => setState(() => selected = value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollView = find.byType(SingleChildScrollView);
    expect(scrollView, findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.drag(scrollView, const Offset(-400, 0));
    await tester.pumpAndSettle();

    final viewport = tester.getRect(scrollView);
    final finalLabel = tester.getRect(find.text('Use a custom appearance'));
    expect(finalLabel.left, greaterThanOrEqualTo(viewport.left - 1));
    expect(finalLabel.right, lessThanOrEqualTo(viewport.right + 1));

    await tester.tap(find.text('Use a custom appearance'));
    await tester.pumpAndSettle();
    expect(selected, 'custom');
    expect(tester.takeException(), isNull);
  });
}
