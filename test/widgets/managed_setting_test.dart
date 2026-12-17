import 'dart:convert';

import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/context_menu.dart';
import 'package:fl_clash/ui/list.dart' as app_ui;
import 'package:fl_clash/ui/popup.dart';
import 'package:fl_clash/ui/switch.dart';
import 'package:fl_clash/views/config/additional_mihomo_settings.dart';
import 'package:fl_clash/views/config/general.dart';
import 'package:fl_clash/views/proxies/setting.dart';
import 'package:fl_clash/views/resources.dart';
import 'package:fl_clash/views/theme.dart';
import 'package:fl_clash/widgets/managed_setting.dart';
import 'package:fl_clash/widgets/managed_setting_yaml.dart';
import 'package:fl_clash/widgets/config_item.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:mocktail/mocktail.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

/// Off the global Core, whose transport another file in a bundle may leave open.
class _NoProfileBaseCore extends Mock implements CoreHandlerInterface {
  @override
  Future<ProfileBase> getProfileBase(String path) =>
      Future.error(StateError('no Core in this test'));
}

void main() {
  test('source captions distinguish unknown, absent, zero, false and inherited', () {
    const values = <String, Object>{'clash.keep-alive-idle': 0, 'clash.tcp-concurrent': false};
    expect(yamlSourceCaption(values, 'clash.keep-alive-idle', owned: true, russian: true), 'Из подписки: 0');
    expect(yamlSourceCaption(values, 'clash.tcp-concurrent', owned: true, russian: false), 'From subscription: disabled');
    expect(yamlSourceCaption(values, 'clash.keep-alive-idle', owned: false, russian: true), 'Из подписки');
    expect(yamlSourceCaption(values, 'clash.ipv6', owned: false, russian: false), 'Default');
    expect(yamlSourceCaption(null, 'clash.ipv6', owned: false, russian: false), isNull);
  });
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Windows setting describes the parameter without duplicating provider values', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    globalState.container = container;
    final keep = container.listen(appSettingProvider, (_, _) {});
    addTearDown(keep.close);
    container.read(appSettingProvider.notifier).update((s) => s.copyWith(
      ownedSettings: {'clash.keep-alive-idle'},
    ));
    container.read(managedClashKeysProvider.notifier).set({'clash.keep-alive-idle'});
    container.read(yamlSettingReferencesProvider.notifier).set({'clash.keep-alive-idle': 60});
    await tester.pumpWidget(UncontrolledProviderScope(container: container,
      child: TestApp(theme: ThemeData(platform: TargetPlatform.windows),
        locale: const Locale('en'), includeNavigatorKey: false,
        child: const Scaffold(body: ManagedSetting(settingKey: 'clash.keep-alive-idle',
          child: app_ui.ListItem(title: Text('Keep-alive idle'), trailing: Text('15')))))),
    );
    expect(find.text('Idle time before TCP keepalive, seconds'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    container.read(yamlSettingReferencesProvider.notifier).set({'clash.keep-alive-idle': 90});
    await tester.pump();
    expect(find.text('Idle time before TCP keepalive, seconds'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  late ProviderContainer container;
  ProviderContainer? activeContainer;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  void testManagedWidgets(
    String description,
    Future<void> Function(WidgetTester) callback,
  ) {
    testWidgets(description, (tester) async {
      try {
        await callback(tester);
      } finally {
        try {
          await tester.pumpWidget(const SizedBox.shrink());
        } finally {
          activeContainer?.dispose();
          activeContainer = null;
        }
      }
    });
  }

  Override noCore() => coreHandlerProvider.overrideWithValue(
    CoreController.scoped(_NoProfileBaseCore()),
  );

  const profile = Profile(
    id: 1,
    label: 'Plan',
    type: ProfileType.url,
    autoUpdateDuration: Duration.zero,
    providerHeaders: {'flclashx-settings': 'minimize'},
  );

  Future<void> pumpGeneral(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        noCore(),
        // The managed rows these tests walk sit in the full client's list.
        simpleModeProvider.overrideWithValue(false),
      ],
    );
    activeContainer = container;
    globalState.container = container;
    container.listen(appSettingProvider, (_, _) {});
    container.listen(profileHeadersActionProvider, (_, _) {});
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
  }

  AppSettingProps setting() => container.read(appSettingProvider);

  Finder row() => find.widgetWithText(ListTile, 'Minimize on exit');

  testManagedWidgets('a managed row is dimmed and asks before it is taken over', (
    tester,
  ) async {
    await pumpGeneral(tester);
    expect(setting().minimizeOnExit, isTrue);
    expect(
      find.ancestor(of: row(), matching: find.byType(Opacity)),
      findsOneWidget,
    );

    await tester.tap(row());
    await tester.pumpAndSettle();
    expect(find.text('Managed by your provider'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(setting().minimizeOnExit, isTrue);
    expect(setting().ownedSettings, isEmpty);

    await tester.tap(row());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();

    expect(setting().ownedSettings, {'app.minimizeOnExit'});
    expect(setting().minimizeOnExit, isFalse);
    expect(
      find.ancestor(of: row(), matching: find.byType(Opacity)),
      findsNothing,
    );
  });

  testManagedWidgets(
    'a locked toggle row keeps its switch on the line of the unlocked ones',
    (tester) async {
      // The read-out a locked row shows is a real switch, and it must sit at
      // the very same distance from the row's edge as the live switches of
      // the unlocked rows around it - otherwise the section's controls float
      // left and right from row to row.
      tester.view.physicalSize = const Size(1000, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      container = ProviderContainer(overrides: [
        settingLockedProvider('app.minimizeOnExit').overrideWithValue(true),
        settingReleasableProvider('app.minimizeOnExit').overrideWithValue(false),
      ]);
      activeContainer = container;
      globalState.container = container;
      container.listen(appSettingProvider, (_, _) {});
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            theme: ThemeData(platform: TargetPlatform.windows),
            child: Scaffold(
              body: Column(
                children: [
                  ConfigToggleItem(
                    title: (l) => 'Minimize on exit',
                    managedKey: 'app.minimizeOnExit',
                    selector: appSettingProvider
                        .select((state) => state.minimizeOnExit),
                    onChanged: (ref, value) {},
                  ),
                  app_ui.ListItem.toggle(
                    title: const Text('Plain toggle'),
                    value: true,
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Rect switchIn(String title) => tester.getRect(find.descendant(
            of: find.widgetWithText(ListTile, title),
            matching: find.byType(CommonSwitch),
          ));
      Rect tileIn(String title) =>
          tester.getRect(find.widgetWithText(ListTile, title));
      final locked = switchIn('Minimize on exit');
      final plain = switchIn('Plain toggle');
      // The two rows carry their switch at the very same distance from the
      // row's right edge, whatever the lock state.
      expect(locked.width, plain.width);
      expect(locked.right, plain.right);
      // And each switch sits at the vertical center of its own row.
      expect(locked.center.dy, tileIn('Minimize on exit').center.dy);
      expect(plain.center.dy, tileIn('Plain toggle').center.dy);
    },
  );

  testManagedWidgets('Enter on a locked row asks before a takeover', (tester) async {
    await pumpGeneral(tester);
    final detector = find
        .ancestor(of: row(), matching: find.byType(FocusableActionDetector))
        .first;
    final inside = find
        .descendant(of: detector, matching: find.byType(GestureDetector))
        .first;
    Focus.of(tester.element(inside)).requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('Managed by your provider'), findsOneWidget);
    expect(setting().minimizeOnExit, isTrue);
    expect(setting().ownedSettings, isEmpty);
  });

  testManagedWidgets('a locked row takes focus itself, never its control', (
    tester,
  ) async {
    await pumpGeneral(tester);
    final nodes = <FocusNode>[];
    void collect(Element element) {
      if (element.widget is Focus) {
        element.visitChildren((child) => nodes.add(Focus.of(child)));
      }
      element.visitChildren(collect);
    }

    tester.element(row()).visitChildren(collect);
    expect(nodes, isNotEmpty);
    expect(nodes.where((node) => node.canRequestFocus), isEmpty);

    final detector = find
        .ancestor(of: row(), matching: find.byType(FocusableActionDetector))
        .first;
    final inside = find
        .descendant(of: detector, matching: find.byType(GestureDetector))
        .first;
    expect(Focus.of(tester.element(inside)).canRequestFocus, isTrue);
  });

  testManagedWidgets('a taken-over row is handed back from its context menu', (
    tester,
  ) async {
    await pumpGeneral(tester);
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            ownedSettings: {'app.minimizeOnExit'},
            minimizeOnExit: false,
          ),
        );
    await tester.pumpAndSettle();

    await tester.tap(row(), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hand back to provider'));
    await tester.pumpAndSettle();

    expect(setting().ownedSettings, isEmpty);
    expect(setting().minimizeOnExit, isTrue);
  });

  testManagedWidgets('proxy options restore the provider from the row context menu', (
    tester,
  ) async {
    const styled = Profile(
      id: 5,
      label: 'Provider',
      type: ProfileType.url,
      autoUpdateDuration: Duration.zero,
      providerHeaders: {'flclashz-view': 'proxies.type:list;proxies.card-columns:4'},
    );
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles([styled])),
        currentProfileIdProvider.overrideWithBuild((_, _) => styled.id),
        noCore(),
      ],
    );
    activeContainer = container;
    globalState.container = container;
    container.listen(profileHeadersActionProvider, (_, _) {});
    container.read(appSettingProvider.notifier).update((state) =>
        state.copyWith(ownedSettings: {'view.proxies.card-columns'}));
    container.read(proxiesStyleSettingProvider.notifier).update((state) =>
        state.copyWith(cardColumns: 2));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const TestApp(child: ProxiesSetting()),
    ));
    await tester.pumpAndSettle();

    final columns = find.widgetWithText(ListTile, 'Card columns');
    expect(columns, findsOneWidget);
    expect(container.read(settingReleasableProvider('view.proxies.card-columns')), isTrue);
    final value = find.descendant(
      of: columns,
      matching: find.text('2'),
    );
    expect(value, findsOneWidget);
    await tester.tap(value, buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hand back to provider'));
    await tester.pumpAndSettle();
    expect(container.read(proxiesStyleSettingProvider).cardColumns, 4);
    expect(container.read(settingLockedProvider('view.proxies.card-columns')), isTrue);
    expect(setting().ownedSettings, isEmpty);
  });


  testManagedWidgets('proxy options restore the provider directly from the columns menu', (
    tester,
  ) async {
    const styled = Profile(
      id: 5,
      label: 'Provider',
      type: ProfileType.url,
      autoUpdateDuration: Duration.zero,
      providerHeaders: {'flclashz-view': 'proxies.type:list;proxies.card-columns:4'},
    );
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles([styled])),
        currentProfileIdProvider.overrideWithBuild((_, _) => styled.id),
        noCore(),
      ],
    );
    activeContainer = container;
    globalState.container = container;
    container.listen(profileHeadersActionProvider, (_, _) {});
    container.read(appSettingProvider.notifier).update((state) =>
        state.copyWith(ownedSettings: {'view.proxies.card-columns'}));
    container.read(proxiesStyleSettingProvider.notifier).update((state) =>
        state.copyWith(cardColumns: 2));
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const TestApp(child: ProxiesSetting()),
    ));
    await tester.pumpAndSettle();

    final columns = find.widgetWithText(ListTile, 'Card columns');
    expect(columns, findsOneWidget);
    expect(container.read(settingReleasableProvider('view.proxies.card-columns')), isTrue);
    final value = find.descendant(
      of: columns,
      matching: find.text('2'),
    );
    expect(value, findsOneWidget);
    await tester.tap(value);
    await tester.pumpAndSettle();
    // The column picker holds every option plus the hand-back entry, so the
    // entry can fall below the fold; scroll it into view before tapping.
    final handBack = find.text('Hand back to provider');
    await tester.scrollUntilVisible(
      handBack,
      200,
      scrollable: find
          .descendant(
            of: find.byType(CommonPopupMenu),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(handBack);
    await tester.pumpAndSettle();
    expect(container.read(proxiesStyleSettingProvider).cardColumns, 4);
    expect(container.read(settingLockedProvider('view.proxies.card-columns')), isTrue);
    expect(setting().ownedSettings, isEmpty);
  });

  testManagedWidgets(
    'an options menu can hand back an owned Clash key absent from current YAML',
    (tester) async {
      const unprovided = Profile(
        id: 8,
        label: 'Provider',
        type: ProfileType.url,
        autoUpdateDuration: Duration.zero,
      );
      container = ProviderContainer(
        overrides: [
          profilesProvider.overrideWith(() => TestProfiles([unprovided])),
          currentProfileIdProvider.overrideWithBuild((_, _) => unprovided.id),
          noCore(),
        ],
      );
      activeContainer = container;
      globalState.container = container;
      container.listen(profileHeadersActionProvider, (_, _) {});
      container.read(appSettingProvider.notifier).update(
        (state) => state.copyWith(ownedSettings: {'clash.log-level'}),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            child: Scaffold(
              body: ConfigOptionsItem<LogLevel>(
                title: (_) => 'Log level',
                managedKey: 'clash.log-level',
                selector: patchClashConfigProvider.select(
                  (state) => state.logLevel,
                ),
                onChanged: (ref, value) => ref
                    .read(patchClashConfigProvider.notifier)
                    .update((state) => state.copyWith(logLevel: value)),
                options: LogLevel.values,
                textBuilder: (value) => value.name,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(container.read(settingReleasableProvider('clash.log-level')), isFalse);
      final current = container.read(patchClashConfigProvider).logLevel.name;
      await tester.tap(find.text(current));
      await tester.pumpAndSettle();
      expect(find.text('Hand back to provider'), findsOneWidget);
      await tester.tap(find.text('Hand back to provider'));
      await tester.pumpAndSettle();
      expect(container.read(appSettingProvider).ownedSettings, isEmpty);
    },
  );

  testManagedWidgets('one row in diagnostics hands every setting back', (
    tester,
  ) async {
    await pumpGeneral(tester);
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            ownedSettings: {'app.minimizeOnExit', 'clash.allow-lan'},
            minimizeOnExit: false,
          ),
        );
    await tester.pumpAndSettle();

    final handBack = find.text('Hand settings back to provider');
    // A built list item can still be outside the visible viewport.
    // Scroll until its center actually receives pointer events.
    await tester.scrollUntilVisible(
      handBack.hitTestable(),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(handBack.hitTestable(), findsOneWidget);
    await tester.tap(handBack.hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(setting().ownedSettings, isEmpty);
    expect(setting().minimizeOnExit, isTrue);
  });

  Future<void> pumpTheme(WidgetTester tester, String view) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final styled = Profile(
      id: 2,
      label: 'Plan',
      type: ProfileType.url,
      autoUpdateDuration: Duration.zero,
      providerHeaders: {'flclashx-view': view},
    );
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles([styled])),
        currentProfileIdProvider.overrideWithBuild((_, _) => styled.id),
        noCore(),
      ],
    );
    activeContainer = container;
    globalState.container = container;
    container
        .read(viewSizeProvider.notifier)
        .update((_) => const Size(1000, 3000));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ThemeView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testManagedWidgets('the theme key dims the appearance block', (tester) async {
    await pumpTheme(tester, 'app.theme:dark');

    expect(
      find.ancestor(
        of: find.text('Appearance'),
        matching: find.byType(Opacity),
      ),
      findsOneWidget,
    );
    expect(
      find.ancestor(
        of: find.text('Theme mode'),
        matching: find.byType(Opacity),
      ),
      findsNothing,
    );
  });

  testManagedWidgets('the hint shows only on a page with a managed row', (
    tester,
  ) async {
    await pumpGeneral(tester);
    expect(
      find.text(
        'Dimmed settings with a closed lock are set by your subscription. '
        'Tap one to change it yourself.',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ProxiesSetting()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ManagedSettingsHint), findsOneWidget);
    expect(find.textContaining('Dimmed settings'), findsNothing);
  });

  Finder lock({required bool locked}) => find.byWidgetPredicate(
    (widget) => widget is SettingLock && widget.locked == locked,
  );

  testManagedWidgets(
    'a provider row shows a closed lock, a taken-over one an open one',
    (tester) async {
      await pumpGeneral(tester);
      expect(
        find.descendant(of: row(), matching: lock(locked: true)),
        findsOneWidget,
      );
      expect(lock(locked: false), findsNothing);
      expect(find.textContaining('An open lock marks'), findsNothing);

      container
          .read(appSettingProvider.notifier)
          .update(
            (state) => state.copyWith(
              ownedSettings: {'app.minimizeOnExit', 'clash.allow-lan'},
            ),
          );
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: row(), matching: lock(locked: true)),
        findsNothing,
      );
      // The taken-over row of a subscription setting keeps the pair honest:
      // an open lock and the accent title say the value is the user's now,
      // and the hand-back stays in the context menu.
      expect(
        find.descendant(of: row(), matching: lock(locked: false)),
        findsOneWidget,
      );
      expect(find.textContaining('An open lock marks'), findsNothing);
    },
  );

  testManagedWidgets('a locked theme block shows its lock once, not on nested rows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const colored = Profile(
      id: 3,
      label: 'Plan',
      type: ProfileType.url,
      autoUpdateDuration: Duration.zero,
      providerHeaders: {'flclashx-view': 'app.color:#FF5733'},
    );
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles([colored])),
        currentProfileIdProvider.overrideWithBuild((_, _) => colored.id),
        noCore(),
      ],
    );
    activeContainer = container;
    globalState.container = container;
    container
        .read(viewSizeProvider.notifier)
        .update((_) => const Size(1000, 3000));
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ThemeView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SettingLock), findsOneWidget);
  });

  testManagedWidgets('a card that opts out keeps its menu but shows no lock', (
    tester,
  ) async {
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles([profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
        noCore(),
      ],
    );
    activeContainer = container;
    globalState.container = container;
    container
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(ownedSettings: {'app.minimizeOnExit'}),
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          child: ManagedSetting(
            settingKey: 'app.minimizeOnExit',
            showsLock: false,
            child: Text('Card'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SettingLock), findsNothing);
    expect(
      find.ancestor(
        of: find.text('Card'),
        matching: find.byType(ContextMenuRegion),
      ),
      findsOneWidget,
    );
  });

  testManagedWidgets(
    'column ownership survives profile switches and config restart',
    (tester) async {
      const managed = Profile(
        id: 51,
        label: 'Managed',
        type: ProfileType.url,
        autoUpdateDuration: Duration.zero,
        providerHeaders: {
          'flclashz-view': 'proxies.type:list;proxies.card-columns:4',
        },
      );
      const unmanaged = Profile(
        id: 52,
        label: 'Unmanaged',
        type: ProfileType.url,
        autoUpdateDuration: Duration.zero,
      );

      ProviderContainer createContainer({Config? config}) {
        return ProviderContainer(
          overrides: [
            profilesProvider.overrideWith(
              () => TestProfiles([managed, unmanaged]),
            ),
            if (config == null)
              currentProfileIdProvider.overrideWithBuild(
                (_, _) => managed.id,
              )
            else
              ...buildConfigOverrides(config),
            noCore(),
          ],
        );
      }

      void attach(ProviderContainer next) {
        container = next;
        activeContainer = next;
        globalState.container = next;
        next.listen(configProvider, (_, _) {});
        next.listen(profileHeadersActionProvider, (_, _) {});
      }

      Future<void> settleProviders() async {
        await tester.pump();
        await tester.pumpAndSettle();
      }

      const key = 'view.proxies.card-columns';
      attach(createContainer());
      await settleProviders();

      expect(
        container.read(proxiesStyleSettingProvider).cardColumns,
        4,
      );
      expect(container.read(settingLockedProvider(key)), isTrue);

      container.read(managedSettingsActionProvider.notifier).takeOver(key);
      container.read(proxiesStyleSettingProvider.notifier).update(
        (state) => state.copyWith(cardColumns: 2),
      );
      await settleProviders();

      expect(
        container.read(proxiesStyleSettingProvider).cardColumns,
        2,
      );
      expect(setting().ownedSettings, contains(key));
      final ownedConfig = Config.fromJson(
        Map<String, Object?>.from(
          jsonDecode(jsonEncode(container.read(configProvider).toJson()))
              as Map,
        ),
      );

      container.dispose();
      attach(createContainer(config: ownedConfig));
      await settleProviders();

      expect(
        container.read(proxiesStyleSettingProvider).cardColumns,
        2,
      );
      expect(setting().ownedSettings, contains(key));
      expect(container.read(settingReleasableProvider(key)), isTrue);

      container.read(currentProfileIdProvider.notifier).value = unmanaged.id;
      await settleProviders();
      expect(
        container.read(proxiesStyleSettingProvider).cardColumns,
        2,
      );
      expect(setting().ownedSettings, contains(key));
      expect(container.read(managedSettingsProvider), isNot(contains(key)));

      container.read(currentProfileIdProvider.notifier).value = managed.id;
      await settleProviders();
      expect(
        container.read(proxiesStyleSettingProvider).cardColumns,
        2,
      );
      expect(container.read(settingReleasableProvider(key)), isTrue);

      container.read(managedSettingsActionProvider.notifier).release(key);
      await settleProviders();
      expect(
        container.read(proxiesStyleSettingProvider).cardColumns,
        4,
      );
      expect(setting().ownedSettings, isNot(contains(key)));
      expect(setting().headerBackup['proxies.card-columns'], 2);

      final releasedConfig = Config.fromJson(
        Map<String, Object?>.from(
          jsonDecode(jsonEncode(container.read(configProvider).toJson()))
              as Map,
        ),
      );
      container.dispose();
      attach(createContainer(config: releasedConfig));
      await settleProviders();

      expect(
        container.read(proxiesStyleSettingProvider).cardColumns,
        4,
      );
      expect(setting().ownedSettings, isNot(contains(key)));
      expect(setting().headerBackup['proxies.card-columns'], 2);

      container.read(currentProfileIdProvider.notifier).value = unmanaged.id;
      await settleProviders();
      expect(
        container.read(proxiesStyleSettingProvider).cardColumns,
        2,
      );

      container.read(currentProfileIdProvider.notifier).value = managed.id;
      await settleProviders();
      expect(
        container.read(proxiesStyleSettingProvider).cardColumns,
        4,
      );
    },
  );

  testManagedWidgets(
    'inherited additional Mihomo settings ask before local takeover',
    (tester) async {
      const managed = Profile(
        id: 61,
        label: 'Managed',
        type: ProfileType.url,
        autoUpdateDuration: Duration.zero,
      );
      container = ProviderContainer(
        overrides: [
          profilesProvider.overrideWith(() => TestProfiles([managed])),
          currentProfileIdProvider.overrideWithBuild((_, _) => managed.id),
        ],
      );
      activeContainer = container;
      globalState.container = container;
      container.read(viewSizeProvider.notifier).value = const Size(1000, 1000);
      container.read(yamlSectionSourcesProvider.notifier).set(
        yamlSectionSourcesOf(
          managed.id,
          {'tun': {'endpoint-independent-nat': false}},
        ),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            child: Consumer(
              builder: (context, ref, _) {
                final editor = AdditionalMihomoEditor(
                  profileId: managed.id,
                  destination: AdditionalMihomoDestination.tun,
                );
                final state = editor.snapshot(ref, watch: true);
                return app_ui.generateSection(items: editor.rows(context, ref, state));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The row is named in plain language; the core path travels in its
      // description line, not as the title.
      final row = find.widgetWithText(
        ListTile,
        'Endpoint-independent NAT',
      );
      expect(row, findsOneWidget);
      expect(
        find.textContaining('(tun.endpoint-independent-nat)'),
        findsOneWidget,
      );

      Map<String, Object> saved() =>
          decodeAdditionalSettings(
            container
                .read(profilesProvider)
                .getProfile(managed.id)!
                .overrides
                .additionalSettingsYaml,
          );

      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text('Managed by your provider'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(saved(), isEmpty);
      expect(find.byType(SimpleDialog), findsNothing);

      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      // The boolean pick opens as the side sheet every other choice carries.
      expect(find.byType(SelectionSheet<bool>), findsOneWidget);
      await tester.tap(find.text('enabled'));
      await tester.pumpAndSettle();
      expect(
        saved(),
        {'tun.endpoint-independent-nat': true},
      );

      await tester.tap(row, buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hand back to provider'));
      await tester.pumpAndSettle();
      expect(saved(), isEmpty);
    },
  );

  testManagedWidgets(
    'an owned boolean Mihomo row flips in place with the shared switch',
    (tester) async {
      const owned = Profile(
        id: 62,
        label: 'Owned',
        type: ProfileType.url,
        autoUpdateDuration: Duration.zero,
        overrides: ProfileOverrides(
          additionalSettingsYaml: 'tun.endpoint-independent-nat: true',
        ),
      );
      container = ProviderContainer(
        overrides: [
          profilesProvider.overrideWith(() => TestProfiles([owned])),
          currentProfileIdProvider.overrideWithBuild((_, _) => owned.id),
        ],
      );
      activeContainer = container;
      globalState.container = container;
      container.read(viewSizeProvider.notifier).value = const Size(1000, 1000);
      container.read(yamlSectionSourcesProvider.notifier).set(
        yamlSectionSourcesOf(owned.id, const {}),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            child: Consumer(
              builder: (context, ref, _) {
                final editor = AdditionalMihomoEditor(
                  profileId: owned.id,
                  destination: AdditionalMihomoDestination.tun,
                );
                final state = editor.snapshot(ref, watch: true);
                return app_ui.generateSection(items: editor.rows(context, ref, state));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final row = find.widgetWithText(
        ListTile,
        'Endpoint-independent NAT',
      );
      expect(row, findsOneWidget);
      // The owned row carries an enabled switch, not the disabled read-out
      // a tap had to answer with a two-option dialog.
      final switchFinder = find.descendant(
        of: row,
        matching: find.byType(CommonSwitch),
      );
      expect(switchFinder, findsOneWidget);
      expect(tester.widget<CommonSwitch>(switchFinder).value, isTrue);
      expect(tester.widget<CommonSwitch>(switchFinder).onChanged, isNotNull);

      await tester.tap(switchFinder);
      await tester.pumpAndSettle();
      expect(
        decodeAdditionalSettings(
          container
              .read(profilesProvider)
              .getProfile(owned.id)!
              .overrides
              .additionalSettingsYaml,
        ),
        {'tun.endpoint-independent-nat': false},
      );
      expect(find.byType(SimpleDialog), findsNothing);
    },
  );


  // Provider hand-back must preserve unrelated profile-owned overrides across profile reloads.
  testManagedWidgets(
    'inherited geodata mode asks before local takeover',
    (tester) async {
      const managed = Profile(
        id: 71,
        label: 'Managed',
        type: ProfileType.url,
        autoUpdateDuration: Duration.zero,
        overrides: ProfileOverrides(
          additionalSettingsYaml: 'profile.store-fake-ip: true',
        ),
      );
      container = ProviderContainer(
        overrides: [
          profilesProvider.overrideWith(() => TestProfiles([managed])),
          currentProfileIdProvider.overrideWithBuild((_, _) => managed.id),
        ],
      );
      activeContainer = container;
      globalState.container = container;
      container.read(viewSizeProvider.notifier).value = const Size(1000, 1000);
      container.read(yamlSectionSourcesProvider.notifier).set(
        yamlSectionSourcesOf(managed.id, {'geodata-mode': false}),
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            child: Scaffold(
              body: ProfileGeoModeItem(
                profileId: managed.id,
                applied: false,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final row = find.widgetWithText(ListTile, 'Geodata format');
      expect(row, findsOneWidget);
      expect(find.byType(SettingLock), findsOneWidget);

      Map<String, Object> saved() => decodeAdditionalSettings(
        container
            .read(profilesProvider)
            .getProfile(managed.id)!
            .overrides
            .additionalSettingsYaml,
      );

      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(find.text('DAT'));
      await tester.pumpAndSettle();
      expect(find.text('Managed by your provider'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(saved(), {'profile.store-fake-ip': true});

      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.tap(find.text('DAT'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change'));
      await tester.pumpAndSettle();
      expect(saved(), {
        'profile.store-fake-ip': true,
        'geodata-mode': true,
      });

      await tester.tap(row, buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hand back to provider'));
      await tester.pumpAndSettle();
      expect(saved(), {'profile.store-fake-ip': true});

    },
  );

  testManagedWidgets('a long value reads on one line in a quarter-wider box', (
    tester,
  ) async {
    // At 800 dp wide the box takes 35% of the screen, capped at 225 dp, and
    // the label stays on a single line — the tooltip carries the full text.
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const label = 'a server list far too long for the value box to hold';
    container = ProviderContainer();
    activeContainer = container;
    globalState.container = container;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(
          child: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SettingValue(value: 1, label: label),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final box = tester.widget<ConstrainedBox>(
      find
          .ancestor(
            of: find.text(label),
            matching: find.byType(ConstrainedBox),
          )
          .first,
    );
    expect(box.constraints.maxWidth, 225.0);
    final text = tester.widget<Text>(find.text(label));
    expect(text.maxLines, 1);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(find.byTooltip(label), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}
