import 'dart:async';

/// The two components are checked independently. A failed check must not
/// suppress the other offer or be reported as "up to date".
typedef ComponentCheck<T> = ({T? offer, Object? error});

Future<ComponentCheck<T>> checkComponent<T>(Future<T?> Function() check) async {
  try {
    return (offer: await check(), error: null);
  } catch (error) {
    return (offer: null, error: error);
  }
}

enum CoreUpdateOutcome { applied, unchanged, failed, cancelled }

/// Activation and its rollback must finish before client installer handoff.
/// A user cancellation stops the sequence; independent failure does not.
Future<void> installApprovedComponents<C, K>({
  required C? client,
  required K? core,
  required bool Function() current,
  required Future<CoreUpdateOutcome> Function(K) installCore,
  required Future<void> Function(C) installClient,
}) async {
  if (!current()) return;
  if (core != null) {
    final outcome = await installCore(core);
    if (outcome == CoreUpdateOutcome.cancelled) return;
  }
  if (client != null && current()) await installClient(client);
}

/// A client offer supersedes a core offer: the new client bundles its core,
/// and the client installer exits the application, which would interrupt a
/// separate core activation. The next check offers the core again if the
/// bundled one is still older.
({C? client, K? core}) preferClientUpdate<C, K>({
  required C? client,
  required K? core,
}) =>
    client != null ? (client: client, core: null) : (client: client, core: core);

/// Own a single check/confirmation/install sequence, including synchronous
/// reentry from its first UI notification. A manual request joins an automatic
/// request without opening a second dialog, but upgrades its feedback policy.
final class ComponentUpdateGate {
  Future<bool>? _pending;
  bool _manual = false;

  bool get manual => _manual;

  Future<bool> run(Future<bool> Function() operation, {bool manual = false}) {
    _manual = _manual || manual;
    final existing = _pending;
    if (existing != null) return existing;
    final completion = Completer<bool>();
    // Reserve the slot before invoking anything that can notify listeners.
    _pending = completion.future;
    unawaited(_complete(operation, completion));
    return completion.future;
  }

  Future<void> _complete(
    Future<bool> Function() operation, Completer<bool> completion,
  ) async {
    try {
      completion.complete(await operation());
    } catch (error, stack) {
      completion.completeError(error, stack);
    } finally {
      _pending = null;
      _manual = false;
    }
  }
}
