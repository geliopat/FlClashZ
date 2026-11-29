import 'dart:async';

import 'package:dio/dio.dart';

/// Shared cancellation for manifest and binary response bodies. A transport
/// may have returned its headers but stopped producing body bytes; cancellation
/// must wake a pending read even when the adapter never emits another chunk.
Future<void> consumeUpdateResponse(
  ResponseBody body, {
  CancelToken? cancelToken,
  required FutureOr<void> Function(List<int>) onChunk,
}) async {
  // Headers can have arrived just before cancellation. Subscribe and close
  // even in that case so the body releases its transport without reading data.
  if (cancelToken?.cancelError case final error?) {
    try { await body.stream.listen(null).cancel(); } catch (_) {}
    throw error;
  }
  final chunks = StreamIterator(body.stream);
  void ensureNotCancelled() {
    final error = cancelToken?.cancelError;
    if (error != null) throw error;
  }

  var finished = false;
  Future<void>? closing;
  Future<void> close() => closing ??= chunks.cancel();
  if (cancelToken != null) {
    unawaited(cancelToken.whenCancel.then((_) async {
      if (finished) return;
      try {
        await close();
      } catch (_) {
        // The consumer reports cancellation, not a secondary close error.
      }
    }));
  }
  try {
    while (true) {
      ensureNotCancelled();
      final available = await chunks.moveNext();
      ensureNotCancelled();
      if (!available) break;
      await onChunk(chunks.current);
    }
  } finally {
    finished = true;
    try {
      await close();
    } catch (_) {
      // Closing is best effort once the body is consumed or rejected.
    }
  }
}
