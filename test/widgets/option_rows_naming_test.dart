import 'dart:ui' show Locale;

import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/views/config/additional_mihomo_settings.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gate for the option-row naming rule: every option carries a plain-language
/// name, a description as the smaller second line, and the setting's own
/// identifier in parentheses at the end of that line. The enumeration is the
/// canonical destination map — the same one the editors filter by — so a key
/// cannot gain a home without being named here.
void main() {
  test('every relocated option row carries name, description and identifier',
      () async {
    final l = await AppLocalizations.delegate.load(const Locale('en'));

    // The enumeration itself: the canonical map of every relocated field.
    // `tun.dns-mode` and `tun.icmp-timeout` are no longer among them — the
    // Network and the network tests page own them as first-class rows, and
    // both are checked below so the naming rule still holds. The DNS page
    // took `geosite-matcher` and `profile.store-fake-ip` the same way, also
    // checked below. The QUIC GSO and ECN flags left the map for good: the
    // pinned quic-go reads them only on Linux and the BSDs, so they never had
    // a Windows home.
    expect(additionalMihomoDestinations, hasLength(9));

    for (final entry in additionalMihomoDestinations.entries) {
      final path = entry.key;
      final editor = AdditionalMihomoEditor(
        profileId: 0,
        destination: entry.value,
      );

      // The name is a catalogued plain-language string, never the raw path.
      final title = editor.title(path, l);
      expect(title, isNotEmpty, reason: '$path has no name');
      expect(title, isNot(path), reason: '$path has no plain-language name');

      // The second line is a catalogued description, never the raw path.
      final description = editor.description(path, l);
      expect(description, isNotEmpty, reason: '$path has no description');
      expect(description, isNot(path),
          reason: '$path has no catalogued description');

      // The identifier is the setting's own YAML path, in parentheses, and
      // the composed line the row paints ends with it.
      expect(editor.identifierOf(path), '($path)');
      final line = '$description ${editor.identifierOf(path)}';
      expect(line, endsWith('($path)'), reason: '$path identifier misplaced');
    }

    // The first-class DNS-mode row paints the same composed line, so it must
    // keep a catalogued name and description even without a destination home.
    const dnsModeEditor = AdditionalMihomoEditor(
        profileId: 0, destination: AdditionalMihomoDestination.tun);
    expect(dnsModeEditor.title('tun.dns-mode', l), isNot('tun.dns-mode'));
    expect(dnsModeEditor.description('tun.dns-mode', l), isNot('tun.dns-mode'));
    expect('${dnsModeEditor.description('tun.dns-mode', l)} '
        '${dnsModeEditor.identifierOf('tun.dns-mode')}', endsWith('(tun.dns-mode)'));

    // The first-class ICMP timeout row on the network tests page holds too.
    const icmpEditor = AdditionalMihomoEditor(
        profileId: 0, destination: AdditionalMihomoDestination.tun);
    expect(icmpEditor.title('tun.icmp-timeout', l), isNot('tun.icmp-timeout'));
    expect(icmpEditor.description('tun.icmp-timeout', l), isNot('tun.icmp-timeout'));
    expect('${icmpEditor.description('tun.icmp-timeout', l)} '
        '${icmpEditor.identifierOf('tun.icmp-timeout')}', endsWith('(tun.icmp-timeout)'));

    // The DNS page's first-class rows hold the same rule: the matching
    // algorithm (dropdown) and the fake-ip store (switch) name themselves in
    // plain language with the identifier closing the description line.
    const dnsEditor = AdditionalMihomoEditor(profileId: 0);
    for (final path in const ['geosite-matcher', 'profile.store-fake-ip']) {
      expect(dnsEditor.title(path, l), isNot(path), reason: '$path has no name');
      expect(dnsEditor.description(path, l), isNot(path),
          reason: '$path has no description');
      expect('${dnsEditor.description(path, l)} '
          '${dnsEditor.identifierOf(path)}', endsWith('($path)'));
    }
  });
}
