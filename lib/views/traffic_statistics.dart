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
  const TrafficStatisticsView({super.key, required this.onBack});
  final VoidCallback onBack;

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

  Future<void> _clear(BuildContext context, TrafficHistory history, bool ru) async {
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text(ru ? 'Очистить историю трафика?' : 'Clear traffic history?'),
      content: Text(ru ? 'История за 30 дней будет удалена. Счётчик текущей сессии останется.' :
        'Stored history will be removed. The current session counter is unchanged.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.appLocalizations.cancel)),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(ru ? 'Очистить' : 'Clear')),
      ],
    ));
    if (confirmed == true) await history.clearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final l = context.appLocalizations;
    final history = ref.watch(trafficHistoryProvider);
    final speeds = ref.watch(trafficsProvider);
    final session = ref.watch(totalTrafficProvider);
    final onlyProxy = ref.watch(appSettingProvider.select((s) => s.onlyStatisticsProxy));
    final running = ref.watch(runTimeProvider) != null &&
      ref.watch(coreStatusProvider) == CoreStatus.connected;
    final latest = running ? speeds.list.safeLast(const Traffic()) : const Traffic();
    final labels = ru ? ['Обзор', 'Приложения', 'Прокси', 'История']
      : ['Overview', 'Applications', 'Proxies', 'History'];
    return CommonScaffold(
      title: ru ? 'Статистика трафика' : 'Traffic statistics',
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
                  tooltip: ru ? 'Очистить историю' : 'Clear history',
                  onPressed: history.loaded
                      ? () => _clear(context, history, ru)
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
          if (_tab == 0) _section(ru ? 'Скорость в реальном времени' : 'Live speed', (context) => Column(children: [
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
              if (_tab == 0) _section(ru ? 'Объём трафика' : 'Traffic volume', (context) => Column(children: [
                _row(context, l.forkSidebarSession, session),
                Text(onlyProxy ? (ru ? 'Сессия: только PROXY' : 'Session: PROXY only')
                  : (ru ? 'Сессия: весь трафик ядра' : 'Session: all core traffic')),
                if (!history.loaded) const CommonCircleLoading(size: 24)
                else for (final days in [1, 7, 30]) ...[
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerLeft, child: Text(days == 1 ? l.forkSidebar24Hours
                    : ru ? 'За $days дней' : 'Last $days days')),
                  _row(context, ru ? 'Всего' : 'Total', history.window.total(now, onlyProxy: false, days: days)),
                  _row(context, 'PROXY', history.window.total(now, onlyProxy: true, days: days)),
                  _row(context, 'DIRECT*', difference(history.window.total(now, onlyProxy: false, days: days),
                    history.window.total(now, onlyProxy: true, days: days))),
                ],
                Text(ru ? '* DIRECT — разница между общим и проксированным трафиком ядра. Только сохранённые наблюдения; пропущенные данные не восстанавливаются.'
                  : '* DIRECT is the difference between total and proxied core traffic. Only recorded observations are included.'),
              ])),
              if (_tab == 3) _section(ru ? 'История по дням' : 'Daily history', (context) => Column(children: [
                if (daily.isEmpty) Text(ru ? 'Нет сохранённых данных' : 'No recorded data'),
                for (final entry in daily.entries)
                  _row(context, entry.key.toIso8601String().split('T').first, entry.value.all),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  TextButton(onPressed: history.loaded ? () => _export(context, history) : null,
                    child: Text(ru ? 'Экспорт CSV' : 'Export CSV')),
                ]),
              ])),
              if (_tab == 1 || _tab == 2)
                _section(labels[_tab], (context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SegmentedControl<int>(
                    segments: [
                      (1, ru ? 'Сегодня' : 'Today'),
                      (7, ru ? '7 дней' : '7 days'),
                      (30, ru ? '30 дней' : '30 days'),
                    ],
                    value: _days,
                    onChanged: (days) => setState(() => _days = days),
                  ),
                  const SizedBox(height: 12),
                  Text(ru
                    ? 'Накопленные данные по событиям ядра. Пропущенные события и трафик до начала сбора не учитываются.'
                    : 'Recorded core events only. Missed events and earlier traffic are not reconstructed.'),
                  if (!history.loaded) const CommonCircleLoading(size: 24)
                  else ...[
                    if (categoryTotals.isEmpty)
                      Text(ru ? 'Нет сохранённых данных' : 'No recorded data'),
                    for (final row in categoryTotals.entries)
                      _row(context, row.key.isEmpty ? (ru ? 'Не определено / прочее' : 'Unknown / other') : row.key, row.value),
                  ],
                ])),
            ]);
          }),
        ],
      ),
    );
  }
}
