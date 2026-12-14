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

  test('the compact settings reach the service journal beside the core journal', () {
    if (!Platform.isWindows) return;
    final journal = navigation.getItems().singleWhere(
      (item) => item.label == PageLabel.serviceJournal,
    );
    expect(journal.glyph, AppGlyphs.clipboardList);
    // The wide window keeps its sidebar row ...
    expect(journal.modes, contains(NavigationItemMode.desktop));
    // ... and the compact window carries the journal in its settings
    // more-section, after the core journal it groups with.
    expect(journal.modes, contains(NavigationItemMode.moreFull));
    // The dock keeps its five destinations; the journal lives in settings.
    expect(journal.modes, isNot(contains(NavigationItemMode.mobile)));
  });

  test('simple mode keeps hiding the connections page', () {
    if (!Platform.isWindows) return;
    final connections = navigation
        .getItems(simple: true)
        .singleWhere((item) => item.label == PageLabel.connections);
    // The footer-menu rows in the settings follow the page's own mode list,
    // so simple mode keeps the page hidden everywhere at once.
    expect(connections.modes, isEmpty);
  });

  test('simple mode hides the service journal everywhere', () {
    if (!Platform.isWindows) return;
    final journal = navigation
        .getItems(simple: true)
        .singleWhere((item) => item.label == PageLabel.serviceJournal);
    // The journal leaves both its entries at once: the sidebar row and the
    // settings more-section row both follow the item's own mode list.
    expect(journal.modes, isEmpty);
  });

  Future<ProviderContainer> pumpTools(
    WidgetTester tester, {
    required Size viewSize,
    bool sidebarExpanded = true,
    bool simple = false,
  }) async {
    tester.view.physicalSize = viewSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        // The mode the item list is built for, pinned here so the
        // more-section tests walk one coherent client shape.
        simpleModeProvider.overrideWithValue(simple),
        navigationItemsStateProvider.overrideWithValue(
          NavigationItemsState(value: navigation.getItems(simple: simple)),
        ),
        appSettingProvider.overrideWithBuild(
          (_, _) => AppSettingProps(sidebarExpanded: sidebarExpanded),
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

  testWidgets('the compact settings carry the traffic statistics and the service journal', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    await pumpTools(tester, viewSize: const Size(500, 800));

    // The sidebar footer that carries traffic statistics only exists in the
    // wide window, so the settings more-section offers the page instead; the
    // service journal joins it after the resources block.
    expect(
      find.text(currentAppLocalizations.forkTrafficStatistics),
      findsOneWidget,
    );
    expect(find.byGlyph(AppGlyphs.speed), findsOneWidget);
    expect(
      find.text(currentAppLocalizations.forkServiceJournal),
      findsOneWidget,
    );
    expect(find.byGlyph(AppGlyphs.clipboardList), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the laptop-range settings carry the footer menu the icons-only sidebar hides', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    await pumpTools(tester, viewSize: const Size(700, 800));

    // The sidebar footer only renders inside an expanded desktop sidebar, and
    // the laptop sidebar stays icons-only, so connections and traffic
    // statistics — the two pages the footer carries that settings lack — get
    // their rows in the more-section instead.
    expect(find.text(currentAppLocalizations.connections), findsOneWidget);
    expect(find.byGlyph(AppGlyphs.network), findsOneWidget);
    expect(
      find.text(currentAppLocalizations.forkTrafficStatistics),
      findsOneWidget,
    );
    expect(find.byGlyph(AppGlyphs.speed), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a collapsed desktop sidebar hands the footer menu to the settings too', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    await pumpTools(
      tester,
      viewSize: const Size(1400, 1000),
      sidebarExpanded: false,
    );

    // Collapsing the desktop sidebar hides the footer the same way the laptop
    // range does, so the settings more-section keeps the entries alive.
    expect(find.text(currentAppLocalizations.connections), findsOneWidget);
    expect(
      find.text(currentAppLocalizations.forkTrafficStatistics),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the wide window keeps traffic and the journal in their wide entries', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    await pumpTools(tester, viewSize: const Size(1400, 1000));

    // The wide window's more-section stays empty: the expanded sidebar footer
    // keeps the only traffic and connections entries, and the sidebar keeps
    // the journal row, exactly as before.
    expect(
      find.text(currentAppLocalizations.forkTrafficStatistics),
      findsNothing,
    );
    expect(find.text(currentAppLocalizations.connections), findsNothing);
    expect(
      find.text(currentAppLocalizations.forkServiceJournal),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the simple compact settings carry no engineering rows', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    await pumpTools(tester, viewSize: const Size(500, 800), simple: true);

    // Simple mode empties the journal, the connections and the resources
    // items, so the more-section has no engineering entries to carry, and
    // the traffic row that hung beside the resources block goes with it.
    expect(
      find.text(currentAppLocalizations.forkTrafficStatistics),
      findsNothing,
    );
    expect(
      find.text(currentAppLocalizations.forkServiceJournal),
      findsNothing,
    );
    expect(find.text(currentAppLocalizations.connections), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the simple laptop settings carry the traffic row the footer hands over', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    await pumpTools(tester, viewSize: const Size(700, 800), simple: true);

    // The laptop range takes the footer's menu over into the more-section;
    // the traffic page stays open to the simple client, so its row hands
    // over the same way, while the connections item keeps empty under
    // simple mode.
    expect(
      find.text(currentAppLocalizations.forkTrafficStatistics),
      findsOneWidget,
    );
    expect(find.text(currentAppLocalizations.connections), findsNothing);
    expect(tester.takeException(), isNull);
  });
}