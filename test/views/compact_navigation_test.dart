import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/app_glyphs.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:fl_clash/views/tools.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/glyph_finders.dart';
import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

/// Entry points the compact Windows window needs: every page that used to
/// live behind the sidebar stays reachable once the window shrinks past the
/// mobile breakpoint and the dock replaces it.
void main() {
  test('the compact window reaches the whole Zapret page through the dock', () {
    if (!Platform.isWindows) return;
    final items = navigation.getItems();
    final zapret = items.singleWhere(
      (item) => item.label == PageLabel.zapret,
    );
    expect(zapret.glyph, AppGlyphs.shieldOff);
    // The wide window keeps its sidebar row ...
    expect(zapret.modes, contains(NavigationItemMode.desktop));
    // ... and the compact window carries the page in its dock.
    expect(zapret.modes, contains(NavigationItemMode.mobile));
  });

  test('simple mode keeps the Zapret dock entry', () {
    if (!Platform.isWindows) return;
    final zapret = navigation
        .getItems(simple: true)
        .singleWhere((item) => item.label == PageLabel.zapret);
    // Simple mode already keeps the Windows engine navigation; the compact
    // entry follows the same rule.
    expect(zapret.modes, contains(NavigationItemMode.mobile));
  });

  Future<ProviderContainer> pumpTools(
    WidgetTester tester, {
    required Size viewSize,
  }) async {
    tester.view.physicalSize = viewSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        navigationItemsStateProvider.overrideWithValue(
          NavigationItemsState(value: navigation.getItems()),
        ),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    container.read(viewSizeProvider.notifier).value = viewSize;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const TestApp(child: ToolsView()),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('the compact settings carry traffic statistics beside resources', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    await pumpTools(tester, viewSize: const Size(500, 800));

    // The sidebar footer that carries traffic statistics only exists in the
    // wide window, so the settings more-section offers the page instead.
    expect(
      find.text(currentAppLocalizations.forkTrafficStatistics),
      findsOneWidget,
    );
    expect(find.byGlyph(AppGlyphs.speed), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the wide window keeps traffic statistics in its sidebar footer', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    await pumpTools(tester, viewSize: const Size(1400, 1000));

    // The wide window's more-section stays empty and the footer keeps the
    // only traffic entry, exactly as before.
    expect(
      find.text(currentAppLocalizations.forkTrafficStatistics),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}