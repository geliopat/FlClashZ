import 'dart:io';

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/icons/app_glyphs.dart';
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
}
