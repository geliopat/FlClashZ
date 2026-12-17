import 'package:fl_clash/common/yaml.dart';

enum MihomoValueKind { boolean, integer, string, strings }

/// Remaining editable fields of the released FlClashZ Core v1.19.34-z.3.
/// Engine d6f29e555e63906208d9b5cba098af802126ba24;
/// source-settings contract: host 03c93c9adf1d847be367f1ecd1f3381d6bb25183.
/// Routing definitions, credentials, internal file descriptors, unsafe
/// controller transports, OS-specific and non-public knobs are not an
/// arbitrary override surface. Existing typed editors own their fields.
const additionalMihomoKeys = <String, MihomoValueKind>{
  'inbound-tfo': MihomoValueKind.boolean,
  'lan-allowed-ips': MihomoValueKind.strings,
  'lan-disallowed-ips': MihomoValueKind.strings,
  'bind-address': MihomoValueKind.string,
  'geodata-mode': MihomoValueKind.boolean,
  'geosite-matcher': MihomoValueKind.string,
  'etag-support': MihomoValueKind.boolean,
  'profile.store-fake-ip': MihomoValueKind.boolean,
  'experimental.dialer-ip4p-convert': MihomoValueKind.boolean,
  'tun.inet6-address': MihomoValueKind.strings,
  'tun.loopback-address': MihomoValueKind.strings,
  'tun.endpoint-independent-nat': MihomoValueKind.boolean,
  'tun.icmp-timeout': MihomoValueKind.integer,
  'tun.dns-mode': MihomoValueKind.string,
};

/// The page each relocated core field is edited on. The standalone "Additional
/// Mihomo settings" page is gone: every key moved onto the page that already
/// owns its subject, which you settled for all sixteen on 2026-12-06.
enum AdditionalMihomoDestination { network, profiles, tun, ports }

/// Where each relocated key lives. `geodata-mode` is deliberately absent: it is
/// already edited per profile by `ProfileGeoModeItem` in Resources, writing the
/// same `additionalSettingsYaml` key, so a second home would list it twice.
const additionalMihomoDestinations = <String, AdditionalMihomoDestination>{
  'inbound-tfo': AdditionalMihomoDestination.network,
  'lan-allowed-ips': AdditionalMihomoDestination.network,
  'lan-disallowed-ips': AdditionalMihomoDestination.network,
  'experimental.dialer-ip4p-convert': AdditionalMihomoDestination.network,
  // geosite-matcher and profile.store-fake-ip are deliberately absent: the DNS
  // page owns both as first-class rows (the matcher with its two-name
  // dropdown, the store behind the usual switch), so a second home in the
  // additional editor would list them twice and re-expose the add-parameter
  // dialog the owner retired. They stay in additionalMihomoKeys so the value
  // still stores and validates.
  'etag-support': AdditionalMihomoDestination.profiles,
  'tun.inet6-address': AdditionalMihomoDestination.tun,
  'tun.loopback-address': AdditionalMihomoDestination.tun,
  'tun.endpoint-independent-nat': AdditionalMihomoDestination.tun,
  // tun.dns-mode is deliberately absent: the Network page owns it as a
  // first-class TUN row (its own lock, takeover and three-value picker), so a
  // second home in the additional editor would list it twice and re-expose the
  // add-default path that read the core's empty legacy default. It stays in
  // additionalMihomoKeys so the value still stores and validates.
  'bind-address': AdditionalMihomoDestination.ports,
  // tun.icmp-timeout is deliberately absent: the network tests page owns it
  // as a first-class row (its own lock, takeover and picker), so a second home
  // in the additional editor would list it twice and re-expose the add
  // parameter path. It stays in additionalMihomoKeys so the value still
  // stores and validates.
};

/// The keys [destination] owns, in the declaration order of
/// [additionalMihomoKeys]. This is the only predicate the editors use, so a key
/// can never be reachable from two pages at once.
List<String> additionalMihomoKeysOf(AdditionalMihomoDestination destination) =>
    additionalMihomoKeys.keys
        .where((path) => additionalMihomoDestinations[path] == destination)
        .toList();

/// The pinned sing-tun listener validates this key itself:
/// `listener/sing_tun/server.go` accepts only `""`, `disabled`, `native` and
/// `hijack`, and an empty value keeps its older behaviour. The Windows
/// application pins its own default to `hijack`, but a subscription value now
/// survives and a profile override may pick any of the three names below.
const tunDnsModes = ['disabled', 'native', 'hijack'];
const defaultTunDnsMode = 'hijack';

/// The GeoSite matcher implementations the pinned core accepts, and its own
/// default: `geodata.SiteMatcherName()` starts at `succinct` and every value
/// outside the set falls back to it. The DNS page's first-class row offers
/// these two names over the same dropdown the DNS-mode row carries.
const geositeMatchers = ['succinct', 'mph'];
const defaultGeositeMatcher = 'succinct';

/// The pinned core's own ICMP timeout: `listener/sing/sing.go` keeps
/// `ICMPTimeout = 10 * time.Second`, and a zero in the YAML keeps that
/// default, so the first-class row shows ten seconds until a profile owns
/// another value.
const defaultTunIcmpTimeout = 10;

/// The whole seconds the first-class ICMP timeout row offers; the core reads
/// the value as seconds and the pinned listener validates the integer range.
const tunIcmpTimeouts = [5, 10, 15, 30, 60];

/// Z3 appends these address-family lists to the generic lists before
/// splitting routes by family. They are compatibility inputs, not separate
/// user-facing settings.
const _tunRouteAliases = <String, List<String>>{
  'route-address': ['inet4-route-address', 'inet6-route-address'],
  'route-exclude-address': ['inet4-route-exclude-address', 'inet6-route-exclude-address'],
};

/// Preserve order, duplicates, explicit empty lists and unrelated options.
/// Do not hide malformed lists from native validation.
Map<String, dynamic> normalizeTunRouteAliases(Map<String, dynamic> raw) {
  final result = Map<String, dynamic>.of(raw);
  for (final entry in _tunRouteAliases.entries) {
    final aliases = entry.value;
    if (!aliases.any(raw.containsKey)) continue;
    final names = [entry.key, ...aliases];
    if (names.any((name) {
      final value = raw[name];
      return value != null &&
          (value is! List || value.any((route) => route is! String));
    })) {
      continue;
    }
    result[entry.key] = [
      for (final name in names)
        if (raw[name] case final List routes) ...routes.cast<String>(),
    ];
    for (final alias in aliases) {
      result.remove(alias);
    }
  }
  return result;
}

bool _isStoredTunAlias(String path) => _tunRouteAliases.values
    .expand((aliases) => aliases)
    .any((alias) => path == 'tun.$alias');

/// Never infer absence from null/false/zero. Map keys are fixed paths only;
/// policy domains and lists remain values rather than split path components.
({bool present, Object? value}) additionalSourceOf(Map<String, dynamic> config, String path) {
  Object? value = config;
  for (final part in path.split('.')) {
    if (value is! Map || !value.containsKey(part)) return (present: false, value: null);
    value = value[part];
  }
  return (present: true, value: value);
}

Object additionalDefault(MihomoValueKind kind) => switch (kind) {
  MihomoValueKind.boolean => false,
  MihomoValueKind.integer => 0,
  MihomoValueKind.string => '',
  MihomoValueKind.strings => <String>[],
};

Object validateAdditionalValue(String path, Object? value) {
  final kind = additionalMihomoKeys[path];
  if (kind == null) throw FormatException('Unsupported or protected Mihomo setting: $path');
  final valid = switch (kind) {
    MihomoValueKind.boolean => value is bool,
    MihomoValueKind.integer => value is int && value >= 0 && value <= 0x7fffffff,
    MihomoValueKind.string => value is String,
    MihomoValueKind.strings => value is List && value.every((item) => item is String),
  };
  if (!valid) throw FormatException('Invalid value for $path');
  // The core rejects anything outside its own dns-mode set, so the editor must
  // not store a name the pinned listener would refuse to load.
  if (path == 'tun.dns-mode' && !tunDnsModes.contains(value)) {
    throw FormatException('Invalid value for $path');
  }
  if (kind == MihomoValueKind.strings) return (value as List).map((item) => item.toString()).toList();
  return value!;
}

Map<String, Object> decodeAdditionalSettings(String content) {
  final decoded = loadPlainYaml(content);
  if (decoded == null) return {};
  if (decoded is! Map) throw const FormatException('Additional settings must be a mapping');
  // Retire obsolete and unsupported Windows overrides from the unreleased
  // additional editor without invalidating the other settings. The QUIC GSO
  // and ECN flags join here: the pinned quic-go reads them only on Linux and
  // the BSDs, so on Windows they never reached the transport, and a profile
  // that still carries them keeps every other setting.
  // Legacy subscription fields are handled separately by the core overlay.
  return {
    for (final e in decoded.entries)
      if (!const {
        'sniffer.sniffing',
        'sniffer.port-whitelist',
        'inbound-mptcp',
        'experimental.quic-go-disable-gso',
        'experimental.quic-go-disable-ecn',
      }.contains(e.key))
        e.key.toString(): _isStoredTunAlias(e.key.toString())
            ? _decodeStoredTunAlias(e.key.toString(), e.value)
            : validateAdditionalValue(e.key.toString(), e.value),
  };
}

// Retain local data written by the unreleased additional editor; it is
// normalized with the subscription before the generic TUN override wins.
List<String> _decodeStoredTunAlias(String path, Object? value) {
  if (value is! List || value.any((route) => route is! String)) {
    throw FormatException('Invalid value for $path');
  }
  return value.cast<String>().toList();
}

/// Restore explicitly supplied section values before the application's
/// controlled overlays. Do not let a typed/default-filled core representation
/// turn an empty list/map, false or zero into an implicit default.
Map<String, dynamic> restoreExplicitMihomoSettings(
  Map<String, dynamic> raw, Map<String, dynamic> explicit,
) {
  final result = Map<String, dynamic>.of(raw);
  for (final section in ['dns', 'tun', 'sniffer', 'ntp', 'profile', 'experimental']) {
    final source = explicit[section];
    if (source is! Map) continue;
    final previous = result[section];
    final merged = <String, dynamic>{
      if (previous is Map) ...previous.cast<String, dynamic>(),
      ...source.cast<String, dynamic>(),
    };
    if (section == 'dns' && previous is Map) {
      // Mihomo's policy maps are ordered. The typed base carries their
      // order, whereas sourceSettings is a Go map serialized by key.
      for (final key in ['nameserver-policy', 'proxy-server-nameserver-policy']) {
        final supplied = source[key];
        final parsed = previous[key];
        if (supplied is Map && supplied.isNotEmpty && parsed is Map &&
            parsed.length == supplied.length &&
            supplied.keys.every(parsed.containsKey)) {
          merged[key] = parsed;
        }
      }
      final fallback = source['fallback-filter'];
      final parsedFallback = previous['fallback-filter'];
      if (fallback is Map && fallback.isNotEmpty && parsedFallback is Map) {
        merged['fallback-filter'] = {...parsedFallback, ...fallback};
      }
    }
    result[section] = merged;
  }
  for (final key in additionalMihomoKeys.keys.where((key) => !key.contains('.'))) {
    if (explicit.containsKey(key)) result[key] = explicit[key];
  }
  return result;
}

void applyAdditionalSettings(Map<dynamic, dynamic> raw, String content) {
  final values = decodeAdditionalSettings(content);
  for (final entry in values.entries) {
    final parts = entry.key.split('.');
    if (parts.length == 1) {
      raw[parts.single] = entry.value;
    } else {
      final previous = raw[parts.first];
      raw[parts.first] = {if (previous is Map) ...previous, parts.last: entry.value};
    }
  }
}
