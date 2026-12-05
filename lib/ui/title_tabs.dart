import 'dart:async';

import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/hover_glow.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/popup.dart';
import 'package:fl_clash/ui/scaffold.dart';
import 'package:fl_clash/ui/typography.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A compact page switcher in the title slot. Use the application's own
/// buttons and theme, not Flutter Material's unrelated TabBar scopes.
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
      dimension: 40,
      child: CommonPopupBox(
        targetBuilder: (open) => IconButton(
          tooltip: ru ? 'Другие вкладки' : 'More tabs',
          onPressed: open,
          icon: const GlyphIcon(AppGlyphs.listChecks),
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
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
    return SizedBox(
      height: 40,
      child: LayoutBuilder(
        builder: (_, constraints) {
          final bounded = constraints.hasBoundedWidth;
          final width = bounded ? constraints.maxWidth + reclaim : constraints.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: UnconstrainedBox(
                  // The tabs keep their leading origin and grow toward the
                  // trailing edge, where the pinned action buttons sit.
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: width,
                    height: 40,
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
            ),
            ),
            // The overflow menu only answers for tabs that cannot fit even at
            // the full width, and it keeps the trailing position it has today:
            // inside the row, never under the pinned action buttons.
            if (_hasOverflow)
              PositionedDirectional(
                top: 0,
                bottom: 0,
                end: 0,
                child: _overflowMenu(context),
              ),
          ],
        );
      },
      ),
    );
  }
}
