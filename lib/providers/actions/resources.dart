part of '../action.dart';

String profileResourcesUpdatingKey(int id) => 'profile_resources_$id';

// Only acknowledged applications may expose profile resource metadata.
final appliedProfileResourcesProvider = NotifierProvider<AppliedProfileResources, ({int? id, int revision})>(AppliedProfileResources.new);

class AppliedProfileResources extends Notifier<({int? id, int revision})> {
  @override
  ({int? id, int revision}) build() => (id: null, revision: 0);

  void publish(int? id) {
    state = (id: id, revision: state.revision + 1);
  }
}

// Native Z3 events are resource-scoped, not request-scoped. Require a
// locally initiated request, observed start and acknowledgement within one
// applied generation before crediting a profile. This is conservative,
// not a native proof of URL identity.
class _ProfileGeoAttempt {
  _ProfileGeoAttempt(this.profileId, this.generation);
  final int profileId;
  final int generation;
  bool started = false;
  bool acknowledged = false;
  bool ended = false;
  bool succeeded = false;
}

@Riverpod(keepAlive: true)
class ResourcesAction extends _$ResourcesAction {
  var _autoUpdating = false;
  Timer? _timer;
  final _newProfiles = <int, Set<String>>{};
  int? _appliedProfileId;
  bool _refreshingProfile = false;
  int _appliedGeneration = 0;
  final _geoAttempts = <GeoResource, _ProfileGeoAttempt>{};
  final _scopedRefresh = ProfileResourceRefreshPlan();
  bool _refreshingScoped = false;

  bool get _scopedEnabled => system.isWindows &&
      ref.read(coreActionProvider.notifier).supportsProfileGeoData;

  @override
  void build() {
    ref.onDispose(() => _timer?.cancel());
    ref.listen(coreStatusProvider, (before, after) {
      if (before != after && after != CoreStatus.connected) {
        _appliedProfileId = null;
        _appliedGeneration++;
        _geoAttempts.clear();
        _scopedRefresh.resetApplied();
        ref.read(appliedProfileResourcesProvider.notifier).publish(null);
      }
    });
  }

  /// One timer, also while the window is hidden. Core owns its Geo and
  /// native provider timers; this pass covers application-managed resources.
  void startAutoUpdates() {
    if (!system.isWindows) return;
    _timer ??= Timer.periodic(const Duration(minutes: 1), (_) {
      if (ref.mounted && ref.read(initProvider)) unawaited(autoUpdate());
    });
  }

  void profileAdded(int id) {
    _newProfiles.putIfAbsent(id, () => <String>{});
  }

  void profileRemoved(int id) {
    _newProfiles.remove(id);
    _scopedRefresh.remove(id);
    ref.read(geoResourceActionProvider.notifier).forgetProfile(id);
    if (_appliedProfileId == id) {
      _appliedProfileId = null;
      _appliedGeneration++;
      ref.read(appliedProfileResourcesProvider.notifier).publish(null);
    }
  }

  void geoStarted(GeoResource type) {
    final attempt = _geoAttempts[type];
    if (attempt == null || attempt.ended ||
        attempt.generation != _appliedGeneration ||
        !_currentApplied(attempt.profileId)) {
      return;
    }
    attempt.started = true;
  }

  /// Passive and obsolete completions do not establish profile ownership.
  /// Completion can arrive before the asynchronous RPC acknowledgement.
  void geoCompleted(GeoResource type, String? error) {
    final attempt = _geoAttempts[type];
    if (attempt == null) return;
    if (!attempt.started || attempt.generation != _appliedGeneration ||
        !_currentApplied(attempt.profileId)) {
      _geoAttempts.remove(type);
      return;
    }
    attempt.ended = true;
    attempt.succeeded = error == null || error.isEmpty;
    _settleGeoAttempt(type, attempt);
  }

  void _settleGeoAttempt(GeoResource type, _ProfileGeoAttempt attempt) {
    if (!identical(_geoAttempts[type], attempt) ||
        !attempt.acknowledged || !attempt.ended) {
      return;
    }
    _geoAttempts.remove(type);
    if (attempt.generation != _appliedGeneration ||
        !_currentApplied(attempt.profileId)) {
      return;
    }
    final completed = _newProfiles[attempt.profileId];
    if (attempt.succeeded) {
      completed?.add(type.updatingKey);
    } else {
      completed?.remove(type.updatingKey);
    }
  }

  /// Manual and scheduled subscription downloads share this entry point.
  /// Do not enqueue a refresh for an inactive profile. It will be checked
  /// on selection, after the new core has accepted that profile.
  void subscriptionRefreshed(int id) {
    if (!_scopedEnabled || ref.read(currentProfileIdProvider) != id) return;
    _scopedRefresh.request(id);
    _appliedGeneration++;
  }

  // Snapshot before building the YAML, not after the RPC: a newer download
  // during a build must not be credited to the older configuration.
  int? subscriptionRefreshRevision(int? id) =>
      id == null ? null : _scopedRefresh.revisionOf(id);

  Future<void> profileApplied(int? id, {int? subscriptionRevision, String? configDigest}) async {
    if (_appliedProfileId != id) _appliedGeneration++;
    _appliedProfileId = id;
    if (_scopedEnabled) {
      if (id == null || ref.read(coreStatusProvider) != CoreStatus.connected ||
          ref.read(safeModeProvider)) {
        ref.read(appliedProfileResourcesProvider.notifier).publish(null);
        return;
      }
      // A native apply may complete after selection changed. Remember its
      // identity, but do not expose or fetch anything for an inactive profile.
      _scopedRefresh.accept(id, subscriptionRevision, configDigest: configDigest);
      if (!_currentApplied(id)) {
        ref.read(appliedProfileResourcesProvider.notifier).publish(null);
        return;
      }
      ref.read(appliedProfileResourcesProvider.notifier).publish(id);
      _newProfiles.remove(id);
      await _refreshScopedProfile();
      return;
    }
    if (id != null && _newProfiles.containsKey(id)) {
      await _refreshNewProfile();
    }
  }

  /// The profile-information Update all button uses the same cycle.
  Future<List<UpdatingMessage>> refreshAppliedProfile(int id) async {
    final failures = <UpdatingMessage>[];
    if (_refreshingScoped || !_scopedEnabled || !_currentApplied(id) ||
        !_scopedRefresh.refreshNow(id)) {
      return failures;
    }
    _appliedGeneration++;
    await _refreshScopedProfile(failures: failures);
    return failures;
  }

  Future<void> _refreshScopedProfile({List<UpdatingMessage>? failures}) async {
    final id = _appliedProfileId;
    if (id == null || !_scopedEnabled || _refreshingScoped || !_currentApplied(id)) return;
    final work = _scopedRefresh.workFor(id);
    if (work == null) return;
    _refreshingScoped = true;
    final batchKey = profileResourcesUpdatingKey(id);
    final operation = ref.read(updatingKeysProvider.notifier).start(batchKey, scope: UpdatingScope.core);
    final generation = _appliedGeneration;
    bool current() => _appliedGeneration == generation && _currentApplied(id) &&
        identical(_scopedRefresh.workFor(id), work);
    try {
      final core = ref.read(coreHandlerProvider);
      final info = await core.getProfileGeoData();
      if (!current()) return;
      if (info == null || info.profileId != id) {
        throw StateError('Applied geodata identity does not match the profile');
      }
      final providers = await core.getExternalProviders();
      if (!current()) return;
      var allDone = true;
      final geo = ref.read(geoResourceActionProvider.notifier);
      // This is a subscription/selection refresh, NOT the geo-auto-update
      // timer. Check all explicitly owned, mode-eligible files even when
      // geo-auto-update is disabled. Native 304 and hashes avoid rewrites.
      for (final item in info.resources) {
        if (!current()) return;
        final key = scopedGeoKey(item.resource, profileId: id);
        if (work.contains(key)) continue;
        final ok = await _tryUpdate(item.resource.name, () async {
          await geo.updateScopedResource(item.resource,
              profileId: id, announceSuccess: false);
        }, failures: failures);
        if (!current()) return;
        if (ok) { work.add(key); } else { allDone = false; }
      }
      for (final provider in providers) {
        if (!current()) return;
        if (provider.vehicleType.toLowerCase() != 'http') continue;
        final key = provider.updatingKey;
        if (work.contains(key)) continue;
        if (ref.read(updatingKeysProvider).contains(key)) {
          allDone = false;
          continue;
        }
        final ok = await _tryUpdate(provider.name, () async {
          final message = await ref.read(proxiesActionProvider.notifier)
              .updateProvider(provider, showLoading: true,
                  acceptInitialCheck: failures == null);
          if (message.isNotEmpty) throw MessageException(message);
        }, failures: failures);
        if (!current()) return;
        if (ok) { work.add(key); } else { allDone = false; }
      }
      if (allDone && current()) _scopedRefresh.finish(id, work);
    } catch (error) {
      commonPrint.log('scoped profile resources: ${compactError(error)}',
          logLevel: LogLevel.warning);
      if (current() && failures != null) {
        failures.add(UpdatingMessage(label: currentAppLocalizations.resources,
          message: userFacingErrorMessage(error, currentAppLocalizations)));
      }
    } finally {
      if (ref.mounted) ref.read(updatingKeysProvider.notifier).stop(batchKey, operation);
      _refreshingScoped = false;
      if (ref.mounted && generation != _appliedGeneration) {
        // A new accepted selection or subscription may have arrived while
        // an old operation was waiting. It must not be lost.
        unawaited(_refreshScopedProfile());
      }
    }
  }

  bool _currentApplied(int id) => ref.mounted &&
      _appliedProfileId == id &&
      ref.read(currentProfileIdProvider) == id &&
      ref.read(coreStatusProvider) == CoreStatus.connected &&
      !ref.read(safeModeProvider);

  /// Only the applied profile's HTTP providers can be refreshed by the Core.
  /// Do not switch profiles or reload a config just to fetch its resources.
  Future<void> _refreshNewProfile() async {
    final id = _appliedProfileId;
    if (id == null || _refreshingProfile || !_currentApplied(id)) return;
    final completed = _newProfiles[id];
    if (completed == null) return;
    _refreshingProfile = true;
    final generation = _appliedGeneration;
    bool current() => _appliedGeneration == generation && _currentApplied(id);
    try {
      final core = ref.read(coreHandlerProvider);
      final providers = await core.getExternalProviders();
      if (!current()) return;
      var allAccepted = true;
      // Start geo downloads before waiting for remote providers.
      if (ref.read(patchClashConfigProvider).geoAutoUpdate) {
        final geo = ref.read(geoResourceActionProvider.notifier);
        for (final type in GeoResource.values) {
          if (!current()) return;
          final key = type.updatingKey;
          if (completed.contains(key)) continue;
          if (!ref.read(updatingKeysProvider).contains(key)) {
            final attempt = _ProfileGeoAttempt(id, generation);
            _geoAttempts[type] = attempt;
            final accepted = await _tryUpdate(type.name, () =>
                geo.updateGeoResource(type, announceSuccess: false));
            if (identical(_geoAttempts[type], attempt)) {
              if (accepted && current()) {
                attempt.acknowledged = true;
                _settleGeoAttempt(type, attempt);
              } else {
                _geoAttempts.remove(type);
              }
            }
          }
          // A concurrent update and an accepted RPC are both still pending.
          if (!completed.contains(key)) allAccepted = false;
        }
      }
      for (final provider in providers) {
        if (!current()) return;
        if (provider.vehicleType.toLowerCase() != 'http') continue;
        final key = provider.updatingKey;
        if (completed.contains(key)) continue;
        if (ref.read(updatingKeysProvider).contains(key)) {
          allAccepted = false;
          continue;
        }
        if (await _tryUpdate(provider.name, () async {
          final message = await ref.read(proxiesActionProvider.notifier)
              .updateProvider(provider, showLoading: true);
          if (message.isNotEmpty) throw MessageException(message);
        })) {
          if (!current()) return;
          completed.add(key);
        } else {
          allAccepted = false;
        }
      }
      if (allAccepted && current()) _newProfiles.remove(id);
    } catch (error) {
      commonPrint.log('profile resources: ${compactError(error)}',
          logLevel: LogLevel.warning);
    } finally {
      _refreshingProfile = false;
      if (ref.mounted && generation != _appliedGeneration) {
        unawaited(_refreshNewProfile());
      }
    }
  }

  Future<void> updateIconSet(IconSet iconSet) {
    return _track(
      iconSet.updatingKey,
      () => ref.read(iconSetsActionProvider.notifier).sync(iconSet),
    );
  }

  Future<void> updateRuleProvider(ClashProvider provider) {
    return _track(
      provider.updatingKey,
      () => ref
          .read(clashProvidersActionProvider.notifier)
          .putProvider(provider, previous: provider, refresh: true),
    );
  }

  Future<void> updateScript(Script script) {
    return ref.read(scriptsActionProvider.notifier).updateScript(script);
  }

  Future<void> _track(String key, Future<Object?> Function() task) async {
    final updatingKeys = ref.read(updatingKeysProvider.notifier);
    final operation = updatingKeys.start(key);
    try {
      await task();
    } finally {
      updatingKeys.stop(key, operation);
    }
  }

  /// A geo file fails here only when the Core turns the request down; a
  /// download that fails later reaches the user from [GeoResourceAction].
  Future<List<UpdatingMessage>> updateAll() async {
    final appLocalizations = currentAppLocalizations;
    final geoResourceAction = ref.read(geoResourceActionProvider.notifier);
    final failures = <UpdatingMessage>[];
    Future<void> update(
      String key,
      String label,
      Future<void> Function() task,
    ) async {
      if (ref.read(updatingKeysProvider).contains(key)) {
        return;
      }
      try {
        await task();
      } catch (e) {
        failures.add(
          UpdatingMessage(
            label: label,
            message: userFacingErrorMessage(e, appLocalizations),
          ),
        );
      }
    }

    final (iconSets, scripts, providers) = await (
      database.iconSetsDao.query().get(),
      database.scriptsDao.query().get(),
      database.clashProvidersDao.query().get(),
    ).wait;
    await Future.wait([
      for (final geoResource in GeoResource.values)
        update(
          geoResource.updatingKey,
          geoResource.name,
          () => geoResourceAction.updateGeoResource(
            geoResource,
            announceSuccess: false,
          ),
        ),
      for (final iconSet in iconSets)
        if (iconSet.isRemote)
          update(
            iconSet.updatingKey,
            iconSet.name,
            () => updateIconSet(iconSet),
          ),
      for (final provider in providers)
        if (provider.isRemote)
          update(
            provider.updatingKey,
            provider.label,
            () => updateRuleProvider(provider),
          ),
      for (final script in scripts)
        if (script.url != null)
          update(script.updatingKey, script.label, () => updateScript(script)),
    ]);
    return failures;
  }

  /// The existing app timer checks originals independently of profile
  /// timers. Keep the last successful conditional check across core restarts.
  Future<void> autoUpdate() async {
    if (!ref.mounted || ref.read(safeModeProvider)) return;
    if (_scopedEnabled) {
      await _refreshScopedProfile();
    } else {
      await _refreshNewProfile();
    }
    if (!ref.mounted) return;
    final setting = ref.read(patchClashConfigProvider);
    if (!setting.geoAutoUpdate || setting.geoUpdateInterval <= 0 || _autoUpdating) {
      return;
    }
    _autoUpdating = true;
    try {
      final interval = Duration(hours: setting.geoUpdateInterval);
      bool isDue(DateTime? lastUpdateTime) =>
          lastUpdateTime?.add(interval).isBeforeNow ?? true;
      if (_scopedEnabled) {
        final geo = ref.read(geoResourceActionProvider.notifier);
        for (final resource in GeoResource.values) {
          if (!ref.mounted || ref.read(safeModeProvider) ||
              ref.read(coreStatusProvider) != CoreStatus.connected) {
            break;
          }
          final current = ref.read(patchClashConfigProvider);
          if (!current.geoAutoUpdate || current.geoUpdateInterval <= 0) break;
          final source = current.geoXUrl[resource];
          if (source == null || source.trim().isEmpty ||
              ref.read(updatingKeysProvider).contains(resource.updatingKey) ||
              !geo.originalCheckDue(resource, source, DateTime.now(),
                  Duration(hours: current.geoUpdateInterval))) {
            continue;
          }
          await _tryUpdate(resource.name, () async {
            await geo.updateScopedResource(resource,
                originalUrl: source, announceSuccess: false);
          });
        }
      }
      for (final iconSet in await database.iconSetsDao.query().get()) {
        if (!ref.mounted || ref.read(safeModeProvider)) return;
        if (iconSet.isRemote &&
            !ref.read(updatingKeysProvider).contains(iconSet.updatingKey) &&
            isDue(iconSet.lastUpdateTime)) {
          await _tryUpdate(iconSet.name, () => updateIconSet(iconSet));
        }
      }
      for (final script in await database.scriptsDao.query().get()) {
        if (!ref.mounted || ref.read(safeModeProvider)) return;
        if (script.url != null &&
            !ref.read(updatingKeysProvider).contains(script.updatingKey) &&
            isDue(script.lastUpdateTime)) {
          await _tryUpdate(script.label, () => updateScript(script));
        }
      }
      for (final provider in await database.clashProvidersDao.query().get()) {
        if (!ref.mounted || ref.read(safeModeProvider) ||
            ref.read(coreStatusProvider) != CoreStatus.connected) {
          break;
        }
        if (provider.isRemote &&
            !ref.read(updatingKeysProvider).contains(provider.updatingKey) &&
            isDue((await provider.fileInfo)?.lastModified)) {
          await _tryUpdate(provider.label, () => updateRuleProvider(provider));
        }
      }
    } catch (error) {
      commonPrint.log('resource timer: ${compactError(error)}',
          logLevel: LogLevel.warning);
    } finally {
      _autoUpdating = false;
    }
  }

  Future<bool> _tryUpdate(String label, Future<void> Function() update, {
    List<UpdatingMessage>? failures,
  }) async {
    try {
      await update();
      return true;
    } catch (e) {
      if (failures != null && ref.mounted) {
        failures.add(UpdatingMessage(label: label,
          message: userFacingErrorMessage(e, currentAppLocalizations)));
      }
      commonPrint.log(
        'auto update $label: ${compactError(e)}',
        logLevel: LogLevel.warning,
      );
      return false;
    }
  }
}
