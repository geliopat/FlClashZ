/// Scheduling state for active-profile resources. Subscription revision is
/// separate from YAML digest: an unchanged config still warrants checking
/// the remote resource files. No network operations or global UI state here.
final class ProfileResourceRefreshPlan {
  int _revision = 0;
  final _requests = <int, int>{};
  int? _lastApplied;
  String? _lastDigest;
  Set<String>? _work;

  void request(int id) {
    _requests[id] = ++_revision;
    // No further checks may be started on the old config.
    if (_lastApplied == id) _work = null;
  }

  int? revisionOf(int id) => _requests[id];

  void accept(int id, int? revision, {String? configDigest}) {
    final pending = _requests[id];
    final changed = _lastApplied != id || _lastDigest != configDigest;
    // Record actual native admission even if a newer subscription download
    // is waiting. Returning to the previous profile must be a new selection.
    _lastApplied = id;
    _lastDigest = configDigest;
    if (pending != null && pending != revision) {
      _work = null;
      return;
    }
    if (changed || pending != null) {
      _work = <String>{};
    }
    _requests.remove(id);
  }

  Set<String>? workFor(int id) =>
      _lastApplied == id && !_requests.containsKey(id) ? _work : null;

  bool refreshNow(int id) {
    if (_lastApplied != id || _requests.containsKey(id)) return false;
    _work = <String>{};
    return true;
  }

  void finish(int id, Set<String> work) {
    if (identical(workFor(id), work)) _work = null;
  }

  void resetApplied() {
    _lastApplied = null;
    _lastDigest = null;
    _work = null;
  }

  void remove(int id) {
    _requests.remove(id);
    if (_lastApplied == id) resetApplied();
  }
}
