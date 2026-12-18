import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/config/tun.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _profileId = 1;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  Future<void> pumpWidget(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(
          () => TestProfiles([
            const Profile(
              id: _profileId,
              type: ProfileType.custom,
              autoUpdateDuration: Duration.zero,
            ),
          ]),
        ),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container
        .read(viewSizeProvider.notifier)
        .update((_) => const Size(1200, 1000));

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(child: child),
      ),
    );
    await tester.pump();
  }

  Future<void> pumpView(WidgetTester tester) =>
      pumpWidget(tester, TunView(_profileId));

  ProfileOverrides overrides() =>
      container.read(profilesProvider).getProfile(_profileId)!.overrides;

  void setKeys(Set<TunOverrideKey> keys) {
    container
        .read(profilesProvider.notifier)
        .updateProfile(
          _profileId,
          (profile) => profile.copyWith.overrides(tunOverrideKeys: keys),
        );
  }

  testWidgets('offers the TUN keys and lists a picked one at its default', (
    tester,
  ) async {
    await pumpView(tester);
    final l = currentAppLocalizations;
    expect(find.text(l.forkNoExplicitParams), findsOneWidget);

    await tester.tap(find.text(l.addSettingEntry));
    await tester.pumpAndSettle();
    expect(find.text(l.routeAddress), findsOneWidget);
    await tester.tap(find.text(l.disableIcmpForwarding));
    await tester.pumpAndSettle();
    await tester.tapAt(Offset.zero);
    await tester.pumpAndSettle();

    expect(overrides().tunOverrideKeys, {TunOverrideKey.disableIcmpForwarding});
    expect(overrides().tun, defaultProfileTun);
    expect(find.text(l.disableIcmpForwardingDesc), findsOneWidget);

    await tester.tap(find.byType(CommonSwitch));
    await tester.pump();
    expect(overrides().tun.disableIcmpForwarding, isTrue);
  });

  testWidgets('a TUN row wears the glyph its key maps to', (tester) async {
    await pumpView(tester);
    final l = currentAppLocalizations;
    setKeys({TunOverrideKey.strictRoute, TunOverrideKey.routeAddress});
    await tester.pumpAndSettle();

    // The leading icon is the row's first glyph; the trailing ones belong to
    // the value controls.
    GlyphIcon iconOf(String label) => tester.widget<GlyphIcon>(
      find
          .descendant(
            of: find.ancestor(
              of: find.text(label),
              matching: find.byType(ListTile),
            ),
            matching: find.byType(GlyphIcon),
          )
          .first,
    );

    // The strict route wears the lock and the route addresses the locator.
    expect(iconOf(l.strictRoute).glyph, same(AppGlyphs.lock));
    expect(iconOf(l.routeAddress).glyph, same(AppGlyphs.locate));
  });

  testWidgets('offers no quick edit for a part of the TUN section', (
    tester,
  ) async {
    await pumpView(tester);

    expect(find.byTooltip(currentAppLocalizations.quickEdit), findsNothing);
  });

  testWidgets('offers the keys sing-tun reads on Windows', (tester) async {
    await pumpView(tester);
    final l = currentAppLocalizations;

    await tester.tap(find.text(l.addSettingEntry));
    await tester.pumpAndSettle();

    expect(find.text('MTU'), findsOneWidget);
    expect(find.text(l.dnsHijacking), findsOneWidget);
    expect(find.text(l.udpTimeout), findsOneWidget);
    expect(find.text(l.strictRoute), findsOneWidget);
    expect(find.text('GSO'), findsNothing);
    expect(find.text(l.excludeInterface), findsNothing);
    expect(find.text(l.includeUid), findsNothing);
    expect(find.text(l.excludeDstPort), findsNothing);
  });

  testWidgets('a custom profile says its keys win over the app-wide ones', (
    tester,
  ) async {
    await pumpView(tester);

    expect(
      find.text(currentAppLocalizations.profileTunSettingsDesc),
      findsOneWidget,
    );
  });

  testWidgets('a route list validates each entry and writes them as given', (
    tester,
  ) async {
    await pumpView(tester);
    setKeys({TunOverrideKey.routeAddress});
    await tester.pump();
    final l = currentAppLocalizations;
    final ports = find.ancestor(
      of: find.text(l.routeAddress),
      matching: find.byType(ConfigListEditItem),
    );
    final item = tester.widget<ConfigListEditItem>(ports);

    expect(item.itemValidator!('10.0.0.0/8', l), isNull);
    expect(item.itemValidator!('10.0.0.256/8', l), isNotNull);
    expect(item.itemValidator!('https', l), isNotNull);

    item.onChanged(tester.element(ports) as WidgetRef, const [
      '10.0.0.0/8',
      '192.168.0.0/16',
    ]);
    await tester.pump();
    expect(overrides().tun.routeAddress, ['10.0.0.0/8', '192.168.0.0/16']);
    expect(overrides().tun.overrideJson(overrides().tunOverrideKeys), {
      'route-address': ['10.0.0.0/8', '192.168.0.0/16'],
    });
  });
}
