import 'dart:io';

import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/models/managed_settings.dart';
import 'package:fl_clash/views/config/advanced.dart';
import 'package:fl_clash/views/config/dns.dart';
import 'package:fl_clash/views/config/network.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/idle_zapret.dart';
import '../helpers/test_app.dart';
import '../helpers/test_database_providers.dart';
import '../helpers/test_profiles.dart';

ProviderContainer buildContainer() {
  final container = ProviderContainer(overrides: [
    zapretControllerProvider.overrideWith(IdleZapret.new),
    smartHostsProvider.overrideWithBuild((_, _) => const SmartHostsState()),
    profilesProvider.overrideWith(TestProfiles.new),
    scriptsProvider.overrideWith(TestScripts.new),
    globalRulesProvider.overrideWith(TestGlobalRules.new),
    iconSetsProvider.overrideWith(TestIconSets.new),
    clashProvidersProvider.overrideWith(TestClashProviders.new),
  ]);
  globalState.container = container;
  return container;
}

void main() {
  testWidgets(
      'advanced settings expose one row per subsystem and open its own screen',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = buildContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: AdvancedConfigView()),
      ),
    );
    await tester.pump();

    final networkRow = find.text('Network');
    await tester.scrollUntilVisible(
      networkRow,
      300,
      scrollable: find.byType(Scrollable).first,
    );

    // One navigation entry per subsystem, no duplicated editor beside its screen.
    expect(networkRow, findsOneWidget);
    for (final title in const ['DNS', 'Added rules', 'Script']) {
      expect(find.text(title), findsOneWidget);
    }
    for (final title in const ['Sniffer', 'NTP']) {
      // Platform and profile conditional rows may be absent, but never twice.
      expect(find.text(title), anyOf(findsNothing, findsOneWidget));
    }

    // Each subsystem keeps its existing screen; none of it is inlined here.
    expect(find.byType(NetworkListView), findsNothing);
    expect(find.byType(DnsView), findsNothing);
  });

  testWidgets(
      'the retired separate TUN entry stays inside the network screen only',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final container = buildContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: AdvancedConfigView()),
      ),
    );
    await tester.pump();

    // The retired separate TUN navigation entry is not reintroduced.
    expect(find.text('TUN'), findsNothing);
    expect(find.byType(TunSection), findsNothing);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: NetworkListView()),
      ),
    );
    await tester.pump();

    // The network page owns exactly one TUN section, which carries the additional
    // registry rows instead of a second navigation entry.
    expect(find.byType(TunSection), findsOneWidget);
  });

  test('each managed page declares its ownership registry exactly once', () {
    // The pages are long enough that a lazy list may not build the hint at all
    // in a test viewport, so the contract is checked where it is written: the
    // declaration must exist once on its own page and never on the other's.
    String sourceOf(String path) => File(path).readAsStringSync();
    int countOf(String source, String needle) {
      var index = 0;
      var hits = 0;
      while (true) {
        index = source.indexOf(needle, index);
        if (index < 0) break;
        hits++;
        index += needle.length;
      }
      return hits;
    }

    final general = sourceOf('lib/views/config/general.dart');
    final network = sourceOf('lib/views/config/network.dart');

    expect(countOf(general, 'ManagedSettingsHint(keys: generalPageKeys)'), 1);
    expect(countOf(network, 'ManagedSettingsHint(keys: networkPageKeys)'), 1);
    expect(countOf(general, 'ManagedSettingsHint(keys: networkPageKeys)'), 0);
    expect(countOf(network, 'ManagedSettingsHint(keys: generalPageKeys)'), 0);
    expect(generalPageKeys.where((key) => networkPageKeys.contains(key)), isEmpty);
  });
}
