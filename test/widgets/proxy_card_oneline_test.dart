import 'dart:io';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/selection_mark.dart';
import 'package:fl_clash/ui/card.dart';
import 'package:fl_clash/ui/network_palette.dart';
import 'package:fl_clash/views/proxies/card.dart';
import 'package:fl_clash/views/proxies/common.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _testUrl = 'https://example.com/generate_204';
const _pinned = 'A pinned proxy with a name far too long for one line';

/// The control that starts a throughput test, which stands in the card's
/// speed corner until a measurement takes its place.
Finder speedAffordance() => find.byWidgetPredicate(
  (widget) => widget is GlyphIcon && widget.glyph == AppGlyphs.speed,
);

/// A tooltip carrying exactly the given message.
Finder tooltipWith(String message) => find.byWidgetPredicate(
  (widget) => widget is Tooltip && widget.message == message,
);

class _CardSpeedController extends SpeedTestController {
  @override
  SpeedTestState build() => const SpeedTestState();

  void showResult() {
    state = const SpeedTestState(
      results: {_pinned: ProxySpeedResult(download: 12, upload: 5)},
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('standard Windows card keeps speed on the name row and delay below', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        delayDataSourceProvider.overrideWithBuild(
          (_, _) => {_testUrl: {_pinned: 123}},
        ),
        selectedProxyNameProvider('group').overrideWithValue(_pinned),
        speedTestProvider.overrideWith(_CardSpeedController.new),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          homeBuilder: (child) => Scaffold(body: child),
          child: Align(
            alignment: Alignment.topLeft,
            child: Builder(
              builder: (_) => SizedBox(
                width: 320,
                height: getItemHeight(ProxyCardType.standard),
                child: const ProxyCard(
                  groupName: 'group',
                  testUrl: _testUrl,
                  proxy: Proxy(name: _pinned, type: 'Shadowsocks'),
                  groupType: GroupType.Selector,
                  type: ProxyCardType.standard,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byType(ProxyCard);
    final height = tester.getSize(card).height;
    final originalDelay = tester.getRect(find.text('123 ms'));
    expect(find.byType(SelectionBadge), findsNothing);
    final commonCard = tester.widget<CommonCard>(find.descendant(
      of: card, matching: find.byType(CommonCard),
    ));
    expect(commonCard.isSelected, isTrue);
    expect(commonCard.tintsSelection, isTrue);
    expect(commonCard.outlinesSelection, isTrue);
    expect(find.textContaining('↓'), findsNothing);
    expect(find.textContaining('↑'), findsNothing);
    // The corner holds the control that starts a test until there is a
    // measurement to put there instead.
    final affordance = speedAffordance();
    expect(affordance, findsOneWidget);
    final cardRect = tester.getRect(card);
    final affordanceRect = tester.getRect(affordance);
    expect(affordanceRect.left, greaterThan(cardRect.left));
    expect(affordanceRect.right, lessThanOrEqualTo(cardRect.right));
    // First row, where the measured speed goes once there is one.
    expect(affordanceRect.bottom, lessThan(originalDelay.top));
    expect(tester.getSize(card).height, height);

    (container.read(speedTestProvider.notifier) as _CardSpeedController)
        .showResult();
    await tester.pumpAndSettle();
    expect(speedAffordance(), findsNothing);
    final down = find.textContaining('↓ 12.0');
    final up = find.textContaining('↑ 5.0');
    expect(down, findsOneWidget);
    expect(up, findsOneWidget);
    expect(tester.getRect(down).center.dy,
        closeTo(tester.getRect(up).center.dy, 1));
    expect(tester.getRect(down).bottom, lessThan(originalDelay.top));
    expect(tester.getRect(find.text('123 ms')), originalDelay);
    expect(tester.getSize(card).height, height);
    expect(tester.widget<Text>(down).style?.color,
        NetworkTone.download.of(tester.element(down)));
    expect(tester.widget<Text>(up).style?.color,
        NetworkTone.upload.of(tester.element(up)));
    expect(tester.takeException(), isNull);
  }, skip: !Platform.isWindows);

  // The speed corner and the name tooltip are no longer scoped to the
  // standard card alone: the user's 2026-12-07 request moved the speed onto
  // the name row of the loose card as well. This walks the whole card enum so
  // a shape change reaching another type cannot pass unnoticed.
  testWidgets('the standard card alone loses the check mark, while the '
      'standard and loose cards lift the speed onto the name row', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        delayDataSourceProvider.overrideWithBuild(
          (_, _) => {_testUrl: {_pinned: 123}},
        ),
        selectedProxyNameProvider('group').overrideWithValue(_pinned),
        speedTestProvider.overrideWith(_CardSpeedController.new),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    (container.read(speedTestProvider.notifier) as _CardSpeedController)
        .showResult();

    for (final type in ProxyCardType.values) {
      final reason = '${type.name} card';
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TestApp(
            homeBuilder: (child) => Scaffold(body: child),
            child: Align(
              alignment: Alignment.topLeft,
              // Measured inside the tree: `getItemHeight` reads
              // `globalState.measure`, which `TestApp` initializes while it
              // builds, and this workflow runs the file with `--plain-name`,
              // so no earlier test has set it up yet.
              child: Builder(
                builder: (_) => SizedBox(
                  width: 320,
                  height: getItemHeight(type),
                  child: ProxyCard(
                    groupName: 'group',
                    testUrl: _testUrl,
                    proxy: const Proxy(name: _pinned, type: 'Shadowsocks'),
                    groupType: GroupType.Selector,
                    type: type,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final delay = find.text('123 ms');
      final speed = find.textContaining('↓ 12.0');
      expect(delay, findsOneWidget, reason: reason);
      expect(speed, findsOneWidget, reason: reason);
      // Every card offers the full name on hover, however long it is.
      expect(tooltipWith(_pinned), findsOneWidget, reason: reason);
      final badge = find.byType(SelectionBadge);
      if (type == ProxyCardType.standard) {
        // The card tints and outlines the selection instead of marking it.
        expect(badge, findsNothing, reason: reason);
        expect(
          tester.getRect(speed).bottom,
          lessThan(tester.getRect(delay).top),
          reason: reason,
        );
      } else if (type == ProxyCardType.loose) {
        // The loose card keeps its check mark but lifts the speed onto the
        // name row like the standard card does.
        expect(badge, findsOneWidget, reason: reason);
        expect(
          tester.getRect(speed).bottom,
          lessThan(tester.getRect(delay).top),
          reason: reason,
        );
      } else {
        expect(badge, findsOneWidget, reason: reason);
        expect(
          tester.getRect(speed).top,
          greaterThan(tester.getRect(delay).top),
          reason: reason,
        );
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the description row offers its full text in a tooltip', (
    tester,
  ) async {
    const description = 'A provider description far too long for one row';
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        delayDataSourceProvider.overrideWithBuild(
          (_, _) => {_testUrl: {_pinned: 123}},
        ),
        selectedProxyNameProvider('group').overrideWithValue(_pinned),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          homeBuilder: (child) => Scaffold(body: child),
          child: Align(
            alignment: Alignment.topLeft,
            child: Builder(
              builder: (_) => SizedBox(
                width: 320,
                height: getItemHeight(ProxyCardType.standard),
                child: const ProxyCard(
                  groupName: 'group',
                  testUrl: _testUrl,
                  proxy: Proxy(
                    name: _pinned,
                    type: 'Shadowsocks',
                    serverDescription: description,
                  ),
                  groupType: GroupType.Selector,
                  type: ProxyCardType.standard,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The name and the description each carry their own full text.
    expect(tooltipWith(_pinned), findsOneWidget);
    expect(tooltipWith(description), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a pinned one-line fallback card keeps the delay and the pin '
      'on the name line', (tester) async {
    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        delayDataSourceProvider.overrideWithBuild(
          (_, _) => {
            _testUrl: {_pinned: 123},
          },
        ),
        proxyNameProvider('group').overrideWithValue(_pinned),
        selectedProxyNameProvider('group').overrideWithValue(_pinned),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    tester.view.physicalSize = const Size(400, 300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          homeBuilder: (child) => Scaffold(body: child),
          child: Align(
            alignment: Alignment.topLeft,
            child: Builder(
              builder: (_) => SizedBox(
                width: 220,
                height: getItemHeight(ProxyCardType.oneline),
                child: const ProxyCard(
                  groupName: 'group',
                  testUrl: _testUrl,
                  proxy: Proxy(name: _pinned, type: 'Shadowsocks'),
                  groupType: GroupType.Fallback,
                  type: ProxyCardType.oneline,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final delay = tester.getRect(find.text('123 ms'));
    final badge = tester.getRect(find.byType(SelectionBadge));
    final card = tester.getRect(find.byType(ProxyCard));
    expect(badge.left, greaterThanOrEqualTo(delay.right));
    expect(badge.right, lessThanOrEqualTo(card.right));
    expect(delay.center.dy, moreOrLessEquals(badge.center.dy, epsilon: 1));
    expect(badge.top, greaterThanOrEqualTo(card.top));
    expect(badge.bottom, lessThanOrEqualTo(card.bottom));
  });
}
