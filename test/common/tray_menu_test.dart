import 'dart:io';

import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/common/app_ports.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/l10n_labels.dart';
import 'package:fl_clash/common/tray.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/zapret.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:riverpod/riverpod.dart';
import 'package:tray/tray.dart';

import '../helpers/app_paths.dart';
import '../helpers/preferences.dart';

class _TrayZapret extends ZapretController {
  _TrayZapret({this.running = false});
  final bool running;

  @override
  ZapretState build() => ZapretState(running: running);
}

const _channel = MethodChannel('tray');

HotKeyAction _bind(HotAction action, PhysicalKeyboardKey key) {
  return HotKeyAction(
    action: action,
    key: key.usbHidUsage,
    modifiers: const {KeyboardModifier.control, KeyboardModifier.shift},
  );
}

TrayState _trayState({
  bool isStart = false,
  bool tunEnable = false,
  bool systemProxy = false,
  bool autoLaunch = false,
  bool showTrayTitle = false,
  bool monochromeTrayIcon = true,
  bool safeMode = false,
  Mode mode = Mode.rule,
  List<Group> groups = const [],
  Map<HotAction, HotKeyAction> hotKeys = const {},
  bool globalModeAllowed = true,
  bool onlyTun = false,
}) {
  return TrayState(
    mode: mode,
    port: 7890,
    autoLaunch: autoLaunch,
    systemProxy: systemProxy,
    tunEnable: tunEnable,
    isStart: isStart,
    groups: groups,
    selectedMap: const {},
    showTrayTitle: showTrayTitle,
    monochromeTrayIcon: monochromeTrayIcon,
    safeMode: safeMode,
    hotKeys: hotKeys,
    globalModeAllowed: globalModeAllowed,
    onlyTun: onlyTun,
  );
}

List<Map<Object?, Object?>> _items(MethodCall? call) {
  final menu = (call?.arguments as Map?)?['menu'] as List?;
  return menu?.cast<Map<Object?, Object?>>() ?? const [];
}

Map<Object?, Object?> _item(MethodCall? call, String label) {
  return _items(call).firstWhere((item) => item['label'] == label);
}

List<String> _labels(MethodCall? call) {
  return _items(call).map((item) => item['label']).whereType<String>().toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> calls;
  late ProviderContainer container;
  late AppTray tray;

  late Directory root;

  setUpAll(() async {
    root = Directory.systemTemp.createTempSync('tray_menu_test');
    await useAppPaths(root);
    await AppLocalizations.load(const Locale('en'));
  });

  tearDownAll(() {
    // The shared system temp dir is not exclusively ours; another suite running
    // alongside this one can take the tree out from under the teardown, either
    // before the check or between the check and the delete.
    try {
      if (root.existsSync()) {
        root.deleteSync(recursive: true);
      }
    } on FileSystemException {
      return;
    }
  });

  setUp(() async {
    // The tray plugin gates its platform calls on the target platform.
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await mockPreferences();
    calls = [];
    tray = AppTray();
    container = ProviderContainer(overrides: [
      zapretControllerProvider.overrideWith(_TrayZapret.new),
    ]);
    Tray.instance.resetForTesting();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          return true;
        });
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    container.dispose();
  });

  MethodCall? showCall() {
    for (final call in calls.reversed) {
      if (call.method == 'show') {
        return call;
      }
    }
    return null;
  }

  Future<void> update(TrayState trayState, {AppTray? on}) {
    return (on ?? tray).update(
      trayState: trayState,
      traffic: const Traffic(),
      read: container.read,
    );
  }

  test(
    'SystemAction.updateTray builds the menu without reading itself',
    () async {
      globalState.container = container;
      trayPort = tray;
      addTearDown(() => trayPort = null);

      await container.read(systemActionProvider.notifier).updateTray();

      expect(showCall(), isNotNull);
      expect(_labels(showCall()), contains(currentAppLocalizations.exit));
    },
  );

  test('builds the stopped menu without the running-only toggles', () async {
    await update(_trayState());

    final labels = _labels(showCall());
    final l10n = currentAppLocalizations;
    expect(labels, contains(l10n.show));
    expect(labels, contains(l10n.start));
    expect(labels, isNot(contains(l10n.autoLaunch)));
    expect(labels, isNot(contains(l10n.copyEnvVar)));
    expect(labels, contains(l10n.exit));
    expect(labels.indexOf(l10n.restart), labels.indexOf(l10n.exit) - 1);
    expect(labels, isNot(contains(l10n.tun)));
    expect(labels, isNot(contains(l10n.systemProxy)));
  });

  test('adds TUN and system proxy toggles once the core is running', () async {
    await update(_trayState(isStart: true));

    final labels = _labels(showCall());
    final l10n = currentAppLocalizations;
    expect(labels, contains(l10n.stop), reason: 'start flips to stop');
    expect(labels, contains(l10n.tun));
    expect(labels, contains(l10n.systemProxy));
  });

  test('onlytun leaves the TUN and system proxy toggles out', () async {
    await update(_trayState(isStart: true, onlyTun: true));

    final labels = _labels(showCall());
    final l10n = currentAppLocalizations;
    expect(labels, contains(l10n.stop));
    expect(labels, isNot(contains(l10n.tun)));
    expect(labels, isNot(contains(l10n.systemProxy)));
  });

  group('safe mode', () {
    test('keeps the full menu', () async {
      await update(_trayState(isStart: true, safeMode: true));

      final labels = _labels(showCall());
      final l10n = currentAppLocalizations;
      expect(labels, contains(l10n.stop));
      expect(labels, contains(l10n.tun));
      expect(labels, contains(l10n.systemProxy));
    });

    test('names the mode in the tooltip and ships the safe icon', () async {
      await update(_trayState(isStart: true, safeMode: true));

      final arguments = showCall()!.arguments as Map;
      final l10n = currentAppLocalizations;
      expect(arguments['toolTip'], l10n.safeModeAppTitle(appName));
      final icon = arguments['icon'] as Map;
      expect(icon['path'], endsWith('assets/images/tray/windows/status_4.ico'));
    });
  });

  test('offers every outbound mode as a menu entry', () async {
    await update(_trayState(mode: Mode.global));

    final checkedModes = _items(showCall())
        .where((item) => item['checked'] == true)
        .map((item) => item['label'])
        .toList();
    expect(checkedModes, contains(Intl.message(Mode.global.name)));
  });

  test('drops the mode choice when the panel forbids global mode', () async {
    await update(_trayState(globalModeAllowed: false));

    final labels = _labels(showCall());
    for (final mode in Mode.values) {
      expect(labels, isNot(contains(Intl.message(mode.name))));
    }
  });

  test('sends icon, tooltip and menu in a single show call', () async {
    await update(_trayState(isStart: true, tunEnable: true));

    final showCalls = calls.where((call) => call.method == 'show').toList();
    expect(showCalls, hasLength(1));

    final arguments = showCalls.single.arguments as Map;
    expect(arguments['toolTip'], appName);
    expect(arguments['menu'], isNotEmpty);
    final icon = arguments['icon'] as Map;
    expect(icon['isTemplate'], isFalse);
    expect(icon['size'], 16);
    expect(icon['path'], endsWith('assets/images/tray/windows/status_3.ico'));
  });

  test('skips the platform call when the tray state is unchanged', () async {
    await update(_trayState(isStart: true));
    await update(_trayState(isStart: true));

    expect(calls.where((call) => call.method == 'show'), hasLength(1));
  });

  test('menu item ids are stable across identical rebuilds', () async {
    await update(_trayState());
    final first = _items(showCall()).map((item) => item['id']).toList();

    Tray.instance.resetForTesting();
    calls.clear();

    await update(_trayState());
    final second = _items(showCall()).map((item) => item['id']).toList();

    expect(second, first);
    expect(first.first, 1024);
  });

  test('a pick beyond the hundred takes the last place', () {
    final group = Group(
      name: 'Big',
      type: GroupType.Selector,
      all: [for (var i = 0; i < 300; i++) Proxy(name: 'P$i', type: 'Direct')],
    );

    final shown = group.trayProxies('P250');

    expect(shown, hasLength(trayProxyLimit));
    expect(shown.first.name, 'P0');
    expect(shown.last.name, 'P250');
    expect(group.trayProxies('P5').last.name, 'P99');
  });

  test('shows each bound hotkey dimmed beside its entry', () async {
    await update(
      _trayState(
        isStart: true,
        hotKeys: {
          HotAction.view: _bind(HotAction.view, PhysicalKeyboardKey.keyV),
          HotAction.globalMode: _bind(
            HotAction.globalMode,
            PhysicalKeyboardKey.keyG,
          ),
          HotAction.tun: _bind(HotAction.tun, PhysicalKeyboardKey.keyT),
        },
      ),
    );

    final l10n = currentAppLocalizations;
    final call = showCall();
    expect(_item(call, l10n.show)['detail'], 'Ctrl+Shift+V');
    expect(_item(call, Mode.global.label)['detail'], 'Ctrl+Shift+G');
    expect(_item(call, l10n.tun)['detail'], 'Ctrl+Shift+T');
    expect(_item(call, l10n.exit), isNot(contains('detail')));
    expect(_item(call, Mode.rule.label), isNot(contains('detail')));
  });

  test('gets a plain icon, no group submenus and no speed toggle', () async {
    await update(
      _trayState(
        isStart: true,
        groups: [
          const Group(
            name: 'Proxy',
            type: GroupType.Selector,
            all: [Proxy(name: 'A', type: 'Direct')],
          ),
        ],
      ),
    );

    final arguments = showCall()!.arguments as Map;
    expect((arguments['icon'] as Map)['isTemplate'], isFalse);
    expect(
      _items(showCall()).where((item) => item['type'] == 'submenu'),
      isEmpty,
    );
    expect(
      _labels(showCall()),
      isNot(contains(currentAppLocalizations.speedStatistics)),
    );
    expect(
      _labels(showCall()),
      isNot(contains(currentAppLocalizations.monochromeIcon)),
    );
    expect(_labels(showCall()), isNot(contains(HotAction.delayTest.label)));
  });

  test('has one combined start/stop entry, even for Zapret alone', () async {
    await update(_trayState());
    final l10n = currentAppLocalizations;
    expect(_labels(showCall()), contains(l10n.start));
    expect(_labels(showCall()), isNot(contains('Zapret')));
    expect(_item(showCall(), l10n.start)['type'], 'action');

    container.dispose();
    container = ProviderContainer(overrides: [
      zapretControllerProvider.overrideWith(() => _TrayZapret(running: true)),
    ]);
    await update(_trayState());
    expect(_labels(showCall()), contains(l10n.stop));
    expect(_labels(showCall()), isNot(contains(l10n.start)));
    expect(_labels(showCall()), isNot(contains('Zapret')));
  });

  test('joins modifiers with + in the hotkey hints', () async {
    await update(
      _trayState(
        hotKeys: {
          HotAction.view: _bind(HotAction.view, PhysicalKeyboardKey.keyV),
        },
      ),
    );

    expect(
      _item(showCall(), currentAppLocalizations.show)['detail'],
      'Ctrl+Shift+V',
    );
  });
}