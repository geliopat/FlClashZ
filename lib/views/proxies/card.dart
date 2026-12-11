import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/proxies/common.dart';
import 'package:fl_clash/views/chain_health.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/network_palette.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
    // Every composition of the redesigned cards reads its name on one line;
    // a name too long for its slot is ellipsized, and the tooltip is the one
    // place the full name can still be read.
    return _hoverTooltip(
      message: proxy.name,
      child: SizedBox(
        height: measure.textHeight(AppTextStyle.subheadline),
        child: EmojiText(
          proxy.name,
          maxLines: 1,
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
    final isNormal = type == ProxyCardType.normal;
    final isRow = type == ProxyCardType.row;
    // Only the normal composition offers a speed test, and it offers it in
    // the name row's corner until a measurement fills the card's metrics
    // column; compact and row never grow a speed.
    final showSpeed = isNormal &&
        (speedTestableProxy(proxy) ||
            ref
                .watch(
                  groupsProvider.select(
                    (groups) => groups.getGroup(proxy.name) != null,
                  ),
                ));
    final hasMeasuredSpeed = showSpeed &&
        ref.watch(
          speedTestProvider.select(
            (state) => state.results.containsKey(proxy.name),
          ),
        );
    final delayText = _DelayText(
      proxy: proxy,
      testUrl: testUrl,
      alignment: Alignment.centerRight,
    );
    final proxyNameText = _buildProxyNameText(context);
    final typeStyle = AppTextStyle.footnote
        .of(context)
        .copyWith(
          overflow: TextOverflow.ellipsis,
          color: context.colorScheme.onSurface.opacity80,
        );
    // The detail row: description on the left, delay on the right. The
    // compact composition keeps it; the normal card moves its delay into the
    // metrics column, and the row composition drops the row for a bare delay.
    final details = SizedBox(
      height: measure.textHeight(AppTextStyle.footnote),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Flexible(flex: 1, child: _ProxyDesc(proxy: proxy, style: typeStyle)),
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
            radius: isRow ? AppCorner.md : AppCorner.lg,
            enterActionsOnRight: true,
            key: key,
            onPressed: () => _handleSelect(ref),
            isSelected: inUse,
            outlinesSelection: true,
            // The selection shows through tint and outline on every
            // composition; no card carries a check mark any more.
            tintsSelection: true,
            child: LayoutBuilder(
              builder: (context, constraints) => Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: isRow
                    ? Row(
                        spacing: 8,
                        children: [
                          Expanded(child: proxyNameText),
                          delayText,
                        ],
                      )
                    : isNormal
                    ? Row(
                        spacing: 8,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  spacing: 4,
                                  children: [
                                    Expanded(child: proxyNameText),
                                    // Before the first measurement the name
                                    // row keeps the control that starts one;
                                    // once the metrics column carries the
                                    // values, it steps aside.
                                    if (showSpeed && !hasMeasuredSpeed)
                                      _SpeedTestAction(proxy: proxy),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                _ProxyDesc(proxy: proxy, style: typeStyle),
                              ],
                            ),
                          ),
                          // The right column: download, upload and delay on
                          // three rows, all reading one font size — the
                          // largest the card's own width carries.
                          _ProxyMetricsColumn(
                            proxy: proxy,
                            testUrl: testUrl,
                            metricSize: proxyMetricsFontSize(
                              constraints.maxWidth,
                            ),
                            maxWidth: constraints.maxWidth * .45,
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            spacing: 4,
                            children: [
                              Expanded(child: proxyNameText),
                            ],
                          ),
                          const SizedBox(height: 8),
                          details,
                        ],
                      ),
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
    this.textStyle,
    this.lineHeight,
  });

  final Proxy proxy;
  final String? testUrl;
  final Alignment alignment;

  /// The metrics column hands the delay its shared style and row height so
  /// all three metrics read alike; a bare card keeps the caption size.
  final TextStyle? textStyle;
  final double? lineHeight;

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
    final rowHeight =
        widget.lineHeight ?? measure.textHeight(AppTextStyle.caption2);
    final baseStyle =
        widget.textStyle ??
        AppTextStyle.caption2.of(context, emphasized: true);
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
          height: rowHeight,
          child: FadeBox(
            alignment: widget.alignment,
            child: phase != null || delay == null
                ? SizedBox(
                    height: rowHeight,
                    width: rowHeight,
                    child: _withFocusRing(context, switch (phase) {
                      DelayTestPhase.running => CommonCircleLoading(
                        size: rowHeight,
                      ),
                      DelayTestPhase.queued => GlyphIcon(
                        AppGlyphs.clock,
                        size: rowHeight,
                        color: context.colorScheme.onSurfaceVariant.opacity38,
                      ),
                      null => _hoverTooltip(
                        message: context.appLocalizations.delayTest,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _handleTestCurrentDelay,
                          child: GlyphIcon(
                            AppGlyphs.latency,
                            size: rowHeight,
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
                        style: baseStyle.copyWith(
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

/// The normal card's right column: download, upload and delay stacked on
/// three rows, all reading one font size — the largest the card's own width
/// carries. Before a measurement the speed rows hold an em dash, so the
/// column keeps its shape from the first frame to the last.
class _ProxyMetricsColumn extends ConsumerWidget {
  const _ProxyMetricsColumn({
    required this.proxy,
    required this.testUrl,
    required this.metricSize,
    required this.maxWidth,
  });

  final Proxy proxy;
  final String? testUrl;
  final double metricSize;
  final double maxWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.appLocalizations;
    final result = ref.watch(
      speedTestProvider.select((state) => state.results[proxy.name]),
    );
    final lineHeight = proxyMetricsLineHeight(metricSize);
    final style = AppTextStyle.custom(
      context,
      size: metricSize,
      leading: lineHeight,
      weight: FontWeight.w600,
    );
    String format(double? value) => value == null
        ? '—'
        : '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${l.forkSpeedMbps}';
    Widget metric(
      String arrow,
      String label,
      double? value,
      String error,
      NetworkTone tone,
    ) => SizedBox(
      height: lineHeight,
      child: _hoverTooltip(
        message: error.isEmpty
            ? label
            : '$label: ${l.forkSpeedFailed} ($error)',
        child: Text(
          '$arrow ${format(value)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(
            color: (value == null ? NetworkTone.inactive : tone).of(context),
          ),
        ),
      ),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          metric(
            '↓',
            l.download,
            result?.download,
            result?.downloadError ?? '',
            NetworkTone.download,
          ),
          metric(
            '↑',
            l.upload,
            result?.upload,
            result?.uploadError ?? '',
            NetworkTone.upload,
          ),
          _DelayText(
            proxy: proxy,
            testUrl: testUrl,
            alignment: Alignment.centerRight,
            textStyle: style,
            lineHeight: lineHeight,
          ),
        ],
      ),
    );
  }
}
