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

bool _isLetter(String char) =>
    (char.compareTo('a') >= 0 && char.compareTo('z') <= 0) ||
    (char.compareTo('A') >= 0 && char.compareTo('Z') <= 0);

bool _isDigit(String char) => char.compareTo('0') >= 0 && char.compareTo('9') <= 0;

bool _isWordChar(String char) => _isLetter(char) || _isDigit(char);

String _char(String line, int index) => line.substring(index, index + 1);

// The scanning below deliberately walks characters instead of using a pattern:
// `icon:` is also a field name and a size in this codebase, so only an
// argument that names a widget counts.
String? _iconSourceAt(String line, int index) {
  if (!line.startsWith('icon: ', index)) return null;
  if (index > 0 && _isWordChar(_char(line, index - 1))) return null;
  if (index > 0 && _char(line, index - 1) == '_') return null;
  var cursor = index + 6;
  if (line.startsWith('const ', cursor)) cursor += 6;
  if (cursor >= line.length) return null;
  if (!_isLetter(_char(line, cursor))) return null;
  // Only a widget name counts: an upper-case identifier. A lower-case one is a
  // field, a size or a value being forwarded, not a glyph source.
  if (_char(line, cursor).compareTo('A') < 0 ||
      _char(line, cursor).compareTo('Z') > 0) {
    return null;
  }
  final start = cursor;
  while (cursor < line.length &&
      (_isLetter(_char(line, cursor)) || _isDigit(_char(line, cursor)))) {
    cursor++;
  }
  return line.substring(start, cursor);
}

String? _foreignIconAt(String line, int index) {
  if (!line.startsWith('Icons.', index)) return null;
  if (index > 0 && _isWordChar(_char(line, index - 1))) return null;
  if (index > 0 && _char(line, index - 1) == '_') return null;
  final after = index + 6;
  if (after >= line.length) return null;
  if (!_isLetter(_char(line, after))) return null;
  return line.substring(index, after + 1);
}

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
      scanned.any((path) => path.endsWith('lib/views/dashboard/widgets/proxy_groups.dart')),
      isTrue,
    );
    expect(scanned.any((path) => path.endsWith('lib/ui/title_tabs.dart')), isTrue);
  });

  test('no material icon constant reaches any surface', () {
    final offenders = <String>[];
    for (final path in scanned) {
      final lines = _linesOf(path);
      for (var index = 0; index < lines.length; index++) {
        var cursor = lines[index].indexOf('Icons.');
        while (cursor >= 0) {
          if (_foreignIconAt(lines[index], cursor) != null) {
            offenders.add('${path}:${index + 1} ${lines[index].trim()}');
            break;
          }
          cursor = lines[index].indexOf('Icons.', cursor + 1);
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
        var cursor = lines[index].indexOf('icon: ');
        while (cursor >= 0) {
          final source = _iconSourceAt(lines[index], cursor);
          if (source != null && !_allowedSources.contains(source)) {
            offenders.add('${path}:${index + 1} ${lines[index].trim()}');
          }
          cursor = lines[index].indexOf('icon: ', cursor + 1);
        }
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
      var cursor = line.indexOf('icon: ');
      while (cursor >= 0) {
        final source = _iconSourceAt(line, cursor);
        if (source != null) sources.add(source);
        cursor = line.indexOf('icon: ', cursor + 1);
      }
    }
    expect(sources.isEmpty, isFalse);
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
      tray.where((line) => line.contains("icon: '")).toList().length,
      greaterThanOrEqualTo(3),
    );
  });
}
