import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/icons/glyph_icon.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:fl_clash/views/dashboard/widgets/card.dart';
import 'package:fl_clash/views/dashboard/widgets/proxy_groups.dart';
import 'package:fl_clash/views/dashboard/widgets/server_location.dart';
import 'package:fl_clash/views/proxies/proxies.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_profiles.dart';

const _testUrl = 'https://test.example/generate_204';

Group _group(String name, List<String> proxies, {String? now}) => Group(
  type: GroupType.Selector,
  name: name,
  hidden: false,
  now: now,
  testUrl: _testUrl,
  all: [for (final proxy in proxies) Proxy(name: proxy, type: 'ss')],
);

class _RecordingProxiesAction extends ProxiesAction {
  final delayRequests = <({String groupName, String? testUrl})>[];

  @override
  void build() {}

  @override
  Future<void> proxyDelayTest(Proxy proxy, [String? testUrl]) async {
    delayRequests.add((groupName: proxy.name, testUrl: testUrl));
  }
}

class _CompactIps extends OutboundIpProbe {
  final watched = <String>{};
  final requests = <String>[];

  @override
  RoutedProbeState<String, IpInfo> build() => const RoutedProbeState({
    'Node': ProbeEntry(phase: ProbePhase.fresh,
      value: IpInfo(ip: '203.0.113.9', countryCode: 'GB')),
    // A balancer's probe key is its own group name; the answer stands in for
    // whichever member the balancer currently routes through.
    'Pool': ProbeEntry(phase: ProbePhase.fresh,
      value: IpInfo(ip: '198.51.100.7', countryCode: 'DE')),
  });

  @override
  void watch(String target) {
    watched.add(target);
    requests.add(target);
  }

  @override
  void unwatch(String target) => watched.remove(target);
}

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(
          () => TestProfiles([
            const Profile(
              id: 1,
              label: 'P1',
              autoUpdateDuration: Duration.zero,
            ),
          ]),
        ),
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
        outboundIpProbeProvider.overrideWith(_CompactIps.new),
        proxiesActionProvider.overrideWith(_RecordingProxiesAction.new),
      ],
    );
    globalState.container = container;
    container.listen(groupsProvider, (_, _) {});
    container.read(currentProfileIdProvider.notifier).value = 1;
    container.listen(proxiesStyleSettingProvider, (_, _) {});
    container
        .read(proxiesStyleSettingProvider.notifier)
        .update((state) => state.copyWith(type: ProxiesType.tab));
  });

  tearDown(() => container.dispose());

  Future<void> pumpCard(
    WidgetTester tester, {
    DashboardDensity density = DashboardDensity.standard,
    Size size = const Size(1200, 1000),
    double? width,
    double height = 420,
    double textScale = 1,
    bool active = true,
    ThemeData? theme,
    Widget card = const ProxyGroupsCard(),
  }) async {
    container.read(viewSizeProvider.notifier).value = size;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final desktop = density.isDesktop;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          theme: theme,
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width ?? (desktop ? 480 : 360),
                height: desktop ? height : null,
                child: DashboardDensityScope(
                  density: density,
                  scale: textScale,
                  child: PageActivityScope(isActive: active, child: card),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  Finder name(String text) => find.text(text, findRichText: true);

  Finder inSheet(Finder finder) =>
      find.descendant(of: find.byType(ProxiesView), matching: finder);

  testWidgets('compact groups show nested leaf, DIRECT and balancer keys without stale IP', (tester) async {
    container.read(appSettingProvider.notifier).update(
      (state) => state.copyWith(hideIp: true),
    );
    container.read(groupsProvider.notifier).value = [
      _group('Root', ['Nested'], now: 'Nested'),
      _group('Nested', ['Node'], now: 'Node'),
      _group('Local', ['DIRECT'], now: 'DIRECT'),
      const Group(name: 'Pool', type: GroupType.LoadBalance,
        hidden: false, now: 'Never a fixed leaf', testUrl: _testUrl,
        all: [Proxy(name: 'Never a fixed leaf', type: 'ss')]),
      _group('CycleA', ['CycleB'], now: 'CycleB'),
      _group('CycleB', ['CycleA'], now: 'CycleA'),
    ];
    container.read(delayDataSourceProvider.notifier).value = {
      _testUrl: {'Node': 48, 'DIRECT': 12, 'Pool': 87, 'Never a fixed leaf': 1},
    };
    await pumpCard(tester, density: DashboardDensity.mobile, width: 310,
      card: const CompactServerGroupsCard());
    expect(name('Node'), findsNWidgets(2));
    expect(name('DIRECT'), findsOneWidget);
    expect(name('Pool'), findsNWidgets(2));
    expect(name('Never a fixed leaf'), findsNothing);
    expect(find.text('48 ms'), findsNWidgets(2));
    expect(find.text('12 ms'), findsOneWidget);
    expect(find.text('87 ms'), findsOneWidget);
    expect(find.text('1 ms'), findsNothing);
    // No placeholder dashes anywhere: groups without a delay and rows
    // without a resolved node simply leave their spot empty.
    expect(find.text('—'), findsNothing);
    expect(tester.takeException(), isNull);
    container.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    await tester.pump();
    expect(name('Node'), findsNothing);
    expect(find.text('87 ms'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact group flags come from the selected outbound metadata', (tester) async {
    container.read(groupsProvider.notifier).value = [
      Group(
        type: GroupType.Selector,
        name: 'Auto',
        hidden: false,
        now: 'HK-01',
        testUrl: _testUrl,
        all: [Proxy(name: 'HK-01', type: 'ss', serverDescription: '🇭🇰 Hong Kong')],
      ),
    ];
    await pumpCard(tester, density: DashboardDensity.mobile,
      card: const CompactServerGroupsCard());

    final flags = tester.widgetList<CountryFlag>(find.byType(CountryFlag)).toList();
    expect(flags, hasLength(1));
    expect(flags.single.countryCode, 'HK');
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact group flag takes the exit IP country first, the name second, and answers balancers too', (tester) async {
    // A live, visible, unhidden row is what lets the looked-up country paint;
    // runTimeProvider drives isStartProvider, the card's `running` gate.
    container.listen(runTimeProvider, (_, _) {});
    container.read(runTimeProvider.notifier).value = 1;
    container.read(appSettingProvider.notifier).update(
      (state) => state.copyWith(hideIp: false, localProviderMode: true),
    );
    container.read(groupsProvider.notifier).value = [
      // _CompactIps answers 'Node' with GB, so the country must come from the
      // lookup even though the proxy's own description says Japan.
      Group(
        type: GroupType.Selector,
        name: 'IPWins',
        hidden: false,
        now: 'Node',
        testUrl: _testUrl,
        all: [Proxy(name: 'Node', type: 'ss', serverDescription: '🇯🇵 Tokyo')],
      ),
      // Nothing answers 'Lonely', so the name's flag carries this row.
      Group(
        type: GroupType.Selector,
        name: 'NameFallback',
        hidden: false,
        now: 'Lonely',
        testUrl: _testUrl,
        all: [Proxy(name: 'Lonely', type: 'ss', serverDescription: '🇫🇷 Paris')],
      ),
      // A balancer probes under its own group name, so the lookup answers
      // with the exit country of whichever member it routes through now.
      const Group(name: 'Pool', type: GroupType.LoadBalance,
        hidden: false, now: 'Never a fixed leaf', testUrl: _testUrl,
        all: [Proxy(name: 'Never a fixed leaf', type: 'ss')]),
    ];
    await pumpCard(tester, density: DashboardDensity.mobile,
      card: const CompactServerGroupsCard());

    final flags = tester.widgetList<CountryFlag>(find.byType(CountryFlag)).toList();
    // All three rows carry a flag now: the two fixed groups and the balancer,
    // whose probe key is its own group name.
    expect(flags, hasLength(3));
    final countries = flags.map((flag) => flag.countryCode).toSet();
    // The looked-up country wins over the name's flag...
    expect(countries, contains('GB'));
    expect(countries, isNot(contains('JP')));
    // ...and the name's flag carries the row when the lookup has no answer.
    expect(countries, contains('FR'));
    // The balancer answers with the exit IP country of its current member.
    expect(countries, contains('DE'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact group actions keep Stable 1.2.1 button appearance', (tester) async {
    container.read(groupsProvider.notifier).value = [
      _group('Auto', ['HK-01'], now: 'HK-01'),
    ];
    // The delay read-out only exists once a delay is known, so the fixture
    // supplies one for the appearance check.
    container.read(delayDataSourceProvider.notifier).value = {
      _testUrl: {'HK-01': 48},
    };
    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'micaAlt', 'opacity': .35},
    });
    await pumpCard(
      tester,
      density: DashboardDensity.mobile,
      card: const CompactServerGroupsCard(),
      theme: ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
    );

    for (final key in [
      const ValueKey('compact-group-select-Auto'),
      const ValueKey('compact-group-delay-Auto'),
    ]) {
      final action = find.byKey(key);
      expect(action, findsOneWidget);
      final actionSurface = find.ancestor(
        of: action,
        matching: find.byType(ButtonMaterialSurface),
      );
      expect(actionSurface, findsOneWidget);
      expect(
        find.descendant(
          of: actionSurface,
          matching: find.byType(LocalMaterialPane),
        ),
        findsNothing,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact rows preserve group picking and manual delay testing', (tester) async {
    container.read(groupsProvider.notifier).value = [
      _group('Auto', ['HK-01'], now: 'HK-01'),
      _group('Media', ['JP-01'], now: 'JP-01'),
    ];
    container.read(delayDataSourceProvider.notifier).value = {
      _testUrl: {'HK-01': 48, 'JP-01': 92},
    };
    await pumpCard(tester, density: DashboardDensity.mobile,
      card: const CompactServerGroupsCard());

    await tester.tap(name('Media'));
    await tester.pumpAndSettle();
    expect(container.read(currentProfileProvider)!.currentGroupName, 'Media');
    expect(find.byType(ProxiesView), findsOneWidget);
    Navigator.of(tester.element(find.byType(ProxiesView))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('92 ms'));
    final action = container.read(proxiesActionProvider.notifier)
        as _RecordingProxiesAction;
    expect(action.delayRequests, [
      (groupName: 'Media', testUrl: _testUrl),
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact groups hide the IP text but keep following it for the flag', (tester) async {
    const longLabel = 'Очень длинное название группы для проверки переноса строк и масштаба';
    container.listen(runTimeProvider, (_, _) {});
    container.read(runTimeProvider.notifier).value = 1;
    container.read(groupsProvider.notifier).value = [
      _group(longLabel, ['Node'], now: 'Node'),
    ];
    void hide(bool value) => container.read(appSettingProvider.notifier)
      .update((state) => state.copyWith(
        hideIp: value,
        localProviderMode: true,
      ));
    hide(true);
    await pumpCard(tester, density: DashboardDensity.mobile, width: 360,
      textScale: 1.5, card: const CompactServerGroupsCard());
    final ips = container.read(outboundIpProbeProvider.notifier) as _CompactIps;
    expect(name(longLabel), findsOneWidget);
    expect(find.text('203.0.113.9'), findsNothing);
    // The probe still runs so the flag can paint its country...
    expect(ips.watched, {'Node'});
    hide(false);
    await tester.pump();
    await tester.pump();
    expect(find.text('203.0.113.9'), findsOneWidget);
    hide(true);
    await tester.pump();
    // ...while the text alone disappears with the setting and the
    // subscription survives it.
    expect(find.text('203.0.113.9'), findsNothing);
    expect(ips.watched, {'Node'});
    expect(ips.requests, ['Node']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('simple mode keeps the flag on the looked-up country with the IP hidden', (tester) async {
    container.listen(runTimeProvider, (_, _) {});
    container.read(runTimeProvider.notifier).value = 1;
    // Simple mode is provider mode off; the exit address stays hidden with
    // it and only the flag should survive.
    container.read(appSettingProvider.notifier).update(
      (state) => state.copyWith(localProviderMode: false),
    );
    container.read(groupsProvider.notifier).value = [
      Group(
        type: GroupType.Selector,
        name: 'Simple',
        hidden: false,
        now: 'Node',
        testUrl: _testUrl,
        all: [Proxy(name: 'Node', type: 'ss', serverDescription: '🇯 Tokyo')],
      ),
    ];
    await pumpCard(tester, density: DashboardDensity.mobile,
      card: const CompactServerGroupsCard());

    // The lookup answers 'Node' with GB even though the name says Japan...
    final flags = tester
        .widgetList<CountryFlag>(find.byType(CountryFlag))
        .toList();
    expect(flags.single.countryCode, 'GB');
    // ...and the hidden address text stays off the row.
    expect(find.text('203.0.113.9'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the compact group IP sits directly under the delay read-out', (tester) async {
    container.listen(runTimeProvider, (_, _) {});
    container.read(runTimeProvider.notifier).value = 1;
    container.read(appSettingProvider.notifier).update(
      (state) => state.copyWith(hideIp: false, localProviderMode: true),
    );
    container.read(groupsProvider.notifier).value = [
      _group('Media', ['Node'], now: 'Node'),
    ];
    container.read(delayDataSourceProvider.notifier).value = {
      _testUrl: {'Node': 58},
    };
    await pumpCard(tester, density: DashboardDensity.mobile, width: 360,
      card: const CompactServerGroupsCard());

    final ip = find.text('203.0.113.9');
    expect(ip, findsOneWidget);
    final ipRect = tester.getRect(ip);
    final pingRect = tester.getRect(find.text('58 ms'));
    final groupRect = tester.getRect(name('Media'));
    // The IP rides the right column directly under the delay value, its
    // right edge aligned with it - no third text row of the group.
    expect(ipRect.top, greaterThanOrEqualTo(pingRect.bottom));
    expect(ipRect.right, closeTo(pingRect.right, 2));
    expect(ipRect.top, greaterThan(groupRect.top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('compact group IP subscriptions stop on a hidden page and resume on return', (tester) async {
    container.listen(runTimeProvider, (_, _) {});
    container.read(runTimeProvider.notifier).value = 1;
    container.read(appSettingProvider.notifier).update(
      (state) => state.copyWith(hideIp: false, localProviderMode: true),
    );
    container.read(groupsProvider.notifier).value = [
      _group('Root', ['Node'], now: 'Node'),
    ];
    Future<void> show(bool active) => pumpCard(tester,
      density: DashboardDensity.mobile, active: active,
      card: const CompactServerGroupsCard());
    await show(true);
    final ips = container.read(outboundIpProbeProvider.notifier) as _CompactIps;
    expect(ips.watched, {'Node'});
    expect(find.text('203.0.113.9'), findsOneWidget);
    await show(false);
    expect(ips.watched, isEmpty);
    expect(find.text('203.0.113.9'), findsNothing);
    await show(true);
    expect(ips.watched, {'Node'});
    expect(ips.requests, ['Node', 'Node']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without groups both cards say why', (tester) async {
    await pumpCard(tester);
    expect(find.text('No Proxy group yet'), findsOneWidget);

    await pumpCard(tester, density: DashboardDensity.mobile);
    expect(find.text('No Proxy group yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the desktop summary says why in the main group\'s place', (
    tester,
  ) async {
    container.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    await pumpCard(tester, height: 120, card: const ProxyGroupsSummaryCard());

    expect(find.text('Core is not running'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the desktop summary counts the groups instead of showing the '
      'main one', (tester) async {
    container.read(groupsProvider.notifier).value = [
      _group('Auto', ['HK-01', 'SG-01'], now: 'HK-01'),
      _group('Media', ['JP-01'], now: 'JP-01'),
    ];
    await pumpCard(
      tester,
      density: DashboardDensity.compact,
      height: 112,
      card: const ProxyGroupsSummaryCard(),
    );

    expect(find.text('2 groups', findRichText: true), findsOneWidget);
    expect(name('HK-01'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Proxy group'));
    await tester.pumpAndSettle();
    expect(inSheet(name('SG-01')), findsOneWidget);
  });

  testWidgets('the phone card counts the groups as the desktop summary does', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = [
      _group('Auto', ['HK-01'], now: 'HK-01'),
      _group('Media', ['JP-01'], now: 'JP-01'),
    ];
    await pumpCard(
      tester,
      density: DashboardDensity.mobile,
      card: const ProxyGroupsSummaryCard(),
    );

    expect(find.text('2 groups', findRichText: true), findsOneWidget);
    expect(name('Auto'), findsNothing);
    expect(name('HK-01'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byType(ProxyGroupsSummaryCard));
    await tester.pumpAndSettle();
    expect(inSheet(name('HK-01')), findsOneWidget);
  });

  testWidgets('a stopped Core is named instead of an empty list', (
    tester,
  ) async {
    container.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    await pumpCard(tester);

    expect(find.text('Core is not running'), findsOneWidget);
  });

  testWidgets('the desktop card counts the groups in a chip by its title and '
      'lists each as a tile', (tester) async {
    container.read(groupsProvider.notifier).value = [
      for (var index = 0; index < 6; index++)
        _group('G$index', ['N$index'], now: 'N$index'),
    ];
    await pumpCard(tester);

    final count = find.descendant(
      of: find.byTooltip('6 groups'),
      matching: find.widgetWithText(DashboardChip, '6'),
    );
    expect(count, findsOneWidget);
    final title = tester.getRect(find.text('Proxy group'));
    expect(tester.getCenter(count).dy, moreOrLessEquals(title.center.dy));
    expect(tester.getRect(count).left, moreOrLessEquals(title.right + 8));
    for (var index = 0; index < 6; index++) {
      expect(name('G$index'), findsWidgets);
      expect(name('N$index'), findsOneWidget);
    }
    expect(find.text('+2'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('both cards draw icons whatever style the proxies page uses', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = [
      _group('G0', ['N0'], now: 'N0'),
      _group('G1', ['N1'], now: 'N1'),
    ];
    final inTiles = find.descendant(
      of: find.byType(DashboardBlock),
      matching: find.byType(GroupMonogram),
    );

    for (final style in ProxiesIconStyle.values) {
      container.read(proxiesStyleSettingProvider.notifier).value = container
          .read(proxiesStyleSettingProvider)
          .copyWith(iconStyle: style);

      await pumpCard(tester, height: 200);
      expect(inTiles, findsNWidgets(2), reason: style.name);

      await pumpCard(tester, density: DashboardDensity.mobile);
      expect(find.byType(GroupMonogram), findsNWidgets(2), reason: style.name);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a narrow card lists its tiles in one column', (tester) async {
    container.read(groupsProvider.notifier).value = [
      _group('G0', ['N0'], now: 'N0'),
      _group('G1', ['N1'], now: 'N1'),
    ];
    await pumpCard(tester);
    expect(tester.getTopLeft(name('N1')).dy, tester.getTopLeft(name('N0')).dy);

    await pumpCard(tester, width: 340);
    expect(tester.getTopLeft(name('N1')).dx, tester.getTopLeft(name('N0')).dx);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a timed out selection is counted in the header, not on its '
      'tile', (tester) async {
    container.read(groupsProvider.notifier).value = [
      _group('Auto', ['HK-01'], now: 'HK-01'),
      _group('Media', ['JP-01'], now: 'JP-01'),
    ];
    container.read(delayDataSourceProvider.notifier).value = {
      _testUrl: {'HK-01': 48, 'JP-01': -1},
    };
    await pumpCard(tester);

    expect(find.text('48 ms'), findsNothing);
    expect(find.text('1 timed out'), findsOneWidget);
  });

  testWidgets('a tile opens the sheet on its group', (tester) async {
    container.read(groupsProvider.notifier).value = [
      _group('Auto', ['HK-01']),
      _group('Media', ['JP-01', 'US-01'], now: 'JP-01'),
    ];
    await pumpCard(tester);

    await tester.tap(name('Media').first);
    await tester.pumpAndSettle();

    expect(inSheet(name('JP-01')), findsOneWidget);
    expect(inSheet(name('US-01')), findsOneWidget);
    expect(inSheet(name('HK-01')), findsNothing);
    expect(container.read(currentProfileProvider)!.currentGroupName, 'Media');
  });

  testWidgets('the sheet switches groups and picks a proxy', (tester) async {
    container.read(groupsProvider.notifier).value = [
      _group('Auto', ['HK-01', 'SG-01'], now: 'HK-01'),
      _group('Media', ['JP-01', 'US-01'], now: 'JP-01'),
    ];
    await pumpCard(tester, density: DashboardDensity.mobile);

    await tester.tap(find.byType(ProxyGroupsSummaryCard));
    await tester.pumpAndSettle();
    expect(inSheet(name('HK-01')), findsOneWidget);

    await tester.tap(inSheet(name('Media')).first);
    await tester.pumpAndSettle();
    expect(inSheet(name('HK-01')), findsNothing);

    await tester.tap(inSheet(name('US-01')));
    await tester.pump();

    expect(container.read(currentProfileProvider)!.selectedMap, {
      'Media': 'US-01',
    });
    debouncer.cancel((FunctionTag.changeProxy, 1, 'Media'));
  });

  testWidgets('the sheet searches apart from the proxies page', (tester) async {
    container.read(groupsProvider.notifier).value = [
      _group('Auto', ['HK-01', 'SG-01']),
    ];
    final query = queryProvider(QueryTag.proxies);
    container.listen(query, (_, _) {});
    container.read(query.notifier).value = 'HK';
    await pumpCard(tester);

    await tester.tap(name('Auto').first);
    await tester.pumpAndSettle();
    expect(inSheet(name('SG-01')), findsOneWidget);

    container.read(query.notifier).value = 'SG';
    Navigator.of(tester.element(find.byType(ProxiesView))).pop();
    await tester.pumpAndSettle();

    expect(find.byType(ProxiesView), findsNothing);
    expect(container.read(query), 'HK');
  });

  for (final (type, desktop, searching, mobile) in [
    (ProxiesType.list, ['Close', 'Search'], ['Cancel'], ['Close']),
    (
      ProxiesType.tab,
      ['Search', 'Delay test', 'Close'],
      ['Delay test', 'Cancel'],
      ['Close', 'Delay test'],
    ),
  ]) {
    testWidgets('the sheet bar of the ${type.name} layout keeps search and '
        'the delay test beside close', (tester) async {
      container
          .read(proxiesStyleSettingProvider.notifier)
          .update((state) => state.copyWith(type: type));
      container.read(groupsProvider.notifier).value = [
        _group('Auto', ['HK-01', 'SG-01']),
      ];
      Iterable<String?> barButtons() => tester
          .widgetList<AppBarActionButton>(
            inSheet(find.byType(AppBarActionButton).hitTestable()),
          )
          .map((button) => button.data.tooltip);

      await pumpCard(tester);
      await tester.tap(name('Auto').first);
      await tester.pumpAndSettle();
      expect(barButtons(), unorderedEquals(desktop));
      await tester.tap(inSheet(find.byTooltip('Search')));
      await tester.pumpAndSettle();
      expect(barButtons(), unorderedEquals(searching));
      await tester.tap(inSheet(find.byTooltip('Cancel')));
      await tester.pumpAndSettle();

      Navigator.of(tester.element(find.byType(ProxiesView))).pop();
      await tester.pumpAndSettle();
      await pumpCard(
        tester,
        density: DashboardDensity.mobile,
        size: const Size(400, 860),
      );
      await tester.tap(find.byType(ProxyGroupsSummaryCard));
      await tester.pumpAndSettle();
      expect(barButtons(), mobile);
      expect(inSheet(find.byType(SearchField)), findsOneWidget);
    });
  }

  testWidgets('the list in a bottom sheet starts below the sheet bar', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = [
      _group('Auto', ['HK-01']),
      _group('Media', ['JP-01']),
    ];
    container.listen(proxiesStyleSettingProvider, (_, _) {});
    container
        .read(proxiesStyleSettingProvider.notifier)
        .update((state) => state.copyWith(type: ProxiesType.list));
    await pumpCard(
      tester,
      density: DashboardDensity.mobile,
      size: const Size(400, 860),
    );
    await tester.tap(find.byType(ProxyGroupsSummaryCard));
    await tester.pumpAndSettle();

    final barBottom = tester.getRect(inSheet(find.byType(AppBar))).bottom;
    expect(
      tester.getRect(inSheet(name('Auto'))).top,
      greaterThanOrEqualTo(barBottom),
    );
  });

  testWidgets('long names never overflow a tile', (tester) async {
    container.read(groupsProvider.notifier).value = [
      _group('Streaming-Services-Regional-Unlock-Fallback', [
        'VPS-HongKong-Premium-Dedicated-Line-01-Backup-Route',
      ], now: 'VPS-HongKong-Premium-Dedicated-Line-01-Backup-Route'),
    ];
    await pumpCard(tester);
    expect(tester.takeException(), isNull);

    await pumpCard(tester, density: DashboardDensity.mobile);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the layers badge glyph keeps AA on the tone it is drawn on', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = const [];
    await pumpCard(tester);

    final badge = tester.widget<ShapeBadge>(find.byType(ShapeBadge).first);
    final glyph = tester.widget<GlyphIcon>(
      find
          .descendant(
            of: find.byType(ShapeBadge),
            matching: find.byType(GlyphIcon),
          )
          .first,
    );
    // Both colours come from the widget tree: the glyph is painted on the block
    // tone, not on the card surface, so that pairing has to clear WCAG AA.
    expect(
      foregroundContrast(glyph.color!, badge.color),
      greaterThanOrEqualTo(4.5),
      reason: 'the empty-state badge glyph must stay legible on its tone fill',
    );
    // A badge is drawn inside a row, so it carries the chip surface rather than
    // the surface the rows of this card share.
    final surface = tester.element(find.byType(ShapeBadge));
    expect(badge.color, DashboardColors.of(surface).tone2);
    expect(badge.color, isNot(DashboardColors.of(surface).tone));
  });

  testWidgets('rows share one surface while chips inside them step down a tone', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = [
      for (var inner = 0; inner < 6; inner++)
        _group('G$inner', ['N$inner'], now: 'N$inner'),
    ];
    // Every row needs a known delay for its read-out chip to exist at all.
    container.read(delayDataSourceProvider.notifier).value = {
      _testUrl: {for (var inner = 0; inner < 6; inner++) 'N$inner': 40 + inner},
    };
    await pumpCard(
      tester,
      density: DashboardDensity.mobile,
      card: const CompactServerGroupsCard(),
    );

    final surface = tester.element(find.byType(ButtonMaterialSurface).first);
    final row = DashboardColors.of(surface).tone;
    final chip = DashboardColors.of(surface).tone2;
    expect(row, isNot(chip), reason: 'the two surfaces must stay distinguishable');

    // The two cells of every compact row paint the same row surface, so a row in
    // this widget cannot read differently from a row in another one.
    for (final key in [
      const ValueKey('compact-group-select-G0'),
      const ValueKey('compact-group-delay-G0'),
    ]) {
      final painted = tester.widget<ButtonMaterialSurface>(
        find
            .ancestor(
              of: find.byKey(key),
              matching: find.byType(ButtonMaterialSurface),
            )
            .first,
      ).color;
      expect(painted, row, reason: 'the $key cell must use the shared row surface');
    }

    // The overflow counter is a chip drawn on a row, so it takes the second
    // surface. It belongs to the summary card, so that card is pumped here rather
    // than reading the counter out of the compact rows above.
    await pumpCard(tester, card: const ProxyGroupsSummaryCard());
    final counter = tester.widget<Text>(find.text('+2'));
    final chipContainer = tester.widget<Container>(
      find
          .ancestor(of: find.text('+2'), matching: find.byType(Container))
          .first,
    );
    final decoration = chipContainer.decoration! as ShapeDecoration;
    expect(decoration.color!, chip);
    expect(
      foregroundContrast(counter.style!.color!, decoration.color!),
      greaterThanOrEqualTo(4.5),
      reason: 'the counter must stay legible on the chip it is painted on',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the group count chip keeps AA on its own tone fill', (
    tester,
  ) async {
    container.read(groupsProvider.notifier).value = [
      for (var inner = 0; inner < 6; inner++) _group('G$inner', ['N$inner'], now: 'N$inner'),
    ];
    await pumpCard(tester, card: const ProxyGroupsSummaryCard());

    // Only the first stackedIcons groups are drawn, the rest collapse into one
    // chip painted with the same tone, so its text needs the same treatment.
    final counter = tester.widget<Text>(find.text('+2'));
    final chip = tester.widget<Container>(
      find
          .ancestor(of: find.text('+2'), matching: find.byType(Container))
          .first,
    );
    final decoration = chip.decoration!;
    expect(decoration, isA<ShapeDecoration>());
    expect(
      foregroundContrast(
        counter.style!.color!,
        (decoration as ShapeDecoration).color!,
      ),
      greaterThanOrEqualTo(4.5),
      reason: 'the count chip text must stay legible on its tone fill',
    );
    expect(tester.takeException(), isNull);
  });
}
