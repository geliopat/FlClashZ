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
//   * SizedBox.square in lib/views/dashboard/widgets/core_status_button.dart -
//     an explicit spacer where the button deliberately shows no glyph.
const _allowedSources = [
  'GlyphIcon',
  'AnimatedGlyph',
  'CaptionIcon',
  'CommonExpandIcon',
  'TrayIcon',
  'AppBarActionButton',
  'SizedBox',
];

// `icon:` is also a field and a size in this codebase, so only arguments that
// name a widget (an upper-case identifier) count here.
final _iconArgument = RegExp(r'(?<![A-Za-z_])icon: (const )?([A-Z][A-Za-z]*)');
final _foreignIcon = RegExp(r'(?<![A-Za-z_])Icons\.[a-z]');

String _normalize(String path) => path.replaceAll('\\', '/');

List<String> _dartFiles(String root) => [
  for (final entry in Directory(root).listSync(recursive: true))
    if (entry is File && entry.name.endsWith('.dart')) _normalize(entry.path),
];

void main() {
  final scanned = _uiRoots.flatMap((root) => _dartFiles(root)).toList();

  test('the scan really covers the surfaces people see', () {
    expect(scanned.length, greaterThan(300));
    expect(
      scanned.any((path) => path.endsWith('lib/views/dashboard/widgets/proxy_groups.dart')),
      isTrue,
    );
    expect(
      scanned.any((path) => path.endsWith('lib/ui/title_tabs.dart')),
      isTrue,
    );
  });

  test('no material icon constant reaches any surface', () {
    final offenders = [
      for (final path in scanned)
        for (final line in File(path).readAsLinesSync())
          if (_foreignIcon.test(line)) line.trim(),
    ];
    expect(offenders, isEmpty);
  });

  test('every icon argument names the shared glyph or a listed exception', () {
    final offenders = <String>[];
    for (final path in scanned) {
      final lines = File(path).readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        final match = _iconArgument.match(lines[index]);
        if (match == null) continue;
        if (_allowedSources.contains(match[2])) continue;
        offenders.add('${path}:${index + 1} ${lines[index].trim()}');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('the caption and tray exceptions stay the only OS-shaped chrome', () {
    final caption = File('lib/manager/window_manager.dart').readAsLinesSync();
    final sources = [
      for (final line in caption)
        if (_iconArgument.match(line) case final match?) match[2]!,
    ];
    // The caption buttons and the animated tab affordances are the only icon
    // sources this file may paint, and they are the four caption controls plus
    // the animated ones.
    expect(sources, isNot(empty));
    expect(
      sources.where((source) => source != 'AnimatedGlyph' && source != 'CaptionIcon')
          .toList(),
      isEmpty,
    );
    expect(
      caption.where((line) => line.contains('CaptionIcon(')).toList().length,
      greaterThanOrEqualTo(4),
    );
    final tray = File('lib/common/tray.dart').readAsLinesSync();
    expect(tray.any((line) => line.contains('TrayIcon.asset(')), isTrue);
  });
}
