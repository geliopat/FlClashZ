import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The row is read out of the page source instead of being rendered: the scaffold
// decides visibility and grouping, and the requirement here is about which
// controls a page owns and the order it declares them in.
List<String> rowGlyphs(String region) =>
    RegExp(r'AppGlyphs\.(\w+)')
        .allMatches(region)
        .map((match) => match.group(1)!)
        .toList();

String between(String source, String start, String end, String path) {
  final from = source.indexOf(start);
  expect(from, isNot(-1), reason: '$path lost the "$start" anchor');
  final to = source.indexOf(end, from);
  expect(to, isNot(-1), reason: '$path lost the "$end" anchor');
  return source.substring(from, to);
}

void main() {
  const journal = 'lib/views/logs.dart';
  const zapret = 'lib/views/zapret_logs.dart';
  const requests = 'lib/views/connection/requests.dart';

  test('both journal rows declare the shared prefix in the requested order', () {
    final logsRow = between(
      File(journal).readAsStringSync(),
      'final ru = Localizations',
      '\n  }',
      journal,
    );
    final zapretRow = between(
      File(zapret).readAsStringSync(),
      'iconActions: [',
      'searchState: AppBarSearchState',
      zapret,
    );

    // search is the app bar lead on both pages, so the row itself starts with
    // the re-read control, then the clear, then the log folder, and the page
    // specific copy control last: exactly the order the user listed. The
    // journal page declares the one clear button once; the Zapret page declares
    // it twice — once behind the live-tab guard, which clears the displayed log
    // on tab 0, and once in the else branch, which clears the journal or the
    // crash history on the other tabs after a destructive confirmation — so
    // exactly one clear control is on screen at a time on both pages.
    const journalGlyphs = ['refresh', 'clearAll', 'openExternal', 'copy'];
    const zapretGlyphs = [
      'refresh',
      'clearAll',
      'clearAll',
      'openExternal',
      'copy',
    ];
    expect(
      rowGlyphs(logsRow),
      equals(journalGlyphs),
      reason: '$journal does not declare $journalGlyphs in that order',
    );
    expect(
      rowGlyphs(zapretRow),
      equals(zapretGlyphs),
      reason: '$zapret does not declare $zapretGlyphs in that order',
    );

    // The Zapret clear behind the live-tab guard comes first, so the tab 0
    // control keeps the position the reorder settled.
    final guard = zapretRow.indexOf('if (_tab == 0)');
    expect(
      guard,
      isNot(-1),
      reason: '$zapret lost the live-tab guard in front of its clear',
    );
    expect(
      guard < zapretRow.indexOf('AppGlyphs.clearAll'),
      isTrue,
      reason: '$zapret clear no longer follows its live-tab guard',
    );
  });

  test('the requests tab owns a row instead of having none', () {
    final source = File(requests).readAsStringSync();
    final row = between(
      source,
      'iconActions: [',
      'body: ValueListenableBuilder',
      requests,
    );
    expect(rowGlyphs(row), equals(['refresh']));

    // The glyph names resolve: the page imports the icon set it names.
    expect(
      source,
      contains("import 'package:fl_clash/ui/icons/icons.dart';"),
      reason: '$requests uses glyphs without importing the icon set',
    );

    // It re-reads the records the shared provider already feeds this page,
    // through the same controller the live feed writes, so the button cannot
    // invent a second source of records.
    expect(source, contains('setTrackerInfos('));
    expect(source, contains('ref.read(requestsProvider).list'));

    // This tab has no live connection to close and no journal file to clear,
    // so it is not given the connections page's close control or a clear.
    expect(
      source,
      isNot(contains('closeConnections')),
      reason: '$requests was handed a connection control',
    );
    expect(
      source,
      isNot(contains('clearVisible')),
      reason: '$requests was handed a clear control',
    );
  });

  test('the rows keep the words these pages already used', () {
    // No new label waits on a translation pass: every tooltip the reordered rows
    // show is a key that already exists in the generated localizations.
    final localizations = File('lib/l10n/l10n.dart').readAsStringSync();
    for (final key in ['update', 'openLogsFolder']) {
      expect(
        localizations,
        contains('String get $key {'),
        reason: 'lib/l10n/l10n.dart has no $key label',
      );
      for (final path in [journal, zapret]) {
        final source = File(path).readAsStringSync();
        // The journal page reaches the localizations through
        // `context.appLocalizations`, the Zapret page through its `l` alias.
        expect(
          source.contains('appLocalizations.$key') || source.contains('l.$key'),
          isTrue,
          reason: '$path no longer uses the existing $key label',
        );
      }
    }
  });

  test('the journal page keeps its narrower non-Windows row', () {
    // Recorded rather than hidden: off Windows the page still offers only the
    // export control, so folder, clear and refresh remain Windows behaviour.
    final source = File(journal).readAsStringSync();
    expect(
      rowGlyphs(
        between(source, 'if (!system.isWindows)', 'final ru = Localizations', journal),
      ),
      equals(['export']),
    );
  });
}
