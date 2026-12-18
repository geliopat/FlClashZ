import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

Profile _profile({
  required Duration left,
  String? renew,
  String? service,
  int id = 1,
  int upload = 0,
  int download = 0,
  int total = 0,
}) => Profile(
  id: id,
  label: 'Plan',
  type: ProfileType.url,
  url: 'https://sub.example/x',
  autoUpdateDuration: const Duration(hours: 24),
  subscriptionInfo: SubscriptionInfo(
    expire: DateTime.now().add(left).millisecondsSinceEpoch ~/ 1000,
    upload: upload,
    download: download,
    total: total,
  ),
  providerHeaders: {
    'flclashx-buyplan': ?renew,
    'flclashx-servicename': ?service,
  },
);

class _FakeNotifications implements NotificationPort {
  final shown = <({String title, String body, String? url})>[];
  bool available = true;

  @override
  Future<bool> show({
    required String title,
    required String body,
    required String channelName,
    String? url,
  }) async {
    if (!available) {
      return false;
    }
    shown.add((title: title, body: body, url: url));
    return true;
  }
}

void main() {
  late ProviderContainer container;
  late _FakeNotifications notifications;

  setUp(() {
    notifications = _FakeNotifications();
    notificationPort = notifications;
    addTearDown(() => notificationPort = null);
  });

  Future<void> pumpHost(WidgetTester tester) async {
    const size = Size(1000, 800);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(() => TestProfiles([]))],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.listen(appSettingProvider, (_, _) {});
    container.read(viewSizeProvider.notifier).update((_) => size);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: Scaffold(body: SizedBox.shrink())),
      ),
    );
    await tester.pump();
  }

  ProfilesAction action() => container.read(profilesActionProvider.notifier);

  testWidgets('three days before the end the system is told, with the link', (
    tester,
  ) async {
    await pumpHost(tester);
    final l10n = currentAppLocalizations;

    await action().noticeSubscriptionExpiry(
      _profile(
        left: const Duration(days: 2, hours: 3),
        renew: 'https://pay.example/renew',
        service: 'MyVPN',
      ),
    );
    await tester.pump();

    expect(notifications.shown, [
      (
        title: 'MyVPN',
        body: l10n.subscriptionExpiresInDays(3),
        url: 'https://pay.example/renew',
      ),
    ]);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('without system notifications a dialog offers to renew', (
    tester,
  ) async {
    await pumpHost(tester);
    notifications.available = false;
    final l10n = currentAppLocalizations;

    unawaited(
      action().noticeSubscriptionExpiry(
        _profile(
          left: const Duration(days: 2, hours: 3),
          renew: 'https://pay.example/renew',
          service: 'MyVPN',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('MyVPN'), findsOneWidget);
    expect(find.text(l10n.subscriptionExpiresInDays(3)), findsOneWidget);
    expect(find.widgetWithText(TextButton, l10n.renew), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, l10n.confirm));
    await tester.pumpAndSettle();
    expect(find.text('MyVPN'), findsNothing);
  });

  testWidgets('each step is said once; far-off or missing ends never', (
    tester,
  ) async {
    await pumpHost(tester);
    final l10n = currentAppLocalizations;
    final soon = _profile(left: const Duration(hours: 5));

    await action().noticeSubscriptionExpiry(soon);
    await action().noticeSubscriptionExpiry(soon);
    await action().noticeSubscriptionExpiry(
      _profile(left: const Duration(days: 30), id: 2),
    );
    await action().noticeSubscriptionExpiry(
      const Profile(id: 3, autoUpdateDuration: Duration.zero),
    );

    expect(notifications.shown.map((n) => n.body), [
      l10n.subscriptionExpiresInDays(1),
    ]);
  });

  testWidgets('a notice for one profile keeps the records of the others', (
    tester,
  ) async {
    await pumpHost(tester);
    final l10n = currentAppLocalizations;
    final first = _profile(left: const Duration(days: 1, hours: 3));
    final second = _profile(left: const Duration(days: 2, hours: 3), id: 2);
    Iterable<String> recorded() =>
        container.read(appSettingProvider).subscriptionNotices.keys;

    await action().noticeSubscriptionExpiry(first);
    await action().noticeSubscriptionExpiry(second);
    await action().noticeSubscriptionExpiry(first);
    await action().noticeSubscriptionExpiry(second);

    expect(notifications.shown.map((n) => n.body), [
      l10n.subscriptionExpiresInDays(3),
      l10n.subscriptionExpiresInDays(3),
    ]);
    expect(recorded(), unorderedEquals(['1:d3', '2:d3']));

    await action().noticeSubscriptionExpiry(
      _profile(left: const Duration(hours: 5)),
    );

    expect(notifications.shown.last.body, l10n.subscriptionExpiresInDays(1));
    expect(recorded(), unorderedEquals(['1:d1', '2:d3']));
  });

  testWidgets('under two hours the notice says so, the last step', (
    tester,
  ) async {
    await pumpHost(tester);
    final l10n = currentAppLocalizations;

    await action().noticeSubscriptionExpiry(
      _profile(left: const Duration(hours: 1, minutes: 30)),
    );

    expect(notifications.shown.single.body, l10n.subscriptionExpiresInHours);
  });

  testWidgets('an expired plan says so, without a link to renew', (
    tester,
  ) async {
    await pumpHost(tester);
    final l10n = currentAppLocalizations;

    await action().noticeSubscriptionExpiry(
      _profile(left: const Duration(days: -2)),
    );

    expect(notifications.shown.single.body, l10n.subscriptionExpired);
    expect(notifications.shown.single.url, isNull);
  });

  testWidgets('the traffic steps speak at ninety and ninety-nine percent', (
    tester,
  ) async {
    await pumpHost(tester);
    final l10n = currentAppLocalizations;

    // Under the first step the plan stays quiet, even with an end near.
    await action().noticeSubscriptionExpiry(
      _profile(left: const Duration(days: 30), upload: 40, download: 45, total: 100),
    );
    expect(notifications.shown, isEmpty);

    await action().noticeSubscriptionExpiry(
      _profile(left: const Duration(days: 30), upload: 45, download: 46, total: 100),
    );
    await action().noticeSubscriptionExpiry(
      _profile(left: const Duration(days: 30), upload: 45, download: 46, total: 100),
    );
    expect(notifications.shown.map((n) => n.body), [
      l10n.subscriptionTraffic90Used,
    ]);

    await action().noticeSubscriptionExpiry(
      _profile(left: const Duration(days: 30), upload: 50, download: 50, total: 100),
    );
    expect(notifications.shown.last.body, l10n.subscriptionTraffic99Used);
  });

  testWidgets('an unlimited quota and a missing one never speak of traffic', (
    tester,
  ) async {
    await pumpHost(tester);

    // The quota is unlimited: the expiry step still may, the traffic one not.
    await action().noticeSubscriptionExpiry(
      _profile(left: const Duration(days: 30), upload: 900, download: 900),
    );
    await action().noticeSubscriptionExpiry(
      const Profile(id: 2, autoUpdateDuration: Duration.zero),
    );

    expect(notifications.shown, isEmpty);
  });

  testWidgets('the traffic step speaks even without an end date', (
    tester,
  ) async {
    await pumpHost(tester);
    final l10n = currentAppLocalizations;

    await action().noticeSubscriptionExpiry(
      const Profile(
        id: 4,
        autoUpdateDuration: Duration.zero,
        subscriptionInfo: SubscriptionInfo(
          upload: 10,
          download: 85,
          total: 100,
        ),
      ),
    );

    expect(notifications.shown.single.body, l10n.subscriptionTraffic90Used);
  });
}
