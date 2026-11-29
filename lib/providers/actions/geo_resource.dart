part of '../action.dart';

// A completion may arrive without its start event. File details must still
// refresh even when the progress flag was never set.
final scopedGeoRevisionProvider = NotifierProvider<ScopedGeoRevision, Map<String, int>>(ScopedGeoRevision.new);

class ScopedGeoRevision extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  void changed(String key) => state = {...state, key: (state[key] ?? 0) + 1};

  void forgetProfile(int id) {
    final next = Map<String, int>.of(state)
      ..removeWhere((key, _) => key.startsWith('profile_geo_${id}_'));
    state = next;
  }

  void clear() => state = const {};
}

@Riverpod(keepAlive: true)
class GeoResourceAction extends _$GeoResourceAction {
  /// Whether each manual update announces a success; a failure always shows.
  final _manualUpdates = <GeoResource, bool>{};
  final _operations = <GeoResource, int>{};
  final _requests = <GeoResource, int>{};
  int _nextRequest = 0;
  final _scoped = <String, _ScopedGeoOperation>{};
  final _scopedPending = <String, bool>{};
  final _originalChecks = OriginalGeoCheckPlan();

  bool originalCheckDue(GeoResource resource, String source, DateTime now, Duration interval) =>
      _originalChecks.isDue(resource, source, now, interval);

  bool? pendingState(GeoResource resource, {int? profileId}) =>
      _scopedPending[scopedGeoKey(resource, profileId: profileId)];

  bool isPending(GeoResource resource, {int? profileId}) =>
      _scopedPending[scopedGeoKey(resource, profileId: profileId)] ?? false;

  CoreController get _core => ref.read(coreHandlerProvider);

  @override
  void build() {
    ref.onDispose(() => _clearScopedOperations(stopProgress: false));
    ref.listen(coreStatusProvider, (_, next) {
      if (next != CoreStatus.connected) {
        _manualUpdates.clear();
        _operations.clear();
        _requests.clear();
        _clearScopedOperations(stopProgress: true);
        _scopedPending.clear();
        ref.read(scopedGeoRevisionProvider.notifier).clear();
      }
    });
  }

  /// The stale sweep drops an update's key when its end never arrived, while
  /// its token stays here and would keep the next update from showing.
  bool _isRunning(GeoResource geoResource) {
    if (_operations.containsKey(geoResource) &&
        !ref.read(updatingKeysProvider).contains(geoResource.updatingKey)) {
      _operations.remove(geoResource);
    }
    return _operations.containsKey(geoResource);
  }

  int _startUpdating(GeoResource geoResource) {
    _isRunning(geoResource);
    return _operations.putIfAbsent(
      geoResource,
      () => ref
          .read(updatingKeysProvider.notifier)
          .start(geoResource.updatingKey, scope: UpdatingScope.core),
    );
  }

  void _stopUpdating(GeoResource geoResource, [int? operation]) {
    final current = _operations[geoResource];
    if (current == null || (operation != null && current != operation)) {
      return;
    }
    _operations.remove(geoResource);
    ref
        .read(updatingKeysProvider.notifier)
        .stop(geoResource.updatingKey, current);
  }

  /// Completes once the Core has accepted the update, not once it finishes.
  /// Completion arrives as a geo-update event through [handleCoreUpdate];
  /// callers that need it watch [isUpdatingProvider] for the key to clear.
  /// A request the Core turns down leaves an update already running as it
  /// was.
  Future<void> updateGeoResource(
    GeoResource geoResource, {
    bool announceSuccess = true,
  }) async {
    if (system.isWindows && ref.read(coreActionProvider.notifier).supportsProfileGeoData) {
      final source = ref.read(patchClashConfigProvider).geoXUrl[geoResource];
      if (source == null || source.trim().isEmpty) throw StateError('Original geodata URL is missing');
      await updateScopedResource(geoResource, originalUrl: source, announceSuccess: announceSuccess);
      return;
    }
    final running = _isRunning(geoResource);
    final previous = _manualUpdates[geoResource];
    _manualUpdates[geoResource] = announceSuccess;
    final operation = _startUpdating(geoResource);
    final request = ++_nextRequest;
    _requests[geoResource] = request;
    try {
      final message = await _core.updateGeoData(geoResource.name);
      if (message.isNotEmpty) {
        throw MessageException(message);
      }
    } catch (_) {
      // A late rejection must not resurrect feedback after completion,
      // disconnect, or a newer request for the same resource.
      if (!ref.mounted || _requests[geoResource] != request ||
          _operations[geoResource] != operation) {
        rethrow;
      }
      if (previous != null) {
        _manualUpdates[geoResource] = previous;
      } else {
        _manualUpdates.remove(geoResource);
      }
      if (!running) {
        _stopUpdating(geoResource, operation);
        _requests.remove(geoResource);
      }
      rethrow;
    }
  }

  void handleCoreUpdate(
    String geoType,
    bool updating,
    bool skipped,
    String? error,
  ) {
    final geoResource = GeoResource.fromJson(geoType.toLowerCase());
    final announceSuccess = updating
        ? null
        : _manualUpdates.remove(geoResource);
    if (announceSuccess != null && error != null && error.isNotEmpty) {
      dialogs.showNotifier(error, level: MessageLevel.error);
    } else if (announceSuccess == true) {
      final l10n = currentAppLocalizations;
      final message = skipped
          ? l10n.geoSkipped(geoResource.name)
          : l10n.geoUpdated(geoResource.name);
      dialogs.showNotifier(message);
    }
    if (updating) {
      _startUpdating(geoResource);
      if (system.isWindows) {
        ref.read(resourcesActionProvider.notifier).geoStarted(geoResource);
      }
    } else {
      _requests.remove(geoResource);
      _stopUpdating(geoResource);
      if (system.isWindows) {
        ref.read(resourcesActionProvider.notifier).geoCompleted(geoResource, error);
      }
    }
  }

  /// A scoped request succeeds only after both native acknowledgement and
  /// the matching completion event. Joined callers share that final result,
  /// never the unacknowledged event or an unrelated native timer check.
  Future<ScopedGeoStatus> updateScopedResource(
    GeoResource resource, {
    int? profileId,
    String? originalUrl,
    bool announceSuccess = true,
  }) async {
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      throw StateError('Core is not connected');
    }
    final applied = profileId == null ? null : ref.read(appliedProfileResourcesProvider);
    if (profileId != null &&
        (profileId != ref.read(currentProfileIdProvider) || applied?.id != profileId)) {
      throw StateError('Profile is not applied');
    }
    final key = scopedGeoKey(resource, profileId: profileId);
    final existing = _scoped[key];
    if (existing != null) {
      if (existing.requestId == null) {
        // A lost passive completion must not block explicit admission.
        // Native claimGeoUpdate is authoritative and rejects a real overlap.
        _scoped.remove(key);
        ref.read(updatingKeysProvider.notifier).stop(key, existing.progress);
        if (!existing.result.isCompleted) {
          existing.result.completeError(StateError('Passive progress superseded'));
        }
      } else {
        if (existing.originalUrl != originalUrl || existing.appliedRevision != applied?.revision) {
          throw StateError('A previous source or profile revision is still updating');
        }
        return existing.settled.future;
      }
    }
    final request = ScopedGeoRequest(
      resource: resource,
      profileId: profileId,
      originalUrl: originalUrl,
      requestId: 'client-${DateTime.now().microsecondsSinceEpoch}-${++_nextRequest}',
    );
    final op = _ScopedGeoOperation(
      request.requestId,
      ref.read(updatingKeysProvider.notifier).start(key, scope: UpdatingScope.core),
      announceSuccess,
      originalUrl: originalUrl,
      appliedRevision: applied?.revision,
    );
    _scoped[key] = op;
    // Install handlers before IPC: either response can arrive first.
    unawaited(op.settled.future.then<void>((_) {},
      onError: (Object _, StackTrace _) {}));
    final completion = Future.wait<Object>(
      [op.acknowledgement.future, op.result.future],
      eagerError: true,
    ).timeout(const Duration(minutes: 3));
    var recovering = false;
    bool active() => ref.mounted && identical(_scoped[key], op) &&
        ref.read(coreStatusProvider) == CoreStatus.connected &&
        (profileId == null ||
          (profileId == ref.read(currentProfileIdProvider) &&
           applied == ref.read(appliedProfileResourcesProvider)));

    // The exact native registry entry proves admission even if the RPC
    // reply was lost. Events alone do not establish admission. Poll from
    // submission, not from acknowledgement; never resend the download.
    final recovery = Timer.periodic(const Duration(seconds: 5), (_) async {
      if (!active() || recovering ||
          (op.acknowledgement.isCompleted && op.result.isCompleted)) {
        return;
      }
      recovering = true;
      try {
        final status = await _core.getScopedGeoUpdateStatus(request);
        if (!active() || status == null ||
            status.requestId != request.requestId ||
            status.profileId != request.profileId ||
            status.resource != request.resource) {
          return;
        }
        if (!op.acknowledgement.isCompleted) {
          op.acknowledgement.complete('');
        }
        if (!op.result.isCompleted) handleScopedUpdate(status);
      } catch (_) {
        // A missing entry or transport failure is not proof of admission.
        // Keep the bounded operation deadline and wait for later evidence.
      } finally {
        recovering = false;
      }
    });
    unawaited(Future<String>.sync(() => _core.updateScopedGeoData(request))
      .then<void>((message) {
        if (op.acknowledgement.isCompleted) return;
        if (message.isNotEmpty) {
          op.acknowledgement.completeError(MessageException(message));
        } else {
          op.acknowledgement.complete(message);
        }
      }, onError: (Object error, StackTrace stack) {
        if (op.acknowledgement.isCompleted) return;
        // Only uncertain transport outcomes are recoverable. Explicit
        // native rejection must still fail the original operation.
        if (error is TimeoutException ||
            (error is CoreMethodException &&
             const {'no_response', 'transport_error', 'transport_disconnected'}
                 .contains(error.code))) {
          return;
        }
        op.acknowledgement.completeError(error, stack);
      }));
    bool current() => ref.mounted &&
        identical(_scoped[key], op) &&
        ref.read(coreStatusProvider) == CoreStatus.connected &&
        (profileId == null ||
          (profileId == ref.read(currentProfileIdProvider) &&
           applied == ref.read(appliedProfileResourcesProvider)));
    try {
      final status = (await completion)[1] as ScopedGeoStatus;
      if (!current()) throw StateError('Geodata request is no longer current');
      _scopedPending[key] = status.pending;
      ref.read(scopedGeoRevisionProvider.notifier).changed(key);
      if (originalUrl != null) {
        _originalChecks.record(resource, originalUrl, DateTime.now(), ok: true);
      }
      if (op.announce) {
        final l10n = currentAppLocalizations;
        dialogs.showNotifier(status.skipped
            ? l10n.geoSkipped(resource.name)
            : l10n.geoUpdated(resource.name));
      }
      op.settled.complete(status);
      return status;
    } catch (error, stack) {
      if (current() && originalUrl != null) {
        _originalChecks.record(resource, originalUrl, DateTime.now(), ok: false);
      }
      op.settled.completeError(error, stack);
      rethrow;
    } finally {
      recovery.cancel();
      if (ref.mounted && identical(_scoped[key], op)) {
        _scoped.remove(key);
        ref.read(updatingKeysProvider.notifier).stop(key, op.progress);
      }
      // Release the other half of the wait after rejection or timeout.
      final error = StateError('Geodata request ended without completion');
      if (!op.acknowledgement.isCompleted) {
        op.acknowledgement.completeError(error);
      }
      if (!op.result.isCompleted) op.result.completeError(error);
    }
  }

  void forgetProfile(int id) {
    for (final resource in GeoResource.values) {
      final key = scopedGeoKey(resource, profileId: id);
      _scopedPending.remove(key);
      final op = _scoped.remove(key);
      if (op == null) continue;
      final error = StateError('Profile removed');
      if (op.requestId != null && !op.acknowledgement.isCompleted) {
        op.acknowledgement.completeError(error);
      }
      if (!op.result.isCompleted) op.result.completeError(error);
      ref.read(updatingKeysProvider.notifier).stop(key, op.progress);
    }
    ref.read(scopedGeoRevisionProvider.notifier).forgetProfile(id);
  }

  void _clearScopedOperations({required bool stopProgress}) {
    final previous = Map.of(_scoped);
    _scoped.clear();
    for (final entry in previous.entries) {
      if (stopProgress) ref.read(updatingKeysProvider.notifier).stop(entry.key, entry.value.progress);
      final op = entry.value;
      final error = StateError('Core disconnected');
      if (op.requestId != null && !op.acknowledgement.isCompleted) {
        op.acknowledgement.completeError(error);
      }
      if (!op.result.isCompleted) op.result.completeError(error);
    }
  }

  void handleScopedUpdate(ScopedGeoStatus status) {
    if (ref.read(coreStatusProvider) != CoreStatus.connected) return;
    final key = scopedGeoKey(status.resource, profileId: status.profileId);
    final op = _scoped[key];
    if (status.requestId != null) {
      if (op == null || op.requestId != status.requestId || op.result.isCompleted) return;
      if (status.updating) return;
      if (status.error case final error? when error.isNotEmpty) {
        final applied = ref.read(appliedProfileResourcesProvider);
        if (op.announce && (status.profileId == null ||
            (applied.id == status.profileId && applied.revision == op.appliedRevision &&
             ref.read(currentProfileIdProvider) == status.profileId))) {
          dialogs.showNotifier(error, level: MessageLevel.error);
        }
        op.result.completeError(MessageException(error));
      } else {
        op.result.complete(status);
      }
      return;
    }
    // Native automatic events have no request ID. They must never finish a
    // manual request; preserve scope-specific progress for passive checks.
    if (status.profileId != null &&
        (status.profileId != ref.read(currentProfileIdProvider) ||
         status.profileId != ref.read(appliedProfileResourcesProvider).id)) {
      return;
    }
    if (op != null) {
      if (op.requestId != null || status.updating) return;
      _scoped.remove(key);
      _scopedPending[key] = status.pending;
      ref.read(scopedGeoRevisionProvider.notifier).changed(key);
      ref.read(updatingKeysProvider.notifier).stop(key, op.progress);
      if (status.error case final error? when error.isNotEmpty) {
        op.result.completeError(MessageException(error));
      } else {
        op.result.complete(status);
      }
      return;
    }
    if (status.updating) {
      final passive = _ScopedGeoOperation(null,
        ref.read(updatingKeysProvider.notifier).start(key, scope: UpdatingScope.core), false);
      _scoped[key] = passive;
      unawaited(passive.result.future.timeout(const Duration(minutes: 3)).then<void>(
        (_) {}, onError: (Object error, StackTrace _) {
          if (ref.mounted && identical(_scoped[key], passive)) {
            _scoped.remove(key);
            ref.read(updatingKeysProvider.notifier).stop(key, passive.progress);
          }
          if (!passive.result.isCompleted) passive.result.completeError(error);
        },
      ));
    }
    if (!status.updating) {
      _scopedPending[key] = status.pending;
      ref.read(scopedGeoRevisionProvider.notifier).changed(key);
    }
  }

  void updateGeoResourceUrl(GeoResource geoResource, String newUrl) {
    final sources = ref.read(yamlSectionSourcesProvider);
    if (system.isWindows && !ref.read(coreActionProvider.notifier).supportsProfileGeoData &&
        sources?.profileId == ref.read(currentProfileIdProvider) &&
        profileGeoUrls(sources?.explicit['geox-url']).containsKey(geoResource)) {
      throw StateError('This resource source is defined by the subscription');
    }
    if (!newUrl.isUrl) {
      throw ArgumentError.value(newUrl, 'newUrl', 'Not a valid URL');
    }
    ref.read(patchClashConfigProvider.notifier).update((state) {
      return state.copyWith(geoXUrl: {...state.geoXUrl, geoResource: newUrl});
    });
  }
}

class _ScopedGeoOperation {
  _ScopedGeoOperation(this.requestId, this.progress, this.announce, {
    this.originalUrl, this.appliedRevision,
  });
  final String? originalUrl;
  final int? appliedRevision;
  final String? requestId;
  final int progress;
  final bool announce;
  final acknowledgement = Completer<String>();
  final result = Completer<ScopedGeoStatus>();
  final settled = Completer<ScopedGeoStatus>();
}
