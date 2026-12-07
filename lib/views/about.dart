import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/update/core_release_manifest.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/zapret_components.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class Person {
  const Person({this.avatar, required this.name, this.link});

  final String? avatar;
  final String name;
  final String? link;
}

const _forkAuthors = [
  Person(
    avatar: 'assets/images/avatar/pluralplay.jpg',
    name: 'pluralplay',
    link: 'https://github.com/pluralplay',
  ),
  Person(
    avatar: 'https://avatars.githubusercontent.com/u/267946799?v=4&s=128',
    name: 'geliopat',
    link: 'https://github.com/geliopat',
  ),
];

const _upstreamRepository = 'chen08209/FlClash';
const _coreRepository = 'MetaCubeX/mihomo';
const _flClashXRepository = 'pluralplay/FlClashX';
const _zapretComponentLinks = <String, String>{
  'Flowseal 2': 'https://github.com/Flowseal/zapret-discord-youtube',
  'Дополнительные Lua/kinlay0': 'https://github.com/geliopat/zapret2-gui',
};

/// The running core's identity, used for the hero's core pill.
final runningCoreIdentityProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  if (ref.watch(coreStatusProvider) != CoreStatus.connected) return null;
  try {
    return await ref.read(coreHandlerProvider).getCoreIdentity();
  } catch (_) {
    return null;
  }
});

class AboutView extends ConsumerWidget {
  const AboutView({super.key});

  Future<void> _checkUpdate(BuildContext context, WidgetRef ref) async {
    if (ref.read(loadingProvider(LoadingTag.checkUpdate))) return;
    await ref.read(commonActionProvider.notifier).checkComponentUpdates(isUser: true);
  }

  Widget _buildLinkItem({
    required Glyph glyph,
    required String title,
    required String url,
    required String label,
  }) {
    return ListItem(
      leading: _LinkBadge(glyph: glyph),
      title: Text(title),
      subtitle: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const GlyphIcon(AppGlyphs.openExternal),
      onTap: () {
        dialogs.openUrl(url);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final isLoading = ref.watch(loadingProvider(LoadingTag.checkUpdate));
    return CommonScaffold(
      isLoading: isLoading,
      title: appLocalizations.about,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
          top: context.contentTopPadding,
          bottom: 32 + context.bottomInset,
        ),
        children: [
          _AboutHero(
            isCheckingUpdate: isLoading,
            onCheckUpdate: () {
              _checkUpdate(context, ref);
            },
            onEnterDeveloperMode: () {
              ref
                  .read(appSettingProvider.notifier)
                  .update((state) => state.copyWith(developerMode: true));
              context.showNotifier(
                appLocalizations.developerModeEnableTip,
                level: MessageLevel.success,
              );
            },
            onEasterEgg: () => _showEasterEgg(context),
            onUnlockFullSettings: ref.watch(simpleModeProvider)
                ? () {
                    ref.read(fullSettingsUnlockedProvider.notifier).value =
                        true;
                    context.showNotifier(
                      appLocalizations.fullSettingsUnlocked,
                      level: MessageLevel.success,
                    );
                  }
                : null,
          ),
          const SizedBox(height: 8),
          generateSection(
            title: appLocalizations.more,
            items: [
              _buildLinkItem(
                glyph: AppGlyphs.code,
                title: appLocalizations.project,
                url: 'https://github.com/$repository',
                label: 'github.com/$repository',
              ),
              _buildLinkItem(
                glyph: AppGlyphs.link,
                title: 'FlClashX',
                url: 'https://github.com/$_flClashXRepository',
                label: 'github.com/$_flClashXRepository',
              ),
              _buildLinkItem(
                glyph: AppGlyphs.link,
                title: appLocalizations.originalRepository,
                url: 'https://github.com/$_upstreamRepository',
                label: 'github.com/$_upstreamRepository',
              ),
              _buildLinkItem(
                glyph: AppGlyphs.cpu,
                title: 'Mihomo',
                url: 'https://github.com/$_coreRepository',
                label: 'github.com/$_coreRepository',
              ),

            ],
          ),
          generateSection(
            title: appLocalizations.forkAuthor,
            items: const [_PeopleRow(people: _forkAuthors)],
          ),
        ],
      ),
    );
  }

  void _showEasterEgg(BuildContext context) {
    dialogs
        .showMessage(
          context: context,
          title: 'REMNAFAMILY ONE LOVE',
          message: const TextSpan(text: '❤️  TRY REMNAWAVE  ❤️'),
          confirmText: 'docs.rw',
          cancelable: true,
        )
        .then((open) {
          if (open == true) {
            dialogs.openUrl('https://docs.rw');
          }
        });
  }
}

class _AboutHero extends ConsumerWidget {
  final bool isCheckingUpdate;
  final VoidCallback onCheckUpdate;
  final VoidCallback onEnterDeveloperMode;
  final VoidCallback onEasterEgg;
  final VoidCallback? onUnlockFullSettings;

  const _AboutHero({
    required this.isCheckingUpdate,
    required this.onCheckUpdate,
    required this.onEnterDeveloperMode,
    required this.onEasterEgg,
    this.onUnlockFullSettings,
  });

  static const _logoSize = 96.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = context.colorScheme;
    final appLocalizations = context.appLocalizations;
    final connected = ref.watch(coreStatusProvider) == CoreStatus.connected;
    final identity = ref.watch(runningCoreIdentityProvider);
    // AsyncValue may retain a previous value while a new core is connecting.
    // Do not present that version as the current live adapter.
    final coreIdentity = connected && !identity.isLoading ? identity.asData?.value : null;
    final coreRevision = runningCoreReleaseVersion(coreIdentity);
    final bundled = coreIdentity?['version'] == '';
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final coreStatus = coreIdentity == null
        ? (ru ? ' · недоступно' : ' · unavailable')
        : coreRevision == null
            ? (ru ? ' · ревизия неизвестна' : ' · revision unknown')
            : bundled ? (ru ? ' · встроенное' : ' · bundled') : '';
    final raised = context.raisedSurfaceLevel.colorOf(colorScheme);
    // The core digest ties this installation to the release it came from.
    // It appears once the startup hashes land; the log carries the same line.
    final buildIdentity = globalState.buildIdentity;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        children: [
          _TapCounter(
            onEnterDeveloperMode: onEnterDeveloperMode,
            onEasterEgg: onEasterEgg,
            onLongPress: onUnlockFullSettings,
            child: Image.asset(
              'assets/images/icon.png',
              width: _logoSize,
              height: _logoSize,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            appName,
            style: AppTextStyle.title2.of(context, emphasized: true),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              // The version and core pills carry the same neutral fill and
              // ink as the licence and component pills beside them: the
              // accent pairing resolved its ink against the flat accent fill,
              // while a live material setting leaves the pill unpainted, so
              // dark accent ink vanished into the dark page.
              _Pill(
                label: 'FlClashZ v${globalState.packageInfo.displayVersion}',
                url: 'https://github.com/$repository',
                color: raised,
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
              _Pill(
                label: 'FlClashZ Core'
                    '${coreRevision == null ? '' : ' ${coreRevision.value}'}'
                    '$coreStatus',
                url: 'https://github.com/geliopat/Clash.Meta/releases',
                color: raised,
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
              _Pill(
                label: 'GPL-3.0',
                url: 'https://www.gnu.org/licenses/gpl-3.0.html',
                color: raised,
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          if (buildIdentity != null && buildIdentity.coreSha256.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SelectableText(
                '${appLocalizations.aboutCoreSha256}: '
                '${buildIdentity.coreSha256}',
                textAlign: TextAlign.center,
                style: AppTextStyle.caption1
                    .of(context)
                    .copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (final entry in installedZapretComponents.entries)
                _Pill(
                  label: '${entry.key}: ${entry.value}',
                  url: _zapretComponentLinks[entry.key],
                  color: raised,
                  foregroundColor: colorScheme.onSurfaceVariant,
                ),
            ],
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              appLocalizations.desc,
              textAlign: TextAlign.center,
              style: AppTextStyle.subheadline
                  .of(context)
                  .copyWith(color: colorScheme.onSurfaceVariant, height: 1.5),
            ),
          ),
          const SizedBox(height: 20),
          TonalButton(
            size: TonalButtonSize.bar,
            glyph: AppGlyphs.sync,
            label: appLocalizations.checkUpdate,
            onPressed: isCheckingUpdate ? null : onCheckUpdate,
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final String? url;
  final Color color;
  final Color foregroundColor;

  const _Pill({
    required this.label,
    this.url,
    required this.color,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    // Each pill paints its own fill, so its ink is resolved against that fill
    // rather than assumed from the page behind it. With a material pane live the
    // real backdrop differs by the pane's tint, which remains a theme estimate.
    final ink = readableForeground(foregroundColor, color);
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Text(
        label,
        style: AppTextStyle.caption1
            .of(context, emphasized: true)
            .copyWith(color: ink),
      ),
    );
    final link = url;
    if (link == null) {
      return DecoratedBox(
        decoration: ShapeDecoration(color: color, shape: AppShape.full),
        child: content,
      );
    }
    final appearance = MaterialAppearanceTheme.of(context)
        ?.pane(AppearanceSurface.button);
    final usesMaterial = appearance != null &&
        appearance.effect != MaterialEffect.none;
    return Tooltip(
      message: link,
      child: FocusRing(
        shape: AppShape.full,
        standsOff: true,
        child: ButtonMaterialSurface(
          color: color,
          shape: AppShape.full,
          child: Material(
            color: usesMaterial ? Colors.transparent : color,
            shape: AppShape.full,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              mouseCursor: clickableCursor,
              customBorder: AppShape.full,
              hoverColor: foregroundColor.withValues(alpha: 0.08),
              focusColor: foregroundColor.withValues(alpha: 0.12),
              onTap: () => dialogs.openUrl(link),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

class _LinkBadge extends StatelessWidget {
  final Glyph glyph;

  const _LinkBadge({required this.glyph});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    // The badge tile is raised above the page, so the glyph's ink is resolved
    // against the tile rather than against the page.
    final tile = context.raisedSurfaceLevel.colorOf(colorScheme);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: tile,
        shape: AppShape.md,
      ),
      child: SizedBox.square(
        dimension: 40,
        child: Center(
          child: GlyphIcon(
            glyph,
            size: 20,
            color: readableForeground(colorScheme.onSurfaceVariant, tile),
          ),
        ),
      ),
    );
  }
}

/// A row of avatars with names under them; a person with a link opens it.
class _PeopleRow extends StatelessWidget {
  const _PeopleRow({required this.people});

  static const _avatarSize = 56.0;

  final List<Person> people;

  @override
  Widget build(BuildContext context) {
    return ListItem(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      title: Wrap(
        spacing: 16,
        runSpacing: 12,
        children: [
          for (final person in people)
            _Avatar(person: person, size: _avatarSize),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.person, required this.size});

  final Person person;
  final double size;

  @override
  Widget build(BuildContext context) {
    final link = person.link;
    final avatar = person.avatar;
    final initial = Text(person.name.substring(0, 1).toUpperCase());
    final remote = avatar?.startsWith('https://') == true;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: size / 2,
          foregroundImage: avatar == null || remote ? null : AssetImage(avatar),
          child: remote
              ? ClipOval(
                  child: Image.network(
                    avatar!,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
                        frame == null && !wasSynchronouslyLoaded ? initial : child,
                    errorBuilder: (context, error, stackTrace) => initial,
                  ),
                )
              : avatar == null ? initial : null,
        ),
        const SizedBox(height: 4),
        Text(
          person.name,
          style: AppTextStyle.caption1.of(context, emphasized: link != null),
        ),
      ],
    );
    if (link == null) {
      return column;
    }
    return Tooltip(
      message: link,
      child: FocusRing(
        shape: AppShape.md,
        standsOff: true,
        child: InkWell(
          mouseCursor: clickableCursor,
          customBorder: AppShape.md,
          onTap: () => dialogs.openUrl(link),
          child: Padding(padding: const EdgeInsets.all(4), child: column),
        ),
      ),
    );
  }
}

/// Five taps on the logo open developer mode; ten in a row find the egg.
class _TapCounter extends StatefulWidget {
  final Widget child;
  final VoidCallback onEnterDeveloperMode;
  final VoidCallback onEasterEgg;

  /// The simple mode's way back to the full settings, for support.
  final VoidCallback? onLongPress;

  const _TapCounter({
    required this.child,
    required this.onEnterDeveloperMode,
    required this.onEasterEgg,
    this.onLongPress,
  });

  @override
  State<_TapCounter> createState() => _TapCounterState();
}

class _TapCounterState extends State<_TapCounter> {
  static const _developerTaps = 5;
  static const _easterEggTaps = 10;

  int _counter = 0;
  Timer? _timer;

  void _handleTap() {
    _counter++;
    _timer?.cancel();
    if (_counter == _developerTaps) {
      widget.onEnterDeveloperMode();
    }
    if (_counter >= _easterEggTaps) {
      widget.onEasterEgg();
      _resetCounter();
      return;
    }
    _timer = Timer(const Duration(seconds: 1), _resetCounter);
  }

  void _resetCounter() {
    _counter = 0;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _handleTap,
        onLongPress: widget.onLongPress,
        child: widget.child,
      ),
    );
  }
}
