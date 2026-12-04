import 'dart:io';

import 'package:test/test.dart';

// Item 175: the application speaks one icon language. Rows, menus, sheets and
// cards paint the shared vector glyph set, so a stray Material icon constant
// cannot slip back into anything the person using the app sees. Sizes stay
// contextual - the left rail, a row and a Dashboard card each keep their own -
// and tiles are not forced behind icons that have none, so this lint checks
// where a glyph comes from rather than how big it is.
const _uiRoots = [
  'lib/views',
  'lib/pages',
  'lib/features',
  'lib/ui',
  'lib/widgets',
  'lib/common',
  'lib/manager',
];

// The shared language plus the documented exceptions:
//   * AnimatedGlyph - the same glyph paths, animated (tab feedback).
//   * CaptionIcon - the Windows caption buttons, drawn on the OS caption metric
//     by their own painter rather than by AppGlyphs.
//   * CommonExpandIcon - the expand/collapse affordance used by editors.
//   * TrayIcon and the tray's string names - the system tray speaks the OS menu
//     API, it does not paint a glyph.
//   * AppBarActionButton - forwards the glyph it was handed.
//   * SizedBox.square in core_status_button.dart - an explicit spacer where the
//     button deliberately shows no glyph.
const _allowedSources = [
  'GlyphIcon',
  'AnimatedGlyph',
  'CaptionIcon',
  'CommonExpandIcon',
  'TrayIcon',
  'AppBarActionButton',
  'SizedBox',
];

// `icon:` is also a field name and a size in this codebase, so only arguments
// that name a widget - an identifier starting with an upper-case letter - count
// here.
final _iconArgument = RegExp(r'(?<![A-Za-z_])icon: (const )?([A-Z][A-Za-z]*)');
final _foreignIcon = RegExp(r'(?<![A-Za-z_])Icons\.[a-z]');

String _normalize(String path) => path.replaceAll('\\', '/');

List<String> _dartFiles() {
  final found = <String>[];
  for (final root in _uiRoots) {
    for (final entry in Directory(root).listSync(recursive: true)) {
      if (entry is File && entry.path.endsWith('.dart')) {
        found.add(_normalize(entry.path));
      }
    }
  }
  return found;
}

List<String> _linesOf(String path) => File(path).readAsLinesSync();

void main() {
  final scanned = _dartFiles();

  test('the scan really covers the surfaces people see', () {
    expect(scanned.length, greaterThan(300));
    expect(
      scanned.any(
        (path) => path.endsWith('lib/views/dashboard/widgets/proxy_groups.dart'),
      ),
      isTrue,
    );
    expect(
      scanned.any((path) => path.endsWith('lib/ui/title_tabs.dart')),
      isTrue,
    );
  });

  test('no material icon constant reaches any surface', () {
    final offenders = <String>[];
    for (final path in scanned) {
      final lines = _linesOf(path);
      for (var index = 0; index < lines.length; index++) {
        if (_foreignIcon.test(lines[index])) {
          offenders.add('$path:${index + 1} ${lines[index].trim()}');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('every icon argument names the shared glyph or a listed exception', () {
    final offenders = <String>[];
    for (final path in scanned) {
      final lines = _linesOf(path);
      for (var index = 0; index < lines.length; index++) {
        final match = _iconArgument.match(lines[index]);
        if (match == null) continue;
        final source = match[2] ?? '';
        if (_allowedSources.contains(source)) continue;
        offenders.add('$path:${index + 1} ${lines[index].trim()}');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('the caption and tray exceptions stay the only OS-shaped chrome', () {
    // The window chrome is drawn on the operating system's own metrics: the
    // caption buttons through CaptionIcon, the animated tab affordances
    // through AnimatedGlyph, and nothing else.
    final caption = _linesOf('lib/manager/window_manager.dart');
    final sources = <String>[];
    for (final line in caption) {
      final match = _iconArgument.match(line);
      if (match == null) continue;
      sources.add(match[2] ?? '');
    }
    expect(sources, isNot(isEmpty));
    expect(
      sources.where((source) => source != 'AnimatedGlyph' && source != 'CaptionIcon'),
      isEmpty,
    );
    expect(
      caption.where((line) => line.contains('CaptionIcon(')).toList().length,
      greaterThanOrEqualTo(3),
    );

    // The tray speaks the OS menu API: names for its entries, an asset for its
    // icon.
    final tray = _linesOf('lib/common/tray.dart');
    expect(tray.any((line) => line.contains('TrayIcon.asset(')), isTrue);
    expect(
      tray.where((line) => RegExp("icon: '").test(line)).toList().length,
      greaterThanOrEqualTo(3),
    );
  });
}
