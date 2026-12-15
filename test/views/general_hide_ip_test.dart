import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/providers/zapret.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/switch.dart';
import 'package:fl_clash/views/config/general.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';
import '../helpers/idle_zapret.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the general page carries the hide IP toggle', (tester) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        zapretControllerProvider.overrideWith(IdleZapret.new),
        profilesProvider.overrideWith(TestProfiles.new),
        // The connection section sits in the full client's settings.
        simpleModeProvider.overrideWithValue(false),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container
        .read(viewSizeProvider.notifier)
        .update((_) => const Size(1000, 3000));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: GeneralView()),
      ),
    );
    await tester.pumpAndSettle();

    // The toggle left the theme page for the general settings, with its
    // caption joining the section it sits in.
    final row = find.widgetWithText(ListTile, 'Hide IP');
    await tester.scrollUntilVisible(
      row,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Leaves the outbound IP off the dashboard and the service checks.',
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: row, matching: find.byType(CommonSwitch)),
    );
    await tester.pumpAndSettle();

    expect(container.read(appSettingProvider).hideIp, isTrue);
    expect(tester.takeException(), isNull);
  });
}