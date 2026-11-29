import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fl_clash/features/update/response_stream.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a response cancelled before consumption is still released', () async {
    var listened = false;
    var cancelled = false;
    final chunks = StreamController<Uint8List>(
      onListen: () => listened = true,
      onCancel: () { cancelled = true; },
    );
    final token = CancelToken()..cancel('before body');
    try {
      await expectLater(
        consumeUpdateResponse(
          ResponseBody(chunks.stream, 200),
          cancelToken: token,
          onChunk: (_) => fail('Cancelled response must not deliver chunks'),
        ),
        throwsA(same(token.cancelError)),
      );
      expect(listened, isTrue);
      expect(cancelled, isTrue);
    } finally {
      await chunks.close();
    }
  });
}
