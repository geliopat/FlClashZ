part of '../action.dart';

final updatePlatformResolverProvider = Provider<Future<UpdatePlatform> Function(ExitApp)>((ref) =>
    (exitApp) => resolveUpdatePlatform(exitApp: exitApp));

@Riverpod(keepAlive: true)
class CommonAction extends _$CommonAction {
  CoreController get _core => ref.read(coreHandlerProvider);
  Future<void>? _trafficUpdate;
  int _trafficCoreGeneration = 0;
  int _trafficScopeGeneration = 0;
  bool _trayOperationInProgress = false;
  final _componentUpdates = ComponentUpdateGate();

  @override
  void build() {
    ref.listen(coreStatusProvider, (previous, next) {
      if (previous != next) _trafficCoreGeneration++;
    });
    ref.listen(appSettingProvider.select((state) => state.onlyStatisticsProxy),
        (previous, next) {
      if (previous == next) return;
      _trafficScopeGeneration++;
      // The chart and running total belong to one scope only. Persisted
      // history is independent and continues to retain both scopes.
      ref.read(trafficsProvider.notifier).clear();
      ref.read(totalTrafficProvider.notifier).value = const Traffic();
    });
  }

  void toggleRunning() {
    final running = !ref.read(isStartProvider);
    unawaited(
      globalState.safeRun(
        () => ref
            .read(setupActionProvider.notifier)
            .setRunning(
              running,
              initialize: running && !ref.read(initProvider),
            ),
      ),
    );
  }

  /// The Windows tray is an explicit request for both components.
  /// It does not change the persistent linked-start preference.
  Future<void> toggleTrayRunning() async {
    if (_trayOperationInProgress || !ref.read(initProvider)) return;
    if (ref.read(zapretControllerProvider).dashboardRestarting) return;
    _trayOperationInProgress = true;
    try {
      final zapret = ref.read(zapretControllerProvider);
      final running = ref.read(isStartProvider) || zapret.running || zapret.busy;
      await globalState.safeRun(
        () => ref.read(setupActionProvider.notifier).setTrayRunning(!running),
      );
    } finally {
      _trayOperationInProgress = false;
    }
  }

  /// Use exactly the dashboard's coordinated restart, not app relaunch.
  Future<void> restartFromTray() async {
    if (_trayOperationInProgress || !ref.read(initProvider) ||
        ref.read(coreStatusProvider) == CoreStatus.connecting) {
      return;
    }
    final restartAll = !ref.read(safeModeProvider);
    if (restartAll) {
      final zapret = ref.read(zapretControllerProvider);
      if (zapret.busy || zapret.dashboardRestarting) return;
    }
    _trayOperationInProgress = true;
    try {
      await globalState.safeRun(() async {
        if (restartAll) {
          await ref.read(zapretControllerProvider.notifier)
              .restartFromDashboard(restartAll: true);
        } else {
          await ref.read(coreActionProvider.notifier).restartCore();
        }
      });
    } finally {
      _trayOperationInProgress = false;
    }
  }

  void updateSpeedStatistics() {
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(showTrayTitle: !state.showTrayTitle));
  }

  void updateMonochromeTrayIcon() {
    ref
        .read(appSettingProvider.notifier)
        .update(
          (state) =>
              state.copyWith(monochromeTrayIcon: !state.monochromeTrayIcon),
        );
  }

  /// The cycling hotkey, which has nowhere to ask before taking the mode
  /// over from the subscription.
  void updateMode() {
    ref
        .read(managedSettingsActionProvider.notifier)
        .takeOverIfLocked('clash.mode');
    final modes = ref.read(availableModesProvider);
    ref.read(patchClashConfigProvider.notifier).update((state) {
      final index = modes.indexWhere((item) => item == state.mode);
      final nextIndex = index + 1 > modes.length - 1 ? 0 : index + 1;
      return state.copyWith(mode: modes[nextIndex]);
    });
    ref.read(profileHeadersActionProvider.notifier).forgetTakenMode();
  }

  Future<void> updateTraffic() {
    return _trafficUpdate ??= _updateTraffic().whenComplete(() {
      _trafficUpdate = null;
    });
  }

  Future<void> _updateTraffic() async {
    final history = system.isWindows && !ref.read(safeModeProvider)
        ? ref.read(trafficHistoryProvider)
        : null;
    final generation = history?.generation;
    final coreGeneration = _trafficCoreGeneration;
    final scopeGeneration = _trafficScopeGeneration;
    bool current() => ref.mounted &&
        coreGeneration == _trafficCoreGeneration &&
        generation == history?.generation;
    if (history?.resetting == true) return;
    try {
      final onlyStatisticsProxy = ref.read(
        appSettingProvider.select((state) => state.onlyStatisticsProxy),
      );
      final [traffic, totalTraffic, alternateTotal] = await Future.wait([
        _readTraffic(() => _core.getTraffic(onlyStatisticsProxy)),
        _readTraffic(() => _core.getTotalTraffic(onlyStatisticsProxy)),
        if (system.isWindows)
          _readTraffic(() => _core.getTotalTraffic(!onlyStatisticsProxy))
        else
          Future<Traffic?>.value(null),
      ]);
      if (!current()) return;
      if (history != null) {
        await history.record(
          generation: generation!,
          all: onlyStatisticsProxy ? alternateTotal : totalTraffic,
          proxy: onlyStatisticsProxy ? totalTraffic : alternateTotal,
        );
        if (!current()) return;
      }
      // History retains both scopes; the visible series must not mix them.
      if (scopeGeneration != _trafficScopeGeneration) return;
      if (traffic != null) {
        ref.read(trafficsProvider.notifier).addTraffic(traffic);
      }
      if (totalTraffic != null) {
        ref.read(totalTrafficProvider.notifier).value = totalTraffic;
      }
    } catch (error) {
      commonPrint.log('Traffic sample: ${compactError(error)}',
          logLevel: LogLevel.warning);
    }
  }

  Future<Traffic?> _readTraffic(Future<Traffic> Function() request) async {
    try {
      return await request();
    } catch (error) {
      commonPrint.log(
        'updateTraffic error: $error',
        logLevel: coreFailureLogLevel(error),
      );
      return null;
    }
  }

  /// The provider's update manifest for this channel, when its header names
  /// one; it then stands in for GitHub as the update source.
  Future<Map<String, dynamic>?> checkForUpdate({bool reportFailure = false}) {
    final headers = ref.read(currentProfileProvider)?.headers;
    return _checkClientSource(globalState.isPre ? headers?.preUpdateManifestUrl
        : headers?.updateManifestUrl, reportFailure: reportFailure);
  }

  Future<Map<String, dynamic>?> _checkClientSource(String? manifestUrl,
      {required bool reportFailure}) async {
    // Windows fork releases require our signed manifest. Do not fall back
    // to an unsigned GitHub release when the signing key is not configured.
    if (manifestUrl == null && !Platform.isWindows) {
      return request.checkForUpdate();
    }
    try {
      final dev = globalState.appEnv == 'dev';
      String? source = manifestUrl;
      if (source == null && globalState.isPre) {
        final release = await request.latestPrerelease(dev: dev);
        final tag = release?['tag_name'];
        final channelTag = dev
            ? RegExp(r'^v\d+\.\d+\.\d+-dev
          return null;
        }
        source = 'https://github.com/$repository/releases/download/$tag/manifest.json';
      }
      return await fetchManifestUpdate(
        request.dio,
        Uri.parse(source ?? 'https://github.com/$repository/releases/latest/download/manifest.json'),
        currentVersion: globalState.packageInfo.displayVersion,
        pre: globalState.isPre,
        dev: dev,
      );
    } catch (error) {
      commonPrint.log(
        'update manifest failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      if (reportFailure) rethrow;
      return null;
    }
  }

  Future<Directory> _updateCacheRoot() async =>
      Directory(join((await appPath.cacheDir.future).path, 'update'));

  /// Clears the downloads of updates this app already runs, once it starts
  /// after installing one.
  Future<void> removeInstalledUpdates() async => removeStaleUpdates(
    await _updateCacheRoot(),
    currentVersion: globalState.packageInfo.displayVersion,
  );

  Future<bool> autoCheckUpdate() async {
    if (!ref.read(appSettingProvider).autoCheckUpdate) return false;
    return checkComponentUpdates();
  }

  bool get _canUpdateCore => ref.mounted && system.isWindows &&
      !safeModeBuild && !ref.read(safeModeProvider) &&
      ref.read(initProvider) &&
      ref.read(coreStatusProvider) == CoreStatus.connected &&
      !ref.read(systemActionProvider.notifier).exitRequested;

  CoreReleaseUpdater _coreUpdater() => CoreReleaseUpdater(
    downloader: UpdateDownloader(
      root: () async => Directory(join(await appPath.homeDirPath, 'core-update-downloads')),
    ),
    helper: helperClient,
  );

  // Both manual and automatic checks share one in-flight operation.
  Future<bool> checkComponentUpdates({bool isUser = false}) =>
      _componentUpdates.run(_checkComponentUpdates, manual: isUser);

  Future<CoreReleaseOffer?> _findCoreUpdate(CoreReleaseUpdater updater, String? source) async {
    if (!_canUpdateCore) throw StateError('Core unavailable');
    final offer = await updater.check(url: source ?? defaultCoreManifestUrl);
    return await _isNewCoreOffer(offer) ? offer : null;
  }

  Future<bool> _isNewCoreOffer(CoreReleaseOffer offer) async {
    if (!_canUpdateCore) throw StateError('Core unavailable');
    final journal = await coreReleaseSelection.read();
    final identity = await _core.getCoreIdentity();
    if (!_canUpdateCore) throw StateError('Core unavailable');
    if (identity == null) throw StateError('Running core identity unavailable');
    return isNewCoreRelease(offered: offer.manifest.version,
      bundledMihomo: coreVersionDefine.isNotEmpty ? coreVersionDefine : bundledMihomoVersion,
      runningIdentity: identity, committed: journal.current?.version);
  }

  (String?, String?, String?) _updateSources() {
    final headers = ref.read(currentProfileProvider)?.headers;
    return (headers?.updateManifestUrl, headers?.preUpdateManifestUrl,
      headers?.coreUpdateManifestUrl);
  }

  Future<bool> _checkComponentUpdates() async {
    // Do not initialize the profile database just to construct CommonAction.
    // Capture source identity when a real update check starts.
    final sources = _updateSources();
    bool current() => ref.mounted && sources == _updateSources() &&
        !ref.read(systemActionProvider.notifier).exitRequested;
    final ru = Intl.getCurrentLocale().split(RegExp(r'[-_]')).first == 'ru';
    String tr(String russian, String english) => ru ? russian : english;
    final updater = _coreUpdater();
    Map<String, dynamic>? client;
    CoreReleaseOffer? core;
    String? clientError, coreError;
    Future<void> clientCheck() async {
      final result = await checkComponent(() => _checkClientSource(
        globalState.isPre ? sources.$2 : sources.$1, reportFailure: true));
      client = result.offer;
      if (result.error != null) clientError = compactError(result.error!);
      if (!current()) return;
      try {
        if (client != null && (client!['body'] as String? ?? '').trim().isEmpty) {
          final notes = await fetchPublishedReleaseNotes(
            repository: repository, tag: client!['tag_name'] as String,
            downloader: UpdateDownloader(root: _updateCacheRoot));
          client = {...client!, 'body': notes};
        }
      } catch (error) {
        clientError = compactError(error);
      }
    }
    String? coreNotes;
    Future<void> coreCheck() async {
      if (!system.isWindows) return;
      final result = await checkComponent(() => _findCoreUpdate(updater, sources.$3));
      core = result.offer;
      if (result.error != null) coreError = compactError(result.error!);
      final offer = result.offer;
      if (current() && offer != null) {
        coreNotes = await fetchPublishedReleaseNotes(
          repository: 'geliopat/Clash.Meta', tag: 'flclashz-core-${offer.manifest.version.value}',
          downloader: updater.downloader);
      }
    }
    Future<bool> check() async {
      await Future.wait([clientCheck(), coreCheck()]);
      return true;
    }
    if (_componentUpdates.manual) {
      await globalState.loadingRun(check,
        title: currentAppLocalizations.checkUpdate, tag: LoadingTag.checkUpdate);
    } else {
      await check();
    }
    if (!current()) {
      if (ref.mounted && _componentUpdates.manual && !ref.read(systemActionProvider.notifier).exitRequested) {
        dialogs.showNotifier(tr('Источник обновлений изменился. Повторите проверку.',
            'Update source changed. Check again.'));
      }
      return false;
    }
    final isUser = _componentUpdates.manual;
    if (!isUser && client?['_required'] != true &&
        client?['tag_name'] == ref.read(appSettingProvider).hiddenUpdate) {
      client = null;
    }
    final clientOffer = client;
    final coreOffer = core;
    final unavailable = tr('Описание релиза недоступно.', 'Release notes unavailable.');
    final errors = [
      if (clientError != null) tr('Не удалось проверить клиент: $clientError', 'Client check failed: $clientError'),
      if (coreError != null) tr('Не удалось проверить ядро: $coreError', 'Core check failed: $coreError'),
    ];
    if (clientOffer == null && coreOffer == null) {
      if (isUser) {
        await dialogs.showAlert(title: currentAppLocalizations.checkUpdate,
          message: TextSpan(text: errors.isEmpty
            ? tr('Установлены актуальные версии.', 'All components are up to date.')
            : errors.join('\n')));
      }
      return false;
    }
    // A single confirmation presents each available component separately.
    final approved = await dialogs.showMessage(
      title: tr('Обновления FlClashZ', 'FlClashZ updates'),
      message: TextSpan(children: [
        if (clientOffer != null) ...[
          TextSpan(text: 'FlClashZ ${clientOffer['tag_name']}\n',
            style: AppTextStyle.inlineEmphasis),
          TextSpan(text: '${clientOffer['body'] ?? unavailable}\n\n'),
        ],
        if (coreOffer != null) ...[
          TextSpan(text: 'FlClashZ Core ${coreOffer.manifest.version.value}\n',
            style: AppTextStyle.inlineEmphasis),
          TextSpan(text: '${coreNotes ?? unavailable}\n\n'),
        ],
        if (errors.isNotEmpty) TextSpan(text: errors.join('\n')),
      ]),
      confirmText: tr('Обновить', 'Update'),
      cancelable: clientOffer?['_required'] != true,
      dismissible: clientOffer?['_required'] != true,
    );
    if (approved != true || !current()) return true;
    // The core goes first: the client installer may exit the application.
    // A failed core update must not discard the independently approved client.
    await installApprovedComponents(client: clientOffer, core: coreOffer,
      current: current,
      installCore: (offer) => _installCoreOffer(updater, offer, ru: ru,
        current: current, hasClientUpdate: clientOffer != null),
      installClient: (offer) => checkUpdateResultHandle(data: offer,
        isUser: isUser, approved: true, isCurrent: current));
    return true;
  }

  Future<CoreUpdateOutcome> _installCoreOffer(CoreReleaseUpdater updater, CoreReleaseOffer offer,
      {required bool ru, required bool Function() current, required bool hasClientUpdate}) async {
    if (!current()) return CoreUpdateOutcome.cancelled;
    final progress = CoreUpdateProgress();
    PreparedCoreRelease? prepared;
    UpdateException? failure;
    var ok = false;
    Future<void>? shown;
    var closedEarly = false;
    try {
      if (!await _isNewCoreOffer(offer)) return CoreUpdateOutcome.unchanged;
      if (!current()) return CoreUpdateOutcome.cancelled;
      shown = dialogs.showCommonDialog<void>(
        dismissible: false,
        child: CoreUpdateProgressDialog(progress: progress,
          version: offer.manifest.version.value, russian: ru,
          hasClientUpdate: hasClientUpdate),
      ).then((_) {
        // Even a forced route removal may not permit a late activation.
        closedEarly = progress.value.isWorking;
        progress.cancel();
      }, onError: (Object error, StackTrace stack) {
        closedEarly = true;
        progress.cancel();
        commonPrint.log('Core update dialog: ${compactError(error)}', logLevel: LogLevel.warning);
      });
      Future<bool> admitted() async => !progress.cancelled && current() &&
          await _isNewCoreOffer(offer) && !progress.cancelled && current();
      Future<void> transfer() async {
        final package = await updater.downloadOffer(offer, cancelToken: progress.token,
          onProgress: progress.received, onVerifying: progress.verifying);
        prepared = package;
        if (!await admitted()) return;
        final manifest = await updater.stage(package);
        if (!await admitted()) return;
        ok = await ref.read(coreActionProvider.notifier).activateCoreRelease(
          manifest,
          admit: () => current() && !closedEarly && progress.beginInstall() && current(),
        );
      }
      try {
        await transfer();
      } catch (error) {
        if (!progress.cancelled) {
          commonPrint.log('Core update: ${compactError(error)}', logLevel: LogLevel.warning);
          failure = error is UpdateException ? error
              : UpdateException(UpdateErrorKind.installFailed, compactError(error));
        }
      } finally {
        try { await prepared?.dispose(); }
        catch (error) { commonPrint.log('Core update cleanup: ${compactError(error)}', logLevel: LogLevel.warning); }
        progress.finish(success: ok, error: failure);
        await shown;
      }
      return progress.cancelled || closedEarly || !current()
          ? CoreUpdateOutcome.cancelled
          : ok ? CoreUpdateOutcome.applied : CoreUpdateOutcome.failed;
    } catch (error) {
      commonPrint.log('Core update: ${compactError(error)}', logLevel: LogLevel.warning);
      if (ref.mounted) dialogs.showNotifier(compactError(error), level: MessageLevel.error);
      return progress.cancelled || closedEarly || !current()
          ? CoreUpdateOutcome.cancelled : CoreUpdateOutcome.failed;
    } finally {
      progress.dispose();
    }
  }

  TextSpan _releaseSpan(BuildContext context, String? body) {
    final version = parseReleaseChangelog(body);
    return TextSpan(
      children: version == null
          ? [
              TextSpan(text: '\n', style: AppTextStyle.subheadline.of(context)),
              for (final submit in parseReleaseBody(body))
                TextSpan(
                  text: '- $submit \n',
                  style: AppTextStyle.subheadline.of(context),
                ),
            ]
          : _changelogSpans(context, version),
    );
  }

  List<TextSpan> _changelogSpans(
    BuildContext context,
    ChangelogVersion version,
  ) {
    return [
      for (final group in version.visibleGroups) ...[
        TextSpan(
          text:
              '\n${changelogGroupTitle(currentAppLocalizations, group.type)}\n',
          style: AppTextStyle.subheadline
              .of(context, emphasized: true)
              .copyWith(
                color: group.type == ChangelogType.breaking
                    ? context.colorScheme.error
                    : context.colorScheme.primary,
              ),
        ),
        for (final entry in group.entries)
          TextSpan(
            text: '• ${entry.text}\n',
            style: AppTextStyle.subheadline.of(context),
          ),
      ],
    ];
  }

  Future<UpdatePlatform> _updatePlatform() async {
    try {
      return await ref.read(updatePlatformResolverProvider)(
        () => ref.read(systemActionProvider.notifier).handleExit(),
      );
    } catch (error) {
      commonPrint.log(
        'Update platform unresolved: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      return const ManualUpdatePlatform();
    }
  }

  UpdateErrorKind? _updateInstallBlocker() {
    if (!ref.mounted) return UpdateErrorKind.busy;
    if (safeModeBuild || ref.read(safeModeProvider)) {
      return UpdateErrorKind.safeMode;
    }
    if (ref.read(systemActionProvider.notifier).exitRequested ||
        ref.read(setupActionProvider.notifier).isChangingRun) {
      return UpdateErrorKind.busy;
    }
    return null;
  }

  Future<void> checkUpdateResultHandle({
    Map<String, dynamic>? data,
    bool isUser = false,
    bool approved = false,
    bool Function()? isCurrent,
  }) async {
    if (data != null) {
      final context = globalState.navigatorKey.currentContext!;
      final notes = _releaseSpan(context, data['body'] as String?);
      final platform = await _updatePlatform();
      if (!context.mounted || !ref.mounted || isCurrent?.call() == false) return;
      final required = data['_required'] == true;
      final downloader = UpdateDownloader(root: _updateCacheRoot);
      await dialogs.showCommonDialog<void>(
        // A required update is not put off by a tap beside it.
        dismissible: !required,
        child: UpdateDialog(
          version: data['tag_name'] as String,
          approved: approved,
          notes: notes,
          onOpenReleasePage: () =>
              unawaited(launchUrl(releasePageOf(data, repository: repository))),
          onHide: approved || isUser || required
              ? null
              : () => ref
                    .read(appSettingProvider.notifier)
                    .update(
                      (state) => state.copyWith(
                        hiddenUpdate: data['tag_name'] as String,
                      ),
                    ),
          createController: () {
            final controller = UpdateController(
              release: data,
              platform: platform,
              downloader: downloader,
              repository: repository,
              pre: globalState.isPre,
              manifest: data['_isManifest'] == true,
              installBlocker: () {
                if (isCurrent?.call() == false) {
                  dialogs.showNotifier(Intl.getCurrentLocale().startsWith('ru')
                    ? 'Источник обновлений изменился. Повторите проверку.'
                    : 'Update source changed. Check again.');
                  return UpdateErrorKind.busy;
                }
                return _updateInstallBlocker();
              },
            );
            app?.onPackageInstallStatus = controller.onInstallStatus;
            return controller;
          },
        ),
      );
    } else if (isUser) {
      unawaited(
        dialogs.showAlert(
          title: currentAppLocalizations.checkUpdate,
          message: TextSpan(text: currentAppLocalizations.checkUpdateError),
        ),
      );
    }
  }
}
)
            : RegExp(r'^v\d+\.\d+\.\d+-pre\.\d+
          return null;
        }
        source = 'https://github.com/$repository/releases/download/$tag/manifest.json';
      }
      return await fetchManifestUpdate(
        request.dio,
        Uri.parse(source ?? 'https://github.com/$repository/releases/latest/download/manifest.json'),
        currentVersion: globalState.packageInfo.displayVersion,
        pre: globalState.isPre,
      );
    } catch (error) {
      commonPrint.log(
        'update manifest failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      if (reportFailure) rethrow;
      return null;
    }
  }

  Future<Directory> _updateCacheRoot() async =>
      Directory(join((await appPath.cacheDir.future).path, 'update'));

  /// Clears the downloads of updates this app already runs, once it starts
  /// after installing one.
  Future<void> removeInstalledUpdates() async => removeStaleUpdates(
    await _updateCacheRoot(),
    currentVersion: globalState.packageInfo.displayVersion,
  );

  Future<bool> autoCheckUpdate() async {
    if (!ref.read(appSettingProvider).autoCheckUpdate) return false;
    return checkComponentUpdates();
  }

  bool get _canUpdateCore => ref.mounted && system.isWindows &&
      !safeModeBuild && !ref.read(safeModeProvider) &&
      ref.read(initProvider) &&
      ref.read(coreStatusProvider) == CoreStatus.connected &&
      !ref.read(systemActionProvider.notifier).exitRequested;

  CoreReleaseUpdater _coreUpdater() => CoreReleaseUpdater(
    downloader: UpdateDownloader(
      root: () async => Directory(join(await appPath.homeDirPath, 'core-update-downloads')),
    ),
    helper: helperClient,
  );

  // Both manual and automatic checks share one in-flight operation.
  Future<bool> checkComponentUpdates({bool isUser = false}) =>
      _componentUpdates.run(_checkComponentUpdates, manual: isUser);

  Future<CoreReleaseOffer?> _findCoreUpdate(CoreReleaseUpdater updater, String? source) async {
    if (!_canUpdateCore) throw StateError('Core unavailable');
    final offer = await updater.check(url: source ?? defaultCoreManifestUrl);
    return await _isNewCoreOffer(offer) ? offer : null;
  }

  Future<bool> _isNewCoreOffer(CoreReleaseOffer offer) async {
    if (!_canUpdateCore) throw StateError('Core unavailable');
    final journal = await coreReleaseSelection.read();
    final identity = await _core.getCoreIdentity();
    if (!_canUpdateCore) throw StateError('Core unavailable');
    if (identity == null) throw StateError('Running core identity unavailable');
    return isNewCoreRelease(offered: offer.manifest.version,
      bundledMihomo: coreVersionDefine.isNotEmpty ? coreVersionDefine : bundledMihomoVersion,
      runningIdentity: identity, committed: journal.current?.version);
  }

  (String?, String?, String?) _updateSources() {
    final headers = ref.read(currentProfileProvider)?.headers;
    return (headers?.updateManifestUrl, headers?.preUpdateManifestUrl,
      headers?.coreUpdateManifestUrl);
  }

  Future<bool> _checkComponentUpdates() async {
    // Do not initialize the profile database just to construct CommonAction.
    // Capture source identity when a real update check starts.
    final sources = _updateSources();
    bool current() => ref.mounted && sources == _updateSources() &&
        !ref.read(systemActionProvider.notifier).exitRequested;
    final ru = Intl.getCurrentLocale().split(RegExp(r'[-_]')).first == 'ru';
    String tr(String russian, String english) => ru ? russian : english;
    final updater = _coreUpdater();
    Map<String, dynamic>? client;
    CoreReleaseOffer? core;
    String? clientError, coreError;
    Future<void> clientCheck() async {
      final result = await checkComponent(() => _checkClientSource(
        globalState.isPre ? sources.$2 : sources.$1, reportFailure: true));
      client = result.offer;
      if (result.error != null) clientError = compactError(result.error!);
      if (!current()) return;
      try {
        if (client != null && (client!['body'] as String? ?? '').trim().isEmpty) {
          final notes = await fetchPublishedReleaseNotes(
            repository: repository, tag: client!['tag_name'] as String,
            downloader: UpdateDownloader(root: _updateCacheRoot));
          client = {...client!, 'body': notes};
        }
      } catch (error) {
        clientError = compactError(error);
      }
    }
    String? coreNotes;
    Future<void> coreCheck() async {
      if (!system.isWindows) return;
      final result = await checkComponent(() => _findCoreUpdate(updater, sources.$3));
      core = result.offer;
      if (result.error != null) coreError = compactError(result.error!);
      final offer = result.offer;
      if (current() && offer != null) {
        coreNotes = await fetchPublishedReleaseNotes(
          repository: 'geliopat/Clash.Meta', tag: 'flclashz-core-${offer.manifest.version.value}',
          downloader: updater.downloader);
      }
    }
    Future<bool> check() async {
      await Future.wait([clientCheck(), coreCheck()]);
      return true;
    }
    if (_componentUpdates.manual) {
      await globalState.loadingRun(check,
        title: currentAppLocalizations.checkUpdate, tag: LoadingTag.checkUpdate);
    } else {
      await check();
    }
    if (!current()) {
      if (ref.mounted && _componentUpdates.manual && !ref.read(systemActionProvider.notifier).exitRequested) {
        dialogs.showNotifier(tr('Источник обновлений изменился. Повторите проверку.',
            'Update source changed. Check again.'));
      }
      return false;
    }
    final isUser = _componentUpdates.manual;
    if (!isUser && client?['_required'] != true &&
        client?['tag_name'] == ref.read(appSettingProvider).hiddenUpdate) {
      client = null;
    }
    final clientOffer = client;
    final coreOffer = core;
    final unavailable = tr('Описание релиза недоступно.', 'Release notes unavailable.');
    final errors = [
      if (clientError != null) tr('Не удалось проверить клиент: $clientError', 'Client check failed: $clientError'),
      if (coreError != null) tr('Не удалось проверить ядро: $coreError', 'Core check failed: $coreError'),
    ];
    if (clientOffer == null && coreOffer == null) {
      if (isUser) {
        await dialogs.showAlert(title: currentAppLocalizations.checkUpdate,
          message: TextSpan(text: errors.isEmpty
            ? tr('Установлены актуальные версии.', 'All components are up to date.')
            : errors.join('\n')));
      }
      return false;
    }
    // A single confirmation presents each available component separately.
    final approved = await dialogs.showMessage(
      title: tr('Обновления FlClashZ', 'FlClashZ updates'),
      message: TextSpan(children: [
        if (clientOffer != null) ...[
          TextSpan(text: 'FlClashZ ${clientOffer['tag_name']}\n',
            style: AppTextStyle.inlineEmphasis),
          TextSpan(text: '${clientOffer['body'] ?? unavailable}\n\n'),
        ],
        if (coreOffer != null) ...[
          TextSpan(text: 'FlClashZ Core ${coreOffer.manifest.version.value}\n',
            style: AppTextStyle.inlineEmphasis),
          TextSpan(text: '${coreNotes ?? unavailable}\n\n'),
        ],
        if (errors.isNotEmpty) TextSpan(text: errors.join('\n')),
      ]),
      confirmText: tr('Обновить', 'Update'),
      cancelable: clientOffer?['_required'] != true,
      dismissible: clientOffer?['_required'] != true,
    );
    if (approved != true || !current()) return true;
    // The core goes first: the client installer may exit the application.
    // A failed core update must not discard the independently approved client.
    await installApprovedComponents(client: clientOffer, core: coreOffer,
      current: current,
      installCore: (offer) => _installCoreOffer(updater, offer, ru: ru,
        current: current, hasClientUpdate: clientOffer != null),
      installClient: (offer) => checkUpdateResultHandle(data: offer,
        isUser: isUser, approved: true, isCurrent: current));
    return true;
  }

  Future<CoreUpdateOutcome> _installCoreOffer(CoreReleaseUpdater updater, CoreReleaseOffer offer,
      {required bool ru, required bool Function() current, required bool hasClientUpdate}) async {
    if (!current()) return CoreUpdateOutcome.cancelled;
    final progress = CoreUpdateProgress();
    PreparedCoreRelease? prepared;
    UpdateException? failure;
    var ok = false;
    Future<void>? shown;
    var closedEarly = false;
    try {
      if (!await _isNewCoreOffer(offer)) return CoreUpdateOutcome.unchanged;
      if (!current()) return CoreUpdateOutcome.cancelled;
      shown = dialogs.showCommonDialog<void>(
        dismissible: false,
        child: CoreUpdateProgressDialog(progress: progress,
          version: offer.manifest.version.value, russian: ru,
          hasClientUpdate: hasClientUpdate),
      ).then((_) {
        // Even a forced route removal may not permit a late activation.
        closedEarly = progress.value.isWorking;
        progress.cancel();
      }, onError: (Object error, StackTrace stack) {
        closedEarly = true;
        progress.cancel();
        commonPrint.log('Core update dialog: ${compactError(error)}', logLevel: LogLevel.warning);
      });
      Future<bool> admitted() async => !progress.cancelled && current() &&
          await _isNewCoreOffer(offer) && !progress.cancelled && current();
      Future<void> transfer() async {
        final package = await updater.downloadOffer(offer, cancelToken: progress.token,
          onProgress: progress.received, onVerifying: progress.verifying);
        prepared = package;
        if (!await admitted()) return;
        final manifest = await updater.stage(package);
        if (!await admitted()) return;
        ok = await ref.read(coreActionProvider.notifier).activateCoreRelease(
          manifest,
          admit: () => current() && !closedEarly && progress.beginInstall() && current(),
        );
      }
      try {
        await transfer();
      } catch (error) {
        if (!progress.cancelled) {
          commonPrint.log('Core update: ${compactError(error)}', logLevel: LogLevel.warning);
          failure = error is UpdateException ? error
              : UpdateException(UpdateErrorKind.installFailed, compactError(error));
        }
      } finally {
        try { await prepared?.dispose(); }
        catch (error) { commonPrint.log('Core update cleanup: ${compactError(error)}', logLevel: LogLevel.warning); }
        progress.finish(success: ok, error: failure);
        await shown;
      }
      return progress.cancelled || closedEarly || !current()
          ? CoreUpdateOutcome.cancelled
          : ok ? CoreUpdateOutcome.applied : CoreUpdateOutcome.failed;
    } catch (error) {
      commonPrint.log('Core update: ${compactError(error)}', logLevel: LogLevel.warning);
      if (ref.mounted) dialogs.showNotifier(compactError(error), level: MessageLevel.error);
      return progress.cancelled || closedEarly || !current()
          ? CoreUpdateOutcome.cancelled : CoreUpdateOutcome.failed;
    } finally {
      progress.dispose();
    }
  }

  TextSpan _releaseSpan(BuildContext context, String? body) {
    final version = parseReleaseChangelog(body);
    return TextSpan(
      children: version == null
          ? [
              TextSpan(text: '\n', style: AppTextStyle.subheadline.of(context)),
              for (final submit in parseReleaseBody(body))
                TextSpan(
                  text: '- $submit \n',
                  style: AppTextStyle.subheadline.of(context),
                ),
            ]
          : _changelogSpans(context, version),
    );
  }

  List<TextSpan> _changelogSpans(
    BuildContext context,
    ChangelogVersion version,
  ) {
    return [
      for (final group in version.visibleGroups) ...[
        TextSpan(
          text:
              '\n${changelogGroupTitle(currentAppLocalizations, group.type)}\n',
          style: AppTextStyle.subheadline
              .of(context, emphasized: true)
              .copyWith(
                color: group.type == ChangelogType.breaking
                    ? context.colorScheme.error
                    : context.colorScheme.primary,
              ),
        ),
        for (final entry in group.entries)
          TextSpan(
            text: '• ${entry.text}\n',
            style: AppTextStyle.subheadline.of(context),
          ),
      ],
    ];
  }

  Future<UpdatePlatform> _updatePlatform() async {
    try {
      return await ref.read(updatePlatformResolverProvider)(
        () => ref.read(systemActionProvider.notifier).handleExit(),
      );
    } catch (error) {
      commonPrint.log(
        'Update platform unresolved: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      return const ManualUpdatePlatform();
    }
  }

  UpdateErrorKind? _updateInstallBlocker() {
    if (!ref.mounted) return UpdateErrorKind.busy;
    if (safeModeBuild || ref.read(safeModeProvider)) {
      return UpdateErrorKind.safeMode;
    }
    if (ref.read(systemActionProvider.notifier).exitRequested ||
        ref.read(setupActionProvider.notifier).isChangingRun) {
      return UpdateErrorKind.busy;
    }
    return null;
  }

  Future<void> checkUpdateResultHandle({
    Map<String, dynamic>? data,
    bool isUser = false,
    bool approved = false,
    bool Function()? isCurrent,
  }) async {
    if (data != null) {
      final context = globalState.navigatorKey.currentContext!;
      final notes = _releaseSpan(context, data['body'] as String?);
      final platform = await _updatePlatform();
      if (!context.mounted || !ref.mounted || isCurrent?.call() == false) return;
      final required = data['_required'] == true;
      final downloader = UpdateDownloader(root: _updateCacheRoot);
      await dialogs.showCommonDialog<void>(
        // A required update is not put off by a tap beside it.
        dismissible: !required,
        child: UpdateDialog(
          version: data['tag_name'] as String,
          approved: approved,
          notes: notes,
          onOpenReleasePage: () =>
              unawaited(launchUrl(releasePageOf(data, repository: repository))),
          onHide: approved || isUser || required
              ? null
              : () => ref
                    .read(appSettingProvider.notifier)
                    .update(
                      (state) => state.copyWith(
                        hiddenUpdate: data['tag_name'] as String,
                      ),
                    ),
          createController: () {
            final controller = UpdateController(
              release: data,
              platform: platform,
              downloader: downloader,
              repository: repository,
              pre: globalState.isPre,
              manifest: data['_isManifest'] == true,
              installBlocker: () {
                if (isCurrent?.call() == false) {
                  dialogs.showNotifier(Intl.getCurrentLocale().startsWith('ru')
                    ? 'Источник обновлений изменился. Повторите проверку.'
                    : 'Update source changed. Check again.');
                  return UpdateErrorKind.busy;
                }
                return _updateInstallBlocker();
              },
            );
            app?.onPackageInstallStatus = controller.onInstallStatus;
            return controller;
          },
        ),
      );
    } else if (isUser) {
      unawaited(
        dialogs.showAlert(
          title: currentAppLocalizations.checkUpdate,
          message: TextSpan(text: currentAppLocalizations.checkUpdateError),
        ),
      );
    }
  }
}
);
        if (tag is! String || !channelTag.hasMatch(tag)) {
          return null;
        }
        source = 'https://github.com/$repository/releases/download/$tag/manifest.json';
      }
      return await fetchManifestUpdate(
        request.dio,
        Uri.parse(source ?? 'https://github.com/$repository/releases/latest/download/manifest.json'),
        currentVersion: globalState.packageInfo.displayVersion,
        pre: globalState.isPre,
      );
    } catch (error) {
      commonPrint.log(
        'update manifest failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      if (reportFailure) rethrow;
      return null;
    }
  }

  Future<Directory> _updateCacheRoot() async =>
      Directory(join((await appPath.cacheDir.future).path, 'update'));

  /// Clears the downloads of updates this app already runs, once it starts
  /// after installing one.
  Future<void> removeInstalledUpdates() async => removeStaleUpdates(
    await _updateCacheRoot(),
    currentVersion: globalState.packageInfo.displayVersion,
  );

  Future<bool> autoCheckUpdate() async {
    if (!ref.read(appSettingProvider).autoCheckUpdate) return false;
    return checkComponentUpdates();
  }

  bool get _canUpdateCore => ref.mounted && system.isWindows &&
      !safeModeBuild && !ref.read(safeModeProvider) &&
      ref.read(initProvider) &&
      ref.read(coreStatusProvider) == CoreStatus.connected &&
      !ref.read(systemActionProvider.notifier).exitRequested;

  CoreReleaseUpdater _coreUpdater() => CoreReleaseUpdater(
    downloader: UpdateDownloader(
      root: () async => Directory(join(await appPath.homeDirPath, 'core-update-downloads')),
    ),
    helper: helperClient,
  );

  // Both manual and automatic checks share one in-flight operation.
  Future<bool> checkComponentUpdates({bool isUser = false}) =>
      _componentUpdates.run(_checkComponentUpdates, manual: isUser);

  Future<CoreReleaseOffer?> _findCoreUpdate(CoreReleaseUpdater updater, String? source) async {
    if (!_canUpdateCore) throw StateError('Core unavailable');
    final offer = await updater.check(url: source ?? defaultCoreManifestUrl);
    return await _isNewCoreOffer(offer) ? offer : null;
  }

  Future<bool> _isNewCoreOffer(CoreReleaseOffer offer) async {
    if (!_canUpdateCore) throw StateError('Core unavailable');
    final journal = await coreReleaseSelection.read();
    final identity = await _core.getCoreIdentity();
    if (!_canUpdateCore) throw StateError('Core unavailable');
    if (identity == null) throw StateError('Running core identity unavailable');
    return isNewCoreRelease(offered: offer.manifest.version,
      bundledMihomo: coreVersionDefine.isNotEmpty ? coreVersionDefine : bundledMihomoVersion,
      runningIdentity: identity, committed: journal.current?.version);
  }

  (String?, String?, String?) _updateSources() {
    final headers = ref.read(currentProfileProvider)?.headers;
    return (headers?.updateManifestUrl, headers?.preUpdateManifestUrl,
      headers?.coreUpdateManifestUrl);
  }

  Future<bool> _checkComponentUpdates() async {
    // Do not initialize the profile database just to construct CommonAction.
    // Capture source identity when a real update check starts.
    final sources = _updateSources();
    bool current() => ref.mounted && sources == _updateSources() &&
        !ref.read(systemActionProvider.notifier).exitRequested;
    final ru = Intl.getCurrentLocale().split(RegExp(r'[-_]')).first == 'ru';
    String tr(String russian, String english) => ru ? russian : english;
    final updater = _coreUpdater();
    Map<String, dynamic>? client;
    CoreReleaseOffer? core;
    String? clientError, coreError;
    Future<void> clientCheck() async {
      final result = await checkComponent(() => _checkClientSource(
        globalState.isPre ? sources.$2 : sources.$1, reportFailure: true));
      client = result.offer;
      if (result.error != null) clientError = compactError(result.error!);
      if (!current()) return;
      try {
        if (client != null && (client!['body'] as String? ?? '').trim().isEmpty) {
          final notes = await fetchPublishedReleaseNotes(
            repository: repository, tag: client!['tag_name'] as String,
            downloader: UpdateDownloader(root: _updateCacheRoot));
          client = {...client!, 'body': notes};
        }
      } catch (error) {
        clientError = compactError(error);
      }
    }
    String? coreNotes;
    Future<void> coreCheck() async {
      if (!system.isWindows) return;
      final result = await checkComponent(() => _findCoreUpdate(updater, sources.$3));
      core = result.offer;
      if (result.error != null) coreError = compactError(result.error!);
      final offer = result.offer;
      if (current() && offer != null) {
        coreNotes = await fetchPublishedReleaseNotes(
          repository: 'geliopat/Clash.Meta', tag: 'flclashz-core-${offer.manifest.version.value}',
          downloader: updater.downloader);
      }
    }
    Future<bool> check() async {
      await Future.wait([clientCheck(), coreCheck()]);
      return true;
    }
    if (_componentUpdates.manual) {
      await globalState.loadingRun(check,
        title: currentAppLocalizations.checkUpdate, tag: LoadingTag.checkUpdate);
    } else {
      await check();
    }
    if (!current()) {
      if (ref.mounted && _componentUpdates.manual && !ref.read(systemActionProvider.notifier).exitRequested) {
        dialogs.showNotifier(tr('Источник обновлений изменился. Повторите проверку.',
            'Update source changed. Check again.'));
      }
      return false;
    }
    final isUser = _componentUpdates.manual;
    if (!isUser && client?['_required'] != true &&
        client?['tag_name'] == ref.read(appSettingProvider).hiddenUpdate) {
      client = null;
    }
    final clientOffer = client;
    final coreOffer = core;
    final unavailable = tr('Описание релиза недоступно.', 'Release notes unavailable.');
    final errors = [
      if (clientError != null) tr('Не удалось проверить клиент: $clientError', 'Client check failed: $clientError'),
      if (coreError != null) tr('Не удалось проверить ядро: $coreError', 'Core check failed: $coreError'),
    ];
    if (clientOffer == null && coreOffer == null) {
      if (isUser) {
        await dialogs.showAlert(title: currentAppLocalizations.checkUpdate,
          message: TextSpan(text: errors.isEmpty
            ? tr('Установлены актуальные версии.', 'All components are up to date.')
            : errors.join('\n')));
      }
      return false;
    }
    // A single confirmation presents each available component separately.
    final approved = await dialogs.showMessage(
      title: tr('Обновления FlClashZ', 'FlClashZ updates'),
      message: TextSpan(children: [
        if (clientOffer != null) ...[
          TextSpan(text: 'FlClashZ ${clientOffer['tag_name']}\n',
            style: AppTextStyle.inlineEmphasis),
          TextSpan(text: '${clientOffer['body'] ?? unavailable}\n\n'),
        ],
        if (coreOffer != null) ...[
          TextSpan(text: 'FlClashZ Core ${coreOffer.manifest.version.value}\n',
            style: AppTextStyle.inlineEmphasis),
          TextSpan(text: '${coreNotes ?? unavailable}\n\n'),
        ],
        if (errors.isNotEmpty) TextSpan(text: errors.join('\n')),
      ]),
      confirmText: tr('Обновить', 'Update'),
      cancelable: clientOffer?['_required'] != true,
      dismissible: clientOffer?['_required'] != true,
    );
    if (approved != true || !current()) return true;
    // The core goes first: the client installer may exit the application.
    // A failed core update must not discard the independently approved client.
    await installApprovedComponents(client: clientOffer, core: coreOffer,
      current: current,
      installCore: (offer) => _installCoreOffer(updater, offer, ru: ru,
        current: current, hasClientUpdate: clientOffer != null),
      installClient: (offer) => checkUpdateResultHandle(data: offer,
        isUser: isUser, approved: true, isCurrent: current));
    return true;
  }

  Future<CoreUpdateOutcome> _installCoreOffer(CoreReleaseUpdater updater, CoreReleaseOffer offer,
      {required bool ru, required bool Function() current, required bool hasClientUpdate}) async {
    if (!current()) return CoreUpdateOutcome.cancelled;
    final progress = CoreUpdateProgress();
    PreparedCoreRelease? prepared;
    UpdateException? failure;
    var ok = false;
    Future<void>? shown;
    var closedEarly = false;
    try {
      if (!await _isNewCoreOffer(offer)) return CoreUpdateOutcome.unchanged;
      if (!current()) return CoreUpdateOutcome.cancelled;
      shown = dialogs.showCommonDialog<void>(
        dismissible: false,
        child: CoreUpdateProgressDialog(progress: progress,
          version: offer.manifest.version.value, russian: ru,
          hasClientUpdate: hasClientUpdate),
      ).then((_) {
        // Even a forced route removal may not permit a late activation.
        closedEarly = progress.value.isWorking;
        progress.cancel();
      }, onError: (Object error, StackTrace stack) {
        closedEarly = true;
        progress.cancel();
        commonPrint.log('Core update dialog: ${compactError(error)}', logLevel: LogLevel.warning);
      });
      Future<bool> admitted() async => !progress.cancelled && current() &&
          await _isNewCoreOffer(offer) && !progress.cancelled && current();
      Future<void> transfer() async {
        final package = await updater.downloadOffer(offer, cancelToken: progress.token,
          onProgress: progress.received, onVerifying: progress.verifying);
        prepared = package;
        if (!await admitted()) return;
        final manifest = await updater.stage(package);
        if (!await admitted()) return;
        ok = await ref.read(coreActionProvider.notifier).activateCoreRelease(
          manifest,
          admit: () => current() && !closedEarly && progress.beginInstall() && current(),
        );
      }
      try {
        await transfer();
      } catch (error) {
        if (!progress.cancelled) {
          commonPrint.log('Core update: ${compactError(error)}', logLevel: LogLevel.warning);
          failure = error is UpdateException ? error
              : UpdateException(UpdateErrorKind.installFailed, compactError(error));
        }
      } finally {
        try { await prepared?.dispose(); }
        catch (error) { commonPrint.log('Core update cleanup: ${compactError(error)}', logLevel: LogLevel.warning); }
        progress.finish(success: ok, error: failure);
        await shown;
      }
      return progress.cancelled || closedEarly || !current()
          ? CoreUpdateOutcome.cancelled
          : ok ? CoreUpdateOutcome.applied : CoreUpdateOutcome.failed;
    } catch (error) {
      commonPrint.log('Core update: ${compactError(error)}', logLevel: LogLevel.warning);
      if (ref.mounted) dialogs.showNotifier(compactError(error), level: MessageLevel.error);
      return progress.cancelled || closedEarly || !current()
          ? CoreUpdateOutcome.cancelled : CoreUpdateOutcome.failed;
    } finally {
      progress.dispose();
    }
  }

  TextSpan _releaseSpan(BuildContext context, String? body) {
    final version = parseReleaseChangelog(body);
    return TextSpan(
      children: version == null
          ? [
              TextSpan(text: '\n', style: AppTextStyle.subheadline.of(context)),
              for (final submit in parseReleaseBody(body))
                TextSpan(
                  text: '- $submit \n',
                  style: AppTextStyle.subheadline.of(context),
                ),
            ]
          : _changelogSpans(context, version),
    );
  }

  List<TextSpan> _changelogSpans(
    BuildContext context,
    ChangelogVersion version,
  ) {
    return [
      for (final group in version.visibleGroups) ...[
        TextSpan(
          text:
              '\n${changelogGroupTitle(currentAppLocalizations, group.type)}\n',
          style: AppTextStyle.subheadline
              .of(context, emphasized: true)
              .copyWith(
                color: group.type == ChangelogType.breaking
                    ? context.colorScheme.error
                    : context.colorScheme.primary,
              ),
        ),
        for (final entry in group.entries)
          TextSpan(
            text: '• ${entry.text}\n',
            style: AppTextStyle.subheadline.of(context),
          ),
      ],
    ];
  }

  Future<UpdatePlatform> _updatePlatform() async {
    try {
      return await ref.read(updatePlatformResolverProvider)(
        () => ref.read(systemActionProvider.notifier).handleExit(),
      );
    } catch (error) {
      commonPrint.log(
        'Update platform unresolved: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
      return const ManualUpdatePlatform();
    }
  }

  UpdateErrorKind? _updateInstallBlocker() {
    if (!ref.mounted) return UpdateErrorKind.busy;
    if (safeModeBuild || ref.read(safeModeProvider)) {
      return UpdateErrorKind.safeMode;
    }
    if (ref.read(systemActionProvider.notifier).exitRequested ||
        ref.read(setupActionProvider.notifier).isChangingRun) {
      return UpdateErrorKind.busy;
    }
    return null;
  }

  Future<void> checkUpdateResultHandle({
    Map<String, dynamic>? data,
    bool isUser = false,
    bool approved = false,
    bool Function()? isCurrent,
  }) async {
    if (data != null) {
      final context = globalState.navigatorKey.currentContext!;
      final notes = _releaseSpan(context, data['body'] as String?);
      final platform = await _updatePlatform();
      if (!context.mounted || !ref.mounted || isCurrent?.call() == false) return;
      final required = data['_required'] == true;
      final downloader = UpdateDownloader(root: _updateCacheRoot);
      await dialogs.showCommonDialog<void>(
        // A required update is not put off by a tap beside it.
        dismissible: !required,
        child: UpdateDialog(
          version: data['tag_name'] as String,
          approved: approved,
          notes: notes,
          onOpenReleasePage: () =>
              unawaited(launchUrl(releasePageOf(data, repository: repository))),
          onHide: approved || isUser || required
              ? null
              : () => ref
                    .read(appSettingProvider.notifier)
                    .update(
                      (state) => state.copyWith(
                        hiddenUpdate: data['tag_name'] as String,
                      ),
                    ),
          createController: () {
            final controller = UpdateController(
              release: data,
              platform: platform,
              downloader: downloader,
              repository: repository,
              pre: globalState.isPre,
              manifest: data['_isManifest'] == true,
              installBlocker: () {
                if (isCurrent?.call() == false) {
                  dialogs.showNotifier(Intl.getCurrentLocale().startsWith('ru')
                    ? 'Источник обновлений изменился. Повторите проверку.'
                    : 'Update source changed. Check again.');
                  return UpdateErrorKind.busy;
                }
                return _updateInstallBlocker();
              },
            );
            app?.onPackageInstallStatus = controller.onInstallStatus;
            return controller;
          },
        ),
      );
    } else if (isUser) {
      unawaited(
        dialogs.showAlert(
          title: currentAppLocalizations.checkUpdate,
          message: TextSpan(text: currentAppLocalizations.checkUpdateError),
        ),
      );
    }
  }
}
