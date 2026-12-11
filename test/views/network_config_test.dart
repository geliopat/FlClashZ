import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/switch.dart';
import 'package:fl_clash/ui/title_badge.dart';
import 'package:fl_clash/views/config/network.dart';
import 'package:fl_clash/views/config/tun.dart';
import 'package:fl_clash/widgets/config_item.dart';
import 'package:fl_clash/widgets/managed_setting.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

class _ToggleCase {
  final String name;
  final Widget widget;
  final bool Function(ProviderContainer container) read;
  final bool initial;

  const _ToggleCase(this.name, this.widget, this.read, {this.initial = false});
}

final _toggleCases = <_ToggleCase>[
  _ToggleCase(
    'VPN',
    const VPNItem(),
    (c) => c.read(vpnSettingProvider).enable,
    initial: true,
  ),
  _ToggleCase(
    'TUN',
    const TUNItem(),
    (c) => c.read(patchClashConfigProvider).tun.enable,
    initial: true,
  ),
  _ToggleCase(
    'allow bypass',
    const AllowBypassItem(),
    (c) => c.read(vpnSettingProvider).allowBypass,
  ),
  _ToggleCase(
    'vpn system proxy',
    const VpnSystemProxyItem(),
    (c) => c.read(vpnSettingProvider).systemProxy,
  ),
  _ToggleCase(
    'system proxy',
    const SystemProxyItem(),
    (c) => c.read(networkSettingProvider).systemProxy,
  ),
  _ToggleCase(
    'ipv6',
    const Ipv6Item(),
    (c) => c.read(vpnSettingProvider).ipv6,
    initial: true,
  ),
  _ToggleCase(
    'auto set system dns',
    const AutoSetSystemDnsItem(),
    (c) => c.read(networkSettingProvider).autoSetSystemDns,
    initial: true,
  ),
  _ToggleCase(
    'dns hijacking',
    const DNSHijackingItem(),
    (c) => c.read(vpnSettingProvider).dnsHijacking,
  ),
  _ToggleCase(
    'bypass private route',
    const BypassPrivateRouteItem(),
    (c) => c.read(networkSettingProvider).bypassPrivateRoute,
    initial: true,
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(TestProfiles.new)],
    );
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = const Size(1200, 1000);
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

  group('toggles write to their own setting', () {
    for (final testCase in _toggleCases) {
      testWidgets('${testCase.name} flips both ways', (tester) async {
        await pumpItem(tester, testCase.widget);

        expect(testCase.read(container), testCase.initial);

        await tester.tap(find.byType(CommonSwitch));
        await tester.pumpAndSettle();
        expect(testCase.read(container), !testCase.initial);

        await tester.tap(find.byType(CommonSwitch));
        await tester.pumpAndSettle();
        expect(testCase.read(container), testCase.initial);
      });
    }
  });

  group('option pickers', () {
    testWidgets('the stack picker writes the chosen tun stack', (tester) async {
      await pumpItem(tester, const TunStackItem());
      final initial = container.read(patchClashConfigProvider).tun.stack;
      final target = TunStack.values.firstWhere((item) => item != initial);

      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(target.name).last);
      await tester.pumpAndSettle();

      expect(container.read(patchClashConfigProvider).tun.stack, target);
    });

    testWidgets('the interface name mode picker writes the chosen mode', (
      tester,
    ) async {
      await pumpItem(tester, const InterfaceNameModeItem());
      final initial = container
          .read(patchClashConfigProvider)
          .interfaceNameMode;
      final target = InterfaceNameMode.values.firstWhere(
        (item) => item != initial,
      );

      await tester.tap(find.byType(ListTile).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(_interfaceNameModeLabel(target)).last);
      await tester.pumpAndSettle();

      expect(
        container.read(patchClashConfigProvider).interfaceNameMode,
        target,
      );
    });
  });

  group('network options items', () {
    List<Type> types({
      required bool isDesktop,
      bool isCustomInterfaceName = true,
    }) {
      return networkOptionsItems(
        isDesktop: isDesktop,
        isMacOS: false,
        isCustomInterfaceName: isCustomInterfaceName,
      ).map((item) => item.runtimeType).toList();
    }

    test('interface name rows appear only on desktop', () {
      final desktopTypes = types(isDesktop: true);
      expect(desktopTypes, contains(InterfaceNameModeItem));
      expect(desktopTypes, contains(InterfaceNameItem));

      final androidTypes = types(isDesktop: false);
      expect(androidTypes, isNot(contains(InterfaceNameModeItem)));
      expect(androidTypes, isNot(contains(InterfaceNameItem)));
    });

    test('the interface name row is listed only for the custom mode', () {
      expect(
        types(isDesktop: true, isCustomInterfaceName: false),
        isNot(contains(InterfaceNameItem)),
      );
    });
  });

  group('tun settings', () {
    List<Widget> items({bool isMipsStack = true}) =>
        tunItems(isMipsStack: isMipsStack);

    test('Android sets the routes its VPN service starts with', () {
      final types = items().map((item) => item.runtimeType);
      expect(types, contains(BypassPrivateRouteItem));
      expect(types, contains(RouteAddressItem));
      expect(items(), hasLength(5));
      expect(items(isMipsStack: false), hasLength(4));
    });

    Widget desktopSection({bool isWindows = false}) =>
        TunSection(isDesktop: true, isLinux: false, isWindows: isWindows);

    void setOverrideKeys(Set<TunOverrideKey> keys) {
      container
          .read(patchClashConfigProvider.notifier)
          .update((state) => state.copyWith(tunOverrideKeys: keys));
    }

    testWidgets('desktop adds an override from the last row of the section', (
      tester,
    ) async {
      await pumpItem(tester, desktopSection());
      final l = currentAppLocalizations;
      expect(find.text(l.bypassPrivateRoute), findsOneWidget);
      expect(find.text('MTU'), findsNothing);
      expect(find.textContaining(l.tunOverrideDesc), findsOneWidget);

      await tester.tap(find.text(l.addOverrideEntry));
      await tester.pumpAndSettle();
      expect(find.text(l.strictRoute), findsNothing);
      await tester.tap(find.text('MTU'));
      await tester.pumpAndSettle();
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      final config = container.read(patchClashConfigProvider);
      expect(config.tunOverrideKeys, {TunOverrideKey.mtu});
      expect(config.tunOverride.mtu, defaultTunMtu);
      expect(find.text('MTU'), findsOneWidget);
    });

    testWidgets('Windows keeps protected auto-route, editable interception and an editable first-class DNS mode', (tester) async {
      container.read(profilesProvider.notifier).put(const Profile(
        id: 1, type: ProfileType.custom, autoUpdateDuration: Duration.zero,
      ));
      final active = container.listen(currentProfileIdProvider, (_, _) {});
      addTearDown(active.close);
      container.read(currentProfileIdProvider.notifier).value = 1;
      await pumpItem(tester, desktopSection(isWindows: true));
      // The DNS mode row is a first-class setting: it carries the plain-language
      // name and the application default while no subscription names the key,
      // and it is no longer a locked "managed by the application" stub.
      expect(find.text(currentAppLocalizations.dnsMode), findsOneWidget);
      // The free row is the options dropdown, so the application default shows
      // as its value button rather than a read-out.
      expect(find.text('hijack'), findsAtLeastNWidgets(1));
      expect(
        find.ancestor(
          of: find.text(currentAppLocalizations.dnsMode),
          matching: find.byType(TitleBadge),
        ),
        findsNothing,
      );
      // Tapping the free row opens the dropdown with the three values the
      // pinned core accepts, the same control every other options row carries.
      await tester.tap(find.text(currentAppLocalizations.dnsMode));
      await tester.pumpAndSettle();
      for (final mode in ['disabled', 'native', 'hijack']) {
        expect(find.text(mode), findsAtLeastNWidgets(1));
      }
      await tester.tap(find.text('native').last);
      await tester.pumpAndSettle();
      // The choice is stored in the profile's additional settings.
      expect(
        decodeAdditionalSettings(
          container.read(profilesProvider).getProfile(1)!.overrides.additionalSettingsYaml,
        ),
        {'tun.dns-mode': 'native'},
      );
      final autoRoute = find.byKey(const ValueKey('protected-auto-route'));
      final toggle = tester.widget<CommonSwitch>(find.descendant(
        of: autoRoute, matching: find.byType(CommonSwitch),
      ));
      expect(toggle.value, isTrue);
      expect(toggle.onChanged, isNull);
      expect(toggle.readOnlyState, isTrue);
      // The protected rows read with the plain-language name of the key,
      // never the raw YAML key, and their descriptions live in the footer.
      expect(find.text('Automatic routing'), findsOneWidget);
      expect(find.text('Outbound interface auto-detection'), findsOneWidget);
      expect(find.text('auto-route'), findsNothing);
      expect(find.text('auto-detect-interface'), findsNothing);
      expect(
        find.textContaining('Automatic routing: the core routes all traffic'),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'Outbound interface auto-detection: the core picks the outbound',
        ),
        findsOneWidget,
      );
      expect(find.text(currentAppLocalizations.dnsHijacking), findsOneWidget);
      expect(find.text('any:53'), findsOneWidget);
      final hijack = find.byKey(const ValueKey('default-dns-hijack'));
      final hijackTitle = find.descendant(
        of: hijack,
        matching: find.byType(TitleBadge),
      );
      expect(tester.widget<TitleBadge>(hijackTitle).badge, isA<SettingLock>());
      expect(container.read(patchClashConfigProvider).tunOverrideKeys, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'Windows dns-hijack writes a local override beside the first-class DNS mode row',
      (tester) async {
        late WidgetRef activeRef;
        container.read(profilesProvider.notifier).put(const Profile(
          id: 1, type: ProfileType.custom, autoUpdateDuration: Duration.zero,
        ));
        final active = container.listen(currentProfileIdProvider, (_, _) {});
        addTearDown(active.close);
        container.read(currentProfileIdProvider.notifier).value = 1;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(
              child: Consumer(
                builder: (context, ref, _) {
                  activeRef = ref;
                  return Scaffold(
                    body: ListView(
                      children: [desktopSection(isWindows: true)],
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final hijack = find.byKey(const ValueKey('default-dns-hijack'));
        final itemFinder = find.descendant(
          of: hijack,
          matching: find.byType(ConfigListEditItem),
        );
        final item = tester.widget<ConfigListEditItem>(itemFinder);
        item.onChanged(activeRef, const ['127.0.0.1:53']);
        await tester.pump();

        final state = container.read(patchClashConfigProvider);
        expect(state.tunOverrideKeys, contains(TunOverrideKey.dnsHijack));
        expect(state.tunOverride.dnsHijack, ['127.0.0.1:53']);

        // The DNS mode row sits beside it as an editable first-class setting,
        // not a protected stub: plain-language name, application default and no
        // lock badge while the subscription says nothing about the key.
        expect(find.text(currentAppLocalizations.dnsMode), findsOneWidget);
        expect(
          find.ancestor(
            of: find.text(currentAppLocalizations.dnsMode),
            matching: find.byType(TitleBadge),
          ),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('the existing TUN picker includes profile-scoped additional fields', (tester) async {
      container.read(profilesProvider.notifier).put(const Profile(
        id: 1, type: ProfileType.custom, autoUpdateDuration: Duration.zero,
      ));
      // Keep the auto-disposed current-profile provider alive before mounting.
      final active = container.listen(currentProfileIdProvider, (_, _) {});
      addTearDown(active.close);
      container.read(currentProfileIdProvider.notifier).value = 1;
      await pumpItem(tester, desktopSection(isWindows: true));
      expect(find.byKey(const ValueKey('additional-tun-settings')), findsNothing);
      await tester.tap(find.text(currentAppLocalizations.addOverrideEntry));
      await tester.pumpAndSettle();
      expect(find.text('MTU'), findsOneWidget);
      // The picker names the field in plain language.
      expect(find.text('Endpoint-independent NAT'), findsOneWidget);
      await tester.tap(find.text('Endpoint-independent NAT'));
      await tester.pumpAndSettle();
      final saved = container.read(profilesProvider).getProfile(1)!;
      expect(decodeAdditionalSettings(saved.overrides.additionalSettingsYaml),
          {'tun.endpoint-independent-nat': false});
      expect(container.read(patchClashConfigProvider).tunOverrideKeys, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a subscription dns-mode owns the row and can be taken over to another core variant', (tester) async {
      container.read(profilesProvider.notifier).put(const Profile(
        id: 1, type: ProfileType.custom, autoUpdateDuration: Duration.zero,
      ));
      final active = container.listen(currentProfileIdProvider, (_, _) {});
      addTearDown(active.close);
      container.read(currentProfileIdProvider.notifier).value = 1;
      container.read(yamlSectionSourcesProvider.notifier).set(
        yamlSectionSourcesOf(1, {
          'tun': {'dns-mode': 'native', 'dns-hijack': ['192.0.2.1:53'], 'auto-route': true},
        }),
      );
      await pumpItem(tester, desktopSection(isWindows: true));

      // The application only speaks for an unstated key, so its protected row
      // must be gone while the subscription value is displayed instead.
      expect(find.byKey(const ValueKey('protected-dns-mode')), findsNothing);
      // The additional row carries a plain-language name, not the core path.
      expect(find.text(currentAppLocalizations.dnsMode), findsOneWidget);
      // SettingValue paints its label twice, in a Text and in the tooltip message,
      // so the inherited value is checked inside that widget rather than globally.
      expect(
        find.descendant(of: find.byType(SettingValue), matching: find.text('native')),
        findsAtLeastNWidgets(1),
      );
      final locked = find.ancestor(
        of: find.text(currentAppLocalizations.dnsMode),
        matching: find.byType(TitleBadge),
      ).first;
      expect(tester.widget<TitleBadge>(locked).badge, isA<SettingLock>());
      expect(
        decodeAdditionalSettings(
          container.read(profilesProvider).getProfile(1)!.overrides.additionalSettingsYaml,
        ),
        isEmpty,
      );

      await tester.tap(find.text(currentAppLocalizations.dnsMode));
      await tester.pumpAndSettle();
      await tester.tap(find.text(currentAppLocalizations.takeOver));
      await tester.pumpAndSettle();
      // The takeover claims the subscription's mode as the profile's own value;
      // the row becomes the dropdown instead of opening a dialog.
      expect(find.byType(SimpleDialog), findsNothing);
      expect(
        decodeAdditionalSettings(
          container.read(profilesProvider).getProfile(1)!.overrides.additionalSettingsYaml,
        ),
        {'tun.dns-mode': 'native'},
      );
      // Refine the choice through the dropdown to another core variant.
      await tester.tap(find.text(currentAppLocalizations.dnsMode));
      await tester.pumpAndSettle();
      await tester.tap(find.text('hijack').last);
      await tester.pumpAndSettle();

      expect(
        decodeAdditionalSettings(
          container.read(profilesProvider).getProfile(1)!.overrides.additionalSettingsYaml,
        ),
        {'tun.dns-mode': 'hijack'},
      );
      expect(container.read(patchClashConfigProvider).tunOverrideKeys, isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a listed override leaves the section with its button', (
      tester,
    ) async {
      setOverrideKeys({TunOverrideKey.strictRoute});
      await pumpItem(tester, desktopSection(isWindows: true));
      final l = currentAppLocalizations;
      expect(find.text(l.strictRoute), findsOneWidget);
      expect(find.textContaining('\n${l.strictRouteDesc}'), findsOneWidget);

      await tester.tap(find.byTooltip(l.remove));
      await tester.pumpAndSettle();

      expect(container.read(patchClashConfigProvider).tunOverrideKeys, isEmpty);
      expect(find.text(l.strictRoute), findsNothing);
    });

    testWidgets('the add row leaves once every offered key is listed', (
      tester,
    ) async {
      setOverrideKeys(
        appTunOverrideSpec(isLinux: false, isWindows: false).values.toSet(),
      );
      await pumpItem(tester, desktopSection());

      expect(find.text(currentAppLocalizations.addOverrideEntry), findsNothing);
    });

    testWidgets('a number shows the core default and resets to it', (
      tester,
    ) async {
      await pumpItem(tester, items().first);
      final l = currentAppLocalizations;
      expect(find.text('9000'), findsOneWidget);

      await tester.tap(find.text('MTU'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '1400');
      await tester.tap(find.text(l.submit));
      await tester.pumpAndSettle();
      expect(container.read(patchClashConfigProvider).tun.mtu, 1400);

      await tester.tap(find.text('MTU'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.reset));
      await tester.pumpAndSettle();
      expect(container.read(patchClashConfigProvider).tun.mtu, 9000);
    });

    test('keep-alive rows stay off Android and the mark is Linux only', () {
      expect(outboundItems(isDesktop: false, isLinux: false), isEmpty);
      expect(outboundItems(isDesktop: true, isLinux: false), hasLength(3));
      expect(outboundItems(isDesktop: true, isLinux: true), hasLength(4));
    });
  });
}

String _interfaceNameModeLabel(InterfaceNameMode mode) {
  return switch (mode) {
    InterfaceNameMode.clear => 'Clear',
    InterfaceNameMode.follow => 'Follow config',
    InterfaceNameMode.custom => 'Custom',
  };
}
