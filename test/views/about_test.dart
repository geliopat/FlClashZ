import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/zapret_components.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/list.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/button.dart';
import 'package:fl_clash/views/about.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../helpers/test_app.dart';

class _MockCore extends Mock implements CoreHandlerInterface {}

void main() {
  late ProviderContainer container;
  late _MockCore core;

  setUp(() {
    core = _MockCore();
    when(() => core.getCoreVersion()).thenAnswer((_) async => 'v1.19.32');
    when(() => core.invokeMethod<Map<String, dynamic>>(
      method: CoreMethod.getCoreIdentity,
    )).thenAnswer((_) async => null);
    container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        coreStatusProvider.overrideWithBuild((_, _) => CoreStatus.connected),
      ],
    );
    globalState.container = container;
    globalState.packageInfo = PackageInfo(
      appName: appName,
      packageName: packageName,
      version: '1.2.3',
      buildNumber: '7',
    );
    addTearDown(container.dispose);
  });

  Future<void> pump(WidgetTester tester, {ThemeData? theme}) async {
    tester.view.physicalSize = const Size(600, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          theme: theme,
          locale: const Locale('en'),
          child: const AboutView(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows the app and core versions as badges', (tester) async {
    await pump(tester);

    expect(find.text('FlClashZ v1.2.3'), findsOneWidget);
    expect(find.text('Mihomo'), findsOneWidget);
    expect(find.text('GPL-3.0'), findsOneWidget);
    expect(find.text('Check for updates'), findsOneWidget);
  });

  testWidgets('keeps the running core revision and component versions in the hero', (tester) async {
    when(() => core.invokeMethod<Map<String, dynamic>>(
      method: CoreMethod.getCoreIdentity,
    )).thenAnswer((_) async => {'version': 'v1.19.34-z.6'});
    await pump(tester);

    final coreBadge = find.text('FlClashZ Core v1.19.34-z.6');
    expect(coreBadge, findsOneWidget);
    final coreTooltip = find.ancestor(of: coreBadge, matching: find.byType(Tooltip));
    expect(coreTooltip, findsOneWidget);
    expect(tester.widget<Tooltip>(coreTooltip).message,
        'https://github.com/geliopat/Clash.Meta/releases');
    expect(find.text('GPL-3.0'), findsOneWidget);
    expect(find.text('Flowseal 2: ${installedZapretComponents['Flowseal 2']}'), findsOneWidget);
    expect(find.text('Дополнительные Lua/kinlay0: ${installedZapretComponents['Дополнительные Lua/kinlay0']}'), findsOneWidget);

    for (final title in ['FlClashX', 'Mihomo']) {
      final row = find.ancestor(of: find.text(title), matching: find.byType(DecorationListItem));
      expect(row, findsOneWidget);
      expect(find.ancestor(of: find.text(title), matching: find.byType(Tooltip)), findsNothing);
    }
    expect(find.text('github.com/chen08209/FlClash'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows an explicit bundled core revision', (tester) async {
    when(() => core.invokeMethod<Map<String, dynamic>>(
      method: CoreMethod.getCoreIdentity,
    )).thenAnswer((_) async => {
      'version': '',
      'bundledVersion': 'v1.19.34-z.6',
      'engineRevision': '60e54c2047e0fc8cc08940189ded5b5842fa8d5b',
    });
    await pump(tester);

    expect(find.text('FlClashZ Core v1.19.34-z.6 · bundled'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('version badges have the expected repository links', (tester) async {
    await pump(tester);

    final links = <String, String>{
      'FlClashZ v1.2.3': 'https://github.com/geliopat/FlClashZ',
      'GPL-3.0': 'https://www.gnu.org/licenses/gpl-3.0.html',
      'Flowseal 2: ${installedZapretComponents['Flowseal 2']}':
          'https://github.com/Flowseal/zapret-discord-youtube',
      'Дополнительные Lua/kinlay0: ${installedZapretComponents['Дополнительные Lua/kinlay0']}':
          'https://github.com/geliopat/zapret2-gui',
    };
    for (final entry in links.entries) {
      final badge = find.text(entry.key);
      expect(badge, findsOneWidget);
      final tooltip = find.ancestor(of: badge, matching: find.byType(Tooltip));
      expect(tooltip, findsOneWidget);
      expect(tester.widget<Tooltip>(tooltip).message, entry.value);
      final ink = find.descendant(of: tooltip, matching: find.byType(InkWell));
      expect(ink, findsOneWidget);
      expect(tester.widget<InkWell>(ink).onTap, isNotNull);
    }
    for (final (title, address) in [
      ('FlClashX', 'github.com/pluralplay/FlClashX'),
      ('Mihomo', 'github.com/MetaCubeX/mihomo'),
    ]) {
      final row = find.ancestor(
        of: find.text(title),
        matching: find.byType(DecorationListItem),
      );
      expect(row, findsOneWidget);
      expect(find.descendant(of: row, matching: find.text(address)), findsOneWidget);
      expect(tester.widget<DecorationListItem>(row).onPressed, isNotNull);
    }
  });

  testWidgets('version link pills keep their Stable 1.2.1 button appearance', (
    tester,
  ) async {
    final appearance = decodeMaterialAppearance({
      'button': {'effect': 'acrylic', 'opacity': 0, 'blur': 18, 'tint': .5},
    });
    await pump(
      tester,
      theme: ThemeData(extensions: [MaterialAppearanceTheme(appearance)]),
    );
    final link = find.text('FlClashZ v1.2.3');
    expect(link, findsOneWidget);
    expect(
      find.ancestor(of: link, matching: find.byType(LocalMaterialPane)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('lists the links and the people behind the fork', (tester) async {
    await pump(tester);

    expect(find.text('Original repository'), findsOneWidget);
    expect(find.text('github.com/chen08209/FlClash'), findsOneWidget);
    expect(find.text('github.com/MetaCubeX/mihomo'), findsOneWidget);
    expect(find.text('github.com/pluralplay/FlClashX'), findsOneWidget);
    expect(find.text('Fork author'), findsOneWidget);
    expect(find.text('pluralplay'), findsOneWidget);
    expect(find.byType(CircleAvatar), findsNWidgets(2));
    expect(find.text('x_kit_'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a core that does not answer keeps repository rows versionless', (
    tester,
  ) async {
    when(() => core.getCoreVersion()).thenThrow(StateError('not running'));
    await pump(tester);

    expect(find.text('FlClashZ v1.2.3'), findsOneWidget);
    expect(find.text('FlClashZ Core · unavailable'), findsOneWidget);
    // The two upstream rows carry a name and a link only: their version comes
    // and goes with the core, and the row that stays must not show one.
    expect(find.text('Mihomo'), findsOneWidget);
    expect(find.text('FlClashX'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^(Mihomo |FlClashX v)')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('every version pill keeps AA ink against its own fill', (
    tester,
  ) async {
    await pump(tester);

    // Both the fill and the ink are read back out of the widget tree, so this
    // measures the actual pairing rather than a palette guess: each pill's text
    // has to clear WCAG AA against the surface the pill paints behind it.
    final fills = <String, Color>{};
    for (final label in [
      'GPL-3.0',
      'Flowseal 2: ${installedZapretComponents['Flowseal 2']}',
      'FlClashZ v1.2.3',
    ]) {
      final text = tester.widget<Text>(find.text(label));
      final surface = tester.widget<ButtonMaterialSurface>(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(ButtonMaterialSurface),
        ),
      );
      fills[label] = surface.color;
      expect(
        foregroundContrast(text.style!.color!, surface.color),
        greaterThanOrEqualTo(4.5),
        reason: label,
      );
    }
    // The version pill stands with the licence and component pills beside it:
    // one neutral fill for the whole hero row, so no pill resolves its ink
    // against a fill the page never paints.
    expect(fills.values.toSet(), hasLength(1), reason: '$fills');
    expect(tester.takeException(), isNull);
  });

  testWidgets('the hero shows the installed core digest once recorded', (
    tester,
  ) async {
    // The startup identity record lands in globalState; the About page must
    // tie the installation to the release by showing the core digest.
    globalState.buildIdentity = BuildIdentity(
      appVersion: '1.2.3',
      buildNumber: '7',
      guiSha256: 'a' * 64,
      coreSha256: 'b' * 64,
    );
    addTearDown(() => globalState.buildIdentity = null);
    await pump(tester);

    expect(find.text('Core sha256: ${'b' * 64}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
