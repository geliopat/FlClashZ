import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/connection_snapshot.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core.dart';

/// A successful poll is a new time sample even when the connection counters
/// have not moved. Speed projections must be able to decay to zero.
class ConnectionStatisticsSample {
  const ConnectionStatisticsSample(this.snapshot, this.sampledAt);

  final ConnectionSnapshot snapshot;
  final DateTime sampledAt;
}

/// A refresh requests a new sample without disposing the shared feed.
final connectionStatisticsRefreshProvider =
    NotifierProvider<ConnectionStatisticsRefresh, int>(ConnectionStatisticsRefresh.new);

class ConnectionStatisticsRefresh extends Notifier<int> {
  @override
  int build() => 0;

  void request() => state++;
}

/// One demand-driven UI connection feed per provider container. The core
/// controller still owns coalescing and invalidation for explicit reads.
final connectionStatisticsProvider =
    StreamProvider.autoDispose<ConnectionStatisticsSample?>((ref) {
  final core = ref.watch(coreHandlerProvider);
  final stream = StreamController<ConnectionStatisticsSample?>();
  Timer? timer;
  var disposed = false;
  var listening = false;
  var paused = false;
  var polling = false;
  var emitted = false;
  var generation = 0;
  var freshRequired = false;
  var visible = ref.read(appVisibleProvider);
  var status = ref.read(coreStatusProvider);
  ConnectionSnapshot? previous;

  bool getEligible() =>
      !disposed && listening && !paused && visible &&
      status == CoreStatus.connected;

  void publish(ConnectionSnapshot? sample) {
    if (disposed || !listening || paused ||
        (emitted && previous == null && sample == null)) {
      return;
    }
    emitted = true;
    previous = sample;
    stream.add(sample == null ? null : ConnectionStatisticsSample(sample, DateTime.now()));
  }

  Future<void> poll() async {
    if (!getEligible() || polling) return;
    polling = true;
    final requestGeneration = generation;
    try {
      final fresh = freshRequired;
      freshRequired = false;
      final sample = await core.getConnectionSnapshot(fresh: fresh);
      if (getEligible() && requestGeneration == generation) {
        publish(sample);
      }
    } catch (error) {
      if (getEligible() && requestGeneration == generation) {
        if (!emitted || previous != null) {
          commonPrint.log(
            'Connection statistics unavailable: $error',
            logLevel: coreFailureLogLevel(error),
          );
        }
        publish(null);
      }
    } finally {
      // Do not overlap reads, even across a visibility or connection change.
      polling = false;
      if (getEligible()) {
        if (requestGeneration != generation) {
          // The previous read has settled. Resume on the next microtask,
          // bypassing its cached sample but preserving reader coalescing.
          scheduleMicrotask(() => unawaited(poll()));
        } else {
          timer = Timer(const Duration(seconds: 1), () {
            timer = null;
            unawaited(poll());
          });
        }
      }
    }
  }

  void reconcile() {
    generation++;
    freshRequired = true;
    timer?.cancel();
    timer = null;
    if (getEligible()) {
      unawaited(poll());
    } else {
      publish(null);
    }
  }

  // Refreshes use the same generation guard and wait for an admitted read.
  ref.listen(connectionStatisticsRefreshProvider, (_, _) => reconcile());

  // Keep one subscription alive across visibility changes rather than
  // replacing it with a completed Stream.value(null).
  ref.listen(appVisibleProvider, (_, next) {
    if (visible == next) return;
    visible = next;
    reconcile();
  });
  ref.listen(coreStatusProvider, (_, next) {
    if (status == next) return;
    status = next;
    reconcile();
  });
  ref.onCancel(() {
    paused = true;
    reconcile();
  });
  ref.onResume(() {
    paused = false;
    reconcile();
  });
  ref.onDispose(() {
    disposed = true;
    generation++;
    timer?.cancel();
    unawaited(stream.close());
  });
  stream.onListen = () {
    listening = true;
    reconcile();
  };
  return stream.stream;
});
