import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/connection_statistics.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:fl_clash/views/dashboard/style.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'card.dart';
import 'connections_table.dart';

/// The counts of the three feeds, each opening its list, for the phone and
/// for a desktop page too short for the table.
class ConnectionStatsCard extends ConsumerWidget {
  const ConnectionStatsCard({super.key});

  static const _inset = 8.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connected = ref.watch(coreStatusProvider) == CoreStatus.connected;
    final active = PageActivityScope.isActiveOf(context) &&
        TickerMode.valuesOf(context).enabled;
    final count = !connected ? 0 : active
        ? ref.watch(connectionStatisticsProvider.select(
            (value) => value.asData?.value?.snapshot.count))
        : null;
    final shape = AppShape.all(
      dashboardCardRadius(DashboardDensityScope.of(context)) - _inset,
    );
    return DashboardCard(
      semanticLabel: context.appLocalizations.connectionStats,
      padding: const EdgeInsets.all(_inset),
      child: Padding(
        // The tiles keep clear of the card's own edge instead of touching it.
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          spacing: 8,
          children: [
            _Stat(
              feed: DashboardFeed.connections,
              shape: shape,
              count: _Count(count),
            ),
            _Stat(
              feed: DashboardFeed.requests,
              shape: shape,
              count: ThrottledCount(
                provider: requestCountProvider,
                builder: (_, count) => _Count(count),
              ),
            ),
            _Stat(
              feed: DashboardFeed.dns,
              shape: shape,
              count: ThrottledCount(
                provider: dnsQueryCountProvider,
                builder: (_, count) => _Count(count),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.count);

  final int? count;

  @override
  Widget build(BuildContext context) {
    return Text(
      count == null ? '—' : dashboardCount(count!),
      maxLines: 1,
      style: DashboardText.figure(
        context,
        AppTextStyle.title2,
      ).copyWith(letterSpacing: 0),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.feed, required this.shape, required this.count});

  final DashboardFeed feed;
  final OutlinedBorder shape;
  final Widget count;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DashboardItemPane(
        padding: EdgeInsets.zero,
        child: Semantics(
          button: true,
          label: feed.label,
          child: FocusRing(
            shape: shape,
            child: InkWell(
              mouseCursor: clickableCursor,
              customBorder: shape,
              hoverColor: DashboardColors.of(context).tone,
              onTap: () => openDashboardFeed(context, feed),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 2,
                  children: [
                    count,
                    // A label too long for its third of a narrow card shrinks
                    // to fit instead of vanishing behind an ellipsis.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        feed.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DashboardText.label(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
