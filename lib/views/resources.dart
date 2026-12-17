import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:fl_clash/views/proxies/providers.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' hide context;

// Capability is published before connected status.
final scopedGeoUiProvider = Provider<bool>((ref) {
  final connected = ref.watch(coreStatusProvider) == CoreStatus.connected;
  return system.isWindows && connected && !ref.watch(safeModeProvider) &&
      ref.read(coreActionProvider.notifier).supportsProfileGeoData;
});

final _originalGeoInfoProvider = FutureProvider.autoDispose<Map<GeoResource, OriginalGeoResourceInfo>>((ref) async {
  final connected = ref.watch(coreStatusProvider) == CoreStatus.connected;
  ref.watch(initProvider);
  if (!ref.watch(scopedGeoUiProvider) || !connected) return const {};
  final items = await ref.read(coreHandlerProvider).getOriginalGeoData();
  return {for (final item in items) item.resource: item};
});

typedef _ProfileResourcesSnapshot = ({
  ProfileGeoDataInfo geo,
  List<ExternalProvider> providers,
});

final _profileResourcesSnapshotProvider = FutureProvider.autoDispose.family<_ProfileResourcesSnapshot?, int>((ref, id) async {
  final applied = ref.watch(appliedProfileResourcesProvider);
  final selected = ref.watch(currentProfileIdProvider);
  final connected = ref.watch(coreStatusProvider) == CoreStatus.connected;
  ref.watch(providersProvider);
  if (!ref.watch(scopedGeoUiProvider) || !connected || selected != id || applied.id != id) return null;
  final core = ref.read(coreHandlerProvider);
  final geo = await core.getProfileGeoData();
  if (!ref.mounted || geo == null || geo.profileId != id) return null;
  final providers = await core.getExternalProviders();
  if (!ref.mounted || ref.read(currentProfileIdProvider) != id ||
      ref.read(appliedProfileResourcesProvider) != applied) {
    return null;
  }
  return (geo: geo, providers: providers);
});

typedef _RemoteResources = ({
  List<IconSet> iconSets,
  List<ClashProvider> ruleProviders,
  List<Script> scripts,
});

const _RemoteResources _noResources = (
  iconSets: <IconSet>[],
  ruleProviders: <ClashProvider>[],
  scripts: <Script>[],
);

class ResourcesView extends ConsumerStatefulWidget {
  const ResourcesView({super.key});

  @override
  ConsumerState<ResourcesView> createState() => _ResourcesViewState();
}

class _ResourcesViewState extends ConsumerState<ResourcesView> {
  _RemoteResources? _resources;
  var _fileInfos = const <String, FileInfo?>{};

  @override
  void initState() {
    super.initState();
    ref.listenManual(iconSetsProvider, (_, _) => _refreshResources());
    ref.listenManual(clashProvidersProvider, (_, _) => _refreshResources());
    ref.listenManual(scriptsProvider, (_, _) => _refreshResources());
    unawaited(_load());
  }

  Future<void> _load() async {
    await Future.wait<Object>([
      ref.read(iconSetsProvider.future),
      ref.read(clashProvidersProvider.future),
      ref.read(scriptsProvider.future),
    ]).catchError((Object _) => const <Object>[]);
    if (!mounted) {
      return;
    }
    final resources = _readResources();
    final loads = <String, Future<FileInfo?>>{
      if (!ref.read(scopedGeoUiProvider))
        for (final type in GeoResource.values)
          type.updatingKey: _geoFileInfo(type),
      for (final provider in resources.ruleProviders)
        provider.updatingKey: provider.fileInfo,
      for (final script in resources.scripts)
        script.updatingKey: script.fileInfo,
    };
    final fileInfos = await Future.wait([
      for (final load in loads.values) load.catchError((Object _) => null),
    ]);
    if (!mounted) {
      return;
    }
    setState(() {
      _resources = _readResources();
      _fileInfos = Map.fromIterables(loads.keys, fileInfos);
    });
  }

  _RemoteResources _readResources() => (
    iconSets: [
      for (final iconSet in ref.read(iconSetsProvider).value ?? <IconSet>[])
        if (iconSet.isRemote) iconSet,
    ],
    ruleProviders: [
      for (final provider
          in ref.read(clashProvidersProvider).value ?? <ClashProvider>[])
        if (provider.isRemote) provider,
    ],
    scripts: [
      for (final script in ref.read(scriptsProvider).value ?? <Script>[])
        if (script.url != null) script,
    ],
  );

  void _refreshResources() {
    if (_resources == null) {
      return;
    }
    setState(() => _resources = _readResources());
  }

  Future<void> _updateAll() async {
    final failures = await ref
        .read(resourcesActionProvider.notifier)
        .updateAll();
    dialogs.showFailures(failures);
  }

  Future<void> _updateInterval() async {
    final appLocalizations = context.appLocalizations;
    final updateInterval = ref.read(patchClashConfigProvider).geoUpdateInterval;
    final value = await dialogs.showCommonDialog<String>(
      child: InputDialog(
        title: appLocalizations.resourceUpdateInterval,
        value: updateInterval.toString(),
        suffixText: appLocalizations.hours,
        keyboardType: TextInputType.number,
        inputFormatters: TextInputLimits.digitsOnly(
          TextInputLimits.geoUpdateInterval,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return appLocalizations.emptyTip(
              appLocalizations.resourceUpdateInterval,
            );
          }
          final interval = int.tryParse(value);
          if (interval == null) {
            return appLocalizations.numberTip(
              appLocalizations.resourceUpdateInterval,
            );
          }
          if (interval <= 0) {
            return appLocalizations.resourceUpdateIntervalTip;
          }
          return null;
        },
      ),
    );
    final interval = int.tryParse(value ?? '');
    if (interval == null || interval <= 0 || !mounted) {
      return;
    }
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(geoUpdateInterval: interval));
  }

  void _updateAutoUpdate(bool value) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(geoAutoUpdate: value));
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final autoUpdate = ref.watch(
      patchClashConfigProvider.select((state) => state.geoAutoUpdate),
    );
    final updateInterval = ref.watch(
      patchClashConfigProvider.select((state) => state.geoUpdateInterval),
    );
    final resources = _resources;
    final (:iconSets, :ruleProviders, :scripts) = resources ?? _noResources;
    final resourceKeys = [
      for (final geoResource in GeoResource.values) geoResource.updatingKey,
      for (final iconSet in iconSets) iconSet.updatingKey,
      for (final provider in ruleProviders) provider.updatingKey,
      for (final script in scripts) script.updatingKey,
    ];
    final isUpdating = ref.watch(
      updatingKeysProvider.select((keys) => resourceKeys.any(keys.contains)),
    );

    return CommonScaffold(
      title: appLocalizations.resources,
      iconActions: [
        IconButtonData(
          glyph: AppGlyphs.sync,
          tooltip: appLocalizations.update,
          isLoading: isUpdating,
          onPressed: _updateAll,
        ),
      ],
      body: NullStatusSwitcher(
        isLoading: resources == null,
        loadingStatus: const NullStatus(
          illustration: NullStatusIllustration.data,
        ),
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
            top: context.sectionsTopPadding,
            bottom: 16 + context.bottomInset,
          ),
          children: [
            generateSection(
              items: [
                ListItem.toggle(
                  leading: const GlyphIcon(AppGlyphs.cloudSync),
                  title: Text(appLocalizations.autoUpdate),
                  value: autoUpdate,
                  onChanged: _updateAutoUpdate,
                ),
                if (autoUpdate)
                  ListItem(
                    leading: const GlyphIcon(AppGlyphs.clock),
                    title: Text(appLocalizations.resourceUpdateInterval),
                    subtitle: Text('$updateInterval ${appLocalizations.hours}'),
                    onTap: _updateInterval,
                  ),
              ],
            ),
            generateSection(
              title: ref.watch(scopedGeoUiProvider)
                  ? appLocalizations.forkOriginalGeoResources : appLocalizations.geoResources,
              items: [
                for (final geoResource in GeoResource.values)
                  _GeoResourceItem(geoResource, preloaded: _fileInfos),
              ],
            ),
            generateSection(
              title: appLocalizations.iconSets,
              items: [
                for (final iconSet in iconSets)
                  _IconSetItem(iconSet, key: ValueKey(iconSet.id)),
              ],
            ),
            generateSection(
              title: appLocalizations.ruleProviders,
              items: [
                for (final provider in ruleProviders)
                  _RuleProviderItem(
                    provider,
                    preloaded: _fileInfos,
                    key: ValueKey(provider.id),
                  ),
              ],
            ),
            generateSection(
              title: appLocalizations.script,
              items: [
                for (final script in scripts)
                  _ScriptItem(
                    script,
                    preloaded: _fileInfos,
                    key: ValueKey(script.id),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResourceItem extends StatelessWidget {
  final String title;
  final String? url;
  final String? chip;
  final DateTime? lastUpdateTime;
  final bool pending;
  final bool staged;
  final bool showSource;
  final bool showSyncButton;
  final bool allowSync;
  final bool isUpdating;
  final Future<void> Function() onSync;
  final VoidCallback? onEdit;

  const _ResourceItem({
    required this.title,
    required this.url,
    required this.chip,
    required this.lastUpdateTime,
    this.pending = false,
    this.staged = false,
    this.showSource = false,
    this.showSyncButton = false,
    this.allowSync = true,
    required this.isUpdating,
    required this.onSync,
    this.onEdit,
  });

  Future<void> _copyLink(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) {
      context.showNotifier(
        context.appLocalizations.copySuccess,
        level: MessageLevel.success,
      );
    }
  }

  List<CommonPopupMenuItem> _menuItems(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final url = this.url;
    return [
      if (!isUpdating && allowSync)
        CommonPopupMenuItem(
          glyph: AppGlyphs.sync,
          label: appLocalizations.sync,
          onPressed: () {
            globalState.safeRun<void>(onSync, title: title, silence: false);
          },
        ),
      if (onEdit != null)
        CommonPopupMenuItem(
          glyph: AppGlyphs.edit,
          label: appLocalizations.edit,
          onPressed: onEdit,
        ),
      if (url != null)
        CommonPopupMenuItem(
          glyph: AppGlyphs.copy,
          label: appLocalizations.copyLink,
          onPressed: () {
            _copyLink(context, url);
          },
        ),
    ];
  }

  Widget _buildTrailing(BuildContext context) {
    final chip = this.chip;
    final colorScheme = context.colorScheme;
    return AnimatedSwitcher(
      duration: context.motionDuration(commonDuration),
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: AlignmentDirectional.centerEnd,
        children: [...previousChildren, ?currentChild],
      ),
      child: isUpdating
          ? const CommonCircleLoading(key: ValueKey('updating'), size: 24)
          : chip == null
          ? const SizedBox.shrink()
          : TonalChip(
              key: const ValueKey('chip'),
              label: chip,
              color: context.raisedSurfaceLevel.colorOf(colorScheme),
              foregroundColor: colorScheme.onSurfaceVariant,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subtitleStyle = context.listCaptionStyle;
    return ContextMenuRegion(
      menuItems: _menuItems(context),
      child: DecorationListItem(
        onPressed: onEdit,
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: !showSource && !staged
            ? (lastUpdateTime != null || pending
                ? LastUpdateTimeText(lastUpdateDate: lastUpdateTime, style: subtitleStyle)
                : Text(context.appLocalizations.unknown, style: subtitleStyle))
            : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showSource && url != null)
              Text(url!, style: subtitleStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (lastUpdateTime != null || pending)
              LastUpdateTimeText(lastUpdateDate: lastUpdateTime, style: subtitleStyle)
            else
              Text(context.appLocalizations.unknown, style: subtitleStyle),
            if (staged)
              Text(context.appLocalizations.forkGeoPendingRestart, style: subtitleStyle),
          ],
        ),
        trailing: showSyncButton && !isUpdating && allowSync
            ? Row(mainAxisSize: MainAxisSize.min, children: [
                _buildTrailing(context),
                IconButton(
                  tooltip: context.appLocalizations.sync,
                  icon: const GlyphIcon(AppGlyphs.sync),
                  onPressed: () => globalState.safeRun<void>(onSync, title: title, silence: false),
                ),
              ])
            : _buildTrailing(context),
      ),
    );
  }
}

/// An update can rewrite the file without changing [source], so the file is
/// read again once [updatingKey] settles.
class _FileInfoBuilder extends ConsumerStatefulWidget {
  final Object source;
  final String updatingKey;
  final Map<String, FileInfo?> preloaded;
  final Future<FileInfo?> Function() load;
  final Widget Function(BuildContext context, FileInfo? fileInfo, bool pending)
  builder;

  const _FileInfoBuilder({
    super.key,
    required this.source,
    required this.updatingKey,
    required this.preloaded,
    required this.load,
    required this.builder,
  });

  @override
  ConsumerState<_FileInfoBuilder> createState() => _FileInfoBuilderState();
}

class _FileInfoBuilderState extends ConsumerState<_FileInfoBuilder> {
  Future<FileInfo?>? _fileInfoFuture;

  @override
  void initState() {
    super.initState();
    if (!widget.preloaded.containsKey(widget.updatingKey)) {
      _fileInfoFuture = widget.load();
    }
  }

  @override
  void didUpdateWidget(covariant _FileInfoBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source != widget.source || oldWidget.updatingKey != widget.updatingKey) {
      _fileInfoFuture = widget.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(isUpdatingProvider(widget.updatingKey), (previous, next) {
      if (previous == true && !next) {
        setState(() {
          _fileInfoFuture = widget.load();
        });
      }
    });
    return FutureBuilder<FileInfo?>(
      future: _fileInfoFuture,
      initialData: widget.preloaded[widget.updatingKey],
      builder: (context, snapshot) => widget.builder(
        context,
        snapshot.data,
        _fileInfoFuture != null &&
            snapshot.connectionState != ConnectionState.done &&
            !snapshot.hasData,
      ),
    );
  }
}

Future<FileInfo?> _geoFileInfo(GeoResource type) async {
  final fileName = switch (type) {
    GeoResource.MMDB => MMDB,
    GeoResource.ASN => ASN,
    GeoResource.GEOIP => GEOIP,
    GeoResource.GEOSITE => GEOSITE,
  };
  final homePath = await appPath.homeDirPath;
  return _geoFileInfoAt(join(homePath, fileName), type);
}

Future<FileInfo?> _geoFileInfoAt(String path, GeoResource type) async {
  final file = File(path);
  // Windows stages mapped databases until the next Core restart.
  if (Platform.isWindows && (type == GeoResource.MMDB || type == GeoResource.ASN)) {
    final pending = File('${file.path}.pending');
    if (await pending.exists()) return pending.getFileInfo();
  }
  return file.getFileInfo();
}

class _GeoResourceItem extends ConsumerWidget {
  final GeoResource type;
  final Map<String, FileInfo?> preloaded;

  const _GeoResourceItem(this.type, {required this.preloaded});

  Future<void> _updateUrl(
    BuildContext context,
    WidgetRef ref,
    String url,
  ) async {
    final newUrl = await dialogs.showCommonDialog<String>(
      child: UpdateGeoUrlFormDialog(
        title: type.name,
        url: url,
        defaultValue: defaultGeoXUrl[type],
      ),
    );
    if (newUrl != null && newUrl != url && context.mounted) {
      try {
        ref
            .read(geoResourceActionProvider.notifier)
            .updateGeoResourceUrl(type, newUrl);
      } catch (e) {
        unawaited(
          dialogs.showAlert(
            title: type.name,
            message: TextSpan(text: e.toString()),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUpdating = ref.watch(isUpdatingProvider(type.updatingKey));
    final url = ref.watch(
      patchClashConfigProvider.select((state) => state.geoXUrl[type]),
    );
    final scoped = ref.watch(scopedGeoUiProvider);
    final original = scoped ? ref.watch(_originalGeoInfoProvider) : null;
    final metadata = original == null || original.isLoading
        ? null : original.asData?.value[type];
    final sources = ref.watch(yamlSectionSourcesProvider);
    final supplied = sources?.profileId == ref.watch(currentProfileIdProvider)
        ? profileGeoUrls(sources?.explicit['geox-url'])[type] : null;
    final locked = !scoped && system.isWindows && supplied != null;
    final revision = scoped ? ref.watch(scopedGeoRevisionProvider.select((state) => state[type.updatingKey] ?? 0)) : 0;
    final staged = scoped && (ref.read(geoResourceActionProvider.notifier).pendingState(type) ?? metadata?.pending ?? false);
    return _FileInfoBuilder(
      key: ValueKey((type, scoped, metadata?.path)),
      source: (type, scoped, metadata?.path, revision),
      updatingKey: type.updatingKey,
      preloaded: scoped ? const {} : preloaded,
      load: () async {
        if (!scoped) return _geoFileInfo(type);
        if (metadata == null) return null;
        return _geoFileInfoAt(metadata.path, type);
      },
      builder: (context, fileInfo, pending) => _ResourceItem(
        title: type.name,
        url: locked ? supplied : url,
        chip: fileInfo?.size.traffic.show,
        lastUpdateTime: fileInfo?.lastModified,
        pending: pending,
        staged: staged,
        allowSync: !scoped || metadata != null,
        isUpdating: isUpdating,
        onSync: () => ref
            .read(geoResourceActionProvider.notifier)
            .updateGeoResource(type),
        onEdit: locked || url == null ? null : () => _updateUrl(context, ref, url),
      ),
    );
  }
}

/// The profile information sheet uses the acknowledged native scope.
class ProfileResourcesSliver extends ConsumerWidget {
  const ProfileResourcesSliver({super.key, required this.profileId});
  final int profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.appLocalizations;
    final snapshot = ref.watch(_profileResourcesSnapshotProvider(profileId));
    final updating = ref.watch(isUpdatingProvider(profileResourcesUpdatingKey(profileId)));
    final data = snapshot.isLoading ? null : snapshot.asData?.value;
    if (data == null) {
      return SliverToBoxAdapter(
        child: generateSection(title: l10n.resources, items: [
          ListItem(
            leading: const GlyphIcon(AppGlyphs.warning),
            title: Text(l10n.forkProfileResourcesUnavailable),
            trailing: snapshot.isLoading ? const CommonCircleLoading(size: 24) : null),
        ]),
      );
    }
    final geo = data.geo;
    return SliverMainAxisGroup(slivers: [
      SliverToBoxAdapter(child: ListHeader(
        title: l10n.resources,
        actions: [
          IconButtonData(
            glyph: AppGlyphs.sync, tooltip: l10n.update, isLoading: updating,
            onPressed: () async {
              if (updating) return;
              final failures = await ref.read(resourcesActionProvider.notifier).refreshAppliedProfile(profileId);
              if (context.mounted) dialogs.showFailures(failures);
            },
          ),
        ],
      )),
      SliverToBoxAdapter(child: generateSection(
        title: l10n.geoResources,
        items: [
          ProfileGeoModeItem(profileId: profileId, applied: geo.geodataMode),
          for (final item in geo.resources)
            _ProfileGeoResourceItem(profileId: profileId, item: item,
              key: ValueKey((profileId, item.resource, item.path))),
        ],
      )),
      if (data.providers.isNotEmpty)
        ExternalProvidersSliver(providers: data.providers, showUpdateAll: false),
    ]);
  }
}

/// Configure the geodata format beside the actual profile resources only.
class ProfileGeoModeItem extends ConsumerWidget {
  const ProfileGeoModeItem({
    required this.profileId,
    required this.applied,
  });
  final int profileId;
  final bool applied;

  void _write(WidgetRef ref, bool? value) {
    ref.read(profilesProvider.notifier).updateProfile(profileId, (profile) {
      final settings = decodeAdditionalSettings(profile.overrides.additionalSettingsYaml);
      if (value == null) {
        settings.remove('geodata-mode');
      } else {
        settings['geodata-mode'] = value;
      }
      return profile.copyWith(overrides: profile.overrides.copyWith(
        additionalSettingsYaml: settings.isEmpty ? '' : yaml.encode(settings)));
    });
  }

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    bool? value,
  ) async {
    if (ref.read(currentProfileIdProvider) != profileId) return;
    final profile = ref.read(profileProvider(profileId));
    final source = ref.read(yamlSectionSourcesProvider);
    if (profile == null || source?.profileId != profileId) return;

    bool? local;
    try {
      local = decodeAdditionalSettings(
        profile.overrides.additionalSettingsYaml,
      )['geodata-mode'] as bool?;
    } catch (_) {
      return;
    }

    final inherited = additionalSourceOf(
      source!.explicit,
      'geodata-mode',
    ).present;
    if (inherited && local == null) {
      final agreed = await dialogs.showMessage(
        title: context.appLocalizations.managedByProvider,
        message: TextSpan(
          text: context.appLocalizations.managedByProviderTip,
        ),
        confirmText: context.appLocalizations.takeOver,
      );
      if (agreed != true || !context.mounted) return;
      if (ref.read(currentProfileIdProvider) != profileId) return;

      final latestProfile = ref.read(profileProvider(profileId));
      final latestSource = ref.read(yamlSectionSourcesProvider);
      if (latestProfile == null || latestSource?.profileId != profileId) {
        return;
      }
      try {
        final latestLocal = decodeAdditionalSettings(
          latestProfile.overrides.additionalSettingsYaml,
        )['geodata-mode'];
        if (latestLocal != null) return;
      } catch (_) {
        return;
      }
      if (!additionalSourceOf(
        latestSource!.explicit,
        'geodata-mode',
      ).present) {
        return;
      }
    }

    _write(ref, value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider(profileId));
    final source = ref.watch(yamlSectionSourcesProvider);
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final ready = source?.profileId == profileId;
    bool? local;
    bool invalid = false;
    try {
      local = decodeAdditionalSettings(profile?.overrides.additionalSettingsYaml ?? '')['geodata-mode'] as bool?;
    } catch (_) {
      invalid = true;
    }
    final inherited = ready && additionalSourceOf(source!.explicit, 'geodata-mode').present;
    final editable = ready && !invalid && profile != null;
    final value = local ?? applied;
    final row = ListItem<bool>.options(
      leading: const GlyphIcon(AppGlyphs.globe),
      title: Text(ru ? 'Формат геобаз' : 'Geodata format'),
      subtitle: Text(value != applied
        ? (ru ? 'geodata-mode · Ожидается применение' : 'geodata-mode · Pending apply')
        : 'geodata-mode'),
      options: const [false, true],
      value: value,
      textBuilder: (value) => value ? 'DAT' : 'MMDB',
      onChanged: editable ? (next) => _change(context, ref, next) : null,
    );
    return ManagedSettingRegion(
      locked: false, releasable: editable && local != null,
      showsOpenLock: inherited,
      onTakeOver: () {}, onRelease: () => _write(ref, null),
      child: inherited && local == null
        ? TitleBadge(badge: const SettingLock(locked: true), child: row)
        : row,
    );
  }
}

class _ProfileGeoResourceItem extends ConsumerWidget {
  const _ProfileGeoResourceItem({super.key, required this.profileId, required this.item});
  final int profileId;
  final ProfileGeoResourceInfo item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = scopedGeoKey(item.resource, profileId: profileId);
    final updating = ref.watch(isUpdatingProvider(key));
    final revision = ref.watch(scopedGeoRevisionProvider.select((state) => state[key] ?? 0));
    final staged = ref.read(geoResourceActionProvider.notifier).pendingState(
      item.resource, profileId: profileId,
    ) ?? item.pending;
    return _FileInfoBuilder(
      source: (item.path, revision),
      updatingKey: key,
      preloaded: const {},
      load: () => _geoFileInfoAt(item.path, item.resource),
      builder: (context, fileInfo, pending) => _ResourceItem(
        title: basename(item.path), url: item.url,
        chip: fileInfo?.size.traffic.show, lastUpdateTime: fileInfo?.lastModified,
        pending: pending, staged: staged, isUpdating: updating,
        showSource: true, showSyncButton: true,
        onSync: () async {
          await ref.read(geoResourceActionProvider.notifier).updateScopedResource(
            item.resource, profileId: profileId,
          );
        },
      ),
    );
  }
}

class _IconSetItem extends ConsumerWidget {
  final IconSet iconSet;

  const _IconSetItem(this.iconSet, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _ResourceItem(
      title: iconSet.name,
      url: iconSet.url,
      chip: iconSet.icons.length.compact,
      lastUpdateTime: iconSet.lastUpdateTime,
      isUpdating: ref.watch(isUpdatingProvider(iconSet.updatingKey)),
      onSync: () =>
          ref.read(resourcesActionProvider.notifier).updateIconSet(iconSet),
    );
  }
}

class _RuleProviderItem extends ConsumerWidget {
  final ClashProvider provider;
  final Map<String, FileInfo?> preloaded;

  const _RuleProviderItem(this.provider, {required this.preloaded, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUpdating = ref.watch(isUpdatingProvider(provider.updatingKey));
    return _FileInfoBuilder(
      source: provider,
      updatingKey: provider.updatingKey,
      preloaded: preloaded,
      load: () => provider.fileInfo,
      builder: (context, fileInfo, pending) => _ResourceItem(
        title: provider.label,
        url: provider.url,
        chip: fileInfo?.size.traffic.show,
        lastUpdateTime: fileInfo?.lastModified,
        pending: pending,
        isUpdating: isUpdating,
        onSync: () => ref
            .read(resourcesActionProvider.notifier)
            .updateRuleProvider(provider),
      ),
    );
  }
}

class _ScriptItem extends ConsumerWidget {
  final Script script;
  final Map<String, FileInfo?> preloaded;

  const _ScriptItem(this.script, {required this.preloaded, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isUpdating = ref.watch(isUpdatingProvider(script.updatingKey));
    return _FileInfoBuilder(
      source: script,
      updatingKey: script.updatingKey,
      preloaded: preloaded,
      load: () => script.fileInfo,
      builder: (context, fileInfo, _) => _ResourceItem(
        title: script.label,
        url: script.url,
        chip: fileInfo?.size.traffic.show,
        lastUpdateTime: script.lastUpdateTime,
        isUpdating: isUpdating,
        onSync: () =>
            ref.read(resourcesActionProvider.notifier).updateScript(script),
      ),
    );
  }
}

class UpdateGeoUrlFormDialog extends StatelessWidget {
  final String title;
  final String url;
  final String? defaultValue;

  const UpdateGeoUrlFormDialog({
    super.key,
    required this.title,
    required this.url,
    this.defaultValue,
  });

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return InputDialog(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      title: title,
      value: url,
      resetValue: defaultValue,
      inputFormatters: TextInputLimits.limit(TextInputLimits.url),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return appLocalizations.emptyTip('').trim();
        }
        if (!value.isUrl) {
          return appLocalizations.urlTip('').trim();
        }
        return null;
      },
    );
  }
}
