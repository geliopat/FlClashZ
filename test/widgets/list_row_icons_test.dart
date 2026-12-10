import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The icon-consistency item of 2026-12-07: every settings row in `lib/`
/// carries a leading glyph, and the only rows without one are the recorded
/// families below. The scan covers the row vocabulary of the app - the
/// `ListItem` family with all its named constructors, the `ConfigItem` family
/// and `DecorationListItem` - at every construction site.
///
/// Families outside the settings-row vocabulary and therefore not scanned:
/// `SelectedDecorationListItem` (selection rows, whose affordance is the
/// checkbox), `MoreActionButton` (a card button with a chevron trailing, not a
/// row) and the raw `ListTile` of the reorderable dialog list. The definition
/// files of the scanned families carry constructors, not rows, and are
/// excluded. The scanner skips string literals while balancing parentheses;
/// triple-quoted literals are not handled, and none of them stands at a row
/// construction site today.
void main() {
  test('every settings row carries a leading glyph; the recorded families are the only gaps', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.path.replaceAll(r'\', '/'))
        .where((p) => !_definitionFiles.contains(p))
        .toList()
      ..sort();

    final sites = [for (final path in files) ..._scanFile(path)];
    expect(sites, isNotEmpty, reason: 'the scan found no row construction sites at all');

    final gaps = sites
        .where((s) => !RegExp(r'\bleading\s*:').hasMatch(s.args))
        .toList();

    bool matches(_Site site, (String, String, String?) entry) =>
        site.file == entry.$1 &&
        site.family == entry.$2 &&
        (entry.$3 == null || site.args.contains(entry.$3!));

    for (final gap in gaps) {
      final hits = _exceptions.where((e) => matches(gap, e)).toList();
      expect(
        hits,
        hasLength(1),
        reason: '${gap.file}:${gap.line} renders a ${gap.kind} without a leading '
            'glyph and matches no recorded exception exactly once; give the row '
            'a glyph, or record the exception together with its reason',
      );
    }
    for (final entry in _exceptions) {
      final hits = gaps.where((s) => matches(s, entry)).toList();
      expect(
        hits,
        isNotEmpty,
        reason: 'the exception ${entry.$1} (${entry.$2}${entry.$3 == null ? '' : ', ${entry.$3}'}) '
            'matches no gap any more; the row probably gained its glyph, so drop '
            'the stale exception',
      );
    }
  });
}

/// The row families whose construction sites the scan reads.
final _sitePattern = RegExp(
  r'\b(ListItem(?:<[^>]*>)?(?:\.\w+)?|DecorationListItem|ConfigToggleItem'
  r'|ConfigOptionsItem(?:<[^>]*>)?|ConfigTextItem|ConfigListEditItem)\s*\(',
);

/// Files that define the row constructors rather than build rows.
const _definitionFiles = {
  'lib/ui/list.dart',
  'lib/ui/list_selected.dart',
  'lib/widgets/config_item.dart',
};

/// The recorded exceptions: a settings row without a glyph is allowed exactly
/// where one of these matches. Each entry names the file, the family and - for
/// the per-site exceptions - a substring of the site's own arguments that
/// identifies it; `null` marks a family exception, which covers every site of
/// that family in the file.
const _exceptions = <(String, String, String?)>[
  // The About people row is a row of avatars; the avatars are the row.
  ('lib/views/about.dart', 'ListItem', '_Avatar(person:'),
  // The inherited override row sits under the subscription lock badge; its
  // owned siblings lead with the remove button, and there is nothing to
  // remove here, so the slot stays empty on purpose.
  ('lib/views/config/override.dart', 'ListItem', 'inheritedText'),
  // The DNS page's Hosts hub entry is a hub door, not a settings row: the
  // user asked for it glyph-free, its value is the record count on the
  // right, and it opens the smart hosts editor like an override opens its
  // own editor.
  ('lib/views/config/dns.dart', 'ListItem', 'SmartHostsView()'),
  // The service journal record card is a record card, a family of its own.
  ('lib/widgets/record.dart', 'ListItem', 'tileTitleAlignment: ListTileTitleAlignment.top'),
  // The memory card is a sensor read-out: its rows are bars, and the
  // not-running row replaces them, so it carries no glyph any of them carry.
  ('lib/views/dashboard/widgets/memory_info.dart', 'ListItem', 'memoryCoreNotRunning'),
  ('lib/views/dashboard/widgets/memory_info.dart', 'ListItem', 'percent.fixed'),
  // The subscription info and the profile detail rows are value read-outs.
  ('lib/views/dashboard/widgets/profile_detail.dart', 'ListItem', 'SubscriptionInfoView('),
  ('lib/views/dashboard/widgets/profile_detail.dart', 'ListItem', 'DefaultTextStyle.merge'),
  // The profile card is a card, and the profiles page is all cards.
  ('lib/views/profiles/profiles.dart', 'ListItem', '_profileItemHeight'),
  // The DecorationListItem collection-entry family: rules, scripts,
  // providers, resources, records, selections and dialog labels. The entry
  // and its trailing affordance - switch, checkbox, drag handle, menu - are
  // the row's identity; a decorative glyph is not part of that family.
  ('lib/common/dialog.dart', 'DecorationListItem', null),
  ('lib/features/form/batch_section.dart', 'DecorationListItem', null),
  ('lib/features/form/rule.dart', 'DecorationListItem', null),
  ('lib/features/form/selection_sheet.dart', 'DecorationListItem', null),
  ('lib/features/ip_quality/ip_quality_sheet.dart', 'DecorationListItem', null),
  ('lib/views/config/providers.dart', 'DecorationListItem', null),
  ('lib/views/config/scripts.dart', 'DecorationListItem', null),
  ('lib/views/profiles/edit.dart', 'DecorationListItem', null),
  ('lib/views/profiles/profiles.dart', 'DecorationListItem', null),
  ('lib/views/proxies/providers.dart', 'DecorationListItem', null),
  ('lib/views/resources.dart', 'DecorationListItem', null),
  ('lib/widgets/record.dart', 'DecorationListItem', null),
  ('lib/widgets/subscription_info_view.dart', 'DecorationListItem', null),
];

class _Site {
  _Site(this.file, this.line, this.kind, this.family, this.args);

  final String file;
  final int line;
  final String kind;
  final String family;
  final String args;
}

List<_Site> _scanFile(String path) {
  final text = File(path).readAsStringSync();
  final sites = <_Site>[];
  for (final m in _sitePattern.allMatches(text)) {
    final kind = m.group(1)!;
    sites.add(_Site(
      path,
      '\n'.allMatches(text.substring(0, m.start)).length + 1,
      kind,
      kind.startsWith('DecorationListItem') ? 'DecorationListItem' : 'ListItem',
      _balancedArgs(text, m.end - 1),
    ));
  }
  return sites;
}

/// The argument list of the construction at [open], the index of its `(`.
String _balancedArgs(String text, int open) {
  var depth = 0;
  var i = open;
  while (i < text.length) {
    final c = text[i];
    if (c == '(') {
      depth++;
    } else if (c == ')') {
      depth--;
      if (depth == 0) return text.substring(open + 1, i);
    } else if (c == "'" || c == '"') {
      final quote = c;
      i++;
      while (i < text.length) {
        if (text[i] == r'\') {
          i += 2;
          continue;
        }
        if (text[i] == quote) break;
        i++;
      }
    }
    i++;
  }
  return text.substring(open + 1);
}
