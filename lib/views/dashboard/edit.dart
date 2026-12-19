import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/button.dart';
import 'package:fl_clash/ui/card_surface.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'dashboard.dart';
import 'layout.dart';
import 'style.dart';
import 'widget_registry.dart';

const _rowHeight = 64.0;
const _rowGap = 8.0;
const _addableTop = 14.0;
const _swayLoop = Duration(milliseconds: 3600);
const _swaysPerLoop = [6, 7, 5];
const _swayPhaseStep = 1.7;
const _swayTurn = 0.7 * math.pi / 180;
const _swayBob = 1.25;
const _roomDuration = Duration(milliseconds: 260);
const _appearDuration = Duration(milliseconds: 200);
const _appearScale = 0.92;
const _liftGrowth = 0.03;
const _draggedOpacity = 0.35;

/// Edits the cards where they stand: the grid keeps the real layout, every
/// card sways and wears its remove badge, placement chips and a held card
/// drags to a new column or trades places with another card.
class DashboardEditor extends ConsumerStatefulWidget {
  const DashboardEditor({
    super.key,
    required this.widgets,
    required this.cardKeyOf,
    required this.padding,
    required this.gap,
    required this.onDone,
  });

  final List<DashboardWidget> widgets;

  /// Shared with the cards outside edit mode, so each keeps its state.
  final GlobalKey Function(DashboardWidget widget) cardKeyOf;
  final EdgeInsets padding;
  final double gap;
  final VoidCallback onDone;

  @override
  ConsumerState<DashboardEditor> createState() => _DashboardEditorState();
}

class _DashboardEditorState extends ConsumerState<DashboardEditor>
    with SingleTickerProviderStateMixin {
  late final _sway = AnimationController(vsync: this, duration: _swayLoop);

  /// The saved cards and any removed one still on its way out.
  late var _cards = widget.widgets;
  final _leaving = <DashboardWidget>{};
  final _entering = <DashboardWidget>{};

  /// The free placement of every card, keyed by the widget name; kept local
  /// while editing and saved with the cards.
  late var _placements = <String, DashboardCardPlacement>{};

  /// The grid geometry of the last build, for the chips and the drag.
  ({double width, int columns})? _geometry;

  // The drag: the held card, the pointer in both coordinate spaces, the
  // grabbed cell and the drop target the highlight marks.
  DashboardWidget? _dragged;
  Offset _dragPointer = Offset.zero;
  Offset _dragLocal = Offset.zero;
  Offset _grabDelta = Offset.zero;
  Size _dragCellSize = Size.zero;
  int? _dropRow;
  int? _dropColumn;

  final _gridKey = GlobalKey();

  List<DashboardWidget> get _shown => [
    for (final card in _cards)
      if (!_leaving.contains(card)) card,
  ];

  @override
  void initState() {
    super.initState();
    _placements = {...ref.read(appSettingProvider).dashboardCardPlacements};
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.disableAnimations) {
      _sway.stop();
    } else if (!_sway.isAnimating) {
      _sway.repeat();
    }
  }

  @override
  void didUpdateWidget(DashboardEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.widgets, _shown)) {
      _cards = widget.widgets;
      _leaving.clear();
      _entering.clear();
      _placements = {...ref.read(appSettingProvider).dashboardCardPlacements};
    }
  }

  @override
  void dispose() {
    _sway.dispose();
    super.dispose();
  }

  void _save() {
    final shown = _shown;
    ref
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(
            dashboardWidgets: _keepingHidden(state.dashboardWidgets, shown),
            dashboardWidgetsChosen: true,
            dashboardCardPlacements: _placements,
            ownedSettings: {...state.ownedSettings, dashboardWidgetsSetting},
            headerBackup: headerBackupWithout(
              state.headerBackup,
              dashboardWidgetsSetting,
            ),
          ),
        );
  }

  /// Cards not shown here, an announcement the subscription stopped sending,
  /// stay where they were among the rest.
  List<DashboardWidget> _keepingHidden(
    List<DashboardWidget> saved,
    List<DashboardWidget> shown,
  ) {
    final result = [...shown];
    var at = 0;
    for (final card in saved) {
      final hidden =
          card == DashboardWidget.announcement &&
          !widget.widgets.contains(card);
      if (!hidden) {
        final index = result.indexOf(card);
        if (index != -1) at = index + 1;
      } else {
        result.insert(at++, card);
      }
    }
    return result;
  }

  void _remove(DashboardWidget card) {
    setState(() => _leaving.add(card));
    _save();
  }

  void _add(DashboardWidget card) {
    setState(() {
      if (!_leaving.remove(card)) {
        _entering.add(card);
        _cards = [..._cards, card];
      }
    });
    _save();
  }

  void _settle(DashboardWidget card) {
    _entering.remove(card);
    if (mounted && _leaving.remove(card)) {
      setState(() => _cards = [..._cards]..remove(card));
    }
  }

  DashboardCardPlacement _placementOf(DashboardWidget card) =>
      _placements[card.name] ?? const DashboardCardPlacement();

  void _setPlacement(DashboardWidget card, DashboardCardPlacement placement) {
    setState(() => _placements = {..._placements, card.name: placement});
    _save();
  }

  /// The span chip cycles 1…max and back to 1, where max is what the card's
  /// pinned column still leaves of the grid.
  DashboardCardPlacement _nextSpan(
    DashboardCardPlacement placement,
    int columns,
  ) {
    final column = placement.column;
    final maxSpan = column == null
        ? columns
        : columns - column.clamp(0, columns - 1);
    final span = placement.span >= maxSpan ? 1 : placement.span + 1;
    return placement.copyWith(span: span);
  }

  /// The column chip cycles auto → 1 → … → last and back to auto; pinning
  /// clamps the span so the card still fits its column.
  DashboardCardPlacement _nextColumn(
    DashboardCardPlacement placement,
    int columns,
  ) {
    final column = placement.column;
    if (column == null) {
      return placement.copyWith(
        column: 0,
        span: math.min(placement.span, columns),
      );
    }
    if (column + 1 >= columns) {
      return placement.copyWith(column: null);
    }
    final next = column + 1;
    return placement.copyWith(
      column: next,
      span: math.min(placement.span, columns - next),
    );
  }

  // ---------------------------------------------------------------- drag

  RenderBox? _boxOf(GlobalKey key) {
    final object = key.currentContext?.findRenderObject();
    return object is RenderBox && object.hasSize ? object : null;
  }

  Rect? _cellRectGlobal(DashboardWidget card) {
    final box = _boxOf(widget.cardKeyOf(card));
    if (box == null) {
      return null;
    }
    return box.localToGlobal(Offset.zero) & box.size;
  }

  Rect? _cellRectLocal(DashboardWidget card) {
    final rect = _cellRectGlobal(card);
    final grid = _boxOf(_gridKey);
    if (rect == null || grid == null) {
      return null;
    }
    return grid.globalToLocal(rect.topLeft) & rect.size;
  }

  /// The row bands of the laid-out cards in grid coordinates, for turning a
  /// pointer into a drop row.
  List<({int row, Rect band})> _rowBands() {
    final geometry = _geometry;
    if (geometry == null) {
      return const [];
    }
    final shown = _shown;
    final cells = packDashboardCards(
      [for (final card in shown) _placementOf(card)],
      geometry.columns,
    );
    final bands = <int, Rect>{};
    for (var index = 0; index < shown.length; index++) {
      final rect = _cellRectLocal(shown[index]);
      if (rect == null) {
        continue;
      }
      final row = cells[index].row;
      bands[row] = bands.containsKey(row)
          ? bands[row]!.expandToInclude(rect)
          : rect;
    }
    final result = [
      for (final entry in bands.entries)
        (row: entry.key, band: entry.value),
    ]..sort((a, b) => a.row.compareTo(b.row));
    return result;
  }

  int? _rowAt(double y) {
    final bands = _rowBands();
    if (bands.isEmpty) {
      return 0;
    }
    for (final band in bands) {
      if (y <= band.band.bottom) {
        return band.row;
      }
    }
    return bands.last.row;
  }

  DashboardWidget? _cardAt(Offset pointer, {required DashboardWidget except}) {
    for (final card in _shown) {
      if (card == except) {
        continue;
      }
      final rect = _cellRectGlobal(card);
      if (rect != null && rect.contains(pointer)) {
        return card;
      }
    }
    return null;
  }

  void _beginDrag(DashboardWidget card, DragStartDetails details) {
    if (_leaving.contains(card)) {
      return;
    }
    final rect = _cellRectGlobal(card);
    if (rect == null) {
      return;
    }
    setState(() {
      _dragged = card;
      _dragPointer = details.globalPosition;
      _grabDelta = details.globalPosition - rect.topLeft;
      _dragCellSize = rect.size;
      _dropRow = null;
      _dropColumn = null;
    });
    _updateDrag(details.globalPosition);
  }

  void _updateDrag(Offset pointer) {
    final grid = _boxOf(_gridKey);
    final geometry = _geometry;
    if (_dragged == null || grid == null || geometry == null) {
      return;
    }
    final local = grid.globalToLocal(pointer);
    final column = (local.dx / (geometry.width + widget.gap))
        .floor()
        .clamp(0, geometry.columns - 1);
    setState(() {
      _dragPointer = pointer;
      _dragLocal = local;
      _dropColumn = column;
      _dropRow = _rowAt(local.dy);
    });
  }

  void _endDrag() {
    final dragged = _dragged;
    final row = _dropRow;
    final column = _dropColumn;
    final geometry = _geometry;
    if (dragged != null && row != null && column != null && geometry != null) {
      final over = _cardAt(_dragPointer, except: dragged);
      final result = dropDashboardCard(
        order: _cards,
        placements: _placements,
        dragged: dragged,
        over: over,
        column: over == null ? column : null,
        row: row,
        columns: geometry.columns,
      );
      setState(() {
        _cards = result.order;
        _placements = {...result.placements};
      });
      _save();
    }
    _clearDrag();
  }

  void _cancelDrag() => _clearDrag();

  void _clearDrag() {
    setState(() {
      _dragged = null;
      _dropRow = null;
      _dropColumn = null;
    });
  }

  /// The floating copy of the held card and the highlight of its drop
  /// target, in grid coordinates.
  Widget? _buildOverlay(BuildContext context) {
    final dragged = _dragged;
    final geometry = _geometry;
    final row = _dropRow;
    final column = _dropColumn;
    if (dragged == null || geometry == null || row == null || column == null) {
      return null;
    }
    final colorScheme = context.colorScheme;
    final placement = _placementOf(dragged);
    final span = math.min(
      placement.span.clamp(1, geometry.columns),
      geometry.columns - column,
    );
    final x = column * (geometry.width + widget.gap);
    final width = dashboardCardWidthOf(
      width: geometry.width,
      gap: widget.gap,
      span: span,
    );
    final band = _rowBands()
        .where((entry) => entry.row == row)
        .firstOrNull
        ?.band;
    final highlight = Rect.fromLTWH(
      x,
      band?.top ?? 0,
      width,
      band?.height ?? _boxOf(_gridKey)?.size.height ?? 0,
    );
    return Stack(
      children: [
        Positioned.fromRect(
          rect: highlight,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              shape: RoundedSuperellipseBorder(
                borderRadius: AppRadius.all(DashboardCorner.mobileCard),
                side: BorderSide(color: colorScheme.primary, width: 2),
              ),
            ),
          ),
        ),
        Positioned(
          left: _dragLocal.dx - _grabDelta.dx,
          top: _dragLocal.dy - _grabDelta.dy,
          width: _dragCellSize.width,
          height: _dragCellSize.height,
          child: _LiftedCard(
            animation: const AlwaysStoppedAnimation(1),
            child: RepaintBoundary(child: dragged.card),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------- layout

  @override
  Widget build(BuildContext context) {
    final cards = _cards;
    final shown = _shown;
    final addable = [
      for (final card in DashboardWidget.values)
        if (card.removable &&
            !shown.contains(card) &&
            !(isCompactGroupAlias(card) &&
                (card == DashboardWidget.currentOutbound ||
                    shown.any(isCompactGroupAlias))))
          card,
    ];
    final sway = context.disableAnimations ? null : _sway;
    final appLocalizations = context.appLocalizations;

    final revealPadding = EdgeInsets.only(
      top: widget.padding.top,
      bottom: widget.padding.bottom,
    );

    return BackLayerScope(
      onBack: widget.onDone,
      child: SliverPadding(
        padding: widget.padding,
        sliver: SliverMainAxisGroup(
          slivers: [
            // The cards keep the very grid they have outside editing: the
            // geometry is measured here, exactly as the plain view measures
            // it, so entering edit mode never moves a card.
            SliverLayoutBuilder(
              builder: (context, constraints) {
                final aimed = ref.watch(
                  appSettingProvider.select(
                    (state) => state.dashboardColumns,
                  ),
                );
                final size = adaptiveDashboardSize(
                  available: constraints.crossAxisExtent,
                  preferred: dashboardPreferredWidth(
                    context,
                    cards,
                    dashboardCardLabels(ref, cards, context),
                  ),
                  gap: widget.gap,
                  aim: aimed == 0 ? null : aimed,
                );
                _geometry = size;
                return SliverToBoxAdapter(
                  child: DashboardCards(
                    widgets: cards,
                    gap: widget.gap,
                    cardKeyOf: widget.cardKeyOf,
                    size: size,
                    gridKey: _gridKey,
                    cardWrap: (context, item, card) => _Presence(
                      key: ValueKey(item),
                      entering: _entering.contains(item),
                      leaving: _leaving.contains(item),
                      revealPadding: revealPadding,
                      onSettled: () => _settle(item),
                      child: _wrapEditable(context, item, card, sway),
                    ),
                    overlay: _buildOverlay(context),
                  ),
                );
              },
            ),
            // The one view choice the editor keeps: how many columns the grid
            // aims for once the editing is done.
            SliverPadding(
              padding: EdgeInsets.only(top: widget.gap, bottom: widget.gap),
              sliver: const SliverToBoxAdapter(child: _ColumnsPicker()),
            ),
            if (addable.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.only(top: _addableTop),
                sliver: SliverList.list(
                  children: [
                    _SectionLabel(appLocalizations.dashboardAddableSection),
                    for (final card in addable)
                      Padding(
                        padding: const EdgeInsets.only(bottom: _rowGap),
                        child: _AddRow(item: card, onAdd: () => _add(card)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// One editable cell: the card under a drag gesture, its remove badge and
  /// its placement chips, all swaying while the grid is held still.
  Widget _wrapEditable(
    BuildContext context,
    DashboardWidget item,
    Widget card,
    Animation<double>? sway,
  ) {
    final colorScheme = context.colorScheme;
    final dragged = _dragged == item;
    final columns = _geometry?.columns ?? dashboardColumnCountMax;
    final placement = _placementOf(item);
    final onRemove = item.removable ? () => _remove(item) : null;
    final content = Stack(
      fit: StackFit.passthrough,
      children: [
        // Desktop moves a card on press-and-move right away: hold the left
        // mouse button on a card and drag, and it rides with the cursor into
        // another column or onto another card.
        GestureDetector(
          onPanStart: (details) => _beginDrag(item, details),
          onPanUpdate: (details) => _updateDrag(details.globalPosition),
          onPanEnd: (_) => _endDrag(),
          onPanCancel: _cancelDrag,
          // Editing moves cards, it does not open them: the absorbed tap
          // keeps the card's own gestures out while the pan above still
          // rides the held pointer.
          child: AbsorbPointer(child: card),
        ),
        if (onRemove != null)
          PositionedDirectional(
            top: 0,
            end: 0,
            child: _RoundButton(
              glyph: AppGlyphs.remove,
              tooltip:
                  '${context.appLocalizations.remove} ${item.label(context)}',
              background: colorScheme.errorContainer,
              foreground: colorScheme.onErrorContainer,
              onPressed: onRemove,
            ),
          ),
        PositionedDirectional(
          top: 0,
          start: 0,
          child: _PlacementChips(
            placement: placement,
            columns: columns,
            onSpan: () => _setPlacement(item, _nextSpan(placement, columns)),
            onColumn: () =>
                _setPlacement(item, _nextColumn(placement, columns)),
          ),
        ),
      ],
    );
    // The sway repaints every frame; the boundary keeps that to this card.
    return RepaintBoundary(
      child: Opacity(
        opacity: dragged ? _draggedOpacity : 1,
        child: IgnorePointer(
          ignoring: dragged,
          child: sway == null
              ? content
              : _Sway(sway: sway, seed: item.index, child: content),
        ),
      ),
    );
  }
}

/// Brings an added card in once its room has opened and scrolled into view,
/// and takes a removed one out before closing its room, so the cards around
/// it slide instead of jumping.
class _Presence extends StatefulWidget {
  const _Presence({
    super.key,
    required this.entering,
    required this.leaving,
    required this.revealPadding,
    required this.onSettled,
    required this.child,
  });

  final bool entering;
  final bool leaving;

  /// What floats over the viewport's edges, kept clear of an opening room.
  final EdgeInsets revealPadding;
  final VoidCallback onSettled;
  final Widget child;

  @override
  State<_Presence> createState() => _PresenceState();
}

class _PresenceState extends State<_Presence>
    with SingleTickerProviderStateMixin {
  final _content = GlobalKey();
  late final _controller = AnimationController(
    vsync: this,
    value: widget.entering ? 0 : 1,
  );
  late final _roomShare =
      _roomDuration.inMicroseconds /
      (_roomDuration + _appearDuration).inMicroseconds;
  late final _room = CurvedAnimation(
    parent: _controller,
    curve: Interval(0, _roomShare, curve: Curves.easeOutCubic),
    reverseCurve: Interval(0, _roomShare, curve: Curves.easeInCubic),
  );
  late final _appear = CurvedAnimation(
    parent: _controller,
    curve: Interval(_roomShare, 1, curve: Curves.easeOutCubic),
  );
  VoidCallback? _follow;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.motionDuration(
      _roomDuration + _appearDuration,
    );
    if (widget.entering && _controller.isDismissed) {
      _run();
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  @override
  void didUpdateWidget(_Presence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.leaving != oldWidget.leaving) {
      _run();
    }
  }

  @override
  void dispose() {
    _stopFollowing();
    _room.dispose();
    _appear.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _run() {
    final run = widget.leaving ? _controller.reverse() : _controller.forward();
    run.then((_) {
      if (mounted) {
        widget.onSettled();
      }
    });
  }

  void _reveal() {
    final box = _content.currentContext?.findRenderObject();
    final position = Scrollable.maybeOf(context)?.position;
    if (!mounted || box is! RenderBox || !box.hasSize || position == null) {
      return;
    }
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) {
      return;
    }
    final rect = widget.revealPadding.inflateRect(Offset.zero & box.size);
    final leading = viewport.getOffsetToReveal(box, 0, rect: rect).offset;
    final trailing = viewport.getOffsetToReveal(box, 1, rect: rect).offset;
    final from = position.pixels;
    final to = clampDouble(
      trailing > leading ? leading : clampDouble(from, trailing, leading),
      position.minScrollExtent,
      position.maxScrollExtent + box.size.height * (1 - _room.value),
    );
    if ((to - from).abs() < precisionErrorTolerance) {
      return;
    }
    // Moved once each frame has laid the grown room out: a jump past the old
    // scroll end would send the position bouncing back to it.
    void follow() {
      final room = _room.value;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && position.hasPixels) {
          position.jumpTo(lerpDouble(from, to, room)!);
        }
      });
      if (room == 1) {
        _stopFollowing();
      }
    }

    _follow = follow;
    _room.addListener(follow);
  }

  void _stopFollowing() {
    final follow = _follow;
    if (follow != null) {
      _room.removeListener(follow);
      _follow = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: widget.leaving,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, child) => Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: _room.value,
          child: KeyedSubtree(
            key: _content,
            child: Opacity(
              opacity: _appear.value,
              child: Transform.scale(
                scale: lerpDouble(_appearScale, 1, _appear.value)!,
                child: child,
              ),
            ),
          ),
        ),
        child: widget.child,
      ),
    );
  }
}

class _Sway extends AnimatedWidget {
  const _Sway({
    required Animation<double> sway,
    required this.seed,
    required this.child,
  }) : super(listenable: sway);

  final int seed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final swings = _swaysPerLoop[seed % _swaysPerLoop.length];
    final turn =
        (listenable as Animation<double>).value * 2 * math.pi * swings +
        seed * _swayPhaseStep;
    return Transform.translate(
      offset: Offset(0, math.cos(turn) * _swayBob),
      child: Transform.rotate(angle: math.sin(turn) * _swayTurn, child: child),
    );
  }
}

class _LiftedCard extends StatelessWidget {
  const _LiftedCard({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final shadows = DashboardShadows.e2(context);
    final shape = AppShape.all(DashboardCorner.mobileCard);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = Curves.easeOut.transform(animation.value);
        return Transform.scale(
          scale: 1 + _liftGrowth * t,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              shape: shape,
              shadows: [
                for (final shadow in shadows)
                  shadow.copyWith(
                    color: shadow.color.withValues(alpha: shadow.color.a * t),
                  ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// The two placement controls of one card: how many columns it spans and
/// which column it stands in, or none at all to flow into the first free
/// slot. Both cycle on tap.
class _PlacementChips extends StatelessWidget {
  const _PlacementChips({
    required this.placement,
    required this.columns,
    required this.onSpan,
    required this.onColumn,
  });

  final DashboardCardPlacement placement;
  final int columns;
  final VoidCallback onSpan;
  final VoidCallback onColumn;

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final column = placement.column;
    final pinned = column != null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Tooltip(
          message: appLocalizations.forkDashboardCardWidth,
          child: _PlacementChip(
            glyph: AppGlyphs.swap,
            label: '${placement.span.clamp(1, columns)}/$columns',
            onPressed: onSpan,
          ),
        ),
        Tooltip(
          message: pinned
              ? '${appLocalizations.forkDashboardCardColumn} ${column + 1}'
              : appLocalizations.forkDashboardCardColumn,
          child: _PlacementChip(
            glyph: AppGlyphs.dashboard,
            label: pinned ? '${column + 1}' : appLocalizations.auto,
            selected: pinned,
            onPressed: onColumn,
          ),
        ),
      ],
    );
  }
}

class _PlacementChip extends StatelessWidget {
  const _PlacementChip({
    required this.glyph,
    required this.label,
    required this.onPressed,
    this.selected = false,
  });

  final Glyph glyph;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final colors = DashboardColors.of(context);
    final foreground = selected
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: ShapeDecoration(
            color: selected ? colorScheme.primary : colors.card,
            shape: AppShape.all(DashboardCorner.badge),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              GlyphIcon(glyph, size: 12, color: foreground),
              Text(
                label,
                style: AppTextStyle.footnote
                    .of(context, emphasized: true)
                    .copyWith(
                      color: selected
                          ? colorScheme.onPrimary
                          : colorScheme.onSurface,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
      child: Text(
        text,
        style: AppTextStyle.footnote
            .of(context, emphasized: true)
            .copyWith(color: context.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

/// The dashboard's column aim: auto leaves the adaptive layout in charge, a
/// number aims for that many columns while the window still caps them. A
/// profile header that names the setting locks the picker like every other
/// managed key, and the user can take it over from the lock itself.
class _ColumnsPicker extends ConsumerWidget {
  const _ColumnsPicker();

  static const managedKey = 'view.app.dashboard-columns';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final current = ref.watch(
      appSettingProvider.select((state) => state.dashboardColumns),
    );
    return ManagedSetting(
      settingKey: managedKey,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                appLocalizations.forkDashboardColumns,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.footnote
                    .of(context, emphasized: true)
                    .copyWith(color: context.colorScheme.onSurfaceVariant),
              ),
            ),
            for (final option in [
              0,
              for (
                var count = dashboardColumnCountMin;
                count <= dashboardColumnCountMax;
                count++
              )
                count,
            ])
              _ColumnOption(
                selected: current == option,
                label: option == 0 ? appLocalizations.auto : '$option',
                onPressed: () => ref
                    .read(appSettingProvider.notifier)
                    .update(
                      (state) => state.copyWith(dashboardColumns: option),
                    ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ColumnOption extends StatelessWidget {
  const _ColumnOption({
    required this.selected,
    required this.label,
    required this.onPressed,
  });

  final bool selected;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 44,
          height: 36,
          decoration: ShapeDecoration(
            color: selected
                ? colorScheme.primary
                : DashboardColors.of(context).card,
            shape: AppShape.all(DashboardCorner.badge),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyle.footnote
                  .of(context, emphasized: true)
                  .copyWith(
                    color: selected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddRow extends StatelessWidget {
  const _AddRow({required this.item, required this.onAdd});

  final DashboardWidget item;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final colors = DashboardColors.of(context);
    final label = item.label(context);
    final description = item.description(context);
    return CardSurface(
      color: colors.card.withValues(alpha: 0.55),
      radius: AppRadius.all(DashboardCorner.mobileBlock),
      shape: AppShape.all(DashboardCorner.mobileBlock),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: _rowHeight,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 8, 0),
          child: Row(
            spacing: 12,
            children: [
              _RoundButton(
                glyph: AppGlyphs.add,
                tooltip: '${context.appLocalizations.add} $label',
                background: colorScheme.primary,
                foreground: colorScheme.onPrimary,
                onPressed: onAdd,
              ),
              Container(
                width: 40,
                height: 40,
                decoration: ShapeDecoration(
                  color: colors.card,
                  shape: AppShape.all(DashboardCorner.badge),
                ),
                child: Center(
                  child: GlyphIcon(
                    item.glyph,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.subheadline.of(
                        context,
                        emphasized: true,
                      ),
                    ),
                    if (description != null)
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DashboardText.label(context),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.glyph,
    required this.tooltip,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final Glyph glyph;
  final String tooltip;
  final Color background;
  final Color foreground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final style = buttonMaterialStyleOf(
      context,
      IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        shape: AppShape.circle,
        minimumSize: const Size.square(28),
        fixedSize: const Size.square(28),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      surfaceColor: background,
    );
    return SizedBox.square(
      dimension: 28,
      child: ButtonMaterialSurface(
        color: background,
        shape: AppShape.circle,
        child: IconButton(
          tooltip: tooltip,
          padding: EdgeInsets.zero,
          style: style,
          onPressed: onPressed,
          icon: GlyphIcon(glyph, size: 16),
        ),
      ),
    );
  }
}