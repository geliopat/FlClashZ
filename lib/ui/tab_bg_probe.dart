import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Debug-only probe for the tab-switch background glitches. Enabled with
/// `--dart-define=FLCLASHZ_TAB_BG_PROBE`; a release build folds the const to
/// false and the whole probe away with it. Every page switch is logged to the
/// console and to `events.log`, and the wrapped area is snapshotted around
/// the switch so the frames can be compared off-screen. Probe failures never
/// propagate: a broken snapshot must not break the app being observed.
const kTabBgProbe = bool.fromEnvironment('FLCLASHZ_TAB_BG_PROBE');

class TabBgProbe {
  TabBgProbe._();

  static final TabBgProbe instance = TabBgProbe._();

  static final DateTime _start = DateTime.now();

  BuildContext? _context;
  int _switch = 0;

  Directory get _dir => Directory(
    '${Platform.environment['TEMP'] ?? Directory.systemTemp.path}'
    '${Platform.pathSeparator}flclashz-tabbg',
  );

  void attach(BuildContext context) => _context = context;

  /// Logs one page switch and snapshots the area around it. [from] and [to]
  /// are page labels for the log only.
  void noteSwitch(String from, String to) {
    if (!kTabBgProbe) return;
    final number = ++_switch;
    _log('switch #$number: $from -> $to');
    for (final (label, atMs) in const [
      ('start', 0),
      ('mid', 120),
      ('late', 300),
      ('end', 520),
    ]) {
      Future.delayed(Duration(milliseconds: atMs), () {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _capture(number, from, to, label, atMs),
        );
      });
    }
  }

  void _log(String message) {
    final offset = DateTime.now().difference(_start);
    final line = '[tabbg +${offset.inMsString}] $message';
    debugPrint(line);
    try {
      final dir = _dir;
      if (!dir.existsSync()) dir.createSync(recursive: true);
      File('${dir.path}${Platform.pathSeparator}events.log')
          .writeAsStringSync('$line\n', mode: FileMode.append);
    } catch (error) {
      debugPrint('[tabbg] logging failed: $error');
    }
  }

  Future<void> _capture(
    int number,
    String from,
    String to,
    String label,
    int atMs,
  ) async {
    try {
      final boundary = _context?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) return;
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ImageByteFormat.png);
      if (data == null) return;
      final dir = _dir;
      if (!dir.existsSync()) dir.createSync(recursive: true);
      final file = File(
        '${dir.path}${Platform.pathSeparator}'
        'switch-$number-$label-at${atMs}ms.png',
      );
      await file.writeAsBytes(data.buffer.asUint8List());
      _log('captured ${file.path} ($from -> $to)');
    } catch (error) {
      _log('capture failed at ${label}ms: $error');
    }
  }
}

extension on Duration {
  String get inMsString => '${inMilliseconds}ms';
}

/// Wraps the area to observe in a repaint boundary the probe can snapshot.
class TabBgProbeScope extends StatefulWidget {
  const TabBgProbeScope({super.key, required this.child});

  final Widget child;

  @override
  State<TabBgProbeScope> createState() => _TabBgProbeScopeState();
}

class _TabBgProbeScopeState extends State<TabBgProbeScope> {
  @override
  Widget build(BuildContext context) {
    TabBgProbe.instance.attach(context);
    return RepaintBoundary(child: widget.child);
  }
}
