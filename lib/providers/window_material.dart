import 'dart:async';
import 'dart:io';
import 'dart:ui' show Brightness, Color;

import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window/window.dart';

const windowMaterials = [
  WindowEffect.none,
  WindowEffect.mica,
  WindowEffect.micaAlt,
  WindowEffect.acrylic,
];

WindowEffect parseWindowMaterial(String? name) =>
    switch (name) {
      'mica' => WindowEffect.mica,
      'micaAlt' => WindowEffect.micaAlt,
      'acrylic' => WindowEffect.acrylic,
      _ => WindowEffect.none,
    };

const _key = 'theme.windowMaterial';

final windowMaterialPreferenceProvider = FutureProvider<WindowEffect>((ref) async {
  if (!Platform.isWindows) return WindowEffect.none;
  try {
    final prefs = await SharedPreferences.getInstance();
    return parseWindowMaterial(prefs.getString(_key));
  } catch (_) {
    return WindowEffect.none;
  }
});

Future<void> saveWindowMaterial(WidgetRef ref, WindowEffect effect) async {
  if (!Platform.isWindows || !windowMaterials.contains(effect)) return;
  final prefs = await SharedPreferences.getInstance();
  if (!await prefs.setString(_key, effect.name)) {
    throw StateError('Unable to save window material');
  }
  if (ref.context.mounted) ref.invalidate(windowMaterialPreferenceProvider);
}

/// Coalesce related native notifications without persisting an effective
/// fallback as the user's chosen material. Retry on the next visible transition.
class WindowMaterialRecovery with WindowListener {
  WindowMaterialRecovery(this.onRefresh);

  final void Function() onRefresh;
  Timer? _timer;
  bool _disposed = false;
  bool _hidden = false;
  bool _minimized = false;
  bool _focused = true;

  void _cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void _schedule() {
    _cancel();
    if (_hidden || _minimized || !_focused) return;
    _timer = Timer(const Duration(milliseconds: 150), () {
      _timer = null;
      if (!_disposed) onRefresh();
    });
  }

  @override
  void onWindowEvent(WindowEvent event) {
    if (_disposed) return;
    switch (event) {
      case WindowEvent.focus:
        // Backdrop/display notifications can arrive after the user switches
        // to a game. Never reapply the effect until this window is active.
        _focused = true;
        _minimized = false;
        _schedule();
      case WindowEvent.restore:
        _minimized = false;
        _schedule();
      case WindowEvent.maximize:
        if (_minimized) {
          _minimized = false;
          _schedule();
        }
      case WindowEvent.show:
        _hidden = false;
        _schedule();
      case WindowEvent.backdropChanged:
        _schedule();
      case WindowEvent.hide:
        _hidden = true;
        _focused = false;
        _cancel();
      case WindowEvent.minimize:
        _minimized = true;
        _focused = false;
        _cancel();
      case WindowEvent.blur:
        _focused = false;
        _cancel();
      default:
        break;
    }
  }

  void dispose() {
    _disposed = true;
    _cancel();
  }
}

/// Only expose a translucent Flutter surface after the native plugin accepts
/// the requested effect. A missing plugin or an unsupported OS stays opaque.
final windowMaterialProvider = FutureProvider<WindowEffect>((ref) async {
  if (!Platform.isWindows) return WindowEffect.none;
  final brightness = ref.watch(currentBrightnessProvider);
  final requested = await ref.watch(windowMaterialPreferenceProvider.future);
  if (!ref.mounted) return WindowEffect.none;
  if (requested != WindowEffect.none) {
    final recovery = WindowMaterialRecovery(() {
      if (ref.mounted) ref.invalidateSelf();
    });
    desktopWindow.addListener(recovery);
    ref.onDispose(() {
      desktopWindow.removeListener(recovery);
      recovery.dispose();
    });
  }
  try {
    await desktopWindow.ensureInitialized();
    final supported = await desktopWindow.isEffectSupported(requested);
    if (!ref.mounted) return WindowEffect.none;
    final effect = supported ? requested : WindowEffect.none;
    if (!supported) {
      commonPrint.log(
        'Window material ${requested.name} is not supported',
        logLevel: LogLevel.warning,
      );
    }
    await desktopWindow.setEffect(
      effect,
      brightness: brightness,
      tint: effect == WindowEffect.acrylic
          ? brightness == Brightness.dark
              ? const Color(0x99202020)
              : const Color(0x99F0F0F0)
          : null,
    );
    return effect;
  } catch (error) {
    if (ref.mounted) {
      commonPrint.log(
        'Window material ${requested.name} apply failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      try {
        await desktopWindow.setEffect(WindowEffect.none, brightness: brightness);
      } catch (fallbackError) {
        commonPrint.log(
          'Window material fallback failed: ${compactError(fallbackError)}',
          logLevel: LogLevel.warning,
        );
      }
    }
    return WindowEffect.none;
  }
});
