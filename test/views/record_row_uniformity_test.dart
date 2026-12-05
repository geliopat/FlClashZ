import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The row is read out of the page source instead of being rendered: the scaffold
// decides visibility and grouping, and the requirement here is about which
// controls a page owns and the order it declares them in.
List<String> rowGlyphs(String region) =>
    RegExp(r'AppGlyphs\.(\w+)')
        .matches(region)
        .map((match) => match.group(1)!)
        .toList();

String between(String source, String start, String end, String path) {
  final from = source.indexOf(start);
  expect(from, isGreaterThan(-1), reason: path + ' lost ' + start);
  final to = source.indexOf(end, from);
  expect(to, isGreaterThan(from), reason: path + ' lost ' + end);
  return source.substring(from, to);
}

void main() {
  const journal = 'lib/views/logs.dart';
  const zapret = 'lib/views/zapret_logs.dart';

  test('the two journal rows declare the shared prefix in the requested order', () {
    final logsRow = between(journal, 'final ru = Localizations', '\n  }', journal);
    final zapretRow = between(
      zapret,
      'iconActions: [',
      'searchState: AppBarSearchState',
      zapret,
    );

    // search is the app bar lead on both pages, so the row itself starts with
    // the re-read control, then the clear, then the log folder: exactly the
    // order the user listed, and the same first three on both pages.
    const prefix = ['refresh', 'clearAll', 'openExternal'];
    for (final entry in {journal: logsRow, zapret: zapretRow}.entries) {
      final glyphs = rowGlyphs(entry.value);
      expect(
        glyphs.take(prefix.length),
        prefix,
        reason: entry.key + ' row does not lead with ' + prefix.join(', '),
      );
    }

    // Nothing was removed by the reorder: both rows still carry every control
    // they had, and the journal page keeps its copy control after the prefix.
    expect(rowGlyphs(logsRow), containsAll(['clearAll', 'openExternal', 'copy']));
    expect(rowGlyphs(zapretRow), containsAll(['copy', 'clearAll']));

    // The controls keep the words these pages already used, so no new label
    // waits on a translation pass.
    for (final path in [journal, zapret]) {
      final source = File(path).readAsStringSync();
      expect(source, contains('update'), reason: path + ' lost the re-read label');
      expect(source, contains('openLogsFolder'), reason: path + ' lost the folder label');
    }
  });

  test('the requests tab owns a row instead of having none', () {
    final source = File('lib/views/connection/requests.dart').readAsStringSync();
    final row = between(
      source,
      'iconActions: [',
      'body: ValueListenableBuilder',
      'lib/views/connection/requests.dart',
    );
    expect(rowGlyphs(row), equals(['refresh']));

    // It re-reads the records the shared provider already feeds this page,
    // through the same controller the live feed writes, so the button cannot
    // invent a second source of records.
    expect(source, contains('setTrackerInfos('));
    expect(source, contains('ref.read(requestsProvider).list'));

    // This tab has no live connection to close and no journal file to clear,
    // so it is not given the connections page's close control or a clear.
    expect(source, not(contains('closeConnections')),
        reason: 'the requests page was handed a connection control');
    expect(source, not(contains('clearVisible')),
        reason: 'the requests page was handed a clear control');
  });

  test('the journal page keeps its narrower non-Windows row', () {
    // Recorded rather than hidden: off Windows the page still offers only the
    // export control, so folder, clear and refresh remain Windows behaviour.
    final source = File(journal).readAsStringSync();
    final branch = between(source, 'if (!system.isWindows)', 'final ru = Localizations', journal);
    expect(rowGlyphs(branch), equals(['export']));
  });
}
