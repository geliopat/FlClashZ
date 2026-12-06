import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Gate for the "inline bilingual labels bypass the localization catalog" item.
///
/// A label painted by an inline `languageCode == 'ru' ? … : …` ternary is
/// invisible to `arb/intl_*.arb`, to the generated message maps and to
/// `test/l10n/localization_contract_test.dart`, which only compares catalog
/// keys. The five files the report names are migrated and are asserted clean.
///
/// The rest of the tree still carries inline labels. They are recorded here so
/// the debt can only shrink: a recorded file may not gain a site and a new file
/// may not appear. Migrating one of these is how the list comes down.
void main() {
  final sentinels = RegExp(r"languageCode == 'ru'|getCurrentLocale\(\)");
  final cyrillic = RegExp(r'[\u0400-\u04FF]');

  /// Files whose inline labels have not been migrated yet, with the number of
  /// sites each holds. Recorded 2026-12-06, after the five named files were
  /// moved into the catalog.
  const recorded = <String, int>{
    'lib/providers/actions/common.dart': 1,
    'lib/views/config/network.dart': 1,
    'lib/views/config/override.dart': 1,
    'lib/views/config/smart_hosts.dart': 1,
    'lib/views/diagnostics.dart': 1,
    'lib/views/dns_queries.dart': 1,
    'lib/views/logs.dart': 1,
    'lib/views/profiles/custom/groups.dart': 1,
    'lib/views/proxies/card.dart': 2,
    'lib/views/proxies/list.dart': 1,
    'lib/views/proxies/proxies.dart': 1,
  };

  /// The files the report names. They must stay free of inline labels.
  const migrated = <String>[
    'lib/providers/app_diagnostics.dart',
    'lib/views/theme.dart',
    'lib/views/tools.dart',
    'lib/views/traffic_statistics.dart',
    'lib/views/zapret_logs.dart',
  ];

  Map<String, List<int>> scan() {
    final root = Directory('lib');
    expect(root.existsSync(), isTrue,
        reason: 'run the tests from the package root');
    final result = <String, List<int>>{};
    for (final entity in root.listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final path = entity.path.replaceAll('\\', '/');
      // The generated localization library holds every translation by design.
      if (path.startsWith('lib/l10n/') || path.contains('/generated/')) continue;
      final text = entity.readAsStringSync();
      final lines = <int>[];
      for (final match in sentinels.allMatches(text)) {
        // The statement window runs to the next `;`, capped so a distant
        // unrelated literal cannot be blamed on this site.
        var end = text.indexOf(';', match.end);
        if (end < 0 || end - match.end > 1200) {
          end = (match.end + 1200).clamp(0, text.length);
        }
        if (cyrillic.hasMatch(text.substring(match.end, end))) {
          final before = text.substring(0, match.start);
          lines.add('\n'.allMatches(before).length + 1);
        }
      }
      if (lines.isNotEmpty) result[path] = lines;
    }
    return result;
  }

  test('the migrated files carry no inline bilingual label', () {
    final found = scan();
    final offenders = <String>[
      for (final path in migrated)
        if (found[path] != null) '$path (${found[path]!.join(', ')})',
    ];
    expect(
      offenders,
      isEmpty,
      reason: 'move these labels into arb/intl_*.arb and the generated message '
          'maps; an inline ternary is invisible to every locale but the two '
          'written here',
    );
  });

  test('no file gains an inline bilingual label and none newly appears', () {
    final found = scan();
    final grew = <String>[];
    final appeared = <String>[];
    for (final entry in found.entries) {
      final expected = recorded[entry.key];
      if (expected == null) {
        appeared.add(entry.key);
      } else if (entry.value.length > expected) {
        grew.add('${entry.key}: ${entry.value.length} > $expected');
      }
    }
    expect(appeared, isEmpty,
        reason: 'a new inline label site appeared; migrate it instead');
    expect(grew, isEmpty,
        reason: 'an existing file gained an inline label site; migrate it');
  });
}
