import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Debug-only probe for the tab-switch background glitches. Enabled with
/// `--dart-define=FLCLASHZ_TAB_BG_PROBE`; a release build folds the const to
/// false and the whole probe away with it. Every page switch is logged to the
/// console and to `events.log`, and the wrapped area is snapshotted on every
/// frame it paints for the first 1.5s after the switch, so a ghost shows up as
/// a sequence rather than a handful of samples. Probe failures never
/// propagate: a broken snapshot must not break the app being observed.
const kTabBgProbe = bool.fromEnvironment('FLCLASHZ_TAB_BG_PROBE');

class TabBgProbe {
  TabBgProbe._();

  static final TabBgProbe instance = TabBgProbe._();

  static final DateTime _start = DateTime.now();

  BuildContext? _context;
  int _switch = 0;

  /// One sub-directory per launch, so captures of consecutive runs never
  /// overwrite each other and the log cannot mix two runs together.
  static final String _run = DateTime.now().toIso8601String().replaceAll(':', '-').substring(0, 19);

  Directory get _dir => Directory(
    '${Platform.environment['TEMP'] ?? Directory.systemTemp.path}'
    '${Platform.pathSeparator}flclashz-tabbg'
    '${Platform.pathSeparator}$_run',
  );

  void attach(BuildContext context) => _context = context;

  /// Logs one page switch and snapshots the area on every frame it paints for
  /// [captureWindow], so a ghost that lingers for a second shows up as a
  /// sequence rather than four samples. [from] and [to] label the log only;
  /// [detail] carries the switch's own state (item count, controller page,
  /// order remap) so a blank or overlapped frame can be correlated with it.
  void noteSwitch(String from, String to, [String detail = '']) {
    if (!kTabBgProbe) return;
    final number = ++_switch;
    _log('switch #$number: $from -> $to$detail');
    var frame = 0;
    Duration? t0;
    void grab(Duration frameStart) {
      final base = t0 ??= frameStart;
      final elapsed = (frameStart - base).inMilliseconds;
      if (elapsed > captureWindow.inMilliseconds || frame >= maxFrames) {
        _log('switch #$number capture window closed at ${elapsed}ms');
        return;
      }
      final index = frame++;
      unawaited(_capture(number, from, to, index, elapsed));
      // An idle app paints no further frames; ask for one so the sequence
      // keeps moving while the switch settles.
      WidgetsBinding.instance.scheduleFrame();
      WidgetsBinding.instance.addPostFrameCallback(grab);
    }

    WidgetsBinding.instance.addPostFrameCallback(grab);
  }

  /// How long after a switch every painted frame is snapshotted.
  static const captureWindow = Duration(milliseconds: 1500);

  /// Upper bound on snapshotted frames per switch, as a disk guard.
  static const maxFrames = 240;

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
    int index,
    int atMs,
  ) async {
    try {
      final boundary = _context?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) {
        // Silent until now: log once per switch so a dead capture window is
        // distinguishable from a switch that simply never needed frames.
        if (index == 0) {
          _log('switch #$number frame 0: no boundary, '
              'context=${_context != null} mounted=${_context?.mounted} '
              'boundary=${boundary.runtimeType}');
        }
        return;
      }
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ImageByteFormat.png);
      if (data == null) return;
      final dir = _dir;
      if (!dir.existsSync()) dir.createSync(recursive: true);
      final file = File(
        '${dir.path}${Platform.pathSeparator}'
        's$number-f${index.toString().padLeft(3, '0')}-at${atMs}ms.png',
      );
      await file.writeAsBytes(data.buffer.asUint8List());
      _log('captured ${file.path} ($from -> $to)');
    } catch (error) {
      _log('capture failed at frame $index: $error');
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
