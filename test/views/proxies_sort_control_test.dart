import 'dart:io';

import 'package:fl_clash/common/compute.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one sort control reaches every order the visible list can have', () {
    expect(nextSortType(ProxiesSortType.none), ProxiesSortType.delay);
    expect(nextSortType(ProxiesSortType.delay), ProxiesSortType.name);
    expect(nextSortType(ProxiesSortType.name), ProxiesSortType.none);
    final reached = {ProxiesSortType.none};
    for (var type = nextSortType(ProxiesSortType.none);
        type != ProxiesSortType.none;
        type = nextSortType(type)) {
      reached.add(type);
    }
    expect(reached, Set.of(ProxiesSortType.values));
  });

  test('the proxies page row sorts the list the settings page sorts', () {
    final page = File('lib/views/proxies/proxies.dart').readAsStringSync();
    final settings = File('lib/views/proxies/setting.dart').readAsStringSync();

    // The control is part of the top row, ahead of the delay and speed tests
    // the row already had, so the row reads search, sort, then page actions.
    final row = page.substring(page.indexOf('final barActions = ['));
    expect(row, contains('glyph: AppGlyphs.sort'),
        reason: 'the action row has no sort button');
    // The delay test button was already the row's first action, so the sort
    // control sitting ahead of it is evidence of the order, not of a match
    // somewhere later in the file.
    expect(row.indexOf('AppGlyphs.sort') < row.indexOf('AppGlyphs.latency'),
        isTrue, reason: 'the sort button is not ahead of the delay test');
    expect(row, contains('nextSortType(state.sortType)'),
        reason: 'the row does not advance the order it writes');

    // One setting, one write path: the same provider and field the settings
    // page already writes, so both screens agree on what sorting means here.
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

    // Every order is reachable by name as well as by advancing, and only the
    // one in effect is offered as already chosen.
    expect(page, contains('for (final order in ProxiesSortType.values)'));
    expect(page, contains('checked: currentSort == order'));
  });
}
