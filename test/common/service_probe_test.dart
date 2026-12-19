import 'dart:convert';

import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockCore extends Mock implements CoreHandlerInterface {}

void main() {
  test('IP-only, trace and selectable JSON source formats', () {
    expect(parseFlexibleIpBody('8.8.8.8\n'), const IpInfo(ip: '8.8.8.8', countryCode: ''));
    expect(parseFlexibleIpBody('ip=1.1.1.1\nloc=DE\n'), const IpInfo(ip: '1.1.1.1', countryCode: 'DE'));
    expect(parseFlexibleIpBody('{"ipAddress":"1.1.1.1","countryCode":"GB"}'),
      const IpInfo(ip: '1.1.1.1', countryCode: 'GB'));
    expect(parseFlexibleIpBody('{"success":false,"ip":"1.1.1.1"}'), isNull);
    expect(parseFlexibleIpBody('<html>1.1.1.1</html>'), isNull);
  });
  test('automatic IP sources reject invalid addresses and explicit failures', () {
    for (final (url, body) in [
      ('http://ip-api.com/json', '{"query":"not-an-ip","countryCode":"US"}'),
      ('https://ipinfo.io/json', '{"ip":"999.0.0.1","country":"DE"}'),
      ('https://api.ipquery.io/?format=json', '{"ip":"","location":{"country_code":"GB"}}'),
      ('https://api.seeip.org/geoip', '{"ip":"1.1.1.1","country_code":"US","success":false}'),
      ('https://ident.me/json', '{"ip":"1.1.1.1","cc":"DE","error":true}'),
      ('http://ip-api.com/json', '{"query":"1.1.1.1","countryCode":"US","status":"fail"}'),
    ]) {
      expect(parseOutboundIp(OutboundIpResult(url: url, body: body)), isNull,
          reason: url);
    }
    expect(parseOutboundIp(const OutboundIpResult(
      url: 'https://ipinfo.io/json',
      body: '{"ip":"2001:db8::1","country":"DE"}',
    )), const IpInfo(ip: '2001:db8::1', countryCode: 'DE'));
  });

  setUpAll(() {
    registerFallbackValue(const ServiceCheckParams(timeout: 0));
    registerFallbackValue(const OutboundIpParams(timeout: 0));
  });

  late _MockCore core;
  late CoreController controller;

  setUp(() {
    core = _MockCore();
    controller = CoreController.scoped(core);
  });

  group('ServiceProbeStatus', () {
    test('maps every status the Core can report', () {
      for (final status in ServiceProbeStatus.values) {
        expect(ServiceProbeStatus.byId(status.id), status);
      }
    });

    test('an unknown status reads as a failure rather than throwing', () {
      expect(ServiceProbeStatus.byId('brand-new'), ServiceProbeStatus.failed);
    });
  });

  group('ServiceTarget', () {
    test('ids are unique', () {
      final ids = ServiceTarget.values.map((target) => target.id).toSet();
      expect(ids, hasLength(ServiceTarget.values.length));
    });

    test('resolves an id back to its target', () {
      expect(ServiceTarget.byId('disney-plus'), ServiceTarget.disneyPlus);
      expect(ServiceTarget.byId('nope'), isNull);
    });
  });

  group('orderServiceTargets', () {
    test('an empty order keeps the declared one', () {
      expect(orderServiceTargets(const []), ServiceTarget.values);
    });

    test('drops unknown and repeated ids and appends the missing', () {
      final ordered = orderServiceTargets(const [
        'netflix',
        'retired',
        'google',
        'netflix',
      ]);

      expect(ordered.take(2), [ServiceTarget.netflix, ServiceTarget.google]);
      expect(ordered.skip(2), [
        for (final target in ServiceTarget.values)
          if (target != ServiceTarget.netflix && target != ServiceTarget.google)
            target,
      ]);
    });
  });

  group('ServiceCheck.of', () {
    test('carries the region, node and check time across', () {
      final check = ServiceCheck.of(
        const ServiceCheckItem(
          name: 'netflix',
          status: 'originals-only',
          region: 'JP',
          delay: 87,
          chains: ['JP-02', 'auto'],
          checkedAt: 1700000000000,
          coreEpoch: 7,
          routeVersion: 42,
          hits: [RouteHit(host: 'www.netflix.com:443', exit: 'JP-02')],
        ),
      );

      expect(check.status, ServiceProbeStatus.originalsOnly);
      expect(check.region, 'JP');
      expect(check.delay, 87);
      expect(check.node, 'JP-02');
      expect(check.chains, ['JP-02', 'auto']);
      expect(check.coreEpoch, 7);
      expect(check.routeVersion, 42);
      expect(check.hits, const [
        RouteHit(host: 'www.netflix.com:443', exit: 'JP-02'),
      ]);
      expect(
        check.checkedAt,
        DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
    });

    test('drops the placeholders the Core sends for absent values', () {
      final check = ServiceCheck.of(
        const ServiceCheckItem(name: 'google', status: 'failed'),
      );

      expect(check.status, ServiceProbeStatus.failed);
      expect(check.delay, isNull);
      expect(check.region, isNull);
      expect(check.node, isNull);
      expect(check.checkedAt, isNull);
    });
  });

  group('checkServices', () {
    test(
      'asks the Core for the named targets and keys the answers back',
      () async {
        late ServiceCheckParams sent;
        when(() => core.serviceCheck(any())).thenAnswer((invocation) async {
          sent = invocation.positionalArguments.single as ServiceCheckParams;
          return const [
            ServiceCheckItem(name: 'claude', status: 'available', delay: 40),
            ServiceCheckItem(name: 'gemini', status: 'unsupported-region'),
          ];
        });

        final checks = await checkServices(
          controller,
          proxyName: 'HK-01',
          targets: const [ServiceTarget.claude, ServiceTarget.gemini],
        );

        expect(sent.proxyName, 'HK-01');
        expect(sent.names, ['claude', 'gemini']);
        expect(sent.timeout, probeTimeoutDuration.inMilliseconds);
        expect(
          checks[ServiceTarget.claude]?.status,
          ServiceProbeStatus.available,
        );
        expect(
          checks[ServiceTarget.gemini]?.status,
          ServiceProbeStatus.unsupportedRegion,
        );
      },
    );

    test('an empty target list asks for every service', () async {
      late ServiceCheckParams sent;
      when(() => core.serviceCheck(any())).thenAnswer((invocation) async {
        sent = invocation.positionalArguments.single as ServiceCheckParams;
        return const [];
      });

      await checkServices(controller);

      expect(sent.names, isEmpty);
      expect(sent.proxyName, isEmpty);
    });

    test('skips a name this build does not know', () async {
      when(() => core.serviceCheck(any())).thenAnswer(
        (_) async => const [
          ServiceCheckItem(name: 'someday-tv', status: 'available'),
          ServiceCheckItem(name: 'spotify', status: 'available'),
        ],
      );

      final checks = await checkServices(controller);

      expect(checks.keys, [ServiceTarget.spotify]);
    });
  });

  group('lookupOutboundIp', () {
    test('hands the Core every source and parses the one that won', () async {
      late OutboundIpParams sent;
      when(() => core.outboundIp(any())).thenAnswer((invocation) async {
        sent = invocation.positionalArguments.single as OutboundIpParams;
        return const OutboundIpResult(
          url: 'http://ip-api.com/json',
          body: '{"query":"203.0.113.7","countryCode":"US"}',
        );
      });

      final ipInfo = parseOutboundIp(
        await lookupOutboundIp(controller, 'HK-01'),
      );

      expect(sent.urls, ipInfoSources.keys.toList());
      expect(sent.proxyName, 'HK-01');
      expect(sent.timeout, outboundIpTimeoutDuration.inMilliseconds);
      expect(ipInfo, const IpInfo(ip: '203.0.113.7', countryCode: 'US'));
    });

    test('parses whichever source answered, not just the first', () async {
      when(() => core.outboundIp(any())).thenAnswer(
        (_) async => OutboundIpResult(
          url: 'https://ident.me/json',
          body: jsonEncode({'ip': '198.51.100.4', 'cc': 'DE'}),
        ),
      );

      final ipInfo = parseOutboundIp(
        await lookupOutboundIp(controller, 'DE-01'),
      );

      expect(ipInfo, const IpInfo(ip: '198.51.100.4', countryCode: 'DE'));
    });

    test('gives up on an error, an empty body or an unparseable one', () async {
      final answers = <OutboundIpResult?>[
        const OutboundIpResult(error: 'timeout'),
        const OutboundIpResult(url: 'https://ident.me/json'),
        const OutboundIpResult(url: 'https://ident.me/json', body: 'garbage'),
        const OutboundIpResult(
          url: 'https://unknown.example',
          body: 'ip=1.2.3.4',
        ),
        null,
      ];
      when(
        () => core.outboundIp(any()),
      ).thenAnswer((_) async => answers.removeAt(0));

      for (var attempt = 0; attempt < 5; attempt++) {
        expect(
          parseOutboundIp(await lookupOutboundIp(controller, 'HK-01')),
          isNull,
        );
      }
    });
  });

  group('fetchOutboundIp', () {
    test('asks every source when nothing is picked and keeps the raw result', () async {
      late OutboundIpParams sent;
      when(() => core.outboundIp(any())).thenAnswer((invocation) async {
        sent = invocation.positionalArguments.single as OutboundIpParams;
        return const OutboundIpResult(
          url: 'http://ip-api.com/json',
          body: '{"query":"203.0.113.7","countryCode":"US"}',
          chains: ['DIRECT'],
        );
      });

      final fetched = await fetchOutboundIp(
        controller,
        '',
        timeout: const Duration(seconds: 6),
      );

      expect(sent.proxyName, isEmpty);
      expect(sent.urls, ipInfoSources.keys.toList());
      expect(sent.timeout, 6000);
      expect(fetched.info, const IpInfo(ip: '203.0.113.7', countryCode: 'US'));
      expect(fetched.result?.chains, ['DIRECT']);
    });

    test('a picked source gets half the budget and the fallback the rest', () async {
      final timeouts = <int>[];
      final asked = <List<String>>[];
      var proxyName = '';
      when(() => core.outboundIp(any())).thenAnswer((invocation) async {
        final params = invocation.positionalArguments.single as OutboundIpParams;
        proxyName = params.proxyName;
        timeouts.add(params.timeout);
        asked.add(params.urls);
        // The picked source stalls; a fallback source answers.
        return params.urls.contains('https://ident.me/json')
            ? const OutboundIpResult(
                url: 'https://ident.me/json',
                body: '{"ip":"198.51.100.4","cc":"DE"}',
              )
            : const OutboundIpResult(error: 'timeout');
      });

      final fetched = await fetchOutboundIp(
        controller,
        'HK-01',
        selectedUrl: 'https://ipinfo.io/json',
        timeout: const Duration(seconds: 6),
      );

      expect(asked.first, ['https://ipinfo.io/json']);
      expect(asked.last, isNot(contains('https://ipinfo.io/json')));
      expect(timeouts.first, 3000);
      expect(timeouts.last, inInclusiveRange(1, 6000));
      expect(proxyName, 'HK-01');
      expect(fetched.info, const IpInfo(ip: '198.51.100.4', countryCode: 'DE'));
    });

    test('a custom source parses flexibly and never falls back when disabled', () async {
      when(() => core.outboundIp(any())).thenAnswer(
        (_) async => const OutboundIpResult(
          url: 'https://checkip.amazonaws.com/',
          body: '203.0.113.9\n',
        ),
      );

      final fetched = await fetchOutboundIp(
        controller,
        '',
        selectedUrl: 'https://checkip.amazonaws.com/',
        customUrl: 'https://checkip.amazonaws.com/',
        fallback: false,
        timeout: const Duration(seconds: 6),
      );

      expect(fetched.info, const IpInfo(ip: '203.0.113.9', countryCode: ''));
      verify(() => core.outboundIp(any())).called(1);
    });
  });
}
