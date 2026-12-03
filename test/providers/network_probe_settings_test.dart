import 'dart:convert';
import 'package:fl_clash/providers/network_probe_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings round trip preserves custom URL while using a preset', () {
    const settings = NetworkProbeSettings(ipSource: 'IPinfo', customIpUrl: 'https://example.com/ip',
      ipFallback: false, ipTimeout: 15, serviceTimeout: 20);
    final restored = NetworkProbeSettings.decode(jsonEncode(settings.toJson()));
    expect(restored.ipKey, settings.ipKey);
    expect(restored.serviceTimeout, 20);
    expect(restored.copyWith(ipSource: 'custom').selectedIpUrl, 'https://example.com/ip');
  });
  test('malformed timeout preserves other network probe preferences', () {
    final settings = NetworkProbeSettings.decode(
      '{"source":"IPinfo","customUrl":"https://example.com/ip",'
      '"fallback":false,"ipTimeout":15.0,"serviceTimeout":20}',
    );
    expect(settings.ipSource, 'IPinfo');
    expect(settings.customIpUrl, 'https://example.com/ip');
    expect(settings.ipFallback, isFalse);
    expect(settings.ipTimeout, 6);
    expect(settings.serviceTimeout, 20);

    final reversed = NetworkProbeSettings.decode(
      '{"source":"custom","customUrl":"https://example.com/ip",'
      '"fallback":false,"ipTimeout":15,"serviceTimeout":20.0}',
    );
    expect(reversed.selectedIpUrl, 'https://example.com/ip');
    expect(reversed.ipFallback, isFalse);
    expect(reversed.ipTimeout, 15);
    expect(reversed.serviceTimeout, 10);
  });
  test('invalid saved settings use safe defaults', () {
    final settings = NetworkProbeSettings.decode('{"source":"unknown","customUrl":"file:///tmp/ip","ipTimeout":-1}');
    expect(settings.ipSource, 'auto');
    expect(settings.ipTimeout, 6);
    expect(settings.customIpUrl, const NetworkProbeSettings().customIpUrl);
  });
}
