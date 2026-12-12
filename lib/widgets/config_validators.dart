import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/l10n/l10n.dart';

typedef ConfigValidator =
    String? Function(String? value, AppLocalizations appLocalizations);

String? validateCidr(String? value, AppLocalizations appLocalizations) {
  return isCidr(value ?? '') ? null : appLocalizations.invalidCidrContent;
}

/// The sniffer's address lists also take mihomo's geoip: and rule-set: items.
String? validateIpMatcher(String? value, AppLocalizations appLocalizations) {
  final lower = value?.toLowerCase() ?? '';
  if (lower.startsWith('geoip:') || lower.startsWith('rule-set:')) {
    return null;
  }
  return validateCidr(value, appLocalizations);
}

final _portRange = RegExp(r'^([0-9]{1,5})(?:-([0-9]{1,5}))?$');

final _domainLabel = RegExp(
  r'^[A-Za-z0-9_]([A-Za-z0-9_-]{0,61}[A-Za-z0-9_])?$',
);

final _port = RegExp(r'^[0-9]{1,5}$');

bool _isIpv6(String value) =>
    InternetAddress.tryParse(value)?.type == InternetAddressType.IPv6;

bool _isHost(String value) => value.contains(':')
    ? _isIpv6(value)
    : value.length <= 253 && value.split('.').every(_domainLabel.hasMatch);

String? validateHost(String? value, AppLocalizations appLocalizations) {
  return _isHost(value ?? '') ? null : appLocalizations.invalidHostContent;
}

/// mihomo starts no DNS server, and only logs why, for an address this refuses.
String? validateListenAddress(
  String? value,
  AppLocalizations appLocalizations,
) {
  final text = value ?? '';
  final colon = text.lastIndexOf(':');
  final host = colon < 0 ? null : text.substring(0, colon);
  final port = colon < 0 ? '' : text.substring(colon + 1);
  final validHost = switch (host) {
    null => false,
    '' => true,
    final host when host.startsWith('[') && host.endsWith(']') => _isIpv6(
      host.substring(1, host.length - 1),
    ),
    final host => !host.contains(':') && _isHost(host),
  };
  final validPort =
      _port.hasMatch(port) && int.parse(port) > 0 && int.parse(port) <= 65535;
  return validHost && validPort ? null : appLocalizations.invalidListenContent;
}

String? validatePortRange(String? value, AppLocalizations appLocalizations) {
  final match = _portRange.firstMatch(value ?? '');
  if (match == null ||
      [?match[1], ?match[2]].any((port) => int.parse(port) > 65535)) {
    return appLocalizations.invalidPortRangeContent;
  }
  return null;
}
