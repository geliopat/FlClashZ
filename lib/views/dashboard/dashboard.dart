import 'dart:math' as math;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'edit.dart';
import 'provider_mode.dart';
import 'layout.dart';
import 'style.dart';
import 'widget_registry.dart';
import 'widgets/core_status_button.dart';
import 'widgets/engine_controls.dart';
import 'widgets/zapret_status_button.dart';

/// A local visual-check build: `--dart-define=forceAllDashboardWidgets`
/// renders every card the registry knows instead of the saved list.
const _forceAllDashboardWidgets = bool.fromEnvironment(
  'forceAllDashboardWidgets',
);

class DashboardView extends ConsumerStatefulWidget {
  const DashboardView({super.key});

  @override
  ConsumerState<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends ConsumerState<DashboardView> {
  var _editing = false;
  bool? _sectionActive;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = SectionActivityScope.isActiveOf(context);
    if (_sectionActive == true && !active) {
      _editing = false;
    }
    _sectionActive = active;
  }

  final _cardKeys = <DashboardWidget, GlobalKey>{};

  void _setEditing(bool editing) {
    setState(() => _editing = editing);
  }

  GlobalKey _cardKeyOf(DashboardWidget widget) =>
      _cardKeys.putIfAbsent(widget, GlobalKey.new);

  @override
  Widget build(BuildContext context) {
    final scale = math.max(1.0, MediaQuery.textScalerOf(context).scale(1));
    final providerMode = ref.watch(providerModeProvider);
    final zapretWidgetEnabled = ref.watch(
      currentProfileProvider.select(
        (profile) =>
            profile?.headers.dashboardWidgets?.contains(DashboardWidget.zapret) ??
            false,
      ),
    );
    final editable = !ref.watch(widgetEditingDeniedProvider);
    final widgetsReleasable = ref.watch(
      settingReleasableProvider(dashboardWidgetsSetting),
    );
    if (!editable) {
      _editing = false;
    }
    final editing = _editing;
    final appLocalizations = context.appLocalizations;
    return CommonScaffold(
      backgroundColor: DashboardColors.of(context).page,
      title: editing
          ? appLocalizations.editDashboard
          : appLocalizations.dashboard,
      actions: [
        if (!editing && IntegratedWindowHeaderScope.maybeOf(context)?.hasStatusActions != true)
          const CoreStatusButton(),
        if (editable && !editing && widgetsReleasable)
          ManagedSetting(
            settingKey: dashboardWidgetsSetting,
            dimsWhenLocked: false,
            showsLock: false,
            child: AppBarActionButton(
              data: IconButtonData(
                glyph: AppGlyphs.edit,
                tooltip: appLocalizations.editDashboard,
                onPressed: () => _setEditing(true),
              ),
            ),
          ),
      ],
      confirmationAction: editing
          ? IconButtonData(
              glyph: AppGlyphs.check,
              tooltip: appLocalizations.done,
              onPressed: () => _setEditing(false),
            )
          : null,
      iconActions: [
        if (editable && !editing && !widgetsReleasable)
          IconButtonData(
            glyph: AppGlyphs.edit,
            tooltip: appLocalizations.editDashboard,
            onPressed: () => _setEditing(true),
          ),
      ],
      // The providers learn a resize a frame late, too late for the cards.
      body: LayoutBuilder(
        builder: (context, constraints) {
          final gap = cardSpacingOf(context, ref.watch(viewModeProvider));
          final dashboard = _MobileDashboard(
            gap: gap,
            editing: editing, providerMode: providerMode,
            zapretWidgetEnabled: zapretWidgetEnabled,
            cardKeyOf: _cardKeyOf, onDone: () => _setEditing(false),
          );
          return DashboardDensityScope(
            density: DashboardDensity.mobile,
            scale: scale,
            child: AdaptiveDashboardScope(child: dashboard),
          );
        },
      ),
    );
  }
}

class _MobileDashboard extends ConsumerWidget {
  const _MobileDashboard({
    required this.gap,
    required this.editing,
    required this.providerMode,
    required this.zapretWidgetEnabled,
    required this.cardKeyOf,
    required this.onDone,
  });

  final double gap;
  final bool editing;
  final bool providerMode;
  final bool zapretWidgetEnabled;
  final GlobalKey Function(DashboardWidget widget) cardKeyOf;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<DashboardWidget> saved = ref.watch(
      dashboardStateProvider.select((state) => state.dashboardWidgets),
    );
    // A visual-check build shows every card the registry knows, regardless
    // of the saved list or the profile's widget flags.
    final listed = _forceAllDashboardWidgets
        ? DashboardWidget.values
        : saved;
    final announcement = ref.watch(announcementProvider) != null;
    final top = MediaQuery.paddingOf(context).top + 4;
    // The start button takes the bottom inset when it holds the foot.
    final bottom = 12.0;
    final Widget scroll = CustomScrollView(
      // A viewport per card lays them all out and holds the scroll end still.
      scrollCacheExtent: editing
          ? ScrollCacheExtent.viewport(DashboardWidget.values.length.toDouble())
          : null,
      slivers: [
        SliverLayoutBuilder(
          builder: (context, constraints) {
            final fixed = withFixedCards(
              listed,
              announcement: announcement,
            );
            final widgets = windowsDashboardCards(fixed);
            if (editing) {
              return DashboardEditor(
                widgets: widgets,
                cardKeyOf: cardKeyOf,
                padding: EdgeInsets.fromLTRB(16, top, 16, bottom),
                gap: gap,
                onDone: onDone,
              );
            }
            return SliverPadding(
              padding: EdgeInsets.fromLTRB(16, top, 16, bottom),
              sliver: SliverToBoxAdapter(child: _AdaptiveCards(
                widgets: widgets, gap: gap, cardKeyOf: cardKeyOf,
              )),
            );
          },
        ),
      ],
    );
    return Column(
      children: [
        Expanded(child: scroll),
        Padding(
          padding: EdgeInsets.fromLTRB(0, 0, 0, 16 + context.bottomInset),
          child: EngineControlsLayout(
            vpn: const ProviderConnectButton(),
            zapret: !providerMode || zapretWidgetEnabled
                ? const ProviderZapretButton()
                : null,
          ),
        ),
      ],
    );
  }
}


/// Explicit preferred content widths avoid intrinsic layout on cards that
/// contain LayoutBuilder, charts and scrollables. Dynamic labels are measured
/// once per changed model, not by a second layout of every live card.
class _AdaptiveCards extends ConsumerWidget {
  const _AdaptiveCards({required this.widgets, required this.gap,
    required this.cardKeyOf});
  final List<DashboardWidget> widgets;
  final double gap;
  final GlobalKey Function(DashboardWidget) cardKeyOf;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = DashboardDensityScope.scaleOf(context);
    final cards = widgets;
    final labels = <String>{};
    if (widgets.contains(DashboardWidget.profiles)) {
      labels.add(ref.watch(currentProfileProvider.select((p) => p?.realLabel)) ?? '');
    }
    if (widgets.contains(DashboardWidget.proxyGroups) ||
        widgets.contains(DashboardWidget.currentOutbound)) {
      for (final group in ref.watch(currentGroupsStateProvider).value) {
        labels.add(group.name);
        final effective = ref.watch(
          realSelectedProxyStateProvider(group.name),
        ).proxyName;
        if (effective.isNotEmpty) labels.add(effective);
      }
    }
    if (widgets.contains(DashboardWidget.zapret)) {
      final strategy = ref.watch(zapretControllerProvider.select((s) {
        final id = s.running ? s.activeStrategyId : s.selectedStrategyId;
        return s.strategies.where((item) => item.id == id).firstOrNull?.name;
      }));
      if (strategy != null) labels.add(strategy);
    }
    double preferred = 300 * scale;
    for (final widget in cards) {
      final base = switch (widget) {
        DashboardWidget.currentOutbound => 340.0,
        DashboardWidget.zapret => 400.0,
        DashboardWidget.vpnSpeedtest => 400.0,
        DashboardWidget.networkSpeed => 420.0,
        DashboardWidget.profiles => 340.0,
        _ => 320.0,
      };
      preferred = math.max(preferred, base * scale);
      labels.add(widget.label(context));
    }
    final painter = TextPainter(textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context), maxLines: 1);
    final labelStyle = AppTextStyle.custom(context, size: 14, leading: 18);
    try {
      for (final label in labels) {
        if (label.isEmpty) continue;
        painter.text = TextSpan(text: label, style: labelStyle);
        painter.layout();
        preferred = math.max(preferred, painter.width + 130 * scale);
      }
    } finally {
      painter.dispose();
    }
    return LayoutBuilder(builder: (context, constraints) {
      final aimed = ref.watch(
        appSettingProvider.select((state) => state.dashboardColumns),
      );
      final size = adaptiveDashboardSize(available: constraints.maxWidth,
        preferred: preferred, gap: gap,
        aim: aimed == 0 ? null : aimed);
      final total = size.width * size.columns + gap * (size.columns - 1);
      return Center(child: SizedBox(width: total, child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12), child: ProviderHeader()),
          AdaptiveDashboardColumns(
            width: size.width,
            columns: size.columns,
            gap: gap,
            children: [
              for (final widget in cards)
                RepaintBoundary(key: cardKeyOf(widget), child: widget.card),
            ],
          ),
        ],
      )));
    });
  }
}
