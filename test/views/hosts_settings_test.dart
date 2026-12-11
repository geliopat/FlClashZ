import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/config/dns.dart';
import 'package:fl_clash/views/config/general.dart';
import 'package:fl_clash/views/config/smart_hosts.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/idle_zapret.dart';
import '../helpers/test_app.dart';
import '../helpers/test_database_providers.dart';
import '../helpers/test_profiles.dart';

void main() {
  testWidgets('the Hosts hub lives on the DNS page, not in General settings',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(overrides: [
      zapretControllerProvider.overrideWith(IdleZapret.new),
      smartHostsProvider.overrideWithBuild((_, _) => const SmartHostsState()),
      profilesProvider.overrideWith(TestProfiles.new),
      scriptsProvider.overrideWith(TestScripts.new),
      globalRulesProvider.overrideWith(TestGlobalRules.new),
      iconSetsProvider.overrideWith(TestIconSets.new),
      clashProvidersProvider.overrideWith(TestClashProviders.new),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;

    // General settings host no Hosts entry at all anymore.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: GeneralView()),
      ),
    );
    await tester.pump();
    expect(find.text('Hosts'), findsNothing);
    expect(find.byType(SmartHostsView), findsNothing);

    // The DNS page hosts the single entry that opens the hub, and the hub
    // screen is not inlined into settings.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: DnsView()),
      ),
    );
    await tester.pump();

    final hostsRow = find.text('Hosts');
    await tester.scrollUntilVisible(
      hostsRow,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(hostsRow, findsOneWidget);
    expect(find.byType(SmartHostsView), findsNothing);
  });

  testWidgets('the Hosts screen opens its manual editor first, bound to profile hosts',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = ProviderContainer(overrides: [
      smartHostsProvider.overrideWithBuild((_, _) => const SmartHostsState()),
      zapretControllerProvider.overrideWith(IdleZapret.new),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(patchClashConfigProvider.notifier).update(
      (state) => state.copyWith(
        hosts: const {'youtube.com': 'DIRECT', 'music.youtube.com': 'DIRECT'},
      ),
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: SmartHostsView()),
      ),
    );
    await tester.pump();

    final addRecords = find.text('Add records');
    await tester.scrollUntilVisible(
      addRecords,
      300,
      scrollable: find.byType(Scrollable).first,
    );

    // The first section is the pre-existing manual editor over the same profile
    // value the settings row used before Smart Hosts existed.
    expect(addRecords, findsOneWidget);
    expect(
      find.text(currentAppLocalizations.itemsCount(2)),
      findsAtLeastNWidgets(1),
    );

    final manualTop = tester.getRect(addRecords).top;
    final managementTop = tester.getRect(find.text('Management')).top;
    expect(manualTop, lessThan(managementTop));

    container.read(patchClashConfigProvider.notifier).update(
      (state) => state.copyWith(
        hosts: const {
          'youtube.com': 'DIRECT',
          'music.youtube.com': 'DIRECT',
          'video.example.com': 'DIRECT',
        },
      ),
    );
    await tester.pump();

    expect(
      find.text(currentAppLocalizations.itemsCount(3)),
      findsAtLeastNWidgets(1),
    );
    expect(find.text(currentAppLocalizations.itemsCount(2)), findsNothing);

    // The auto-hostlist learning toggle moved here from the Zapret page.
    final learning = find.text(currentAppLocalizations.forkAutoHostlist);
    await tester.scrollUntilVisible(
      learning,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(learning, findsOneWidget);
  });
}
