import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart' show routedOutbound;
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_new_shapes/material_new_shapes.dart';
import 'package:material_ui/material_ui.dart';

import 'card.dart';
import 'proxy_groups.dart';

const _flagSize = 52.0;

/// The status card of a `providermode` dashboard: the pick of the panel's
/// server group, or of the first group with one, with its flag, the exit
/// address while running and its delay. The whole card opens the picker;
/// the flag checks the location again and the delay region tests the pick.
class ServerLocationCard extends ConsumerStatefulWidget {
  const ServerLocationCard({super.key});

  @override
  ConsumerState<ServerLocationCard> createState() => _ServerLocationCardState();
}

class _ServerLocationCardState extends ConsumerState<ServerLocationCard>
    with ExitIpLookup<ServerLocationCard> {
  bool _testingDelay = false;

  Future<void> _testDelay(Proxy proxy, String? testUrl) async {
    if (_testingDelay ||
        ref.read(coreStatusProvider) != CoreStatus.connected ||
        ref.read(delayTestPhaseProvider(
          proxyName: proxy.name, testUrl: testUrl,
        )) != null) {
      return;
    }
    setState(() => _testingDelay = true);
    try {
      await ref.read(proxiesActionProvider.notifier)
          .proxyDelayTest(proxy, testUrl);
    } finally {
      if (mounted) setState(() => _testingDelay = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final colors = DashboardColors.of(context);
    final groups = ref.watch(currentGroupsStateProvider).value;
    final picked = groups.panelServerGroup(
      ref.watch(
        currentProfileProvider.select((state) => state?.headers.serverGroup),
      ),
    );
    final groupName = picked?.name;
    final selected = groupName == null
        ? null
        : ref.watch(selectedProxyNameProvider(groupName));
    final leaf = selected == null || selected.isEmpty
        ? null
        : ref.watch(realSelectedProxyStateProvider(selected));
    final serverName = selected ?? '';
    final testUrl = leaf?.testUrl ?? picked?.testUrl;
    final proxy = picked?.all.where((item) => item.name == serverName).firstOrNull;
    final phase = serverName.isEmpty ? null : ref.watch(
      delayTestPhaseProvider(proxyName: serverName, testUrl: testUrl),
    );
    final testing = _testingDelay || phase != null;
    final coreConnected = ref.watch(coreStatusProvider) == CoreStatus.connected;
    final canTest = proxy != null && !testing && coreConnected;
    final delay = serverName.isEmpty
        ? null
        : ref.watch(
            delayProvider(
              proxyName: serverName,
              testUrl: testUrl,
            ),
          );
    final isStart = ref.watch(isStartProvider);
    final entry = ref.watch(
      outboundIpProbeProvider.select((state) => state.entryOf(routedOutbound)),
    );
    final hidden = ref.watch(exitIpHiddenProvider);
    final looking = isStart && serverName.isNotEmpty;
    final shown = looking && !hidden;
    final ipInfo = shown ? entry.value : null;
    final checking = looking && entry.isLoading;
    final nameCode = picked == null || serverName.isEmpty
        ? null
        : serverFlagCode(picked, serverName, leaf);
    // The flag never hides with the address: the country comes from the
    // lookup whenever the row resolves, the text alone stays gated.
    final code = exitCountryCode(looking ? entry.value : null) ?? nameCode;
    final others = picked == null
        ? const <String>[]
        : ref
              .watch(groupFlagsProvider(picked.name))
              .where((other) => other != nameCode)
              .toList();
    final otherCount = others.isNotEmpty
        ? others.length
        : picked == null
        ? 0
        : (picked.all.length - 1).clamp(0, 999);
    final title = serverName.isEmpty
        ? appLocalizations.changeServer
        : serverName.withoutLeadingFlag;
    final ipStyle = DashboardText.label(context);
    final Widget? ip = !shown
        ? null
        : ipInfo != null
        ? Text(
            ipInfo.ip,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ipStyle,
          )
        : checking
        ? SkeletonText(width: 110, style: ipStyle)
        : null;
    return DashboardCard(
      semanticLabel: appLocalizations.changeServer,
      onTap: groups.isEmpty
          ? null
          : () => showProxiesSheet(context, groupName: groupName),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Row(
        spacing: 12,
        children: [
          _FlagBadge(
            code: code,
            count: otherCount,
            active: isStart,
            checking: checking,
            onRefresh: looking ? refreshExitIp : null,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  spacing: 6,
                  children: [
                    Flexible(
                      child: EmojiText(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            (hidden
                                    ? AppTextStyle.title3
                                    : AppTextStyle.headline)
                                .of(context, emphasized: true),
                      ),
                    ),
                    if (groups.isNotEmpty)
                      GlyphIcon(
                        AppGlyphs.listChecks,
                        size: 18,
                        color: colorScheme.onSurfaceVariant,
                      ),
                  ],
                ),
                if (ip != null) ...[const SizedBox(height: 2), ip],
              ],
            ),
          ),
          if (serverName.isNotEmpty)
            Tooltip(
              message: appLocalizations.delayTest,
              child: Semantics(
                button: true,
                enabled: canTest,
                child: FocusRing(
                  shape: AppShape.xs,
                  standsOff: true,
                  child: ButtonMaterialSurface(
                    color: DashboardColors.of(context).tone,
                    shape: AppShape.xs,
                    child: InkWell(
                      key: const ValueKey('server-location-delay'),
                      customBorder: AppShape.xs,
                      mouseCursor: canTest
                          ? clickableCursor
                          : SystemMouseCursors.basic,
                      // Keep this region independent of the surrounding card's
                      // picker even while a test is queued or the core is down.
                      onTap: () {
                        if (canTest) _testDelay(proxy, testUrl);
                      },
                      child: SizedBox(
                        width: 52,
                        height: 44,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (testing)
                              const SizedBox(
                                height: 20,
                                child: Center(
                                  child: CommonCircleLoading(size: 16),
                                ),
                              )
                            else
                              _SignalBars(delay: delay),
                            if (delay != null && delay > 0)
                              Text(
                                '$delay ms',
                                maxLines: 1,
                                style: DashboardText.figure(
                                  context,
                                  AppTextStyle.caption1,
                                  color:
                                      colorScheme.delayColor(delay) ??
                                      colors.thumb,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The server's flag in a circle and a count of the group's other
/// countries.
class _FlagBadge extends StatelessWidget {
  const _FlagBadge({
    required this.code,
    required this.count,
    required this.active,
    required this.checking,
    required this.onRefresh,
  });

  final String? code;
  final int count;
  final bool active;
  final bool checking;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final colors = DashboardColors.of(context);
    return SizedBox.square(
      dimension: _flagSize + 6,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(
            child: CountryBadge(
              countryCode: code,
              size: _flagSize,
              active: active,
              checking: checking,
              onRefresh: onRefresh,
            ),
          ),
          if (count > 0)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: ShapeDecoration(
                  color: colorScheme.primary,
                  shape: AppShape.full.copyWith(
                    side: BorderSide(color: colors.card, width: 1.5),
                  ),
                ),
                child: Text(
                  '+$count',
                  style: DashboardText.figure(
                    context,
                    AppTextStyle.caption2,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Four bars, as a phone shows its signal, lit by how low the delay is.
class _SignalBars extends StatelessWidget {
  const _SignalBars({required this.delay});

  static const _heights = [8.0, 12.0, 16.0, 20.0];

  final int? delay;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final dim = colorScheme.onSurfaceVariant.withValues(alpha: 0.25);
    final delay = this.delay;
    final level = switch (delay) {
      null || 0 => 0,
      < 0 => 0,
      < 150 => 4,
      < 300 => 3,
      < 600 => 2,
      _ => 1,
    };
    final lit = colorScheme.delayColor(delay) ?? dim;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 3,
      children: [
        for (final (index, height) in _heights.indexed)
          Container(
            width: 4,
            height: height,
            decoration: ShapeDecoration(
              color: index < level ? lit : dim,
              shape: AppShape.full,
            ),
          ),
      ],
    );
  }
}


/// Compact Windows group list. A load balancer has no fixed leaf: never
/// display a sampled exit IP or country as if it were a permanent selection.
class CompactServerGroupsCard extends ConsumerWidget {
  const CompactServerGroupsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(currentGroupsStateProvider).value;
    final hidden = ref.watch(exitIpHiddenProvider);
    final connected = ref.watch(coreStatusProvider) == CoreStatus.connected;
    final running = ref.watch(isStartProvider);
    final active = PageActivityScope.isActiveOf(context) &&
        TickerMode.valuesOf(context).enabled;
    return DashboardCard(
      semanticLabel: context.appLocalizations.proxyGroup,
      child: Column(mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardCardHeader(glyph: AppGlyphs.layers,
            title: context.appLocalizations.proxyGroup,
            trailing: [DashboardIconButton(glyph: AppGlyphs.listChecks,
              tooltip: context.appLocalizations.changeServer,
              onPressed: groups.isEmpty ? null : () => showProxiesSheet(context))]),
          // The other cards keep twelve between the header and the content;
          // the first panel carries three of them as its own margin.
          if (groups.isNotEmpty) const SizedBox(height: 9),
          if (groups.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(context.appLocalizations.proxyGroupsAfterStart)),
          for (final group in groups)
            _CompactGroupRow(key: ValueKey(group.name), group: group,
              showIp: active && !hidden && running && connected,
              probe: active && running && connected),
        ],
      ),
    );
  }
}

class _CompactGroupRow extends ConsumerWidget {
  const _CompactGroupRow({
    super.key,
    required this.group,
    required this.showIp,
    required this.probe,
  });
  final Group group;
  final bool showIp;
  final bool probe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Resolve from the group itself, so the visible label, delay key and
    // manual action use the same nested selection and health-check URL.
    final leaf = ref.watch(realSelectedProxyStateProvider(group.name));
    final name = leaf.proxyName;
    final terminal = ref.watch(groupsProvider.select((catalog) => catalog.getGroup(name)?.type));
    final connected = ref.watch(coreStatusProvider) == CoreStatus.connected;
    final balancer = terminal == GroupType.LoadBalance;
    final fixed = connected && name.isNotEmpty && terminal == null;
    final resolved = connected && (fixed || balancer);
    // The flag follows the exit address this row already resolves for its IP
    // line, with the precedence the sibling cards use: the looked-up country
    // first, the name's flag when the lookup has no answer. Both a fixed pick
    // and a load balancer get one: the balancer's probe key is its own name,
    // so the lookup answers with whichever member the balancer routes through
    // right now. The country paints whenever the row resolves and the probe
    // runs — a hidden address still gets its flag — while a stopped core never
    // paints a country out of a cached lookup. The probe read stays
    // unconditional to keep the subscription set stable across rebuilds; an
    // unwatched or empty target reads back an empty entry, and the name flag
    // then carries the row.
    final exitIp = ref.watch(
      outboundIpProbeProvider.select((s) => s.entryOf(name).value),
    );
    final flag = resolved
        ? (exitCountryCode(probe ? exitIp : null) ??
            serverFlagCode(group, name, leaf))
        : null;
    final delay = !resolved ? null : ref.watch(delayProvider(proxyName: group.name, testUrl: group.testUrl));
    final phase = !resolved ? null : ref.watch(delayTestPhaseProvider(proxyName: group.name, testUrl: group.testUrl));
    final canTest = resolved && phase == null;
    // The delay and the address ride in the very rows of the heading and
    // the node name, so both read-outs stay level with their text in both
    // directions and a row never grows when the IP appears: the row heights
    // come from the left text alone.
    final row = Row(
      spacing: 8,
      children: [
        Expanded(
          child: FocusRing(
            shape: AppShape.xs,
            child: ButtonMaterialSurface(
              color: DashboardColors.of(context).tone,
              shape: AppShape.xs,
              child: InkWell(
                key: ValueKey('compact-group-select-${group.name}'),
                mouseCursor: clickableCursor,
                customBorder: AppShape.xs,
                onTap: () => showProxiesSheet(context, groupName: group.name),
                child: Row(spacing: 8, crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                  CountryBadge(countryCode: flag, size: 24, active: true,
                    checking: false, onRefresh: null),
                  Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min, children: [
                      Row(spacing: 8, children: [
                        Expanded(child: EmojiText(group.name, maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.subheadline.of(context, emphasized: true))),
                        // No placeholder read-out: while the delay is
                        // unknown or being measured nothing stands there,
                        // except the spinner during the measurement.
                        if (phase != null || (delay != null && delay != 0))
                          Tooltip(message: context.appLocalizations.delayTest,
                            child: InkWell(
                              key: ValueKey('compact-group-delay-${group.name}'),
                              customBorder: AppShape.xs,
                              mouseCursor: canTest ? clickableCursor : null,
                              onTap: canTest ? () => ref.read(proxiesActionProvider.notifier)
                                .proxyDelayTest(Proxy(name: group.name, type: group.type.value), group.testUrl) : null,
                              child: Padding(
                                // No trailing inset: the delay's right edge
                                // lines up with the address under it, and no
                                // vertical inset: the text lines alone set the
                                // tile height, the way it always was.
                                padding: const EdgeInsetsDirectional.only(start: 4),
                                child: phase != null ? const CommonCircleLoading(size: 14)
                                  : Text(delay != null && delay < 0 ? '×' : '$delay ms',
                                      style: DashboardText.figure(context, AppTextStyle.caption1,
                                        color: context.colorScheme.delayColor(delay) ?? context.colorScheme.onSurfaceVariant)),
                              ),
                            )),
                      ]),
                      Row(spacing: 8, children: [
                        // No dash while the group has no resolved node yet:
                        // the line simply stays empty.
                        Expanded(child: EmojiText(resolved ? (balancer ? name : name.withoutLeadingFlag) : '',
                          maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: DashboardText.label(context))),
                        if (probe && resolved)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 120),
                            child: _CompactGroupIp(target: name, showIp: showIp),
                          ),
                      ]),
                    ])),
                  ]),
              ),
            ),
          ),
        ),
      ],
    );
    // The pane keeps the tile snug around the two text lines; the outer
    // padding is the gap between two panels, so the rows never touch.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      // The font's own ascent/descent sits the glyphs a touch low, so the
      // pane shifts a pixel of its air from the top to the bottom to keep
      // the visible gap even above and below the two text lines.
      child: DashboardItemPane(
        padding: const EdgeInsetsDirectional.only(
          start: 8, end: 8, top: 1, bottom: 3,
        ),
        child: row,
      ),
    );
  }
}

class _CompactGroupIp extends ConsumerStatefulWidget {
  const _CompactGroupIp({required this.target, required this.showIp});
  final String target;
  final bool showIp;
  @override
  ConsumerState<_CompactGroupIp> createState() => _CompactGroupIpState();
}

class _CompactGroupIpState extends ConsumerState<_CompactGroupIp> {
  late final OutboundIpProbe _probe = ref.read(outboundIpProbeProvider.notifier);
  String? _watched;

  void _sync() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The probe follows the page, not the hidden setting: the flag beside
      // the row needs the country even while the address text stays hidden.
      if (!mounted) return;
      final target = widget.target;
      if (_watched == target) return;
      if (_watched case final previous?) _probe.unwatch(previous);
      _watched = target;
      _probe.watch(target);
    });
  }

  @override
  void initState() { super.initState(); _sync(); }
  @override
  void didUpdateWidget(covariant _CompactGroupIp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.target != widget.target) _sync();
  }
  @override
  void dispose() {
    if (_watched case final previous?) _probe.unwatch(previous);
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final value = ref.watch(outboundIpProbeProvider.select((s) => s.entryOf(widget.target).value));
    return value == null || !widget.showIp
        ? const SizedBox.shrink()
        : Text(value.ip,
      maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end,
      style: DashboardText.label(context));
  }
}

/// The country of the first flag emoji on [name], the pick of [group]: in the
/// name itself, the panel's description of it, or the node it resolves to.
String? serverFlagCode(Group group, String name, SelectedProxyState? leaf) =>
    name.flagCountryCode ??
    group.all
        .firstWhereOrNull((proxy) => proxy.name == name)
        ?.serverDescription
        ?.flagCountryCode ??
    leaf?.proxyName.flagCountryCode;

/// The country of the exit address [info] names, for the flag beside it.
String? exitCountryCode(IpInfo? info) {
  final code = info?.countryCode.trim().toUpperCase();
  return code == null || code.isEmpty ? null : code;
}

/// Looks the exit address up while the page is live. The address text stays
/// gated by the hidden setting wherever it paints, but the flag needs the
/// country even then, so the probe follows page activity alone.
mixin ExitIpLookup<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  late final OutboundIpProbe _exitProbe;
  var _following = false;
  var _pageActive = false;

  @override
  void initState() {
    super.initState();
    _exitProbe = ref.read(outboundIpProbeProvider.notifier);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pageActive = PageActivityScope.isActiveOf(context) &&
        TickerMode.valuesOf(context).enabled;
    _follow(_pageActive);
  }

  @override
  void dispose() {
    _follow(false);
    super.dispose();
  }

  void _follow(bool wanted) {
    if (wanted == _following) {
      return;
    }
    _following = wanted;
    if (wanted) {
      _exitProbe.watch(routedOutbound);
    } else {
      _exitProbe.unwatch(routedOutbound);
    }
  }

  void refreshExitIp() {
    if (_following) {
      _exitProbe.refresh(const [routedOutbound]);
    }
  }
}

const _spinPeriod = Duration(milliseconds: 1500);

const _badgeMorphDuration = Duration(milliseconds: 350);

final _badgeMorph = Morph(MaterialShapes.circle, MaterialShapes.clover4Leaf);

Path _badgePath(double progress) => _badgeMorph.toPath(
  progress: progress,
  rotationPivotX: 0.5,
  rotationPivotY: 0.5,
);

/// The exit's country on a circle that checks the exit again when tapped and
/// grows into a turning clover while it is being checked: a turning circle
/// would show nothing. Without [onRefresh] it is a plain flag.
class CountryBadge extends StatefulWidget {
  const CountryBadge({
    super.key,
    required this.countryCode,
    required this.size,
    required this.active,
    required this.checking,
    required this.onRefresh,
  });

  final String? countryCode;
  final double size;
  final bool active;
  final bool checking;
  final VoidCallback? onRefresh;

  @override
  State<CountryBadge> createState() => _CountryBadgeState();
}

class _CountryBadgeState extends State<CountryBadge>
    with TickerProviderStateMixin {
  late final AnimationController _turns = AnimationController(
    vsync: this,
    duration: _spinPeriod,
  );
  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: _badgeMorphDuration,
  );
  late final Animation<double> _shape = CurvedAnimation(
    parent: _morph,
    curve: Curves.easeInOutCubic,
  );
  var _hovered = false;
  var _focused = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _spin();
  }

  @override
  void didUpdateWidget(CountryBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.checking != widget.checking) {
      _spin();
    }
  }

  @override
  void dispose() {
    _turns.dispose();
    _morph.dispose();
    super.dispose();
  }

  void _spin() {
    if (context.disableAnimations) {
      _turns.value = 0;
      _morph.value = widget.checking ? 1 : 0;
    } else if (widget.checking) {
      _morph.forward();
      _turns.repeat();
    } else {
      // A clover looks the same every quarter turn, so it stops on the next
      // and only then rounds off again.
      final rest = (_turns.value * 4).ceil() / 4;
      _turns
          .animateTo(rest, duration: _spinPeriod * (rest - _turns.value))
          .whenComplete(() {
            if (mounted && !widget.checking) {
              _morph.reverse();
            }
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final foreground = widget.active
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant;
    final onRefresh = widget.onRefresh;
    final enabled = onRefresh != null && !widget.checking;
    final size = widget.size;
    final code = widget.countryCode;
    final tooltip = context.appLocalizations.retry;
    final color = Color.alphaBlend(
      foreground.withValues(alpha: enabled && _hovered ? 0.08 : 0),
      DashboardColors.of(context).tone2,
    );
    final Widget? flag = CountryFlag.has(code)
        ? CountryFlag(countryCode: code!)
        : null;
    final codeStyle = AppTextStyle.footnote
        .of(context, emphasized: true)
        .copyWith(
          color: readableForeground(foreground, color),
          letterSpacing: 0.04 * AppTextStyle.footnote.size,
        );
    final badge = AnimatedBuilder(
      animation: Listenable.merge([_turns, _shape]),
      builder: (_, child) => ShapeBadge.path(
        path: _badgePath(_shape.value),
        color: color,
        size: size,
        rotation: _turns.value * 2 * math.pi,
        ring: _focused ? focusRingSide(colorScheme) : null,
        background: flag,
        child: child,
      ),
      child: flag != null
          ? null
          : code == null || code.isEmpty
          ? GlyphIcon(AppGlyphs.globe, size: size * 0.42, color: readableForeground(foreground, color))
          : Text(code.toUpperCase(), maxLines: 1, style: codeStyle),
    );
    if (onRefresh == null) {
      return badge;
    }
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        child: InkResponse(
          mouseCursor: clickableCursor,
          onTap: enabled ? onRefresh : null,
          onHover: (value) => setState(() => _hovered = value),
          onFocusChange: (value) => setState(() => _focused = value),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          child: ElasticPress(enabled: enabled, child: badge),
        ),
      ),
    );
  }
}
