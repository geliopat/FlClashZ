import 'dart:math';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/views/chain_health.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'card.dart';
import 'common.dart';

const _headerInset = 10.0;
const _headerButtonInset = 4.0;
const _groupInset = 16.0;
const _liftDistance = 16.0;
const _groupMinWidth = 360.0;

/// The last row's growth offsets the card cover's lift against the grid's
/// bottom padding, so it follows the layout's spacing; the medium spacings
/// already cover the lift, so the growth never goes negative.
double lastRowGrowth(double spacing) => max(0.0, _headerInset - spacing);

/// The row's bottom padding completes the growth back to the side inset, so
/// the last row sits as far from the bottom of the group card as from its
/// sides whatever the layout's spacing is.
double lastRowBottom(double spacing) => _headerInset - lastRowGrowth(spacing);

class ProxiesListView extends ConsumerStatefulWidget {
  const ProxiesListView({super.key, this.picker = false});

  /// The picker sheet reads as one column of group cards regardless of the
  /// window width: the page's multi-column packing squeezes the sheet into
  /// the sliver the owner saw and refused.
  final bool picker;

  @override
  ConsumerState<ProxiesListView> createState() => _ProxiesListViewState();
}

class _ProxiesListViewState extends ConsumerState<ProxiesListView> {
  late final ScrollController _controller;
  int _columns = 1;
  int _groupColumns = 1;
  double _gap = 0;
  double _cardWidth = proxyCardColumnWidth;

  @override
  void initState() {
    super.initState();
    _controller = sheetScrollController(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleChange(String groupName) {
    _autoScrollToGroup(groupName);
    final tempUnfoldSet = Set<String>.from(ref.read(unfoldSetProvider));
    if (!tempUnfoldSet.remove(groupName)) {
      tempUnfoldSet.add(groupName);
    }
    ref
        .read(proxiesActionProvider.notifier)
        .updateCurrentUnfoldSet(tempUnfoldSet);
  }

  GroupOffsets _getGroupOffsets() {
    final state = ref.read(proxiesListStateProvider);
    final offsets = <double>[];
    final rowExtent = getRowExtent(state.proxyCardType, cardWidth: _cardWidth);
    final growth = lastRowGrowth(proxiesGridSpacing);
    final columnOffsets = List.filled(_groupColumns, 0.0);
    for (final (index, group) in state.groups.indexed) {
      final column = index % _groupColumns;
      offsets.add(columnOffsets[column]);
      columnOffsets[column] += listHeaderHeight + _gap;
      if (state.currentUnfoldSet.contains(group.name)) {
        final rowCount = (group.all.length + _columns - 1) ~/ _columns;
        columnOffsets[column] += _rowsExtent(rowCount, rowExtent, growth);
      }
    }
    return GroupOffsets(state.groups, offsets);
  }

  double _getGroupOffset(String groupName) {
    if (!_controller.hasClients || _controller.position.maxScrollExtent == 0) {
      return 0;
    }
    return _getGroupOffsets().offsetOf(groupName);
  }

  void _scrollToMakeVisibleWithPadding({
    required double containerHeight,
    required double pixels,
    required double start,
    required double end,
    double padding = 24,
  }) {
    final visibleStart = pixels;
    final visibleEnd = pixels + containerHeight;

    final isElementVisible = start >= visibleStart && end <= visibleEnd;
    if (isElementVisible) {
      return;
    }

    double targetScrollOffset;

    if (end <= visibleStart) {
      targetScrollOffset = start;
    } else if (start >= visibleEnd) {
      targetScrollOffset = end - containerHeight + padding;
    } else {
      final visibleTopPart = end - visibleStart;
      final visibleBottomPart = visibleEnd - start;
      if (visibleTopPart.abs() >= visibleBottomPart.abs()) {
        targetScrollOffset = end - containerHeight + padding;
      } else {
        targetScrollOffset = start;
      }
    }

    targetScrollOffset = targetScrollOffset.clamp(
      _controller.position.minScrollExtent,
      _controller.position.maxScrollExtent,
    );

    _controller.jumpTo(targetScrollOffset);
  }

  void _autoScrollToGroup(String groupName) {
    final pixels = _controller.position.pixels;
    final offset = _getGroupOffset(groupName);
    _scrollToMakeVisibleWithPadding(
      containerHeight: max(
        _controller.position.viewportDimension - context.contentTopPadding,
        0,
      ),
      pixels: pixels,
      start: offset,
      end: offset + listHeaderHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return Consumer(
      builder: (_, ref, _) {
        final groups = ref.watch(
          proxiesListStateProvider.select((state) => state.groups),
        );
        final cardType = ref.watch(
          proxiesListStateProvider.select((state) => state.proxyCardType),
        );
        ref.watch(themeSettingProvider.select((state) => state.textScale));
        final viewMode = ref.watch(viewModeProvider);
        final cardColumns = ref.watch(
          proxiesStyleSettingProvider.select((state) => state.cardColumns),
        );
        final groupColumns = ref.watch(
          proxiesStyleSettingProvider.select((state) => state.groupColumns),
        );
        final isSearching = ref.watch(
          queryProvider(
            QueryTag.proxies,
          ).select((query) => SearchQuery(query).isNotEmpty),
        );
        return NullStatusSwitcher(
          isEmpty: groups.isEmpty,
          isSearching: isSearching,
          nullStatus: NullStatus(
            illustration: NullStatusIllustration.proxies,
            label: appLocalizations.nullTip(appLocalizations.proxies),
          ),
          child: WidthBuilder(
            builder: (_, maxWidth) {
              const gap = proxiesGridSpacing;
              final width = max(maxWidth - _groupInset * 2, 0.0);
              // The sheet always reads as one column of group cards; the
              // page keeps the packed columns the settings carry.
              final packed = widget.picker
                  ? 1
                  : getProxiesGroupColumns(
                      viewWidth: maxWidth,
                      cardColumns: cardColumns,
                      groupColumns: groupColumns,
                      isMobile: viewMode == ViewMode.mobile,
                      spacing: gap,
                      groupInset: _groupInset,
                      cardInset: _headerInset,
                      minGroupWidth: _groupMinWidth,
                    );
              final groupWidth = (width - gap * (packed - 1)) / packed;
              final double cardArea = max(groupWidth - _headerInset * 2, 0);
              final columns = getProxiesColumns(cardArea, cardColumns);
              // The width one card takes at this column count: the rows and
              // the grid derive their extent from it, and the card derives
              // its metrics font size from its own layout width — the same
              // number.
              final cardWidth =
                  max(cardArea - gap * (columns - 1), 0.0) / columns;
              _columns = columns;
              _groupColumns = packed;
              _gap = gap;
              _cardWidth = cardWidth;
              Widget buildGroup(Group group) => _GroupSliver(
                key: _GroupSliverKey(group.name),
                group: group,
                columns: columns,
                cardWidth: cardWidth,
                cardType: cardType,
                gap: gap,
                onChange: _handleChange,
              );
              return CommonScrollBar(
                controller: _controller,
                thumbVisibility: true,
                child: CustomScrollView(
                  key: proxiesListStoreKey,
                  controller: _controller,
                  slivers: [
                    PinnedHeaderSliver(
                      child: SizedBox(height: context.contentTopPadding),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _groupInset,
                      ),
                      sliver: packed == 1
                          ? SliverMainAxisGroup(
                              slivers: groups.map(buildGroup).toList(),
                            )
                          : SliverCrossAxisGroup(
                              slivers: [
                                for (
                                  var column = 0;
                                  column < packed;
                                  column++
                                ) ...[
                                  if (column > 0)
                                    const SliverConstrainedCrossAxis(
                                      maxExtent: gap,
                                      sliver: SliverToBoxAdapter(),
                                    ),
                                  SliverCrossAxisExpanded(
                                    flex: 1,
                                    sliver: SliverMainAxisGroup(
                                      slivers: [
                                        for (
                                          var index = column;
                                          index < groups.length;
                                          index += packed
                                        )
                                          buildGroup(groups[index]),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                    ),
                    SliverToBoxAdapter(
                      child: SizedBox(height: 16 + context.bottomInset),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

double _rowsExtent(int rowCount, double rowExtent, double growth) =>
    rowCount == 0 ? 0 : rowCount * rowExtent + growth;

class _GroupSliverKey extends ValueKey<String> {
  const _GroupSliverKey(super.value);
}

/// Watches only its own group's fold state, so folding one group leaves the
/// cards of every other group untouched, and keeps its rows sliver while the
/// inputs that shape it are equal.
class _GroupSliver extends ConsumerStatefulWidget {
  const _GroupSliver({
    super.key,
    required this.group,
    required this.columns,
    required this.cardWidth,
    required this.cardType,
    required this.gap,
    required this.onChange,
  });

  final Group group;
  final int columns;
  final double cardWidth;
  final ProxyCardType cardType;
  final double gap;
  final void Function(String groupName) onChange;

  @override
  ConsumerState<_GroupSliver> createState() => _GroupSliverState();
}

class _GroupSliverState extends ConsumerState<_GroupSliver>
    with SingleTickerProviderStateMixin {
  Widget? _rows;
  double _rowExtent = 0;
  late final _controller = AnimationController(
    vsync: this,
    value: ref.read(unfoldSetProvider).contains(widget.group.name) ? 1 : 0,
  );
  late final _unfold = UnfoldEntryTransition.curveOf(_controller);

  /// The grid spacing this group's card grid shares with every other grid.
  double get _spacing => proxiesGridSpacing;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((_) => setState(() {}));
    ref.listenManual(
      unfoldSetProvider.select((state) => state.contains(widget.group.name)),
      (_, isExpand) => _handleUnfold(isExpand),
    );
  }

  @override
  void dispose() {
    _unfold.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleUnfold(bool isExpand) {
    _controller.duration = context.motionDuration(
      UnfoldEntryTransition.duration,
    );
    isExpand ? _controller.forward() : _controller.reverse();
  }

  @override
  void didUpdateWidget(_GroupSliver oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.group != oldWidget.group ||
        widget.columns != oldWidget.columns ||
        widget.cardWidth != oldWidget.cardWidth ||
        widget.cardType != oldWidget.cardType) {
      _rows = null;
    }
  }

  // A delay sort reorders the cards, and a card keyed by its proxy keeps its
  // focus and state instead of handing them to whichever lands in its place.
  // mihomo lets a group list a proxy twice, so a key counts the name's repeats.
  List<(Proxy, ValueKey<(String, int)>)> _keyedProxies({int? limit}) {
    final seen = <String, int>{};
    final proxies = limit == null
        ? widget.group.all
        : widget.group.all.take(limit);
    return [
      for (final proxy in proxies)
        (
          proxy,
          ValueKey((
            proxy.name,
            seen.update(proxy.name, (count) => count + 1, ifAbsent: () => 0),
          )),
        ),
    ];
  }

  Widget _buildCard(Proxy proxy, Key? key) {
    final group = widget.group;
    return ProxyCard(
      testUrl: group.testUrl,
      type: widget.cardType,
      groupType: group.type,
      key: key,
      proxy: proxy,
      groupName: group.name,
    );
  }

  Widget _buildRow(
    BuildContext context,
    List<(Proxy, ValueKey<(String, int)>)> proxies,
  ) {
    final cardType = widget.cardType;
    final children = proxies
        .map<Widget>(
          (keyed) => Flexible(
            child: SizedBox(
              height: getItemHeight(cardType, cardWidth: widget.cardWidth),
              child: _buildCard(keyed.$1, keyed.$2),
            ),
          ),
        )
        .fill(widget.columns, filler: (_) => const Flexible(child: SizedBox()))
        .separated(SizedBox(width: _spacing));
    return SurfaceScope(
      level: context.raisedSurfaceLevel,
      child: Padding(
        padding: EdgeInsets.only(
          left: _headerInset,
          right: _headerInset,
          bottom: lastRowBottom(_spacing),
        ),
        child: Row(children: children.toList()),
      ),
    );
  }

  /// The rows of [_buildRow] laid out as one grid, so a card moving to
  /// another row keeps its element.
  Widget _buildRows(double extent) {
    final keyed = _keyedProxies();
    final indexOf = {
      for (final (index, (_, key)) in keyed.indexed) key.value: index,
    };
    return SliverPadding(
      padding: EdgeInsets.only(
        left: _headerInset,
        right: _headerInset,
        bottom: lastRowBottom(_spacing),
      ),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: widget.columns,
          mainAxisSpacing: _spacing,
          crossAxisSpacing: _spacing,
          mainAxisExtent: extent - _spacing,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => SurfaceScope(
            key: keyed[index].$2,
            level: context.raisedSurfaceLevel,
            child: _buildCard(keyed[index].$1, null),
          ),
          childCount: keyed.length,
          addAutomaticKeepAlives: false,
          findChildIndexCallback: (key) =>
              key is ValueKey<(String, int)> ? indexOf[key.value] : null,
        ),
      ),
    );
  }

  /// The card reaches up behind the header's rounded bottom corners, so the
  /// two read as one while the rows unfold or fold.
  Widget _buildUnfoldingRows(double extent, ShapeDecoration decoration) {
    final rowCount = (widget.group.all.length + widget.columns - 1) ~/
        widget.columns;
    final visible = min(
      rowCount.toDouble(),
      MediaQuery.sizeOf(context).height / extent,
    );
    final count = min(rowCount, visible.floor() + 1);
    // Only the visible animation prefix needs keyed proxies. The settled
    // lazy grid builds its complete key index separately.
    final rows = _keyedProxies(limit: count * widget.columns)
        .chunks(widget.columns).toList();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -AppCorner.xl.ap(context),
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(decoration: decoration),
        ),
        SizeTransition(
          sizeFactor: _unfold,
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              for (var index = 0; index < count; index++)
                UnfoldEntryTransition(
                  animation: _unfold,
                  index: index,
                  visibleCount: visible,
                  child: SizedBox(
                    height: extent,
                    child: _buildRow(context, rows[index]),
                  ),
                ),
              if (count == rowCount) SizedBox(height: lastRowGrowth(_spacing)),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final groupName = widget.group.name;
    final isExpand = ref.watch(
      unfoldSetProvider.select((state) => state.contains(groupName)),
    );
    final unfolded = _controller.isCompleted;
    Widget? rows;
    if (!_controller.isDismissed && widget.group.all.isNotEmpty) {
      final extent = getRowExtent(
        widget.cardType,
        cardWidth: widget.cardWidth,
      );
      // The group's background follows the card material setting like the
      // rows inside it: the sampled colour of the configured pane rather
      // than a pane of its own, and the plain layer colour with none set.
      final decoration = ShapeDecoration(
        color: governedFill(
          context,
          context.raisedSurfaceLevel.colorOf(context.colorScheme),
          surface: AppearanceSurface.card,
        ),
        shape: AppShape.vertical(
          top: AppCorner.none,
          bottom: AppCorner.xl.ap(context),
        ),
      );
      if (!unfolded) {
        _rows = null;
        rows = SliverToBoxAdapter(
          child: _buildUnfoldingRows(extent, decoration),
        );
      } else {
        if (_rows == null || _rowExtent != extent) {
          _rows = _buildRows(extent);
          _rowExtent = extent;
        }
        rows = DecoratedSliver(
          decoration: decoration,
          sliver: SliverMainAxisGroup(
            slivers: [
              _rows!,
              SliverToBoxAdapter(
                child: SizedBox(height: lastRowGrowth(_spacing)),
              ),
            ],
          ),
        );
      }
    } else {
      _rows = null;
    }
    Widget buildHeader({double floating = 0, double lift = 0}) => SizedBox(
      height: listHeaderHeight,
      child: ListHeader(
        enterAnimated: false,
        floating: floating,
        lift: lift,
        key: ValueKey(groupName),
        isExpand: isExpand,
        unfolded: unfolded,
        group: widget.group,
        onChange: widget.onChange,
      ),
    );
    return SliverPadding(
      padding: EdgeInsets.only(bottom: widget.gap),
      sliver: SliverMainAxisGroup(
        slivers: [_buildPinnedHeader(isExpand, buildHeader), ?rows],
      ),
    );
  }

  /// Over a panel backdrop the cover takes the app bar's scrim, so it blends
  /// with the picture instead of cutting a solid band through it.
  Color _coverColorOf(BuildContext context) {
    final page = context.surfaceLevel.colorOf(context.colorScheme);
    return PageBackdropScope.of(context)?.scrimOf(page) ?? page;
  }

  /// Rounds the header and lifts it as its own rows scroll under it, and lets
  /// the shadow go before the end of the group pushes it out. The page color
  /// behind its upper half hides the rows that went under it, which would
  /// otherwise show around its top corners and above it. Every header is laid
  /// out on every pass, so one beyond the cache area builds nothing.
  Widget _buildPinnedHeader(
    bool isExpand,
    Widget Function({double floating, double lift}) buildHeader,
  ) {
    final columns = widget.columns;
    final rowCount = (widget.group.all.length + columns - 1) ~/ columns;
    final spacing = _spacing;
    final rowsExtent =
        isExpand ? _rowsExtent(rowCount, _rowExtent, lastRowGrowth(spacing)) : 0.0;
    final groupExtent =
        listHeaderHeight +
        (_controller.isDismissed
            ? 0.0
            : _rowsExtent(
                rowCount,
                getRowExtent(widget.cardType, cardWidth: widget.cardWidth),
                lastRowGrowth(spacing),
              ));
    (double, double, double, Color)? headerState;
    Widget? header;
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final beyondCache =
            constraints.remainingCacheExtent <= 0 ||
            constraints.scrollOffset + constraints.cacheOrigin >= groupExtent;
        final under = isExpand
            ? constraints.scrollOffset + constraints.overlap
            : 0.0;
        final state = beyondCache
            ? null
            : (
                (under / _liftDistance).clamp(0.0, 1.0),
                (min(under, rowsExtent - under) / _liftDistance).clamp(
                  0.0,
                  1.0,
                ),
                isExpand ? constraints.overlap : 0.0,
                _coverColorOf(context),
              );
        if (header != null && state == headerState) {
          return header!;
        }
        headerState = state;
        if (state == null) {
          return header = PinnedHeaderSliver(
            child: SizedBox(height: listHeaderHeight),
          );
        }
        final (floating, lift, cover, pageColor) = state;
        return header = PinnedHeaderSliver(
          child: RepaintBoundary(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // At rest nothing lies under it, and a cover would show square
                // behind its corners over a translucent page.
                if (floating > 0)
                  Positioned(
                    top: -cover,
                    left: 0,
                    right: 0,
                    height: cover + listHeaderHeight / 2,
                    child: ColoredBox(color: pageColor),
                  ),
                buildHeader(floating: floating, lift: lift),
              ],
            ),
          ),
        );
      },
    );
  }
}

class ListHeader extends ConsumerWidget {
  final Group group;

  final Function(String groupName) onChange;
  final bool isExpand;

  /// Whether the rows have settled under the header, squaring its bottom.
  final bool unfolded;

  final bool enterAnimated;

  /// How far the group's own rows have scrolled under the pinned header, as a
  /// fraction of the distance that rounds its bottom corners.
  final double floating;

  /// The shadow that lifts the header off the rows under it.
  final double lift;

  const ListHeader({
    super.key,
    this.enterAnimated = true,
    this.floating = 0,
    this.lift = 0,
    required this.group,
    required this.onChange,
    required this.isExpand,
    required this.unfolded,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupName = group.name;
    final isDelayTesting = ref.watch(
      delayTestingGroupsProvider.select((state) => state.contains(groupName)),
    );
    // The throughput run is serialized across the whole queue, so any busy
    // speedtest disables the group's speed button while it is in flight.
    final isSpeedTesting = ref.watch(
      speedTestProvider.select((state) => state.busy),
    );
    final colorScheme = context.colorScheme;
    final level = floating > 0
        ? SurfaceLevel.floatingOf(colorScheme)
        : context.raisedSurfaceLevel;
    final radius = AppCorner.xl.ap(context);
    final card = CommonCard(
      enterActionsOnRight: true,
      enterAnimated: enterAnimated,
      key: key,
      radius: radius - _headerButtonInset,
      child: Padding(
        padding: const EdgeInsets.all(_headerInset - _headerButtonInset),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                children: [
                  _GroupIcon(src: group.icon, name: groupName),
                  Flexible(
                    child: _GroupSummary(
                      groupName: groupName,
                      description: group.serverDescription,
                    ),
                  ),
                ],
              ),
            ),
            _GroupActions(
              isExpand: isExpand,
              isDelayTesting: isDelayTesting,
              isSpeedTesting: isSpeedTesting,
              onChainHealth: system.isWindows && group.type == GroupType.LoadBalance
                  ? () => BaseNavigator.push<void>(context, ChainHealthView(groupName: groupName))
                  : null,
              onDelayTest: () {
                ref
                    .read(proxiesActionProvider.notifier)
                    .delayTestPageGroup(groupName);
              },
              onSpeedTest: system.isWindows
                  ? () => ref
                        .read(speedTestProvider.notifier)
                        .testGroupMembers(groupName)
                  : null,
              onToggle: () {
                onChange(groupName);
              },
            ),
          ],
        ),
      ),
      onPressed: () {
        onChange(groupName);
      },
    );
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: governedFill(
          context,
          level.colorOf(colorScheme),
          surface: AppearanceSurface.card,
        ),
        shape: AppShape.vertical(
          top: radius,
          bottom: unfolded ? radius * floating : radius,
        ),
        shadows: lift == 0 ? null : _floatingShadows(colorScheme, lift),
      ),
      child: Padding(
        padding: const EdgeInsets.all(_headerButtonInset),
        child: SurfaceScope(
          // CommonCard fills one level above its scope.
          level: SurfaceLevel.values[level.index - 1],
          child: card,
        ),
      ),
    );
  }
}

List<BoxShadow> _floatingShadows(ColorScheme colorScheme, double lift) {
  final strength = colorScheme.brightness == Brightness.dark ? 3.0 : 1.0;
  return [
    BoxShadow(
      color: colorScheme.shadow.withValues(alpha: 0.08 * strength * lift),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: colorScheme.shadow.withValues(alpha: 0.04 * strength * lift),
      blurRadius: 3,
      offset: const Offset(0, 1),
    ),
  ];
}

class _GroupIcon extends ConsumerWidget {
  const _GroupIcon({required this.src, required this.name});

  final String src;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iconStyle = ref.watch(
      proxiesStyleSettingProvider.select((state) => state.iconStyle),
    );
    return switch (iconStyle) {
      ProxiesIconStyle.filled => LayoutBuilder(
        builder: (_, constraints) {
          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                height: constraints.maxHeight,
                width: constraints.maxWidth,
                alignment: Alignment.center,
                padding: EdgeInsets.all(6.ap(context)),
                decoration: ShapeDecoration(
                  color: context.raisedSurfaceLevel.colorOf(
                    context.colorScheme,
                  ),
                  shape: AppShape.all(AppCorner.xl.ap(context) - _headerInset),
                ),
                clipBehavior: Clip.antiAlias,
                child: IconTheme.merge(
                  data: IconThemeData(
                    size: groupIconSquareSize,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                  child: CommonTargetIcon(
                    src: src,
                    fallback: GroupMonogram(name),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      ProxiesIconStyle.plain => Container(
        margin: const EdgeInsets.only(left: 2, right: 10),
        child: IconTheme.merge(
          data: IconThemeData(
            size: groupIconSquareSize,
            color: context.colorScheme.primary,
          ),
          child: CommonTargetIcon(src: src, fallback: GroupMonogram(name)),
        ),
      ),
      // Lines the title up with the proxy card names below, which sit at the
      // row inset plus the card padding.
      ProxiesIconStyle.hidden => const SizedBox(width: 4),
    };
  }
}

class _GroupSummary extends StatelessWidget {
  const _GroupSummary({required this.groupName, required this.description});

  final String groupName;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EmojiText(
          groupName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.callout.of(context, emphasized: true),
        ),
        const SizedBox(height: 2),
        Flexible(
          flex: 1,
          child: _GroupSubtitle(groupName: groupName, description: description),
        ),
      ],
    );
  }
}

class _GroupSubtitle extends ConsumerWidget {
  const _GroupSubtitle({required this.groupName, required this.description});

  final String groupName;
  final String? description;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitle =
        description ??
        ref.watch(selectedProxyNameProvider(groupName)).takeFirstValid([]);
    if (subtitle.isEmpty) {
      return const SizedBox.shrink();
    }
    return EmojiText(
      subtitle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyle.caption1.of(context, emphasized: true).toLight,
    );
  }
}

class _GroupActions extends StatelessWidget {
  const _GroupActions({
    required this.isExpand,
    required this.isDelayTesting,
    required this.onDelayTest,
    required this.onToggle,
    this.onChainHealth,
    this.onSpeedTest,
    this.isSpeedTesting = false,
  });

  final bool isExpand;
  final bool isDelayTesting;
  final VoidCallback onDelayTest;
  final VoidCallback onToggle;
  final VoidCallback? onChainHealth;

  /// Starts the turn-by-turn throughput run over every member of the group;
  /// null hides the button (it is Windows-only).
  final VoidCallback? onSpeedTest;
  final bool isSpeedTesting;

  @override
  Widget build(BuildContext context) {
    return TonalButtonTheme(
      size: TonalButtonSize.compact,
      child: Row(
        // One spacing governs every gap in the row: the test buttons and the
        // expand button must read as one evenly spaced group, so the old
        // extra SizedBox before the expand button is gone.
        spacing: 6,
        children: [
          if (onChainHealth != null)
            IconButton(
              tooltip: Localizations.localeOf(context).languageCode == 'ru'
                  ? 'Проверка каскада' : 'Chain Health',
              onPressed: onChainHealth,
              icon: const GlyphIcon(AppGlyphs.cpu),
            ),
          IconButton(
            tooltip: context.appLocalizations.delayTest,
            onPressed: isDelayTesting ? null : onDelayTest,
            icon: isDelayTesting
                ? CommonCircleLoading(size: TonalButtonSize.compact.icon)
                : const GlyphIcon(AppGlyphs.latency),
          ),
          if (onSpeedTest != null)
            IconButton(
              tooltip: context.appLocalizations.testGroupServers,
              onPressed: isSpeedTesting ? null : onSpeedTest,
              icon: isSpeedTesting
                  ? CommonCircleLoading(size: TonalButtonSize.compact.icon)
                  : const GlyphIcon(AppGlyphs.speed),
            ),
          ElasticPress(
            child: IconButton(
              tooltip: isExpand
                  ? context.appLocalizations.showLess
                  : context.appLocalizations.showMore,
              onPressed: onToggle,
              icon: CommonExpandIcon(expand: isExpand),
            ),
          ),
        ],
      ),
    );
  }
}
