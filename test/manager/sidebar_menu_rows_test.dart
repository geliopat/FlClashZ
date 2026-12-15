import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/manager/app_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/icons/app_glyphs.dart';
import 'package:fl_clash/views/navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

NavigationItem _item(PageLabel label) => NavigationItem(
  glyph: AppGlyphs.home,
  label: label,
  builder: (_) => const SizedBox.shrink(),
);

void main() {
  test('the left menu drops only the destinations the footer opens', () {
    final items = [
      _item(PageLabel.dashboard),
      _item(PageLabel.proxies),
      _item(PageLabel.profiles),
      _item(PageLabel.connections),
      _item(PageLabel.dns),
      _item(PageLabel.resources),
      _item(PageLabel.tools),
    ];

    // The two the statistics footer carries are not repeated as menu rows,
    // and every other page keeps its row in its original order.
    final menu = sidebarMenuRows(items);
    expect(
      menu.map((index) => items[index].label),
      [
        PageLabel.dashboard,
        PageLabel.proxies,
        PageLabel.profiles,
        PageLabel.dns,
        PageLabel.tools,
      ],
    );
  });

  test('a removed destination is still a page and still has a footer index', () {
    // The pages come from the same list the footer indexes into, so removing a
    // menu row must not remove the page or the footer's handle on it.
    final items = Navigation().getItems(openLogs: true, hasProxies: true);
    for (final label in [PageLabel.connections, PageLabel.resources]) {
      expect(
        items.map((item) => item.label),
        contains(label),
        reason: '$label is no longer a page at all',
      );
      expect(items.indexWhere((item) => item.label == label), greaterThan(-1));
    }

    // And the menu still reaches every page the footer does not carry.
    final menu = sidebarMenuRows(items);
    final reachable = {
      ...menu.map((index) => items[index].label),
      PageLabel.connections,
      PageLabel.resources,
    };
    for (final item in items) {
      expect(reachable, contains(item.label));
    }
  });
}
