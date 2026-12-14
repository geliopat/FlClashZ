import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/dashboard/widgets/zapret_strategy_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/idle_zapret.dart';
import '../helpers/test_app.dart';

/// A catalog with one builtin and one stored custom profile; taps on rows are
/// recorded instead of reaching for the Helper.
class _CatalogZapret extends IdleZapret {
  final selected = <String>[];

  @override
  ZapretState build() => const ZapretState(
        available: true,
        strategies: [
          HelperZapretStrategy(
            id: 'altgfpa',
            name: 'Alternative GFPA',
            filename: 'alt-gfpa.bat',
            description: 'builtin profile',
            engine: 'winws2',
            category: 'flowseal2',
            supportsSplitMode: true,
          ),
          HelperZapretStrategy(
            id: 'my-tune-2',
            name: 'My tune',
            filename: 'my-tune-2.bat',
            description: '',
            engine: 'winws2',
            category: 'custom',
            supportsSplitMode: false,
          ),
        ],
        selectedStrategyId: 'my-tune-2',
      );

  @override
  Future<void> selectStrategy(String strategyId) async {
    selected.add(strategyId);
  }
}

Future<_CatalogZapret> _openSheet(WidgetTester tester, {bool simple = false}) async {
  const size = Size(1200, 1600);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final controller = _CatalogZapret();
  await tester.pumpWidget(TestApp(
    overrides: [
      viewSizeProvider.overrideWithBuild((_, _) => size),
      zapretControllerProvider.overrideWith(() => controller),
      // The mode the sheet is built for, pinned here so the tests walk one
      // coherent client shape: the full client carries the custom profile
      // section, the simple client drops it.
      simpleModeProvider.overrideWithValue(simple),
    ],
    child: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => showZapretStrategiesSheet(context),
          child: const Text('open'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('the custom family lists stored profiles and selects on tap', (
    tester,
  ) async {
    final controller = await _openSheet(tester);

    // The custom section renders with the add row and the stored profile;
    // an empty description falls back to the profile id.
    expect(find.text('Custom profiles'), findsOneWidget);
    expect(find.text('Add profile'), findsOneWidget);
    expect(find.text('My tune'), findsOneWidget);
    expect(find.text('my-tune-2'), findsOneWidget);
    // Builtin rows keep their own family.
    expect(find.text('Alternative GFPA'), findsOneWidget);

    await tester.tap(find.text('My tune'));
    await tester.pumpAndSettle();
    expect(controller.selected, ['my-tune-2']);
  });

  testWidgets('the add row opens the profile editor and cancel dismisses it', (
    tester,
  ) async {
    await _openSheet(tester);

    await tester.tap(find.text('Add profile'));
    await tester.pumpAndSettle();

    // The dialog title repeats the row label; the editor carries the import
    // and cancel actions, and the bat textarea is ready for pasting.
    expect(find.text('Add profile'), findsNWidgets(2));
    expect(find.text('Import .bat'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Import .bat'), findsNothing);
    expect(find.text('Add profile'), findsOneWidget);
  });

  testWidgets('the simple sheet keeps the families and drops custom profiles', (
    tester,
  ) async {
    await _openSheet(tester, simple: true);

    // The builtin family still lists its strategy; the custom section
    // leaves the simple sheet with its add row and the stored profile,
    // which belongs to no builtin family either.
    expect(find.text('Flowseal 2'), findsOneWidget);
    expect(find.text('Alternative GFPA'), findsOneWidget);
    expect(find.text('Custom profiles'), findsNothing);
    expect(find.text('Add profile'), findsNothing);
    expect(find.text('My tune'), findsNothing);
  });
}