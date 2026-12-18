import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/dashboard/widgets/widgets.dart';
import 'package:fl_clash/views/dashboard/layout.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

extension DashboardWidgetView on DashboardWidget {
  Widget get card => switch (this) {
    DashboardWidget.currentOutbound => const _StatusCard(),
    DashboardWidget.announcement => const AnnouncementCard(),
    DashboardWidget.networkSpeed => const NetworkSpeedCard(),
    DashboardWidget.outboundMode => const OutboundModeCard(),
    DashboardWidget.networkTakeover => const NetworkTakeoverCard(),
    DashboardWidget.serviceStatus => const ServiceStatusCard(),
    DashboardWidget.profiles => const ProfilesCard(),
    DashboardWidget.proxyGroups => const _GroupListCard(),
    DashboardWidget.connectionStats => const ConnectionStatsCard(),
    DashboardWidget.intranetIp => const IntranetIpCard(),
    DashboardWidget.memoryInfo => const MemoryInfo(),
    DashboardWidget.zapret => const ZapretDiagnosticsCard(),
    DashboardWidget.vpnSpeedtest => const VpnSpeedtestCard(),
  };

  Glyph get glyph => switch (this) {
    DashboardWidget.currentOutbound => AppGlyphs.status,
    DashboardWidget.announcement => AppGlyphs.info,
    DashboardWidget.networkSpeed => AppGlyphs.speed,
    DashboardWidget.outboundMode => AppGlyphs.split,
    DashboardWidget.networkTakeover => AppGlyphs.shuffle,
    DashboardWidget.serviceStatus => AppGlyphs.verified,
    DashboardWidget.profiles => AppGlyphs.files,
    DashboardWidget.proxyGroups => AppGlyphs.layers,
    DashboardWidget.connectionStats => AppGlyphs.network,
    DashboardWidget.intranetIp => AppGlyphs.devices,
    DashboardWidget.memoryInfo => AppGlyphs.memory,
    DashboardWidget.zapret => AppGlyphs.shieldOff,
    DashboardWidget.vpnSpeedtest => AppGlyphs.latency,
  };

  String label(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return switch (this) {
      DashboardWidget.currentOutbound => appLocalizations.status,
      DashboardWidget.announcement => appLocalizations.announcement,
      DashboardWidget.networkSpeed => appLocalizations.networkSpeed,
      DashboardWidget.outboundMode => appLocalizations.outboundMode,
      DashboardWidget.networkTakeover => appLocalizations.networkTakeover,
      DashboardWidget.serviceStatus => appLocalizations.serviceStatus,
      DashboardWidget.profiles => appLocalizations.profile,
      DashboardWidget.proxyGroups => appLocalizations.proxyGroup,
      DashboardWidget.connectionStats => appLocalizations.connectionStats,
      DashboardWidget.intranetIp => appLocalizations.intranetIP,
      DashboardWidget.memoryInfo => appLocalizations.memoryInfo,
      DashboardWidget.zapret => 'Zapret',
      DashboardWidget.vpnSpeedtest => appLocalizations.forkVpnSpeedtest,
    };
  }

  String? description(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return switch (this) {
      DashboardWidget.currentOutbound => appLocalizations.currentOutboundDesc,
      DashboardWidget.connectionStats => appLocalizations.connectionStatsDesc,
      DashboardWidget.memoryInfo => appLocalizations.memoryInfoDesc,
      _ => null,
    };
  }

  /// The announcement comes and goes with the subscription, so it is the one
  /// card the editor cannot remove; every other card can come and go.
  bool get removable => this != DashboardWidget.announcement;
}

/// The server's location: the compact group card inside an adaptive dashboard,
/// the full card everywhere else.
class _StatusCard extends ConsumerWidget {
  const _StatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AdaptiveDashboardScope.of(context)
      ? const CompactServerGroupsCard()
      : const ServerLocationCard();
}

class _GroupListCard extends StatelessWidget {
  const _GroupListCard();
  @override
  Widget build(BuildContext context) => AdaptiveDashboardScope.of(context)
    ? const CompactServerGroupsCard() : const ProxyGroupsCard();
}

/// The saved cards with the announcement, which comes and goes with the
/// subscription; a card the list never placed goes on top.
List<DashboardWidget> withFixedCards(
  List<DashboardWidget> saved, {
  required bool announcement,
}) {
  return <DashboardWidget>[
    if (announcement && !saved.contains(DashboardWidget.announcement))
      DashboardWidget.announcement,
    for (final card in saved)
      if (announcement || card != DashboardWidget.announcement) card,
  ];
}

/// Windows' historical status and group entries are aliases for
/// one compact group card. Keep the first saved position and do not render a
/// duplicate GlobalKey, even if imported settings contain repeated entries.
bool isCompactGroupAlias(DashboardWidget widget) =>
    widget == DashboardWidget.currentOutbound || widget == DashboardWidget.proxyGroups;

List<DashboardWidget> windowsDashboardCards(List<DashboardWidget> widgets) {
  final seen = <DashboardWidget>{};
  var groupsSeen = false;
  final result = <DashboardWidget>[];
  for (final widget in widgets) {
    if (!seen.add(widget)) continue;
    if (isCompactGroupAlias(widget)) {
      if (groupsSeen) continue;
      groupsSeen = true;
    }
    result.add(widget);
  }
  return result;
}
