import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/connection/requests.dart';
import 'package:fl_clash/views/logs.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late ValueNotifier<bool> visible;

  setUp(() {
    container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(TestProfiles.new)],
    );
    globalState.container = container;
    container.read(viewSizeProvider.notifier).update(
      (_) => const Size(1400, 1000),
    );
    visible = ValueNotifier(true);
  });

  tearDown(() {
    visible.dispose();
    container.dispose();
  });

  Future<void> mount(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: ValueListenableBuilder<bool>(
            valueListenable: visible,
            child: page,
            builder: (_, enabled, child) => TickerMode(
              enabled: enabled,
              child: child!,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> advance(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pumpAndSettle();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('hidden Mihomo log view catches up without rendering interim records',
      (tester) async {
    final notifier = container.read(logsProvider.notifier);
    notifier.value = FixedList<Log>(20, list: [
      const Log(payload: 'first log', dateTime: '2026-01-01 00:00:00'),
    ]);
    await mount(tester, const LogsView());

    List<String> rendered() => tester
        .widgetList<LogItem>(find.byType(LogItem))
        .map((item) => item.log.payload)
        .toList();

    expect(rendered(), contains('first log'));
    for (var index = 0; index < 2; index++) {
      visible.value = false;
      await tester.pump();
      final payload = 'hidden log $index';
      notifier.value = notifier.value.append(
        Log(payload: payload, dateTime: '2026-01-01 00:00:01'),
      );
      await advance(tester);
      expect(rendered(), isNot(contains(payload)));
      expect(container.read(logsProvider).list.last.payload, payload);
      visible.value = true;
      await tester.pump();
      await advance(tester);
      expect(rendered(), contains(payload));
    }
    await unmount(tester);
  });

  testWidgets('hidden request view catches up without rendering interim records',
      (tester) async {
    TrackerInfo request(String id) => TrackerInfo(
      id: id,
      start: DateTime.utc(2026),
      metadata: Metadata(
        network: 'tcp',
        host: '$id.test',
        destinationIP: '1.1.1.1',
        destinationPort: '443',
        process: 'curl',
      ),
      chains: const ['Proxy'],
      rule: 'DOMAIN',
      rulePayload: '$id.test',
    );
    final notifier = container.read(requestsProvider.notifier);
    notifier.value = FixedList<TrackerInfo>(20, list: [request('first')]);
    await mount(tester, const RequestsView());

    expect(find.textContaining('first.test'), findsWidgets);
    for (var index = 0; index < 2; index++) {
      visible.value = false;
      await tester.pump();
      final id = 'hidden-$index';
      notifier.addRequest(request(id));
      await advance(tester);
      expect(find.textContaining('$id.test'), findsNothing);
      expect(container.read(requestsProvider).list.last.id, id);
      visible.value = true;
      await tester.pump();
      await advance(tester);
      expect(find.textContaining('$id.test'), findsWidgets);
    }
    await unmount(tester);
  });
}
