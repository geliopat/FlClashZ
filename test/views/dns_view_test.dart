import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/pages/editor.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/config/dns.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/context_menu.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _profileId = 1;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  Future<void> pumpView(WidgetTester tester, {bool profile = false}) async {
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
        child: TestApp(
          child: profile ? DnsView.profile(_profileId) : const DnsView(),
        ),
      ),
    );
    await tester.pump();
  }

  PatchClashConfig config() => container.read(patchClashConfigProvider);

  ProfileOverrides overrides() =>
      container.read(profilesProvider).getProfile(_profileId)!.overrides;

  void setKeys(Set<DnsOverrideKey> keys) {
    container
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(dnsOverrideKeys: keys));
  }

  void setProfileKeys(Set<DnsOverrideKey> keys) {
    container
        .read(profilesProvider.notifier)
        .updateProfile(
          _profileId,
          (profile) => profile.copyWith.overrides(dnsOverrideKeys: keys),
        );
  }

  String emptyLabel() =>
      currentAppLocalizations.nullTip(currentAppLocalizations.overrideEntries);

  Finder inSheet(String title) => find.descendant(
    of: find.byType(SelectionSheet<DnsOverrideKey>),
    matching: find.text(title),
  );

  Future<void> openAddSheet(WidgetTester tester, {bool profile = false}) async {
    final l = currentAppLocalizations;
    // On Windows the app-wide page hosts the DNS core fields beside the list,
    // so it never goes empty and offers the add control as an app-bar icon
    // action that carries the label as its tooltip; the profile page hosts no
    // extra fields, keeps the plain empty state and its labelled button.
    final add = profile
        ? find.text(l.addSettingEntry)
        : find.byTooltip(l.addOverrideEntry);
    await tester.tap(add);
    await tester.pumpAndSettle();
  }

  IconButton barButton(WidgetTester tester, String tooltip) =>
      tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      );

  testWidgets('a key picked from the sheet starts at its default', (
    tester,
  ) async {
    await pumpView(tester);
    // The page hosts core DNS fields beside the override list, so it never
    // falls back to the empty illustration; what is checked here is that no
    // override row is listed yet.
    expect(find.byTooltip(currentAppLocalizations.remove), findsNothing);

    await openAddSheet(tester);
    expect(inSheet(currentAppLocalizations.addOverrideEntry), findsOneWidget);
    await tester.tap(find.text(currentAppLocalizations.listen));
    await tester.pumpAndSettle();

    expect(config().dnsOverrideKeys, {DnsOverrideKey.listen});
    expect(config().dns.listen, isEmpty);
    expect(find.text(emptyLabel()), findsNothing);
    expect(find.text(currentAppLocalizations.listen), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('an override picker opened for an old profile cannot add a key', (tester) async {
    await pumpView(tester);
    final selection = container.read(currentProfileIdProvider.notifier);
    selection.value = _profileId;
    await tester.pumpAndSettle();
    await openAddSheet(tester);
    selection.value = null;
    await tester.pumpAndSettle();
    await tester.tap(inSheet(currentAppLocalizations.listen));
    await tester.pumpAndSettle();
    expect(config().dnsOverrideKeys, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an inherited DNS takeover cannot cross active profiles', (tester) async {
    await pumpView(tester);
    final selection = container.read(currentProfileIdProvider.notifier);
    final sources = container.read(yamlSectionSourcesProvider.notifier);
    selection.value = _profileId;
    sources.set(yamlSectionSourcesOf(_profileId, {
      'dns': {'ipv6': false},
    }));
    await tester.pumpAndSettle();
    await tester.tap(find.text('IPv6'));
    await tester.pumpAndSettle();
    final confirm = find.text(currentAppLocalizations.takeOver);
    expect(confirm, findsOneWidget);

    selection.value = _profileId + 1;
    sources.set(yamlSectionSourcesOf(_profileId + 1, {
      'dns': {'ipv6': true},
    }));
    await tester.pumpAndSettle();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(config().dnsOverrideKeys, isEmpty);
    expect(tester.takeException(), isNull);
  }, skip: !Platform.isWindows);

  testWidgets('a key added again starts over from its default', (tester) async {
    await pumpView(tester);
    container
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith.dns(ipv6: true));

    await openAddSheet(tester);
    await tester.tap(find.text('IPv6'));
    await tester.pumpAndSettle();

    expect(config().dnsOverrideKeys, {DnsOverrideKey.ipv6});
    expect(config().dns.ipv6, defaultDns.ipv6);
  });

  testWidgets('the empty page says where the entries apply and adds from it', (
    tester,
  ) async {
    final l = currentAppLocalizations;
    await pumpView(tester);

    expect(find.text(l.dnsOverrideDesc), findsOneWidget);
    // The Windows-hosted core fields keep the app-wide page from going empty,
    // so the add control is the app-bar icon action and carries the label as
    // its tooltip; the plain empty state's labelled button belongs to the
    // profile page now.
    expect(find.byTooltip(l.addOverrideEntry), findsOneWidget);

    setKeys({DnsOverrideKey.ipv6});
    await tester.pumpAndSettle();

    expect(find.text(emptyLabel()), findsNothing);
    expect(find.text(l.dnsOverrideDesc), findsOneWidget);
    await tester.tap(find.byTooltip(l.addOverrideEntry));
    await tester.pumpAndSettle();
    expect(inSheet(l.addOverrideEntry), findsOneWidget);
    expect(inSheet('IPv6'), findsNothing);
  });

  testWidgets('the app-wide page offers platform-supported DNS keys', (
    tester,
  ) async {
    await pumpView(tester);

    await openAddSheet(tester);

    final sheet = tester.widget<SelectionSheet<DnsOverrideKey>>(
      find.byType(SelectionSheet<DnsOverrideKey>),
    );
    final offered = sheet.sections.expand((section) => section.items).toSet();
    expect(offered, Platform.isWindows
        ? DnsOverrideKey.values.toSet().difference({DnsOverrideKey.listenRoutingMark})
        : DnsOverrideKey.normalProfileKeys);
    expect(offered, contains(DnsOverrideKey.directNameserver));
  });

  testWidgets('the app-wide page offers no quick edit', (tester) async {
    await pumpView(tester);
    setKeys({DnsOverrideKey.ipv6});
    await tester.pump();

    expect(find.byTooltip(currentAppLocalizations.quickEdit), findsNothing);
  });

  testWidgets('an options key is added without asking for its value', (
    tester,
  ) async {
    await pumpView(tester);

    await openAddSheet(tester);
    await tester.tap(find.text(currentAppLocalizations.dnsMode));
    await tester.pumpAndSettle();

    expect(find.byType(CommonPopupMenu), findsNothing);
    expect(config().dnsOverrideKeys, {DnsOverrideKey.enhancedMode});
    expect(config().dns.enhancedMode, defaultDns.enhancedMode);
    expect(defaultDns.enhancedMode, DnsMode.redirHost);
    expect(find.text('redir-host'), findsOneWidget);
  });

  testWidgets('a toggle entry writes its value and can be removed', (
    tester,
  ) async {
    await pumpView(tester);
    setKeys({DnsOverrideKey.ipv6});
    // The entry rows enter through a staggered animation, so the row is not
    // built until the entrance finishes; settle it before finding and tapping.
    await tester.pumpAndSettle();

    expect(find.text('IPv6'), findsOneWidget);
    await tester.tap(find.byType(CommonSwitch).last);
    await tester.pump();
    expect(config().dns.ipv6, isTrue);

    // The reset lives in the row's menu, beside the value read-out.
    await rightClick(
      tester,
      find.ancestor(
        of: find.text('IPv6'),
        matching: find.byType(ListTile),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(currentAppLocalizations.resetOverride));
    await tester.pumpAndSettle();
    expect(config().dnsOverrideKeys, isEmpty);
    expect(config().dns.ipv6, defaultDns.ipv6);
    expect(find.text('IPv6'), findsNothing);
    // The app-wide page hosts the Windows DNS core fields beside the list, so
    // it never goes empty and the plain empty-state label is not shown even
    // with every key removed; the profile page is the one that shows it.
    expect(find.text(emptyLabel()), findsNothing);
  });

  testWidgets('a DNS row wears the glyph its key maps to', (tester) async {
    await pumpView(tester);
    setKeys({DnsOverrideKey.nameserver, DnsOverrideKey.ipv6});
    // The entry rows enter through a staggered animation; settle it before
    // the rows' icons are read.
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

    // The nameserver row wears the DNS mark, the IPv6 one the globe, and the
    // hosts hub under the toggles wears the record file.
    expect(iconOf('Nameserver').glyph, same(AppGlyphs.dns));
    expect(iconOf('IPv6').glyph, same(AppGlyphs.globe));
    expect(
      iconOf('Hosts').glyph,
      same(AppGlyphs.fileText),
    );
  });

  testWidgets('a list entry without a description summarises its items', (
    tester,
  ) async {
    await pumpView(tester);
    setKeys({DnsOverrideKey.nameserver, DnsOverrideKey.defaultNameserver});
    container
        .read(patchClashConfigProvider.notifier)
        .update(
          (state) => state.copyWith.dns(
            nameserver: ['1.1.1.1', '8.8.8.8'],
            defaultNameserver: [],
          ),
        );
    // Settle the rows' staggered entrance before the summaries are read.
    await tester.pumpAndSettle();

    // The hosts record editor shares this page, so the list summaries are
    // scoped to the DNS override list instead of counted page-wide; the hosts
    // row's own empty-state text must not leak into these assertions.
    final dnsList = find.byType(AnimatedEntries);
    expect(
      find.descendant(
        of: dnsList,
        matching: find.text(currentAppLocalizations.itemsCount(2)),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: dnsList,
        matching: find.text(currentAppLocalizations.none),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the hosts hub anchors under the hosts toggles as a plain row', (
    tester,
  ) async {
    await pumpView(tester);
    setKeys({DnsOverrideKey.useHosts, DnsOverrideKey.useSystemHosts});
    await tester.pumpAndSettle();

    // The hub rides the override list, right under the two rows that decide
    // whether hosts resolution runs at all.
    final dnsList = find.byType(AnimatedEntries);
    final hosts = find.text('Hosts');
    expect(hosts, findsOneWidget);
    expect(find.descendant(of: dnsList, matching: hosts), findsOneWidget);
    // The row reads as a plain open row: the hub states its counts inside,
    // so no value chip trails it.
    final row = find.ancestor(of: hosts, matching: find.byType(ListItem));
    expect(
      find.descendant(of: row, matching: find.byType(SettingValue)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the hosts hub falls back to the bottom of the list when the '
      'hosts toggles are not listed', (tester) async {
    await pumpView(tester);
    setKeys({DnsOverrideKey.ipv6});
    await tester.pumpAndSettle();

    // With no hosts key to anchor under, the hub keeps its place at the
    // bottom of the page, outside the override list.
    final dnsList = find.byType(AnimatedEntries);
    final hosts = find.text('Hosts');
    expect(hosts, findsOneWidget);
    expect(find.descendant(of: dnsList, matching: hosts), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty optional listen is preserved but required DNS servers are not cleared', (
    tester,
  ) async {
    await pumpView(tester);
    setKeys({
      DnsOverrideKey.listen,
      DnsOverrideKey.nameserver,
      DnsOverrideKey.defaultNameserver,
    });
    container
        .read(patchClashConfigProvider.notifier)
        .update(
          (state) => state.copyWith.dns(
            listen: ':1053',
            nameserver: ['1.1.1.1'],
            defaultNameserver: ['223.5.5.5'],
          ),
        );
    // Settle the rows' staggered entrance before tapping the listen row.
    await tester.pumpAndSettle();

    await tester.tap(find.text(currentAppLocalizations.listen));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.text(currentAppLocalizations.submit));
    await tester.pumpAndSettle();
    final defaultNameserver = find.ancestor(
      of: find.text('Default Nameserver'),
      matching: find.byType(ConfigListEditItem),
    );
    tester
        .widget<ConfigListEditItem>(defaultNameserver)
        .onChanged(tester.element(defaultNameserver) as WidgetRef, const []);
    await tester.pumpAndSettle();

    expect(config().dnsOverrideKeys, hasLength(3));
    expect(
      config().dns.overrideJson(config().dnsOverrideKeys, keepEmpty: true),
      {
        'listen': '',
        'nameserver': ['1.1.1.1'],
      },
    );
  });

  testWidgets('the DNS mode options read as mihomo writes them and leave '
      'out hosts', (tester) async {
    await pumpView(tester);
    setKeys({DnsOverrideKey.enhancedMode});
    // A key joining the list enters through an entry transition that starts
    // collapsed, so one frame leaves the row at zero height and the finders
    // cannot see it yet. Let the section open before tapping it.
    await tester.pumpAndSettle();

    await tester.tap(find.text(currentAppLocalizations.dnsMode));
    await tester.pumpAndSettle();

    expect(find.text('normal'), findsOneWidget);
    expect(find.text('fake-ip'), findsOneWidget);
    expect(find.text('redir-host'), findsWidgets);
    expect(find.text(DnsMode.redirHost.name), findsNothing);
    expect(find.text(DnsMode.hosts.name), findsNothing);
  });

  testWidgets('the add button disables while every key is listed', (
    tester,
  ) async {
    await pumpView(tester);
    setKeys(Platform.isWindows
        ? DnsOverrideKey.values.toSet()
        : DnsOverrideKey.normalProfileKeys);
    await tester.pump();

    final add = barButton(tester, currentAppLocalizations.addOverrideEntry);
    expect(add.onPressed, isNull);
  });

  Future<EditorPage> openQuickEdit(WidgetTester tester) async {
    await tester.tap(find.byTooltip(currentAppLocalizations.quickEdit));
    await tester.pumpAndSettle();
    return tester.widget<EditorPage>(find.byType(EditorPage));
  }

  group('a custom profile', () {
    testWidgets('keeps its keys apart from the app-wide ones', (tester) async {
      await pumpView(tester, profile: true);

      await openAddSheet(tester, profile: true);
      await tester.tap(find.text(currentAppLocalizations.respectRules));
      await tester.pumpAndSettle();

      expect(overrides().dnsOverrideKeys, {DnsOverrideKey.respectRules});
      expect(overrides().dns.respectRules, defaultDns.respectRules);
      expect(config().dnsOverrideKeys, isEmpty);
    });

    testWidgets('describes its own settings rather than overrides', (
      tester,
    ) async {
      final l = currentAppLocalizations;
      await pumpView(tester, profile: true);

      expect(find.text(l.forkNoExplicitParams), findsOneWidget);
      expect(find.text(l.profileSettingsDesc), findsOneWidget);
      expect(find.text(l.dnsOverrideDesc), findsNothing);

      await openAddSheet(tester, profile: true);
      expect(inSheet(l.addSettingEntry), findsOneWidget);
    });

    testWidgets('groups entries by what they configure', (tester) async {
      await pumpView(tester, profile: true);
      setProfileKeys({
        DnsOverrideKey.fallbackFilterDomain,
        DnsOverrideKey.nameserver,
        DnsOverrideKey.fakeIpTtl,
        DnsOverrideKey.enable,
      });
      await tester.pump();

      final l = currentAppLocalizations;
      double header(String title) =>
          tester.getTopLeft(find.widgetWithText(ListHeader, title)).dy;
      final headers = [
        l.options,
        'Fake-IP',
        'Nameserver',
        l.fallbackFilter,
      ].map(header).toList();
      for (var i = 1; i < headers.length; i++) {
        expect(headers[i - 1], lessThan(headers[i]));
      }
      final ttl = tester.getTopLeft(find.text(l.fakeipTtl)).dy;
      expect(ttl, inExclusiveRange(headers[1], headers[2]));
      expect(
        tester.getTopLeft(find.text(l.domain)).dy,
        greaterThan(headers[3]),
      );
    });

    testWidgets('a list entry closed unchanged stays and one emptied is '
        'taken off', (tester) async {
      await pumpView(tester, profile: true);
      setProfileKeys({DnsOverrideKey.nameserver, DnsOverrideKey.fallback});
      container
          .read(profilesProvider.notifier)
          .updateProfile(
            _profileId,
            (profile) => profile.copyWith.overrides.dns(
              nameserver: ['1.1.1.1'],
              fallback: [],
            ),
          );
      await tester.pump();

      await tester.tap(find.text('Fallback'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(overrides().dnsOverrideKeys, contains(DnsOverrideKey.fallback));

      final nameserver = find.ancestor(
        of: find.text('Nameserver'),
        matching: find.byType(ConfigListEditItem),
      );
      tester
          .widget<ConfigListEditItem>(nameserver)
          .onChanged(tester.element(nameserver) as WidgetRef, const []);
      await tester.pumpAndSettle();
      expect(overrides().dnsOverrideKeys, {DnsOverrideKey.fallback});
      expect(overrides().dns.nameserver, defaultDns.nameserver);
    });

    testWidgets('a policy entry summarises its rules', (tester) async {
      await pumpView(tester, profile: true);
      setProfileKeys({
        DnsOverrideKey.nameserverPolicy,
        DnsOverrideKey.proxyServerNameserverPolicy,
      });
      container
          .read(profilesProvider.notifier)
          .updateProfile(
            _profileId,
            (profile) => profile.copyWith.overrides.dns(
              nameserverPolicy: {'+.example.com': '1.1.1.1'},
            ),
          );
      await tester.pump();

      expect(find.text(currentAppLocalizations.itemsCount(1)), findsOneWidget);
      expect(find.text(currentAppLocalizations.none), findsOneWidget);
    });

    testWidgets('a number entry writes the integer it is given', (
      tester,
    ) async {
      await pumpView(tester, profile: true);
      setProfileKeys({DnsOverrideKey.ipv6Timeout});
      await tester.pump();

      await tester.tap(find.text(currentAppLocalizations.ipv6Timeout));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '300');
      await tester.tap(find.text(currentAppLocalizations.submit));
      await tester.pumpAndSettle();

      expect(overrides().dns.ipv6Timeout, 300);
      expect(find.text('300'), findsOneWidget);
    });

    testWidgets('quick edit opens its section and applies it on exit', (
      tester,
    ) async {
      await pumpView(tester, profile: true);
      setProfileKeys({DnsOverrideKey.ipv6});
      await tester.pump();

      final editor = await openQuickEdit(tester);
      expect(editor.content, contains('ipv6: false'));
      expect(editor.readOnly, isFalse);
      expect(editor.onSave, isNull);

      final context = tester.element(find.byType(EditorPage));
      final popped = await editor.onPop!(
        context,
        'DNS',
        const EditorContent.text('listen: :53'),
      );
      expect(popped, isTrue);
      expect(overrides().dnsOverrideKeys, {DnsOverrideKey.listen});
      expect(overrides().dns.listen, ':53');
    });

    testWidgets('quick edit preserves newer values of unchanged keys', (tester) async {
      await pumpView(tester, profile: true);
      setProfileKeys({DnsOverrideKey.ipv6});
      await tester.pump();
      final editor = await openQuickEdit(tester);
      expect(editor.content, contains('ipv6: false'));

      // A newer edit to the stored profile arrives while the editor is open.
      container.read(profilesProvider.notifier).updateProfile(
        _profileId,
        (profile) => profile.copyWith.overrides.dns(ipv6: true),
      );
      await tester.pump();
      final context = tester.element(find.byType(EditorPage));
      expect(await editor.onPop!(context, 'DNS',
          const EditorContent.text('ipv6: false\nlisten: :53')), isTrue);
      expect(overrides().dnsOverrideKeys, {
        DnsOverrideKey.ipv6, DnsOverrideKey.listen,
      });
      expect(overrides().dns.ipv6, isTrue);
      expect(overrides().dns.listen, ':53');
    });

    testWidgets('a quick edit naming an unknown key is refused', (
      tester,
    ) async {
      await pumpView(tester, profile: true);
      final editor = await openQuickEdit(tester);
      final context = tester.element(find.byType(EditorPage));

      final popped = editor.onPop!(
        context,
        'DNS',
        const EditorContent.text('bogus: 1'),
      );
      await tester.pump();
      await tester.pump();
      expect(
        find.textContaining(currentAppLocalizations.discardChanges),
        findsOneWidget,
      );
      await tester.tap(find.text(currentAppLocalizations.cancel));
      await tester.pump();
      expect(await popped, isFalse);
      expect(overrides().dnsOverrideKeys, isEmpty);
    });

    testWidgets('a policy picked from the sheet starts empty', (tester) async {
      await pumpView(tester, profile: true);

      await openAddSheet(tester, profile: true);
      await tester.drag(
        inSheet(currentAppLocalizations.addSettingEntry),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('Nameserver Policy'),
        find.byType(SelectionSheet<DnsOverrideKey>),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nameserver Policy'));
      await tester.pumpAndSettle();

      expect(overrides().dnsOverrideKeys, {DnsOverrideKey.nameserverPolicy});
      expect(overrides().dns.nameserverPolicy, isEmpty);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(SelectionSheet<DnsOverrideKey>), findsNothing);
      await tester.tap(find.text('Nameserver Policy'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(overrides().dnsOverrideKeys, {DnsOverrideKey.nameserverPolicy});
    });

    testWidgets('the DNS core fields are first-class rows without an add button', (
      tester,
    ) async {
      await pumpView(tester);
      container.read(currentProfileIdProvider.notifier).value = _profileId;
      await tester.pumpAndSettle();
      final l = currentAppLocalizations;

      // The matching algorithm and the fake-ip store render as plain rows and
      // the retired add-parameter button is gone with them.
      expect(find.text(l.forkGeositeMatcher), findsOneWidget);
      expect(find.text(l.forkStoreFakeIp), findsOneWidget);
      expect(find.text(l.forkMihomoAddParameter), findsNothing);

      Map<String, Object> saved() =>
          decodeAdditionalSettings(overrides().additionalSettingsYaml);
      expect(saved(), isEmpty);

      // The matcher dropdown starts on the core's own succinct matcher and
      // saves the picked name straight into the profile.
      await tester.tap(find.text(l.forkGeositeMatcher));
      await tester.pumpAndSettle();
      await tester.tap(find.text('mph').last);
      await tester.pumpAndSettle();
      expect(saved(), {'geosite-matcher': 'mph'});

      // The store flips in place with the shared switch.
      await tester.tap(find.text(l.forkStoreFakeIp));
      await tester.pumpAndSettle();
      expect(saved(), {
        'geosite-matcher': 'mph',
        'profile.store-fake-ip': true,
      });
    });

    testWidgets('a subscription-stated DNS core field locks and hands back', (
      tester,
    ) async {
      await pumpView(tester);
      container.read(currentProfileIdProvider.notifier).value = _profileId;
      container.read(yamlSectionSourcesProvider.notifier).set(
        yamlSectionSourcesOf(_profileId, {
          'geosite-matcher': 'mph',
          'profile': {'store-fake-ip': true},
        }),
      );
      await tester.pumpAndSettle();
      final l = currentAppLocalizations;

      // Both stated rows carry the closed lock behind the takeover question.
      expect(
        find.ancestor(
          of: find.text(l.forkGeositeMatcher),
          matching: find.byType(TitleBadge),
        ).first,
        findsOneWidget,
      );
      expect(
        find.ancestor(
          of: find.text(l.forkStoreFakeIp),
          matching: find.byType(TitleBadge),
        ).first,
        findsOneWidget,
      );

      Map<String, Object> saved() =>
          decodeAdditionalSettings(overrides().additionalSettingsYaml);
      expect(saved(), isEmpty);

      // Taking the matcher over claims the subscription's choice as the
      // profile's first value without opening a second editor.
      await tester.tap(find.text(l.forkGeositeMatcher));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.takeOver));
      await tester.pumpAndSettle();
      expect(saved(), {'geosite-matcher': 'mph'});

      // The owned row hands its value back to the subscription.
      await tester.tap(
        find.text(l.forkGeositeMatcher),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hand back to provider'));
      await tester.pumpAndSettle();
      expect(saved(), isEmpty);
    });
  });
}
