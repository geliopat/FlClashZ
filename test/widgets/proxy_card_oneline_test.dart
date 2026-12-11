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

/// The throughput control that used to stand in the card's name row. The
/// redesign moved single-server measurement into the context menu, so no card
/// carries the glyph any more; the finder stays as a regression guard.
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

  testWidgets('the normal card stacks download, upload and delay in its '
      'metrics column', (tester) async {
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
                height: getItemHeight(ProxyCardType.normal),
                child: const ProxyCard(
                  groupName: 'group',
                  testUrl: _testUrl,
                  proxy: Proxy(name: _pinned, type: 'Shadowsocks'),
                  groupType: GroupType.Selector,
                  type: ProxyCardType.normal,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byType(ProxyCard);
    final delay = find.text('123 ms');
    expect(find.byType(SelectionBadge), findsNothing);
    final commonCard = tester.widget<CommonCard>(find.descendant(
      of: card, matching: find.byType(CommonCard),
    ));
    expect(commonCard.isSelected, isTrue);
    expect(commonCard.tintsSelection, isTrue);
    expect(commonCard.outlinesSelection, isTrue);
    // Before the first measurement the speed rows keep their shape with an
    // em dash, so the column never jumps when a result arrives.
    final down = find.textContaining('↓');
    final up = find.textContaining('↑');
    expect(down, findsOneWidget);
    expect(up, findsOneWidget);
    expect(tester.widget<Text>(down).data, contains('—'));
    expect(tester.widget<Text>(up).data, contains('—'));
    // The three metrics read top to bottom: download, upload, delay.
    final downRect = tester.getRect(down);
    final upRect = tester.getRect(up);
    final delayRect = tester.getRect(delay);
    expect(downRect.bottom, lessThanOrEqualTo(upRect.top));
    expect(upRect.bottom, lessThanOrEqualTo(delayRect.top));
    // The redesign measures a single server only from the context menu, so
    // the unmeasured card carries no speed glyph anywhere — no empty icon.
    expect(speedAffordance(), findsNothing);
    expect(tester.getSize(card).height, getItemHeight(ProxyCardType.normal));

    (container.read(speedTestProvider.notifier) as _CardSpeedController)
        .showResult();
    await tester.pumpAndSettle();
    expect(speedAffordance(), findsNothing);
    // 12 Mbps is 1.5 MB/s and 5 Mbps is 625 KB/s: the card reads in bytes.
    final measuredDown = find.textContaining('↓ 1.5');
    final measuredUp = find.textContaining('↑ 625');
    expect(measuredDown, findsOneWidget);
    expect(measuredUp, findsOneWidget);
    // The rows keep their places: only the values change, the delay does not
    // move, and each speed reads in its own tone.
    expect(tester.getRect(measuredDown).center.dy,
        closeTo(downRect.center.dy, 1));
    expect(tester.getRect(measuredUp).center.dy,
        closeTo(upRect.center.dy, 1));
    expect(tester.getRect(delay), delayRect);
    expect(tester.widget<Text>(measuredDown).style?.color,
        NetworkTone.download.of(tester.element(measuredDown)));
    expect(tester.widget<Text>(measuredUp).style?.color,
        NetworkTone.upload.of(tester.element(measuredUp)));
    expect(tester.takeException(), isNull);
  }, skip: !Platform.isWindows);

  testWidgets('the normal card keeps the twelve pixel reserve between its '
      'text column and its metrics column', (tester) async {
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
                height: getItemHeight(ProxyCardType.normal),
                child: const ProxyCard(
                  groupName: 'group',
                  testUrl: _testUrl,
                  proxy: Proxy(name: _pinned, type: 'Shadowsocks'),
                  groupType: GroupType.Selector,
                  type: ProxyCardType.normal,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byType(ProxyCard);
    // The reserve is the row's own spacing: the name column is Expanded and
    // the metrics column sizes to its glyphs, so the single spacing-bearing
    // row on the normal card IS the reserve, and it reads the twelve the
    // owner asked for — the double six pixel gap the group buttons carry.
    expect(
      find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (widget) => widget is Row && widget.spacing == 12,
        ),
      ),
      findsOneWidget,
    );
    // The old eight pixel reserve is gone for good.
    expect(
      find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (widget) => widget is Row && widget.spacing == 8,
        ),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  // The redesign gives every composition two decisions: which rows it
  // carries and whether a check mark stands on it. No composition carries a
  // check mark any more, and only the normal one carries a speed — the
  // metrics column is its own. This walks the whole card enum so a shape
  // change reaching another type cannot pass unnoticed.
  testWidgets('no card carries a check mark and only the normal one carries '
      'a metrics column', (tester) async {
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
      expect(delay, findsOneWidget, reason: reason);
      // Every card offers the full name on hover, however long it is.
      expect(tooltipWith(_pinned), findsOneWidget, reason: reason);
      // The selection shows through tint and outline, never a check mark.
      expect(find.byType(SelectionBadge), findsNothing, reason: reason);
      final speed = find.textContaining('↓ 1.5');
      if (type == ProxyCardType.normal) {
        expect(speed, findsOneWidget, reason: reason);
        expect(find.textContaining('↑ 625'), findsOneWidget, reason: reason);
        // The metrics column stacks download above delay.
        expect(
          tester.getRect(speed).bottom,
          lessThanOrEqualTo(tester.getRect(delay).top),
          reason: reason,
        );
      } else {
        // Compact and row never grow a speed, measured or not.
        expect(speed, findsNothing, reason: reason);
        expect(find.textContaining('↑'), findsNothing, reason: reason);
        expect(speedAffordance(), findsNothing, reason: reason);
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
                height: getItemHeight(ProxyCardType.normal),
                child: const ProxyCard(
                  groupName: 'group',
                  testUrl: _testUrl,
                  proxy: Proxy(
                    name: _pinned,
                    type: 'Shadowsocks',
                    serverDescription: description,
                  ),
                  groupType: GroupType.Selector,
                  type: ProxyCardType.normal,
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

  testWidgets('a pinned one-line fallback card keeps the delay beside the '
      'name and no check mark', (tester) async {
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
                height: getItemHeight(ProxyCardType.row),
                child: const ProxyCard(
                  groupName: 'group',
                  testUrl: _testUrl,
                  proxy: Proxy(name: _pinned, type: 'Shadowsocks'),
                  groupType: GroupType.Fallback,
                  type: ProxyCardType.row,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SelectionBadge), findsNothing);
    final delay = tester.getRect(find.text('123 ms'));
    final card = tester.getRect(find.byType(ProxyCard));
    // The delay rides the name line, inside the card.
    expect(delay.right, lessThanOrEqualTo(card.right));
    expect(delay.top, greaterThanOrEqualTo(card.top));
    expect(delay.bottom, lessThanOrEqualTo(card.bottom));
  });
}