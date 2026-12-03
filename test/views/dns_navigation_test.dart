import 'dart:io';

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/icons/app_glyphs.dart';
import 'package:fl_clash/providers/state.dart' show shownPageLabelOf;
import 'package:fl_clash/views/navigation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DNS queries reuse one navigation item with the DNS glyph', () {
    final items = navigation.getItems();
    final dns = items.singleWhere((item) => item.label == PageLabel.dns);
    expect(dns.glyph, AppGlyphs.dns);
    expect(
      dns.modes.contains(NavigationItemMode.desktop),
      Platform.isWindows,
    );
    expect(dns.modes, contains(NavigationItemMode.moreFull));
    expect(dns.modes, isNot(contains(NavigationItemMode.mobile)));
    final simple = navigation.getItems(simple: true)
        .singleWhere((item) => item.label == PageLabel.dns);
    expect(simple.modes, isEmpty);
  });

  test('Zapret logs are kept in the service journal, not a second sidebar item', () {
    if (!Platform.isWindows) return;
    final items = navigation.getItems();
    expect(items.where((item) => item.label == PageLabel.zapretLogs), isEmpty);
    final journal = items.singleWhere(
      (item) => item.label == PageLabel.serviceJournal,
    );
    expect(journal.glyph, AppGlyphs.clipboardList);
    expect(journal.modes, contains(NavigationItemMode.desktop));
    expect(shownPageLabelOf(PageLabel.zapretLogs, items), PageLabel.serviceJournal);
  });

}
