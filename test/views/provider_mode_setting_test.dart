import 'dart:convert';

import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/config/general.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

void main() {
  test('local provider mode defaults off and survives config round trip', () {
    final defaults = AppSettingProps.fromJson({});
    expect(defaults.localProviderMode, isFalse);
    final enabled = defaults.copyWith(localProviderMode: true);
    expect(enabled, isNot(defaults));
    final restored = AppSettingProps.fromJson(
      jsonDecode(jsonEncode(enabled.toJson())) as Map<String, Object?>,
    );
    expect(restored.localProviderMode, isTrue);
    expect(enabled.copyWith(localProviderMode: false).localProviderMode, isFalse);
  });

  testWidgets('subscription provider mode is read-only and restores local choice',
      (tester) async {
    const ordinary = Profile(id: 1, autoUpdateDuration: Duration.zero);
    final managed = ordinary.copyWith(
      id: 2, providerHeaders: {'flclashz-special': 'clientmode:full'},
    );
    final forcedOff = ordinary.copyWith(
      id: 3, providerHeaders: {'flclashz-special': 'clientmode:simple'},
    );
    final container = ProviderContainer(overrides: [
      profilesProvider.overrideWith(() => TestProfiles([ordinary, managed, forcedOff])),
    ]);
    addTearDown(container.dispose);
    globalState.container = container;
    container.listen(currentProfileIdProvider, (_, _) {});
    container.read(currentProfileIdProvider.notifier).value = ordinary.id;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: TestApp(
        locale: const Locale('en'),
        child: Scaffold(body: ListView(children: [
          generateSection(items: const [ProviderModeItem()]),
        ])),
      ),
    ));
    await tester.pumpAndSettle();
    CommonSwitch toggle() => tester.widget<CommonSwitch>(find.byType(CommonSwitch));
    final title = find.text('Provider mode');
    expect(toggle().value, isFalse);
    expect(toggle().onChanged, isNotNull);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(container.read(providerModeProvider), isTrue);
    expect(container.read(appSettingProvider).localProviderMode, isTrue);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(container.read(providerModeProvider), isFalse);

    container.read(currentProfileIdProvider.notifier).value = managed.id;
    await tester.pumpAndSettle();
    expect(toggle().value, isTrue);
    expect(toggle().onChanged, isNull);
    expect(toggle().readOnlyState, isTrue);
    expect(find.byType(SettingLock), findsOneWidget);
    expect(tester.widget<SettingLock>(find.byType(SettingLock)).locked, isTrue);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.byType(SettingLock), findsOneWidget);
    expect(container.read(providerModeProvider), isTrue);
    expect(container.read(appSettingProvider).localProviderMode, isFalse);

    container.read(currentProfileIdProvider.notifier).value = ordinary.id;
    await tester.pumpAndSettle();
    expect(toggle().value, isFalse);
    expect(toggle().onChanged, isNotNull);
    expect(find.byType(SettingLock), findsNothing);
    await tester.tap(title);
    await tester.pumpAndSettle();
    container.read(currentProfileIdProvider.notifier).value = forcedOff.id;
    await tester.pumpAndSettle();
    expect(toggle().value, isFalse);
    expect(toggle().onChanged, isNull);
    expect(toggle().readOnlyState, isTrue);
    expect(find.byType(SettingLock), findsOneWidget);
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(container.read(providerModeProvider), isFalse);
    expect(container.read(appSettingProvider).localProviderMode, isTrue);
    // Refresh removes the policy without changing the selected profile.
    container.read(profilesProvider.notifier).updateProfile(
      forcedOff.id, (profile) => profile.copyWith(providerHeaders: {}),
    );
    await tester.pumpAndSettle();
    expect(toggle().value, isTrue);
    expect(toggle().onChanged, isNotNull);
    expect(find.byType(SettingLock), findsNothing);
    container.read(currentProfileIdProvider.notifier).value = ordinary.id;
    await tester.pumpAndSettle();
    expect(toggle().value, isTrue);
    expect(container.read(appSettingProvider).localProviderMode, isTrue);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
