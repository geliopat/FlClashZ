import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../style.dart';
import 'card.dart';
import 'zapret_strategy_sheet.dart';

class ZapretDiagnosticsCard extends ConsumerWidget {
  const ZapretDiagnosticsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(zapretDiagnosticsProvider);
    final zapret = ref.watch(zapretControllerProvider);
    String? strategyName(String? id) {
      for (final item in zapret.strategies) {
        if (item.id == id) return item.name;
      }
      return null;
    }
    final displayedStrategyName = zapret.running
        ? strategyName(zapret.activeStrategyId)
        : null;
    return DashboardCard(
      semanticLabel: AppLocalizations.of(context).forkZapretStatus,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardCardHeader(
            glyph: AppGlyphs.latency,
            title: AppLocalizations.of(context).forkZapretStatus,
            trailing: zapret.running
                ? [
                    DashboardIconButton(
                      glyph: AppGlyphs.listChecks,
                      tooltip: AppLocalizations.of(context).forkChooseStrategy,
                      onPressed: () => showZapretStrategiesSheet(context),
                    ),
                    DashboardIconButton(
                      glyph: AppGlyphs.latency,
                      tooltip: AppLocalizations.of(context).forkCheckNow,
                      onPressed: () =>
                          ref.read(zapretDiagnosticsProvider.notifier).refresh(),
                    ),
                  ]
                : const [],
          ),
          // While the service is off the card only offers to turn it on; the
          // strategy pane and the probe groups wait for the running service.
          if (!zapret.running)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                AppLocalizations.of(context).forkZapretOff,
                textAlign: TextAlign.center,
                style: AppTextStyle.footnote.of(context).copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else ...[
            // Twelve between the header and the first panel, the way every
            // other card keeps between its header and its content.
            const SizedBox(height: 12),
            // The strategy reads in its own item pane, the way every other
            // dashboard item sits on a control surface.
            DashboardItemPane(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).forkActiveStrategy,
                      style: AppTextStyle.footnote.of(context).copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      displayedStrategyName ?? AppLocalizations.of(context).forkUndefined,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppTextStyle.subheadline.of(context, emphasized: true),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 560;
                final groupWidth = compact
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 8) / 2;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SizedBox(
                      width: groupWidth,
                      child: _ProbeGroup(
                        title: 'YouTube / GoogleVideo',
                        first: ZapretProbeTarget.youtube,
                        second: ZapretProbeTarget.googleVideo,
                        state: state,
                      ),
                    ),
                    SizedBox(
                      width: groupWidth,
                      child: _ProbeGroup(
                        title: 'Discord Voice / Gateway',
                        first: ZapretProbeTarget.discordGateway,
                        second: ZapretProbeTarget.discordVoice,
                        state: state,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _ProbeGroup extends StatelessWidget {
  const _ProbeGroup({
    required this.title,
    required this.first,
    required this.second,
    required this.state,
  });

  final String title;
  final ZapretProbeTarget first;
  final ZapretProbeTarget second;
  final ZapretDiagnosticsState state;

  @override
  Widget build(BuildContext context) {
    // The 1.2.1 grouping: the whole group sits in one filled panel, the
    // title and its probe lines read inside it, the card stays the outer
    // surface.
    return DashboardItemPane(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: AppTextStyle.footnote
                .of(context, emphasized: true)
                .copyWith(color: context.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          _ProbeLine(target: first, result: state.resultOf(first)),
          const SizedBox(height: 7),
          _ProbeLine(target: second, result: state.resultOf(second)),
        ],
      ),
    );
  }
}

class _ProbeLine extends StatelessWidget {
  const _ProbeLine({required this.target, required this.result});

  final ZapretProbeTarget target;
  final ZapretProbeResult result;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final statusColor = switch (result.status) {
      ZapretProbeStatus.operational => scheme.success,
      ZapretProbeStatus.degraded => scheme.warning,
      ZapretProbeStatus.blocked => scheme.error,
      ZapretProbeStatus.checking => scheme.onSurfaceVariant,
    };
    final statusLabel = switch (result.status) {
      ZapretProbeStatus.operational => AppLocalizations.of(context).forkRunning,
      ZapretProbeStatus.degraded => AppLocalizations.of(context).forkSlow,
      ZapretProbeStatus.blocked => AppLocalizations.of(context).forkNoReply,
      ZapretProbeStatus.checking => AppLocalizations.of(context).forkChecking,
    };
    final value = result.latencyMs == null
        ? statusLabel
        : '${result.latencyMs} ms';
    return Tooltip(
      message: [
        target.url,
        if (result.message != null) result.message!,
        if (result.httpStatus != null) 'HTTP ${result.httpStatus}',
      ].join('\n'),
      child: Semantics(
        label: target.label,
        value: value,
        liveRegion: true,
        child: Row(
          children: [
            Expanded(
              child: Text(
                target.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.subheadline.of(context),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              value,
              style: DashboardText.figure(
                context,
                AppTextStyle.subheadline,
                color: statusColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
