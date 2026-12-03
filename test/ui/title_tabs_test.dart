import 'package:fl_clash/ui/title_tabs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('narrow title tabs expose overflow and reveal the selected label', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final selected = ValueNotifier<int>(0);
    addTearDown(selected.dispose);

    await tester.pumpWidget(
      TestApp(
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 240,
              child: ValueListenableBuilder<int>(
                valueListenable: selected,
                builder: (context, index, _) => PageTitleTabs(
                  labels: const [
                    'All events',
                    'Information',
                    'Errors',
                    'Standard error output',
                    'Debugging',
                  ],
                  selectedIndex: index,
                  onSelected: (value) => selected.value = value,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('More tabs'), findsOneWidget);
    expect(tester.takeException(), isNull);

    selected.value = 4;
    await tester.pumpAndSettle();

    final viewport = tester.getRect(find.byType(SingleChildScrollView));
    final selectedLabel = tester.getRect(find.text('Debugging'));
    expect(selectedLabel.left, greaterThanOrEqualTo(viewport.left - 1));
    expect(selectedLabel.right, lessThanOrEqualTo(viewport.right + 1));
    expect(tester.takeException(), isNull);
  });
}
