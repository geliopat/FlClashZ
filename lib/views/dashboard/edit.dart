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

/// Edits the shown cards where they stand: each sways, a removable one wears
/// a remove badge, and a held card drags to a new place.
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

  List<DashboardWidget> get _shown => [
    for (final card in _cards)
      if (!_leaving.contains(card)) card,
  ];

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

  void _reorder(int from, int to) {
    setState(() => _cards = _cards.copyAndReorder(from, to));
    _save();
  }

  void _settle(DashboardWidget card) {
    _entering.remove(card);
    if (mounted && _leaving.remove(card)) {
      setState(() => _cards = [..._cards]..remove(card));
    }
  }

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
    final scale = DashboardDensityScope.scaleOf(context);
    final sway = context.disableAnimations ? null : _sway;
    final appLocalizations = context.appLocalizations;

    final revealPadding = EdgeInsets.only(
      top: widget.padding.top,
      bottom: widget.padding.bottom,
    );

    Widget spaced(Widget child) => Padding(
      padding: EdgeInsets.only(bottom: widget.gap),
      child: child,
    );

    return BackLayerScope(
      onBack: widget.onDone,
      child: SliverPadding(
        padding: widget.padding,
        sliver: SliverMainAxisGroup(
          slivers: [
            // The one view choice the editor keeps: how many columns the grid
            // aims for once the editing is done.
            SliverPadding(
              padding: EdgeInsets.only(bottom: widget.gap),
              sliver: const SliverToBoxAdapter(child: _ColumnsPicker()),
            ),
            SliverReorderableList(
              itemCount: cards.length,
              itemBuilder: (_, index) {
                final card = cards[index];
                return _Presence(
                  key: ValueKey(card),
                  entering: _entering.contains(card),
                  leaving: _leaving.contains(card),
                  revealPadding: revealPadding,
                  onSettled: () => _settle(card),
                  child: spaced(
                    _EditableCard(
                      item: card,
                      cardKey: widget.cardKeyOf(card),
                      index: index,
                      sway: sway,
                      onRemove: card.removable ? () => _remove(card) : null,
                    ),
                  ),
                );
              },
              // The held card rides in the overlay, outside the density scope,
              // and takes its key along while the list leaves its place empty.
              // The adaptive scope sits above the keyed boundary, so the move
              // keeps the card's state like the in-place item does.
              proxyDecorator: (_, index, animation) => AdaptiveDashboardScope(
                child: DashboardDensityScope(
                  density: DashboardDensity.mobile,
                  scale: scale,
                  child: spaced(
                    _LiftedCard(
                      animation: animation,
                      child: AbsorbPointer(
                        child: RepaintBoundary(
                          key: widget.cardKeyOf(cards[index]),
                          child: cards[index].card,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              onReorderItem: _reorder,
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

class _EditableCard extends StatelessWidget {
  const _EditableCard({
    required this.item,
    required this.cardKey,
    required this.index,
    required this.sway,
    required this.onRemove,
  });

  final DashboardWidget item;
  final GlobalKey cardKey;
  final int index;
  final Animation<double>? sway;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final card = AbsorbPointer(
      child: RepaintBoundary(key: cardKey, child: item.card),
    );
    final onRemove = this.onRemove;
    final content = Stack(
      fit: StackFit.passthrough,
      children: [
        // Desktop reorders on press-and-move right away: hold the left mouse
        // button on a card and drag, and it rides with the cursor. The
        // delayed start would make the same gesture wait for a hold the way
        // a touch swipe needs before the list may scroll instead.
        ReorderableDragStartListener(index: index, child: card),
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
      ],
    );
    final sway = this.sway;
    // The sway repaints every frame; the boundary keeps that to this card.
    return RepaintBoundary(
      child: sway == null
          ? content
          : _Sway(sway: sway, seed: item.index, child: content),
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
