import 'package:fl_clash/ui/card_surface.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/disclaimer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    globalState.container = container;
  });

  tearDown(() => container.dispose());

  testWidgets('disclaimer intro uses the configured card material', (
    tester,
  ) async {
    final appearance = decodeMaterialAppearance({
      'card': {'effect': 'acrylic', 'opacity': 0, 'blur': 18, 'tint': .5},
    });

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          theme: ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
          child: const DisclaimerView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final card = find.byType(CardSurface);
    expect(card, findsOneWidget);
    final paneFinder = find.descendant(
      of: card,
      matching: find.byType(LocalMaterialPane),
    );
    expect(paneFinder, findsOneWidget);
    final pane = tester.widget<LocalMaterialPane>(paneFinder);
    expect(pane.appearance, appearance.card);
    expect(pane.appearance.opacity, 0);
    expect(pane.appearance.blur, 18);
    expect(tester.takeException(), isNull);
  });
}
