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

  testWidgets('disclaimer intro keeps its Stable 1.2.1 card surface', (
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

    expect(find.byType(CardSurface), findsOneWidget);
    expect(find.byType(LocalMaterialPane), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
