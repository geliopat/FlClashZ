import 'dart:async';

import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/hover_glow.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/popup.dart';
import 'package:fl_clash/ui/scaffold.dart';
import 'package:fl_clash/ui/typography.dart';
import 'package:fl_clash/ui/view_scope.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A compact page switcher in the title slot. Use the application's own
/// buttons and theme, not Flutter Material's unrelated TabBar scopes.
///
/// Only the full desktop window paints the tabs as a strip; narrower modes
/// collapse them into the menu button alone, so the title slot can never
/// squeeze the labels into collisions the way a narrow strip did.
class PageTitleTabs extends StatefulWidget {
  const PageTitleTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  State<PageTitleTabs> createState() => _PageTitleTabsState();
}

class _PageTitleTabsState extends State<PageTitleTabs> {
  // The submenu button's own width. Whenever it shows, the row reserves it
  // at the trailing edge: the tabs run maximally up to the button's leading
  // edge and never under it, so no label is ever painted inside the button's
  // corridor or past it into the pinned actions' strip.
  static const double _submenuWidth = 40;

  late final ScrollController _scrollController;
  late List<GlobalKey> _tabKeys;
  bool _hasOverflow = false;
  bool _canScrollStart = false;
  bool _canScrollEnd = false;

  @override
  void initState() {
    super.initState();
    _tabKeys = List.generate(widget.labels.length, (_) => GlobalKey());
    _scrollController = ScrollController()..addListener(_updateScrollState);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScrollState();
      _revealSelected();
    });
  }

  @override
  void didUpdateWidget(PageTitleTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.labels.length != widget.labels.length) {
      _tabKeys = List.generate(widget.labels.length, (_) => GlobalKey());
    }
    if (oldWidget.selectedIndex != widget.selectedIndex ||
        !listEquals(oldWidget.labels, widget.labels)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateScrollState)
      ..dispose();
    super.dispose();
  }

  void _updateScrollState() {
    if (!mounted || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    final hasOverflow = position.maxScrollExtent > 1;
    final canScrollStart = position.pixels > position.minScrollExtent + 1;
    final canScrollEnd = position.pixels < position.maxScrollExtent - 1;
    if (hasOverflow != _hasOverflow ||
        canScrollStart != _canScrollStart ||
        canScrollEnd != _canScrollEnd) {
      final gainedOverflow = hasOverflow && !_hasOverflow;
      setState(() {
        _hasOverflow = hasOverflow;
        _canScrollStart = canScrollStart;
        _canScrollEnd = canScrollEnd;
      });
      if (gainedOverflow) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
      }
    }
  }

  bool _handleMetrics(ScrollMetricsNotification _) {
    _updateScrollState();
    return false;
  }

  void _revealSelected() {
    final index = widget.selectedIndex;
    if (!mounted || index < 0 || index >= _tabKeys.length) return;
    final target = _tabKeys[index].currentContext;
    if (target == null) return;
    unawaited(Scrollable.ensureVisible(
      target,
      alignment: 0.5,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
    ));
  }

  Widget _overflowMenu(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return SizedBox.square(
      dimension: _submenuWidth,
      child: CommonPopupBox(
        targetBuilder: (open) => IconButton(
          tooltip: ru ? 'Другие вкладки' : 'More tabs',
          onPressed: open,
          icon: const GlyphIcon(AppGlyphs.listChecks),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(
            width: _submenuWidth,
            height: _submenuWidth,
          ),
        ),
        popupBuilder: (_) => CommonPopupMenu(
          maxVisibleItems: 7,
          items: [
            for (final (index, label) in widget.labels.indexed)
              CommonPopupMenuItem(
                label: label,
                checked: index == widget.selectedIndex,
                onPressed: () => widget.onSelected(index),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final glow = HoverGlowTheme.of(context);
    final reclaim = AppBarTitleInsetScope.maybeOf(context)?.inset ?? 0.0;
    // Outside the full window the tabs never paint as a strip: the menu
    // button is the whole control, sitting at the leading edge where the
    // first tab would start. The selected tab stays reachable there, the
    // menu marks it with its check, and no label can be squeezed into the
    // collisions a narrow title slot produced.
    if (!ViewScope.fullWindowOf(context)) {
      return SizedBox(
        height: 40,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: _overflowMenu(context),
        ),
      );
    }
    return SizedBox(
      height: 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            top: 0,
            bottom: 0,
            start: 0,
            // The bar pads itself by this much at the trailing edge for the
            // pinned action buttons. The tab row takes that width back, so the
            // tabs run under the space those buttons sit in and only start to
            // overflow once even the full width is not enough. When the
            // submenu shows, the row instead stops at the submenu's leading
            // edge: the button owns the trailing strip, so no tab paints
            // under it or past it into the actions' space.
            end: _hasOverflow ? _submenuWidth : -reclaim,
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: _handleMetrics,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    _canScrollStart ? Colors.transparent : Colors.black,
                    Colors.black,
                    Colors.black,
                    _canScrollEnd ? Colors.transparent : Colors.black,
                  ],
                  stops: const [0, 0.04, 0.96, 1],
                ).createShader(
                  bounds,
                  textDirection: Directionality.of(context),
                ),
                child: SingleChildScrollView(
                  controller: _scrollController,
                  primary: false,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var index = 0; index < widget.labels.length; index++)
                        Semantics(
                          selected: index == widget.selectedIndex,
                          child: TextButton(
                            key: _tabKeys[index],
                            style: TextButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              overlayColor: Colors.transparent,
                              foregroundColor: index == widget.selectedIndex
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                              padding: EdgeInsetsDirectional.only(
                                start: index == 0 ? 0 : 10,
                                end: 10,
                              ),
                              minimumSize: const Size(0, 40),
                              elevation: 0,
                            ).copyWith(
                              textStyle: WidgetStateProperty.resolveWith((states) {
                                final color = index == widget.selectedIndex
                                    ? colors.primary
                                    : colors.onSurfaceVariant;
                                return AppTextStyle.headline.of(
                                  context,
                                  emphasized: index == widget.selectedIndex,
                                ).copyWith(
                                  color: color,
                                  shadows: glow.shadows(
                                    colors.primary,
                                    hovered: states.contains(WidgetState.hovered),
                                  ),
                                );
                              }),
                            ),
                            onPressed: () => widget.onSelected(index),
                            child: Container(
                              padding: const EdgeInsets.only(bottom: 4),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(
                                    color: index == widget.selectedIndex
                                        ? colors.primary
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                              ),
                              child: Text(widget.labels[index], maxLines: 1),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // The submenu answers only for tabs that cannot fit even at the full
          // width, and it stays on the trailing edge of the row the bar left
          // for it: never out under the pinned action buttons.
          if (_hasOverflow)
            PositionedDirectional(
              top: 0,
              bottom: 0,
              end: 0,
              child: _overflowMenu(context),
            ),
        ],
      ),
    );
  }
}
