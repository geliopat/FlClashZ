import 'package:fl_clash/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('load resolves accessors for every supported locale', () async {
    for (final locale in AppLocalizations.delegate.supportedLocales) {
      final appLocalizations = await AppLocalizations.load(locale);

      expect(AppLocalizations.current, same(appLocalizations));
      expect(appLocalizations.dashboard, isNotEmpty);
      expect(appLocalizations.proxies, isNotEmpty);
      expect(appLocalizations.settings, isNotEmpty);
      expect(appLocalizations.secondsCount(30), contains('30'));
      expect(appLocalizations.geoUpdated('geoip'), contains('geoip'));
    }
  });

  test('the proxy and profile pages are named servers and subscriptions', () async {
    // The left menu and the pages behind it were renamed together: the
    // catalog answers "Серверы" and "Подписки" in Russian, "Servers" and
    // "Subscriptions" in English.
    final ru = await AppLocalizations.load(const Locale('ru'));
    expect(ru.proxies, 'Серверы');
    expect(ru.profiles, 'Подписки');

    final en = await AppLocalizations.load(const Locale('en'));
    expect(en.proxies, 'Servers');
    expect(en.profiles, 'Subscriptions');
  });

  test('the diagnostics block is named state and the Zapret section keeps its own status', () async {
    // The footer block and the DiagnosticsView title were renamed from
    // "Diagnostics"/"Диагностика" to "State"/"Состояние" in every locale.
    // The Zapret section carries its own forkStateZapret key so the
    // generic forkState stays available to the diagnostics report.
    final ru = await AppLocalizations.load(const Locale('ru'));
    expect(ru.forkDiagnostics, 'Состояние');
    expect(ru.forkStateZapret, 'Состояние');
    expect(ru.forkState, 'Состояние');

    final en = await AppLocalizations.load(const Locale('en'));
    expect(en.forkDiagnostics, 'State');
    expect(en.forkStateZapret, 'Status');
    expect(en.forkState, 'Status');
  });

  test('delegate recognizes only supported locales', () {
    expect(AppLocalizations.delegate.isSupported(const Locale('en')), isTrue);
    expect(AppLocalizations.delegate.isSupported(const Locale('de')), isFalse);
    expect(
      AppLocalizations.delegate.shouldReload(AppLocalizations.delegate),
      isFalse,
    );
  });
}
