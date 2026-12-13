import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/traffic_history.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/network_palette.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/title_tabs.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class TrafficStatisticsView extends ConsumerStatefulWidget {
  const TrafficStatisticsView({super.key, this.onBack});

  /// The sidebar footer swaps this view in and out and closes it itself; a
  /// page opened from a route — the compact window's settings — leaves it
  /// null and the scaffold's leading button pops the route.
  final VoidCallback? onBack;

  @override
  ConsumerState<TrafficStatisticsView> createState() => _TrafficStatisticsViewState();
}

class _TrafficStatisticsViewState extends ConsumerState<TrafficStatisticsView> {
  int _tab = 0;
  int _days = 30;

  String _format(num value) {
    final size = value.traffic;
    return '${size.value} ${size.unit}';
  }

  Widget _section(String title, WidgetBuilder content) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(title, style: AppTextStyle.inlineEmphasis),
      const SizedBox(height: 8),
      CommonCard(
        inert: true,
        padding: const EdgeInsets.all(12),
        child: Builder(builder: content),
      ),
    ]),
  );

  Widget _row(BuildContext context, String title, Traffic value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Expanded(flex: 2, child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)),
      Expanded(child: Text('↓ ${_format(value.down)}', textAlign: TextAlign.end,
        style: TextStyle(color: NetworkTone.download.of(context)))),
      const SizedBox(width: 8),
      Expanded(child: Text('↑ ${_format(value.up)}', textAlign: TextAlign.end,
        style: TextStyle(color: NetworkTone.upload.of(context)))),
    ]),
  );

  Future<void> _export(BuildContext context, TrafficHistory history) async {
    try {
      final lines = <String>['date,all_download_bytes,all_upload_bytes,proxy_download_bytes,proxy_upload_bytes'];
      for (final entry in history.window.daily(DateTime.now()).entries) {
        final date = entry.key.toIso8601String().split('T').first;
        final row = entry.value;
        lines.add('$date,${row.all.down},${row.all.up},${row.proxy.down},${row.proxy.up}');
      }
      await picker.saveFile('FlClashZ-traffic.csv', Uint8List.fromList(utf8.encode(lines.join('\r\n'))));
    } catch (error) {
      if (context.mounted) dialogs.showNotifier(error.toString(), level: MessageLevel.error);
    }
  }

  Future<void> _clear(BuildContext context, TrafficHistory history) async {
    final l = context.appLocalizations;
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text(l.forkClearTrafficHistoryTitle),
      content: Text(l.forkClearTrafficHistoryBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l.forkClear)),
      ],
    ));
    if (confirmed == true) await history.clearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final history = ref.watch(trafficHistoryProvider);
    final speeds = ref.watch(trafficsProvider);
    final session = ref.watch(totalTrafficProvider);
    final onlyProxy = ref.watch(appSettingProvider.select((s) => s.onlyStatisticsProxy));
    final running = ref.watch(runTimeProvider) != null &&
      ref.watch(coreStatusProvider) == CoreStatus.connected;
    final latest = running ? speeds.list.safeLast(const Traffic()) : const Traffic();
    final labels = [
      l.forkTrafficOverview,
      l.forkTrafficApplications,
      l.proxies,
      l.forkTrafficHistoryTab,
    ];
    return CommonScaffold(
      title: l.forkTrafficStatistics,
      backAction: widget.onBack,
      titleWidget: PageTitleTabs(labels: labels, selectedIndex: _tab,
        onSelected: (index) => setState(() => _tab = index)),
      actions: [
        if (_tab == 3)
          ValueListenableBuilder<int>(
            valueListenable: history.revision,
            builder: (context, _, _) => TonalButtonTheme(
              child: AppBarActionButton(
                data: IconButtonData(
                  glyph: AppGlyphs.clearAll,
                  tooltip: l.forkClearHistory,
                  onPressed: history.loaded
                      ? () => _clear(context, history)
                      : null,
                ),
              ),
            ),
          ),
      ],
      body: ListView(
        key: ValueKey('traffic-tab-$_tab'),
        padding: EdgeInsets.fromLTRB(16, context.appBarInset + 16, 16, 24 + context.bottomInset),
        children: [
          if (_tab == 0) _section(l.forkLiveSpeed, (context) => Column(children: [
            Row(children: [
              Expanded(child: Text('↓ ${_format(latest.down)}/s',
                style: TextStyle(color: NetworkTone.download.of(context)))),
              Expanded(child: Text('↑ ${_format(latest.up)}/s', textAlign: TextAlign.end,
                style: TextStyle(color: NetworkTone.upload.of(context)))),
            ]),
            const SizedBox(height: 12),
            SizedBox(height: 100, child: LineChart(
              values: [for (final item in speeds.list) item.down.toDouble()],
              revision: speeds.revision, capacity: speeds.maxLength,
              minScale: 8192.0, baselineRatio: 1, color: NetworkTone.download.of(context))),
            SizedBox(height: 100, child: LineChart(
              values: [for (final item in speeds.list) item.up.toDouble()],
              revision: speeds.revision, capacity: speeds.maxLength,
              minScale: 8192.0, baselineRatio: 1, color: NetworkTone.upload.of(context))),
          ])),
          ValueListenableBuilder<int>(valueListenable: history.revision, builder: (context, _, _) {
            final now = DateTime.now();
            final daily = _tab == 3 ? history.window.daily(now) : const <DateTime, ({Traffic all, Traffic proxy})>{};
            final categoryTotals = _tab == 1 || _tab == 2
              ? history.categories.totals(now, _tab == 1 ? 'apps' : 'proxies', days: _days)
              : const <String, Traffic>{};
            Traffic difference(Traffic a, Traffic b) => Traffic(
              up: math.max(0, a.up - b.up), down: math.max(0, a.down - b.down));
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (_tab == 0) _section(l.forkTrafficVolume, (context) => Column(children: [
                _row(context, l.forkSidebarSession, session),
                Text(onlyProxy ? l.forkSessionProxyOnly : l.forkSessionAllCoreTraffic),
                if (!history.loaded) const CommonCircleLoading(size: 24)
                else for (final days in [1, 7, 30]) ...[
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerLeft, child: Text(
                      days == 1 ? l.forkSidebar24Hours : l.forkLastDays(days))),
                  _row(context, l.total, history.window.total(now, onlyProxy: false, days: days)),
                  _row(context, 'PROXY', history.window.total(now, onlyProxy: true, days: days)),
                  _row(context, 'DIRECT*', difference(history.window.total(now, onlyProxy: false, days: days),
                    history.window.total(now, onlyProxy: true, days: days))),
                ],
                Text(l.forkDirectDifferenceNote),
              ])),
              if (_tab == 3) _section(l.forkDailyHistory, (context) => Column(children: [
                if (daily.isEmpty) Text(l.forkNoRecordedData),
                for (final entry in daily.entries)
                  _row(context, entry.key.toIso8601String().split('T').first, entry.value.all),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  TextButton(onPressed: history.loaded ? () => _export(context, history) : null,
                    child: Text(l.forkExportCsv)),
                ]),
              ])),
              if (_tab == 1 || _tab == 2)
                _section(labels[_tab], (context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SegmentedControl<int>(
                    segments: [
                      (1, l.forkToday),
                      (7, l.forkSevenDays),
                      (30, l.forkThirtyDays),
                    ],
                    value: _days,
                    onChanged: (days) => setState(() => _days = days),
                  ),
                  const SizedBox(height: 12),
                  Text(l.forkRecordedCoreEventsOnly),
                  if (!history.loaded) const CommonCircleLoading(size: 24)
                  else ...[
                    if (categoryTotals.isEmpty)
                      Text(l.forkNoRecordedData),
                    for (final row in categoryTotals.entries)
                      _row(context, row.key.isEmpty ? l.forkUnknownOther : row.key, row.value),
                  ],
                ])),
            ]);
          }),
        ],
      ),
    );
  }
}
