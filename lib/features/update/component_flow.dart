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
