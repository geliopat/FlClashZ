import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_profiles.dart';

/// Off the global Core, whose transport another file in a bundle may leave open.
class _NoProfileBaseCore extends Mock implements CoreHandlerInterface {
  @override
  Future<ProfileBase> getProfileBase(String path) =>
      Future.error(StateError('no Core in this test'));
}

/// One lockable setting of the Proxies page: the key the app owns it under,
/// the field of [ProxiesStyleProps] that holds it, a value the subscription
/// names, and a different value the person can take it over with.
const _cases = <({
  String key,
  String field,
  String header,
  Object provider,
  Object local,
})>[
  (
    key: 'view.proxies.type',
    field: 'type',
    header: 'proxies.type:tab',
    provider: ProxiesType.tab,
    local: ProxiesType.list,
  ),
  (
    key: 'view.proxies.sort',
    field: 'sortType',
    header: 'proxies.sort:delay',
    provider: ProxiesSortType.delay,
    local: ProxiesSortType.none,
  ),
  (
    key: 'view.proxies.card-columns',
    field: 'cardColumns',
    header: 'proxies.card-columns:4',
    provider: 4,
    local: 2,
  ),
  (
    key: 'view.proxies.group-columns',
    field: 'groupColumns',
    header: 'proxies.group-columns:3',
    provider: 3,
    local: 5,
  ),
  (
    key: 'view.proxies.icon',
    field: 'iconStyle',
    header: 'proxies.icon:plain',
    provider: ProxiesIconStyle.plain,
    local: ProxiesIconStyle.filled,
  ),
  (
    key: 'view.proxies.card',
    field: 'cardType',
    header: 'proxies.card:compact',
    provider: ProxyCardType.compact,
    local: ProxyCardType.normal,
  ),
  (
    key: 'view.proxies.hidetimeout',
    field: 'hideTimeoutProxies',
    header: 'proxies.hidetimeout:true',
    provider: true,
    local: false,
  ),
];

Object _valueOf(ProxiesStyleProps state, String field) => switch (field) {
  'type' => state.type,
  'sortType' => state.sortType,
  'cardColumns' => state.cardColumns,
  'groupColumns' => state.groupColumns,
  'iconStyle' => state.iconStyle,
  'cardType' => state.cardType,
  'hideTimeoutProxies' => state.hideTimeoutProxies,
  _ => throw StateError('no proxies style field $field'),
};

ProxiesStyleProps _withValue(ProxiesStyleProps state, String field, Object value) =>
    switch (field) {
      'type' => state.copyWith(type: value as ProxiesType),
      'sortType' => state.copyWith(sortType: value as ProxiesSortType),
      'cardColumns' => state.copyWith(cardColumns: value as int),
      'groupColumns' => state.copyWith(groupColumns: value as int),
      'iconStyle' => state.copyWith(iconStyle: value as ProxiesIconStyle),
      'cardType' => state.copyWith(cardType: value as ProxyCardType),
      'hideTimeoutProxies' => state.copyWith(hideTimeoutProxies: value as bool),
      _ => throw StateError('no proxies style field $field'),
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every lockable Proxies setting is covered', () {
    expect(
      _cases.map((entry) => entry.key).toSet(),
      proxiesPageKeys,
      reason: 'a key added to proxiesPageKeys needs its own case here',
    );
  });

  for (final entry in _cases) {
    testWidgets('${entry.key} locks, is taken over and is handed back', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final profile = Profile(
        id: 90,
        label: 'Provider',
        type: ProfileType.url,
        autoUpdateDuration: Duration.zero,
        providerHeaders: {'flclashz-view': entry.header},
      );
      final container = ProviderContainer(
        overrides: [
          profilesProvider.overrideWith(() => TestProfiles([profile])),
          currentProfileIdProvider.overrideWithBuild((_, _) => profile.id),
          coreHandlerProvider.overrideWithValue(
            CoreController.scoped(_NoProfileBaseCore()),
          ),
        ],
      );
      addTearDown(container.dispose);
      globalState.container = container;
      container.listen(appSettingProvider, (_, _) {});
      container.listen(profileHeadersActionProvider, (_, _) {});
      // The proxies style is an autoDispose provider. With nothing listening,
      // the value the header lands is dropped with the provider and the next
      // read hands back the defaults, so the lock below would be tested
      // against a page that never saw the subscription.
      container.listen(proxiesStyleSettingProvider, (_, _) {});
      await tester.pump();
      await tester.pumpAndSettle();

      Object value() => _valueOf(
        container.read(proxiesStyleSettingProvider),
        entry.field,
      );

      // Lock: the header names this key and nothing else on the page.
      expect(value(), entry.provider, reason: 'the header value must land');
      expect(container.read(managedSettingsProvider), contains(entry.key));
      expect(container.read(settingLockedProvider(entry.key)), isTrue);
      expect(container.read(settingReleasableProvider(entry.key)), isFalse);
      for (final other in proxiesPageKeys.difference({entry.key})) {
        expect(
          container.read(settingLockedProvider(other)),
          isFalse,
          reason: '$entry.header must not lock $other',
        );
      }

      // Takeover: the person's own value wins and stays through re-applies.
      container
          .read(managedSettingsActionProvider.notifier)
          .takeOver(entry.key);
      container.read(proxiesStyleSettingProvider.notifier).update(
        (state) => _withValue(state, entry.field, entry.local),
      );
      await tester.pumpAndSettle();

      expect(value(), entry.local);
      expect(container.read(settingLockedProvider(entry.key)), isFalse);
      expect(container.read(settingReleasableProvider(entry.key)), isTrue);

      // Release: the header value comes back and the key is the
      // subscription's again.
      container.read(managedSettingsActionProvider.notifier).release(entry.key);
      await tester.pumpAndSettle();

      expect(
        value(),
        entry.provider,
        reason: 'handing the key back must re-apply the header',
      );
      expect(container.read(appSettingProvider).ownedSettings, isNot(contains(entry.key)));
      expect(container.read(settingLockedProvider(entry.key)), isTrue);
      expect(container.read(settingReleasableProvider(entry.key)), isFalse);
    });
  }
}
