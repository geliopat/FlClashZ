import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/update_route.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/update/manifest.dart';
import 'package:fl_clash/features/update/manifest_signature.dart';
import 'package:flutter_test/flutter_test.dart';

const _url = 'https://mirror.example/manifest.json';
final _seed = List<int>.generate(32, (i) => i * 11 + 3);

class _Adapter implements HttpClientAdapter {
  final ResponseBody body;

  _Adapter(this.body);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async =>
      body;

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _manifest(String version) => {
  'version': version,
  'assets': [
    {
      'name': 'FlClashZ-windows-amd64-setup.exe',
      'url': 'https://mirror.example/$version/FlClashZ-windows-amd64-setup.exe',
      'sha256': 'b' * 64,
    },
  ],
};

Future<Map<String, dynamic>> _signed(String version) async {
  final manifest = _manifest(version);
  final message = updateManifestMessage(version, [
    for (final asset in manifest['assets'] as List)
      (
        name: asset['name'] as String,
        sha256: asset['sha256'] as String,
      ),
  ]);
  final signature = await signUpdateManifest(message, _seed);
  return {...manifest, 'signature': signature.signature};
}

Future<Map<String, dynamic>?> offer(
  String version, {
  required String current,
  required bool pre,
  bool dev = false,
  bool allowOlder = false,
  required List<String> keys,
}) async {
  final manifest = await _signed(version);
  return fetchManifestUpdate(
    Dio()..httpClientAdapter = _Adapter(
      ResponseBody.fromString(jsonEncode(manifest), 200),
    ),
    Uri.parse(_url),
    currentVersion: current,
    pre: pre,
    dev: dev,
    allowOlder: allowOlder,
    keys: keys,
  );
}

void main() {
  late List<String> keys;

  setUpAll(() async {
    keys = [(await signUpdateManifest(const [], _seed)).publicKey];
  });

  test('the build keeps its own series until another one is chosen', () {
    expect(routeOfBuild('stable'), (pre: false, dev: false));
    expect(routeOfBuild('dev'), (pre: true, dev: true));
    expect(routeOfBuild('pre'), (pre: true, dev: false));
    for (final appEnv in ['stable', 'dev', 'pre']) {
      expect(
        updateRoute(appEnv: appEnv, channel: UpdateChannel.followBuild),
        routeOfBuild(appEnv),
        reason: '$appEnv must keep its own series untouched',
      );
    }
  });

  test('a chosen series replaces the build series, not the whole build', () {
    expect(
      updateRoute(appEnv: 'dev', channel: UpdateChannel.stable),
      (pre: false, dev: false),
    );
    expect(
      updateRoute(appEnv: 'stable', channel: UpdateChannel.dev),
      (pre: true, dev: true),
    );
    expect(
      updateRoute(appEnv: 'stable', channel: UpdateChannel.followBuild),
      routeOfBuild('stable'),
    );
  });

  test('the picked series offers its newest release, an older one included',
      () async {
    expect(
      (await offer(
        'v1.2.1',
        current: '1.3.1-dev',
        pre: false,
        allowOlder: true,
        keys: keys,
      ))?['tag_name'],
      'v1.2.1',
    );
    expect(
      (await offer(
        'v1.4.0-dev',
        current: '1.2.1',
        pre: true,
        dev: true,
        keys: keys,
      ))?['tag_name'],
      'v1.4.0-dev',
    );
  });

  test('a switch is what makes an older release installable, never a stale offer',
      () async {
    expect(
      (await offer('v1.2.1', current: '1.3.1-dev', pre: false, keys: keys)),
      isNull,
    );
    expect(
      (await offer(
        'v1.3.1-dev',
        current: '1.3.1-dev',
        pre: true,
        dev: true,
        allowOlder: true,
        keys: keys,
      )),
      isNull,
    );
  });

  test('the other series is still refused when this one was asked for', () async {
    final dio = Dio()
      ..httpClientAdapter = _Adapter(
        ResponseBody.fromString(jsonEncode(await _signed('v1.3.1-dev')), 200),
      );
    await expectLater(
      fetchManifestUpdate(
        dio,
        Uri.parse(_url),
        currentVersion: '1.2.1',
        pre: false,
        keys: keys,
      ),
      throwsA(
        isA<UpdateManifestException>().having(
          (e) => e.reason,
          'reason',
          contains('other channel'),
        ),
      ),
    );
  });
}
