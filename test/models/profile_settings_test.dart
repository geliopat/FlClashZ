import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:test/test.dart';

/// A user who changed everything the profile may take over.
const _tuned = PatchClashConfig(
  mixedPort: 1080,
  port: 8080,
  socksPort: 1081,
  redirPort: 7892,
  tproxyPort: 7893,
  allowLan: true,
  ipv6: true,
  mode: Mode.global,
  logLevel: LogLevel.debug,
  findProcessMode: FindProcessMode.always,
  interfaceNameMode: InterfaceNameMode.custom,
  interfaceName: 'en1',
  routingMark: 6666,
  tcpConcurrent: false,
  unifiedDelay: false,
  keepAliveInterval: 10,
  keepAliveIdle: 5,
  disableKeepAlive: true,
  externalController: '0.0.0.0:9091',
  secret: 'kept',
  geodataLoader: GeodataLoader.standard,
  geoAutoUpdate: true,
  geoUpdateInterval: 6,
  globalUa: 'mine',
  tun: Tun(enable: true, device: 'utun9', stack: TunStack.gvisor),
);

void main() {
  test('profile geodata ownership contains only explicit canonical URLs', () {
    final payload = profileGeoSetupPayload(42, {
      'geo-ip': 'https://example.invalid/ip.dat',
      'mmdb': '',
      'geosite': 'https://example.invalid/site.dat',
    });
    expect(payload, {
      'profile-id': 42,
      'sources': {
        'geoip': 'https://example.invalid/ip.dat',
        'geosite': 'https://example.invalid/site.dat',
      },
    });
    expect(profileGeoSetupPayload(7, null), {'profile-id': 7, 'sources': {}});
    final params = SetupParams(selectedMap: {}, testUrl: '', profileGeo: payload);
    expect(SetupParams.fromJson(params.toJson()), params);
    expect(params.copyWith(base: const SetupBase(path: 'p', overlay: '{}')).profileGeo, payload);
    expect(params.copyWith(profileGeo: null).toJson().containsKey('profile-geo'), isFalse);
  });

  test('Z3 legacy sniffer protocols appear in the typed inheritance editor', () {
    final legacy = yamlSectionSourcesOf(1, {
      'sniffer': {'sniffing': ['tls', 'HTTP'], 'port-whitelist': [443, '80-81']},
    });
    expect(legacy.sniffer['sniff.TLS'], {'ports': ['443', '80-81']});
    expect(legacy.sniffer['sniff.HTTP'], {'ports': ['443', '80-81']});
    final modern = yamlSectionSourcesOf(1, {
      'sniffer': {
        'sniffing': ['TLS'],
        'port-whitelist': [443],
        'sniff': {'http': {'ports': ['80']}},
      },
    });
    expect(modern.sniffer['sniff.HTTP'], {'ports': ['80']});
    expect(modern.sniffer.containsKey('sniff.TLS'), isFalse);
  });

  test('explicit resource URLs outrank previously owned values and use canonical keys', () {
    final urls = {
      ...defaultGeoXUrl, GeoResource.GEOIP: 'https://old.example/geo.dat',
    };
    final patch = PatchClashConfig(geoXUrl: urls);
    final next = withProfileGeoUrls(patch, {
      'geo-ip': 'https://subscription.example/geo.dat',
      'geo-site': 'https://subscription.example/site.dat',
    });
    expect(next.geoXUrl[GeoResource.GEOIP], 'https://subscription.example/geo.dat');
    expect(next.geoXUrl[GeoResource.GEOSITE], 'https://subscription.example/site.dat');
    expect(next.geoXUrl[GeoResource.MMDB], patch.geoXUrl[GeoResource.MMDB]);
    expect(profileGeoUrls({'geoip': 'https://legacy.example/geo.dat'})[GeoResource.GEOIP],
      'https://legacy.example/geo.dat');
  });
  test(
    'a profile naming nothing leaves the sticky keys and resets the rest',
    () {
      final synced = syncProfileSettings(_tuned, const {}, const []);

      expect(synced.mode, Mode.global);
      expect(synced.tun.enable, isTrue);
      expect(synced.secret, isEmpty);
      expect(synced.externalController, isEmpty);
      expect(synced.copyWith(mode: Mode.rule), const PatchClashConfig());
    },
  );

  test('a geo interval the update timer cannot count is not taken', () {
    for (final interval in [0, -6, 1000000, 3000000, double.infinity]) {
      final synced = syncProfileSettings(
        _tuned,
        {'geo-update-interval': interval},
        const ['geo-update-interval'],
      );

      expect(
        synced.geoUpdateInterval,
        const PatchClashConfig().geoUpdateInterval,
        reason: '$interval',
      );
    }
  });

  test('every named key is taken, converted to the app types', () {
    final synced = syncProfileSettings(
      const PatchClashConfig(),
      const {
        'mixed-port': 7000,
        'socks-port': 7001,
        'allow-lan': true,
        'ipv6': true,
        'mode': 'direct',
        'log-level': 'warning',
        'find-process-mode': 'strict',
        'interface-name': 'eth0',
        'routing-mark': 255,
        'tcp-concurrent': false,
        'unified-delay': false,
        'keep-alive-interval': 15,
        'keep-alive-idle': 7,
        'disable-keep-alive': true,
        'external-controller': '0.0.0.0:9097',
        'secret': 's3cret',
        'geodata-loader': 'standard',
        'geo-auto-update': true,
        'geo-update-interval': 48,
        'geox-url': {'geoip': 'https://geo.example/geoip.dat', 'mmdb': ''},
        'global-ua': 'clash.meta',
        'tun': {'enable': true, 'device': 'utun5', 'stack': 'gVisor'},
      },
      const [
        'mixed-port',
        'socks-port',
        'allow-lan',
        'ipv6',
        'mode',
        'log-level',
        'find-process-mode',
        'interface-name',
        'routing-mark',
        'tcp-concurrent',
        'unified-delay',
        'keep-alive-interval',
        'keep-alive-idle',
        'disable-keep-alive',
        'external-controller',
        'secret',
        'geodata-loader',
        'geo-auto-update',
        'geo-update-interval',
        'geox-url',
        'global-ua',
        'tun',
        'tun.enable',
        'tun.device',
        'tun.stack',
      ],
    );

    expect(synced.mixedPort, 7000);
    expect(synced.socksPort, 7001);
    expect(synced.allowLan, isTrue);
    expect(synced.ipv6, isTrue);
    expect(synced.mode, Mode.direct);
    expect(synced.logLevel, LogLevel.warning);
    expect(synced.findProcessMode, FindProcessMode.strict);
    expect(synced.interfaceNameMode, InterfaceNameMode.custom);
    expect(synced.interfaceName, 'eth0');
    expect(synced.routingMark, 255);
    expect(synced.tcpConcurrent, isFalse);
    expect(synced.unifiedDelay, isFalse);
    expect(synced.keepAliveInterval, 15);
    expect(synced.keepAliveIdle, 7);
    expect(synced.disableKeepAlive, isTrue);
    expect(synced.externalController, '0.0.0.0:9097');
    expect(synced.secret, 's3cret');
    expect(synced.geodataLoader, GeodataLoader.standard);
    expect(synced.geoAutoUpdate, isTrue);
    expect(synced.geoUpdateInterval, 48);
    expect(synced.geoXUrl[GeoResource.GEOIP], 'https://geo.example/geoip.dat');
    expect(synced.geoXUrl[GeoResource.MMDB], defaultGeoXUrl[GeoResource.MMDB]);
    expect(synced.globalUa, 'clash.meta');
    expect(synced.tun.enable, isTrue);
    expect(synced.tun.device, 'utun5');
    expect(synced.tun.stack, TunStack.gvisor);
  });

  test('a key named with a value nothing answers to counts as absent', () {
    final synced = syncProfileSettings(
      _tuned,
      const {
        'mixed-port': 70000,
        'log-level': 'loud',
        'mode': 'tunnel',
        'tun': {'stack': 'kernel', 'enable': 'yes'},
        'allow-lan': 'true',
      },
      const [
        'mixed-port',
        'log-level',
        'mode',
        'tun.stack',
        'tun.enable',
        'allow-lan',
      ],
    );

    expect(synced.mixedPort, defaultMixedPort);
    expect(synced.logLevel, LogLevel.error);
    expect(synced.mode, Mode.global);
    expect(synced.tun.stack, TunStack.mips);
    expect(synced.tun.enable, isTrue);
    expect(synced.allowLan, isFalse);
  });

  test('an empty interface name or controller means off', () {
    final synced = syncProfileSettings(
      _tuned,
      const {'interface-name': '', 'external-controller': '', 'global-ua': ''},
      const ['interface-name', 'external-controller', 'global-ua'],
    );

    expect(synced.interfaceNameMode, InterfaceNameMode.clear);
    expect(synced.externalController, isEmpty);
    expect(synced.globalUa, isNull);
  });

  test('a mode the panel took away is not taken from the file either', () {
    final synced = syncProfileSettings(
      const PatchClashConfig(),
      const {'mode': 'global'},
      const ['mode'],
      modes: const [Mode.rule, Mode.direct],
    );

    expect(synced.mode, Mode.rule);
  });

  test('the settings the sync never touches survive', () {
    final tuned = _tuned.copyWith(
      dnsOverrideKeys: {DnsOverrideKey.nameserver},
      hosts: {'a.example': '10.0.0.1'},
    );

    final synced = syncProfileSettings(tuned, const {}, const []);

    expect(synced.dnsOverrideKeys, {DnsOverrideKey.nameserver});
    expect(synced.hosts, {'a.example': '10.0.0.1'});
  });

  test('a file naming dns takes the whole section into the override layer', () {
    final synced = syncProfileSettings(
      const PatchClashConfig(),
      const {
        'dns': {
          'enable': true,
          'enhanced-mode': 'fake-ip',
          'nameserver': ['https://dns.example/dns-query'],
          'unknown-key': ['ignored'],
          'fallback-filter': {'geoip': true, 'geoip-code': 'RU'},
        },
      },
      const ['dns'],
    );

    expect(synced.dns.enable, isTrue);
    expect(synced.dns.enhancedMode, DnsMode.fakeIp);
    expect(synced.dns.nameserver, ['https://dns.example/dns-query']);
    expect(synced.dnsOverrideKeys, {
      DnsOverrideKey.enable,
      DnsOverrideKey.enhancedMode,
      DnsOverrideKey.nameserver,
      DnsOverrideKey.fallbackFilterGeoip,
      DnsOverrideKey.fallbackFilterGeoipCode,
    });

    // Without the name the layer is the user's and survives untouched.
    final unnamed = syncProfileSettings(synced, const {}, const []);
    expect(unnamed.dnsOverrideKeys, synced.dnsOverrideKeys);
    expect(unnamed.dns.enhancedMode, DnsMode.fakeIp);
  });

  test('a dns section the model cannot hold leaves the layer alone', () {
    final tuned = _tuned.copyWith(
      dns: const Dns(enhancedMode: DnsMode.redirHost),
      dnsOverrideKeys: {DnsOverrideKey.enhancedMode},
    );

    // `hosts` is DNS metadata, not an enhanced-mode; the decode refuses it.
    final synced = syncProfileSettings(
      tuned,
      const {
        'dns': {'enhanced-mode': 'hosts'},
      },
      const ['dns'],
    );

    expect(synced.dns.enhancedMode, DnsMode.redirHost);
    expect(synced.dnsOverrideKeys, {DnsOverrideKey.enhancedMode});
  });

  test('a dns enum the profile leaves empty does not break the sync', () {
    final tuned = _tuned.copyWith(
      dns: const Dns(enhancedMode: DnsMode.fakeIp),
      dnsOverrideKeys: {DnsOverrideKey.enhancedMode},
    );

    // A parsed profile can name an enum field with an empty value; the model's
    // enum decoder throws ArgumentError on it, not the FormatException the
    // section's catch used to cover.
    final synced = syncProfileSettings(
      tuned,
      const {
        'dns': {
          'enable': true,
          'enhanced-mode': 'fake-ip',
          'cache-algorithm': '',
        },
      },
      const ['dns'],
    );

    // The unreadable field leaves the whole section to the file; the layer the
    // user owns survives and the sync returns instead of throwing.
    expect(synced.dns.enhancedMode, DnsMode.fakeIp);
    expect(synced.dnsOverrideKeys, {DnsOverrideKey.enhancedMode});
  });

  test(
    'the tun app lists are taken from the profile and dropped without it',
    () {
      final synced = syncProfileSettings(
        _tuned,
        const {
          'tun': {
            'include-package': [' com.a ', 'com.b', '', 7],
            'exclude-package': ['com.c'],
          },
        },
        const ['tun', 'tun.include-package', 'tun.exclude-package'],
      );

      expect(synced.tun.includePackage, ['com.a', 'com.b']);
      expect(synced.tun.excludePackage, ['com.c']);

      final dropped = syncProfileSettings(synced, const {}, const []);
      expect(dropped.tun.includePackage, isEmpty);
      expect(dropped.tun.excludePackage, isEmpty);
    },
  );

  test('the tun routes are taken from the profile, valid ones only, and '
      'dropped without it', () {
    final synced = syncProfileSettings(
      _tuned,
      const {
        'tun': {
          'route-address': ['0.0.0.0/1', ' 128.0.0.0/1 ', 'nonsense', '::/1'],
          'route-exclude-address': ['10.0.0.0/8', 5],
        },
      },
      const ['tun', 'tun.route-address', 'tun.route-exclude-address'],
    );

    expect(synced.tun.routeAddress, ['0.0.0.0/1', '128.0.0.0/1', '::/1']);
    expect(synced.tun.routeExcludeAddress, ['10.0.0.0/8']);

    final dropped = syncProfileSettings(synced, const {}, const []);
    expect(dropped.tun.routeAddress, isEmpty);
    expect(dropped.tun.routeExcludeAddress, isEmpty);
  });

  test('the file sets the tun mtu and congestion control it names', () {
    final synced = syncProfileSettings(
      _tuned,
      const {
        'tun': {'mtu': 1500, 'congestion-controller': 'BBR'},
      },
      const ['tun', 'tun.mtu', 'tun.congestion-controller'],
    );

    expect(synced.tun.mtu, 1500);
    expect(synced.tun.congestionController, 'bbr');

    final invalid = syncProfileSettings(
      _tuned,
      const {
        'tun': {'mtu': 100, 'congestion-controller': 'vegas'},
      },
      const ['tun', 'tun.mtu', 'tun.congestion-controller'],
    );

    expect(invalid.tun.mtu, defaultTunMtu);
    expect(invalid.tun.congestionController, defaultCongestionController);
  });

  test('the first user:pass entry turns authentication on', () {
    expect(
      authenticationFrom(['alice:s3:cret', 'bob:pw']),
      const AuthenticationProps(
        enable: true,
        username: 'alice',
        password: 's3:cret',
      ),
    );
    expect(
      authenticationFrom([':nouser', 'bob:pw']),
      const AuthenticationProps(enable: true, username: 'bob', password: 'pw'),
    );
    expect(
      authenticationFrom([' alice : secret ']),
      const AuthenticationProps(
        enable: true,
        username: ' alice ',
        password: ' secret ',
      ),
    );
    expect(authenticationFrom(<String>[]), const AuthenticationProps());
    expect(authenticationFrom(null), const AuthenticationProps());
    expect(authenticationFrom('alice:pw'), const AuthenticationProps());
  });
}
