import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/title_tabs.dart';
import 'package:fl_clash/views/diagnostics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/idle_zapret.dart';
import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('diagnostics has direct toolbar actions and ordered controls above results', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        zapretControllerProvider.overrideWith(IdleZapret.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          locale: const Locale('en'),
          theme: ThemeData(platform: TargetPlatform.windows),
          child: const DiagnosticsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PageTitleTabs), findsNothing);
    expect(find.byType(CommonPopupMenu), findsNothing);
    expect(find.text('Run diagnostics'), findsOneWidget);
    expect(find.text('Save diagnostic report'), findsOneWidget);

    final runButton = tester.getTopLeft(find.text('Run diagnostics'));
    final saveButton = tester.getTopLeft(find.text('Save diagnostic report'));
    final mihomo = tester.getTopLeft(find.text('Watchdog Mihomo'));
    final zapret = tester.getTopLeft(find.text('Watchdog Zapret'));
    final helper = tester.getTopLeft(find.text('Reinstall Helper'));
    final results = tester.getTopLeft(find.text('Results'));

    expect(runButton.dy, lessThan(mihomo.dy));
    expect(saveButton.dy, lessThan(mihomo.dy));
    expect(mihomo.dy, lessThan(zapret.dy));
    expect(zapret.dy, lessThan(helper.dy));
    expect(helper.dy, lessThan(results.dy));
    expect(tester.takeException(), isNull);
  });
}
