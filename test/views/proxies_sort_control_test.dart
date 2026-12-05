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
    expect(row, contains('glyph: AppGlyphs.sort'));
    // The delay test button was already the row's first action, so the sort
    // control sitting ahead of it is evidence of the order, not of a match
    // somewhere later in the file.
    expect(row.indexOf('AppGlyphs.sort') < row.indexOf('AppGlyphs.latency'),
        isTrue);
    expect(row, contains('nextSortType(state.sortType)'));

    // One setting, one write path: the same provider and field the settings
    // page already writes, so both screens agree on what sorting means here.
    for (final needle in [
      'proxiesStyleSettingProvider.notifier',
      'copyWith(sortType:',
    ]) {
      expect(page, contains(needle));
      expect(settings, contains(needle));
    }

    // The row names the control with the settings page's label, and the page's
    // menu names each order with the labels that page shows for them.
    for (final needle in [
      'appLocalizations.sort',
      'appLocalizations.defaultText',
      'appLocalizations.delay',
      'appLocalizations.name',
    ]) {
      expect(page, contains(needle));
      expect(settings, contains(needle));
    }

    // Every order is reachable by name as well as by advancing, and only the
    // one in effect is offered as already chosen.
    expect(page, contains('for (final order in ProxiesSortType.values)'));
    expect(page, contains('checked: currentSort == order'));
  });
}
