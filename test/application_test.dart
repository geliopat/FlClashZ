import 'package:fl_clash/application.dart';
import 'package:fl_clash/manager/hotkey_manager.dart';
import 'package:fl_clash/manager/manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _leaf = SizedBox.shrink();

Widget? _childOf(Widget widget) {
  return switch (widget) {
    AppEnvManager(:final child) => child,
    LocaleManager(:final child) => child,
    StatusManager(:final child) => child,
    ThemeManager(:final child) => child,
    WindowManager(:final child) => child,
    TrayManager(:final child) => child,
    HotKeyManager(:final child) => child,
    ProxyManager(:final child) => child,
    AppStateManager(:final child) => child,
    CoreManager(:final child) => child,
    ConnectivityManager(:final child) => child,
    WindowHeaderContainer(:final child) => child,
    _ => null,
  };
}

List<Type> _chainFrom(Widget root) {
  final types = <Type>[];
  Widget? current = root;
  while (current != null && current is! SizedBox) {
    types.add(current.runtimeType);
    current = _childOf(current);
  }
  return types;
}

Widget? _innermostChildOf(Widget root) {
  Widget? current = root;
  Widget? previous;
  while (current != null && current is! SizedBox) {
    previous = current;
    current = _childOf(current);
  }
  return current ?? previous;
}

Widget _stack() {
  return buildManagerStack(onConnectivityChanged: (_) async {}, child: _leaf);
}

void main() {
  test('the manager stack nests in ownership order', () {
    expect(_chainFrom(_stack()), [
      AppEnvManager,
      LocaleManager,
      StatusManager,
      ThemeManager,
      WindowManager,
      TrayManager,
      HotKeyManager,
      ProxyManager,
      AppStateManager,
      CoreManager,
      ConnectivityManager,
      WindowHeaderContainer,
    ]);
  });

  test('Core is mounted before the connectivity callback can fire', () {
    final chain = _chainFrom(_stack());

    expect(
      chain.indexOf(CoreManager),
      lessThan(chain.indexOf(ConnectivityManager)),
      reason: 'connectivity changes read Core-backed state',
    );
  });

  test('the app content stays the innermost child', () {
    expect(
      _innermostChildOf(_stack()),
      same(_leaf),
      reason: 'every manager must wrap the app content, not replace it',
    );
  });
}
