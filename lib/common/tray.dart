import 'dart:async';

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:tray/tray.dart';

import 'app_localizations.dart';
import 'l10n_labels.dart';
import 'app_ports.dart';
import 'constant.dart';
import 'keyboard.dart';
import 'provider_reader.dart';
import 'window.dart';

class AppTray implements TrayPort {
  static AppTray? _instance;

  bool _isShutDown = false;

  AppTray._internal();

  factory AppTray() {
    return _instance ??= AppTray._internal();
  }

  String getTrayIcon({
    required bool isStart,
    required bool tunEnable,
    required bool safeMode,
  }) {
    final status = switch ((safeMode, !isStart, tunEnable)) {
      (true, _, _) => 4,
      (false, true, _) => 1,
      (false, false, false) => 2,
      (false, false, true) => 3,
    };
    return 'assets/images/tray/windows/status_$status.ico';
  }

  @override
  Future<void> shutdown() async {
    _isShutDown = true;
    await Tray.instance.hide();
  }

  @override
  Future<void> update({
    required TrayState trayState,
    required Traffic traffic,
    required ProviderReader read,
  }) async {
    if (_isShutDown) {
      return;
    }
    await Tray.instance.show(
      TraySpec(
        icon: TrayIcon.asset(
          getTrayIcon(
            isStart: trayState.isStart && !trayState.suspended,
            tunEnable: trayState.tunEnable,
            safeMode: trayState.safeMode,
          ),
          isTemplate: false,
          size: 16,
        ),
        toolTip: trayState.safeMode
            ? currentAppLocalizations.safeModeAppTitle(appName)
            : appName,
        menu: _buildMenu(trayState: trayState, read: read),
      ),
    );
  }

  List<TrayMenuItem> _buildMenu({
    required TrayState trayState,
    required ProviderReader read,
  }) {
    final commonAction = read(commonActionProvider.notifier);
    final systemAction = read(systemActionProvider.notifier);
    final setupAction = read(setupActionProvider.notifier);
    final appLocalizations = currentAppLocalizations;
    String? shortcut(HotAction action) => _shortcut(trayState, action);
    final zapret = read(zapretControllerProvider);
    final running =
        trayState.isStart || zapret.running || zapret.busy;
    final showItem = TrayMenuAction(
      label: appLocalizations.show,
      icon: 'show',
      detail: shortcut(HotAction.view),
      onSelected: () {
        window.show();
      },
    );
    final restartItem = TrayMenuAction(
      label: appLocalizations.restart,
      icon: 'restart',
      enabled: read(initProvider) &&
          read(coreStatusProvider) != CoreStatus.connecting &&
          !zapret.busy &&
          !zapret.dashboardRestarting,
      onSelected: () {
        unawaited(commonAction.restartFromTray());
      },
    );
    final exitItem = TrayMenuAction(
      label: appLocalizations.exit,
      icon: 'exit',
      detail: shortcut(HotAction.exit),
      onSelected: () {
        systemAction.handleExit();
      },
    );

    return [
      showItem,
      TrayMenuAction(
        label: running ? appLocalizations.stop : appLocalizations.start,
        icon: running ? 'stop' : 'start',
        enabled: read(initProvider) && !zapret.dashboardRestarting,
        detail: shortcut(HotAction.start),
        onSelected: () => unawaited(commonAction.toggleTrayRunning()),
      ),
      if (trayState.globalModeAllowed) ...[
        const TrayMenuSeparator(),
        for (final mode in Mode.values)
          TrayMenuCheckbox(
            label: mode.label,
            checked: mode == trayState.mode,
            detail: shortcut(switch (mode) {
              Mode.rule => HotAction.ruleMode,
              Mode.global => HotAction.globalMode,
              Mode.direct => HotAction.directMode,
            }),
            onSelected: () {
              unawaited(setupAction.pickMode(mode, ask: false));
            },
          ),
      ],
      const TrayMenuSeparator(),
      if (trayState.isStart && !trayState.onlyTun) ...[
        TrayMenuCheckbox(
          label: appLocalizations.tun,
          checked: trayState.tunEnable,
          detail: shortcut(HotAction.tun),
          onSelected: systemAction.updateTun,
        ),
        TrayMenuCheckbox(
          label: appLocalizations.systemProxy,
          checked: trayState.systemProxy,
          detail: shortcut(HotAction.proxy),
          onSelected: systemAction.updateSystemProxy,
        ),
        const TrayMenuSeparator(),
      ],
      restartItem,
      exitItem,
    ];
  }

  String? _shortcut(TrayState trayState, HotAction action) {
    final hotKey = trayState.hotKeys[action];
    final key = hotKey?.key;
    if (hotKey == null || key == null) {
      return null;
    }
    return const ShortcutLabels().text(hotKey.modifiers, key);
  }
}

final appTray = AppTray();
