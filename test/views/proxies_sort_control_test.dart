import 'dart:io';

import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every order the visible list can have is offered by name', () {
    // The three orders the list can be drawn in, each named once.
    expect(ProxiesSortType.values, hasLength(3));
    expect(
      ProxiesSortType.values,
      containsAll(<ProxiesSortType>[
        ProxiesSortType.none,
        ProxiesSortType.delay,
        ProxiesSortType.name,
      ]),
    );
  });

  test('the proxies page sorts from its own menu in the top row', () {
    final page = File('lib/views/proxies/proxies.dart').readAsStringSync();
    final settings = File('lib/views/proxies/setting.dart').readAsStringSync();

    // The control is a menu of its own in the bar's button row, handed to the
    // scaffold through `leadingActions` so it joins the first button group
    // instead of standing outside it.
    expect(page, contains('leadingActions: [if (!picker) _buildSortAction(context)]'),
        reason: 'the top row does not carry the sort menu');
    expect(page, contains('CommonPopupBox('),
        reason: 'the sort control is not a menu');

    // One setting, one write path: the same provider and field the settings
    // page writes, so both screens agree on what sorting means here.
    for (final needle in [
      'proxiesStyleSettingProvider.notifier',
      'copyWith(sortType:',
    ]) {
      expect(page, contains(needle), reason: 'the page lacks ' + needle);
      expect(settings, contains(needle),
          reason: 'the settings page lacks ' + needle);
    }

    // Each screen names the orders with the labels it already shows for them.
    for (final needle in [
      'appLocalizations.defaultText',
      'appLocalizations.delay',
      'appLocalizations.name',
    ]) {
      expect(page, contains(needle), reason: 'the page menu lacks ' + needle);
      expect(settings, contains(needle),
          reason: 'the settings page lacks ' + needle);
    }
    // The control itself carries the same word on both screens, spelled with
    // each file's own way of reaching the localization object.
    expect(page, contains('appLocalizations.sort'));
    expect(settings, contains('l.sort'));

    // Every order is reachable by name, and only the one in effect is offered
    // as already chosen.
    expect(page, contains('for (final order in ProxiesSortType.values)'));
    expect(page, contains('checked: currentSort == order'));

    // The proxies menu no longer repeats the sort: the orders were one row
    // among its rows, and the top row now owns them.
    final menu = page.substring(
      page.indexOf('List<CommonPopupMenuItem> _buildMenuItems('),
    );
    expect(menu, isNot(contains('copyWith(sortType:')),
        reason: 'the proxies menu still sorts the list');
    expect(menu, isNot(contains('ProxiesSortType.values')),
        reason: 'the proxies menu still lists the orders');
  });
}
