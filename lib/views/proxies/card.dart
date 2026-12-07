import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/chain_health.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/network_palette.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'common.dart';

void selectGroupProxy(
  WidgetRef ref, {
  required String groupName,
  required GroupType groupType,
  required String proxyName,
}) {
  final isComputedSelected = groupType.isComputedSelected;
  if (isComputedSelected || groupType == GroupType.Selector) {
    final currentProxyName = ref.read(proxyNameProvider(groupName));
    final nextProxyName = switch (isComputedSelected) {
      true => currentProxyName == proxyName ? '' : proxyName,
      false => proxyName,
    };
    ref
        .read(proxiesActionProvider.notifier)
        .changeProxyDebounce(groupName, nextProxyName);
    return;
  }
  dialogs.showNotifier(
    currentAppLocalizations.notSelectedTip,
    level: MessageLevel.warning,
  );
}

/// Built-ins and groups have no definition, and a custom profile's own proxies
/// are the local proxies already.
bool _isAddableToLocal(Proxy proxy, {required bool isCustomProfile}) {
  return (proxy.providerName != null || !isCustomProfile) &&
      !reservedCustomProxyNames.contains(proxy.name) &&
      GroupTypeExtension.getGroupType(proxy.type) == null;
}

/// A tooltip that reveals itself on hover only. The default RawTooltip trigger
/// mode is long-press, and its gesture recognizer wins the arena against the
/// card's touch long-press context menu, swallowing the menu gesture whole.
/// Hover is the desktop way to read a tooltip; manual mode leaves the touch
/// long-press free for the menu instead.
Widget _hoverTooltip({required String message, required Widget child}) {
  return Tooltip(
    message: message,
    triggerMode: TooltipTriggerMode.manual,
    child: child,
  );
}

class ProxyCard extends ConsumerWidget {
  final String groupName;
  final Proxy proxy;
  final GroupType groupType;
  final ProxyCardType type;
  final String? testUrl;

  const ProxyCard({
    super.key,
    required this.groupName,
    required this.testUrl,
    required this.proxy,
    required this.groupType,
    required this.type,
  });

  Measure get measure => globalState.measure;

  Widget _buildProxyNameText(BuildContext context) {
    final singleLine = type == ProxyCardType.compact ||
        type == ProxyCardType.oneline ||
        (system.isWindows && type == ProxyCardType.standard);
    // A name too long for its slot is ellipsized, and the tooltip is the one
    // place the full name can still be read.
    return _hoverTooltip(
      message: proxy.name,
      child: SizedBox(
        height: measure.textHeight(AppTextStyle.subheadline) *
            (singleLine ? 1 : 2),
        child: EmojiText(
          proxy.name,
          maxLines: singleLine ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.subheadline.of(context),
        ),
      ),
    );
  }

  void _handleSelect(WidgetRef ref) {
    selectGroupProxy(
      ref,
      groupName: groupName,
      groupType: groupType,
      proxyName: proxy.name,
    );
  }

  void _handleAddToLocalProxies(WidgetRef ref) {
    final proxiesAction = ref.read(proxiesActionProvider.notifier);
    globalState.safeRun(() => proxiesAction.addToLocalProxies(proxy.name));
  }

  List<CommonPopupMenuItem> _menuItems(
    BuildContext context,
    WidgetRef ref, {
    required bool inUse,
    required bool pinned,
    required bool addable,
  }) {
    final appLocalizations = context.appLocalizations;
    final isSpeedGroup = ref.watch(
      groupsProvider.select((groups) => groups.getGroup(proxy.name) != null),
    );
    final speedReady = system.isWindows && !ref.watch(speedTestProvider.select((state) => state.busy)) && ref.watch(coreStatusProvider) == CoreStatus.connected;
    return [
      if (groupType == GroupType.Selector)
        CommonPopupMenuItem(
          glyph: AppGlyphs.checkCircle,
          label: appLocalizations.select,
          checked: inUse,
          onPressed: () => _handleSelect(ref),
        )
      else if (groupType.isComputedSelected)
        CommonPopupMenuItem(
          glyph: AppGlyphs.pin,
          label: appLocalizations.preferred,
          checked: pinned,
          onPressed: () => _handleSelect(ref),
        ),
      if (system.isWindows && (speedTestableProxy(proxy) || isSpeedGroup))
        CommonPopupMenuItem(
          glyph: AppGlyphs.speed,
          label: appLocalizations.forkSpeedTest,
          onPressed: speedReady ? () => ref.read(speedTestProvider.notifier).testProxy(proxy) : null,
        ),
      if (system.isWindows && isSpeedGroup)
        CommonPopupMenuItem(
          glyph: AppGlyphs.speed,
          label: Localizations.localeOf(context).languageCode == 'ru' ? 'Проверить серверы группы' : 'Test group members',
          onPressed: speedReady ? () => ref.read(speedTestProvider.notifier).testGroupMembers(proxy.name) : null,
        ),
      if (system.isWindows && (isSpeedGroup || speedTestableProxy(proxy)))
        CommonPopupMenuItem(
          glyph: AppGlyphs.latency,
          label: Localizations.localeOf(context).languageCode == 'ru'
              ? 'Проверка каскада' : 'Chain Health',
          onPressed: () => BaseNavigator.push<void>(
            context,
            ChainHealthView(
              groupName: isSpeedGroup ? proxy.name : null,
              ownerName: !isSpeedGroup ? proxy.name : null,
            ),
          ),
        ),
      if (addable)
        CommonPopupMenuItem(
          glyph: AppGlyphs.listAdd,
          label: appLocalizations.addToLocalProxies,
          onPressed: () => _handleAddToLocalProxies(ref),
        ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final measure = globalState.measure;
    final isLoose = type == ProxyCardType.loose;
    final isOneline = type == ProxyCardType.oneline;
    final windowsStandard = system.isWindows && type == ProxyCardType.standard;
    final showSpeed = showProxySpeedMetrics(
      ref.watch(proxiesStyleSettingProvider.select((state) => state.layout)),
      isWindows: system.isWindows,
    ) && (speedTestableProxy(proxy) || ref.watch(groupsProvider.select((groups) => groups.getGroup(proxy.name) != null)));
    // The Windows standard card and the loose card carry the speed in the
    // name row's corner; the other cards keep it on a row of its own below.
    final speedOnNameRow = windowsStandard || isLoose;
    final hasMeasuredSpeed = speedOnNameRow && showSpeed &&
        ref.watch(speedTestProvider.select(
          (state) => state.results.containsKey(proxy.name),
        ));
    final delayText = _DelayText(
      proxy: proxy,
      testUrl: testUrl,
      alignment: isLoose ? Alignment.centerLeft : Alignment.centerRight,
    );
    final proxyNameText = _buildProxyNameText(context);
    final typeStyle = AppTextStyle.footnote
        .of(context)
        .copyWith(
          overflow: TextOverflow.ellipsis,
          color: context.colorScheme.onSurface.opacity80,
        );
    final details = isLoose
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: measure.textHeight(AppTextStyle.footnote),
                child: _ProxyDesc(proxy: proxy, style: typeStyle),
              ),
              const SizedBox(height: 6),
              delayText,
            ],
          )
        : SizedBox(
            height: measure.textHeight(AppTextStyle.footnote),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  flex: 1,
                  child: _ProxyDesc(proxy: proxy, style: typeStyle),
                ),
                delayText,
              ],
            ),
          );
    return Consumer(
      builder: (context, ref, _) {
        final inUse = ref.watch(
          selectedProxyNameProvider(
            groupName,
          ).select((name) => name == proxy.name),
        );
        final pinned =
            groupType.isComputedSelected &&
            ref.watch(
              proxyNameProvider(groupName).select((name) => name == proxy.name),
            );
        final isCustomProfile = ref.watch(
          currentProfileProvider.select(
            (profile) => profile?.type == ProfileType.custom,
          ),
        );
        final badge = pinned
            ? SelectionBadge.preferred(inUse: inUse)
            : inUse && !windowsStandard
            ? const SelectionBadge()
            : null;
        return ContextMenuRegion(
          menuItems: _menuItems(
            context,
            ref,
            inUse: inUse,
            pinned: pinned,
            addable: _isAddableToLocal(proxy, isCustomProfile: isCustomProfile),
          ),
          child: CommonCard(
            // A one-line card is about 40 tall, where `lg` would round it into a pill.
            radius: isOneline ? AppCorner.md : AppCorner.lg,
            enterActionsOnRight: true,
            key: key,
            onPressed: () => _handleSelect(ref),
            isSelected: inUse,
            outlinesSelection: true,
            tintsSelection: windowsStandard,
            child: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: windowsStandard
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          spacing: 4,
                          children: [
                            Expanded(flex: 3, child: proxyNameText),
                            if (showSpeed)
                              hasMeasuredSpeed
                                  ? Flexible(
                                    flex: 2,
                                    child: _ProxySpeedText(
                                      proxyName: proxy.name,
                                      measuredOnly: true,
                                    ),
                                  )
                                  // Before the first measurement the same
                                  // corner holds the control that starts one,
                                  // so the row says what it can do instead of
                                  // leaving the corner empty.
                                  : _SpeedTestAction(proxy: proxy),
                            ?badge,
                          ],
                        ),
                        const SizedBox(height: 8),
                        details,
                      ],
                    )
                  : isOneline
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                      spacing: 8,
                      children: [
                        Expanded(child: proxyNameText),
                        delayText,
                        ?badge,
                      ],
                        ),
                        if (showSpeed) ...[
                          const SizedBox(height: 4),
                          _ProxySpeedText(proxyName: proxy.name),
                        ],
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Expanded(
                              // The loose card splits its name row with the
                              // speed corner like the Windows standard card
                              // does; the other cards leave the name the whole
                              // row.
                              flex: isLoose && showSpeed ? 3 : 1,
                              child: proxyNameText,
                            ),
                            if (isLoose && showSpeed)
                              hasMeasuredSpeed
                                  ? Flexible(
                                      flex: 2,
                                      child: _ProxySpeedText(
                                        proxyName: proxy.name,
                                        measuredOnly: true,
                                      ),
                                    )
                                  // Before the first measurement the same
                                  // corner holds the control that starts one,
                                  // exactly like the standard card's.
                                  : _SpeedTestAction(proxy: proxy),
                            ?badge,
                          ],
                        ),
                        const SizedBox(height: 8),
                        details,
                        if (showSpeed && !isLoose) ...[
                          const SizedBox(height: 6),
                          _ProxySpeedText(proxyName: proxy.name),
                        ],
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// The control that starts a throughput test for one proxy, drawn where the
/// measured speed goes once there is one.
class _SpeedTestAction extends ConsumerWidget {
  const _SpeedTestAction({required this.proxy});

  final Proxy proxy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = globalState.measure.textHeight(AppTextStyle.caption2);
    final pending = ref.watch(
      speedTestProvider.select((state) => state.pending.contains(proxy.name)),
    );
    final running = pending &&
        ref.watch(speedTestProvider.select((state) => state.running == proxy.name));
    final ready =
        !ref.watch(speedTestProvider.select((state) => state.busy)) &&
        ref.watch(coreStatusProvider) == CoreStatus.connected;
    return _hoverTooltip(
      message: context.appLocalizations.forkSpeedTest,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ready && !pending
            ? () => ref.read(speedTestProvider.notifier).testProxy(proxy)
            : null,
        child: running
            ? CommonCircleLoading(size: size)
            : GlyphIcon(
                AppGlyphs.speed,
                size: size,
                color: context.colorScheme.onSurfaceVariant.opacity38,
              ),
      ),
    );
  }
}

class _ProxyDesc extends ConsumerWidget {
  const _ProxyDesc({required this.proxy, required this.style});

  final Proxy proxy;
  final TextStyle style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isGroup = GroupType.values.any((type) => type.name == proxy.type);
    final nodeName = isGroup
        ? ref.watch(
            realSelectedProxyStateProvider(
              proxy.name,
            ).select((state) => state.proxyName),
          )
        : proxy.name;
    final description = _describe(nodeName, isGroup: isGroup);
    // The description is ellipsized like the name, so it gets the same
    // escape hatch: a tooltip carrying the full text.
    final text = EmojiText(
      description,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    return description.isEmpty ? text : _hoverTooltip(message: description, child: text);
  }

  // A nested group reads as the host it resolves to, not its bare type, unless
  // its `groupDescription` speaks for it, which then hides the host.
  String _describe(String nodeName, {required bool isGroup}) {
    if (!isGroup) {
      return proxy.description;
    }
    return proxy.serverDescription ??
        (nodeName == proxy.name ? proxy.type : nodeName);
  }
}

class _DelayText extends ConsumerStatefulWidget {
  const _DelayText({
    required this.proxy,
    required this.testUrl,
    required this.alignment,
  });

  final Proxy proxy;
  final String? testUrl;
  final Alignment alignment;

  @override
  ConsumerState<_DelayText> createState() => _DelayTextState();
}

class _DelayTextState extends ConsumerState<_DelayText> {
  final FocusNode _focusNode = SkipTraversalFocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    final isFocused = _focusNode.hasPrimaryFocus;
    if (isFocused == _isFocused) {
      return;
    }
    setState(() {
      _isFocused = isFocused;
    });
  }

  void _handleTestCurrentDelay() {
    ref
        .read(proxiesActionProvider.notifier)
        .proxyDelayTest(widget.proxy, widget.testUrl);
  }

  Widget _withFocusRing(BuildContext context, Widget child) {
    if (!_isFocused) {
      return child;
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: -2,
          right: -3,
          bottom: -2,
          left: -3,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: AppShape.xs.copyWith(
                  side: focusRingSide(context.colorScheme),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final measure = globalState.measure;
    final delay = ref.watch(
      delayProvider(proxyName: widget.proxy.name, testUrl: widget.testUrl),
    );
    final phase = ref.watch(
      delayTestPhaseProvider(
        proxyName: widget.proxy.name,
        testUrl: widget.testUrl,
      ),
    );
    return Actions(
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            _handleTestCurrentDelay();
            return null;
          },
        ),
      },
      child: Focus(
        focusNode: _focusNode,
        child: SizedBox(
          height: measure.textHeight(AppTextStyle.caption2),
          child: FadeBox(
            alignment: widget.alignment,
            child: phase != null || delay == null
                ? SizedBox(
                    height: measure.textHeight(AppTextStyle.caption2),
                    width: measure.textHeight(AppTextStyle.caption2),
                    child: _withFocusRing(context, switch (phase) {
                      DelayTestPhase.running => CommonCircleLoading(
                        size: measure.textHeight(AppTextStyle.caption2),
                      ),
                      DelayTestPhase.queued => GlyphIcon(
                        AppGlyphs.clock,
                        size: measure.textHeight(AppTextStyle.caption2),
                        color: context.colorScheme.onSurfaceVariant.opacity38,
                      ),
                      null => _hoverTooltip(
                        message: context.appLocalizations.delayTest,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _handleTestCurrentDelay,
                          child: GlyphIcon(
                            AppGlyphs.latency,
                            size: measure.textHeight(AppTextStyle.caption2),
                          ),
                        ),
                      ),
                    }),
                  )
                : GestureDetector(
                    onTap: _handleTestCurrentDelay,
                    child: _withFocusRing(
                      context,
                      Text(
                        delay > 0
                            ? '$delay ms'
                            : delayFailureText(delay, context.appLocalizations),
                        maxLines: 1,
                        style: AppTextStyle.caption2
                            .of(context, emphasized: true)
                            .copyWith(
                              overflow: TextOverflow.ellipsis,
                              color: context.colorScheme.delayColor(delay),
                            ),
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _ProxySpeedText extends ConsumerWidget {
  const _ProxySpeedText({
    required this.proxyName,
    this.measuredOnly = false,
  });
  final String proxyName;
  final bool measuredOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(speedTestProvider.select((state) => state.results[proxyName]));
    if (measuredOnly && result == null) return const SizedBox.shrink();
    final pending = !measuredOnly &&
        ref.watch(speedTestProvider.select((state) => state.pending.contains(proxyName)));
    final running = pending &&
        ref.watch(speedTestProvider.select((state) => state.running == proxyName));
    final l = context.appLocalizations;
    final style = AppTextStyle.caption2.of(context).copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    String format(double? value) => value == null ? '—'
        : '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${l.forkSpeedMbps}';
    Widget metric(String arrow, String label, double? value, String error,
        NetworkTone tone) =>
        Expanded(
          child: _hoverTooltip(
            message: error.isEmpty ? label : '$label: ${l.forkSpeedFailed} ($error)',
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  '$arrow ${format(value)}',
                  style: measuredOnly
                      ? style.copyWith(color: (value == null
                            ? NetworkTone.inactive : tone).of(context))
                      : style,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        );
    return SizedBox(
      height: globalState.measure.textHeight(AppTextStyle.caption2) + 2,
      child: pending
          ? Row(children: [
              if (running) const CommonCircleLoading(size: 12)
              else const GlyphIcon(AppGlyphs.clock, size: 12),
              const SizedBox(width: 6),
              Expanded(child: Text(l.forkSpeedTest, style: style,
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
            ])
          : Row(spacing: 6, children: [
              metric('↓', l.download, result?.download, result?.downloadError ?? '', NetworkTone.download),
              metric('↑', l.upload, result?.upload, result?.uploadError ?? '', NetworkTone.upload),
            ]),
    );
  }
}
