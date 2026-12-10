import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/config/additional_mihomo_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(TestProfiles.new)],
    );
    globalState.container = container;
  });

  tearDown(() => container.dispose());

  Future<void> pumpItem(WidgetTester tester, Widget item) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: Scaffold(body: ListView(children: [item])),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget icmpRow() => Consumer(
    builder: (context, ref, _) {
      const editor = AdditionalMihomoEditor(profileId: 1);
      final state = editor.snapshot(ref, watch: true);
      return editor.icmpTimeoutRow(context, ref, state);
    },
  );

  void selectCustomProfile() {
    container.read(profilesProvider.notifier).put(const Profile(
      id: 1, type: ProfileType.custom, autoUpdateDuration: Duration.zero,
    ));
    final active = container.listen(currentProfileIdProvider, (_, _) {});
    addTearDown(active.close);
    container.read(currentProfileIdProvider.notifier).value = 1;
  }

  testWidgets(
    'the ICMP timeout row shows the core default and picks a new one',
    (tester) async {
      selectCustomProfile();
      await pumpItem(tester, icmpRow());

      expect(
        find.text(currentAppLocalizations.forkTunIcmpTimeout),
        findsOneWidget,
      );
      // The pinned core waits ten seconds, so an unset row states it.
      expect(find.text('10 s'), findsOneWidget);

      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('30 s').last);
      await tester.pumpAndSettle();

      final profile = container.read(profileProvider(1));
      expect(
        profile?.overrides.additionalSettingsYaml,
        contains('icmp-timeout: 30'),
      );
      expect(find.text('30 s'), findsOneWidget);
    },
  );
}