import 'dart:io';

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/icons/app_glyphs.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Entry points the compact Windows window needs: every page that used to
/// live behind the sidebar stays reachable once the window shrinks past the
/// mobile breakpoint and the dock replaces it.
void main() {
  test('the compact window reaches the whole Zapret page through the dock', () {
    if (!Platform.isWindows) return;
    final items = navigation.getItems();
    final zapret = items.singleWhere(
      (item) => item.label == PageLabel.zapret,
    );
    expect(zapret.glyph, AppGlyphs.shieldOff);
    // The wide window keeps its sidebar row ...
    expect(zapret.modes, contains(NavigationItemMode.desktop));
    // ... and the compact window carries the page in its dock.
    expect(zapret.modes, contains(NavigationItemMode.mobile));
  });

  test('simple mode keeps the Zapret dock entry', () {
    if (!Platform.isWindows) return;
    final zapret = navigation
        .getItems(simple: true)
        .singleWhere((item) => item.label == PageLabel.zapret);
    // Simple mode already keeps the Windows engine navigation; the compact
    // entry follows the same rule.
    expect(zapret.modes, contains(NavigationItemMode.mobile));
  });
}