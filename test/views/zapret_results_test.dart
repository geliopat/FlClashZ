import 'package:fl_clash/providers/zapret.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/card_surface.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/views/zapret.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/idle_zapret.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('Zapret result cards use independent card material', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [
      zapretControllerProvider.overrideWith(IdleZapret.new),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;
    final run = ZapretTuneRun(
      at: DateTime.utc(2026, 12, 1),
      trials: const [
        ZapretTrial('best-trial', ZapretMode.fullBypass, 6, 42,
          confirmed: true, details: ['Verified']),
        ZapretTrial('failed-trial', ZapretMode.fullBypass, 0, 0,
          error: 'Unavailable'),
      ],
    );
    final appearance = decodeMaterialAppearance({
      'card': {'effect': 'acrylic', 'opacity': 0, 'blur': 18},
      'button': {'effect': 'mica', 'opacity': .7},
    });
    final theme = ThemeData(
      extensions: [MaterialAppearanceTheme(appearance)],
    );

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: TestApp(theme: theme, child: ZapretResultsView(run: run)),
    ));
    await tester.pumpAndSettle();

    final cards = find.byType(CardSurface);
    expect(cards, findsNWidgets(2));
    final panes = tester.widgetList<LocalMaterialPane>(
      find.descendant(of: cards, matching: find.byType(LocalMaterialPane)),
    ).toList();
    expect(panes, hasLength(2));
    for (final pane in panes) {
      expect(pane.appearance, appearance.card);
    }
    expect(panes.first.color, theme.colorScheme.primaryContainer);
    expect(panes.last.color, isNot(panes.first.color));
    expect(find.text('#1 · best-trial'), findsOneWidget);
    expect(find.text('Unavailable'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
