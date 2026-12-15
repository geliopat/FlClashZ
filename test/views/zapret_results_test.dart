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
  testWidgets(
    'Zapret result cards follow the card material and keep the selection tint',
    (tester) async {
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
          ZapretTrial(
            'best-trial',
            ZapretMode.fullBypass,
            6,
            42,
            confirmed: true,
            details: ['Verified'],
          ),
          ZapretTrial('failed-trial', ZapretMode.fullBypass, 0, 0,
              error: 'Unavailable'),
        ],
      );
      final appearance = decodeMaterialAppearance({
        'card': {'effect': 'acrylic', 'opacity': 0, 'blur': 18},
        'button': {'effect': 'mica', 'opacity': .7},
      });
      final scheme = ThemeData().colorScheme;

      // The fills are read off the tree twice: once on the plain theme, where
      // an ungoverned surface sits on its layer colour, and once with the card
      // and button panes set, where the unranked card's fill must be the card
      // pane's sample of that very layer colour — never the button pane's, and
      // with no pane of its own stacked inside the card.
      Future<List<Color>> cardFills(ThemeData theme) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(theme: theme, child: ZapretResultsView(run: run)),
          ),
        );
        await tester.pumpAndSettle();
        Color fillOf(String trialText) => tester
            .widget<CardSurface>(
              find.ancestor(
                of: find.textContaining(trialText),
                matching: find.byType(CardSurface),
              ).first,
            )
            .color;
        return [fillOf('best-trial'), fillOf('failed-trial')];
      }

      final plain = await cardFills(ThemeData());
      // No material: the ranked card keeps the selection tint and the unranked
      // one sits on the plain layer colour.
      expect(plain[0], scheme.primaryContainer);
      expect(plain[1], isNot(scheme.primaryContainer));

      final governed = await cardFills(
        ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
      );
      // The card material governs the unranked card's fill through the card
      // pane's sample of the plain layer colour, and not through the button
      // pane set beside it.
      final expected = paneColor(plain[1], defaultPaneAccent, appearance.card!);
      expect(governed[1], expected);
      expect(governed[1], isNot(paneColor(plain[1], defaultPaneAccent, appearance.button!)));
      // The selection tint is not governed.
      expect(governed[0], scheme.primaryContainer);
      // Governance samples the pane colour; it stacks no pane of its own.
      expect(find.byType(LocalMaterialPane), findsNothing);

      expect(find.text('#1 · best-trial'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}