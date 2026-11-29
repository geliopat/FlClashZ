import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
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
    DashboardWidget.vpnButton => const VpnCard(),
    DashboardWidget.networkTakeover => const NetworkTakeoverCard(),
    DashboardWidget.serviceStatus => const ServiceStatusCard(),
    DashboardWidget.profiles => const ProfilesCard(),
    DashboardWidget.proxyGroups => const _GroupListCard(),
    DashboardWidget.connectionStats => const ConnectionStatsCard(),
    DashboardWidget.intranetIp => const IntranetIpCard(),
    DashboardWidget.memoryInfo => const MemoryInfo(),
    DashboardWidget.zapret => const ZapretWidgetCard(),
  };

  Glyph get glyph => switch (this) {
    DashboardWidget.currentOutbound => AppGlyphs.status,
    DashboardWidget.announcement => AppGlyphs.info,
    DashboardWidget.networkSpeed => AppGlyphs.speed,
    DashboardWidget.outboundMode => AppGlyphs.split,
    DashboardWidget.vpnButton => AppGlyphs.vpn,
    DashboardWidget.networkTakeover => AppGlyphs.shuffle,
    DashboardWidget.serviceStatus => AppGlyphs.verified,
    DashboardWidget.profiles => AppGlyphs.files,
    DashboardWidget.proxyGroups => AppGlyphs.layers,
    DashboardWidget.connectionStats => AppGlyphs.network,
    DashboardWidget.intranetIp => AppGlyphs.devices,
    DashboardWidget.memoryInfo => AppGlyphs.memory,
    DashboardWidget.zapret => AppGlyphs.shieldOff,
  };

  String label(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return switch (this) {
      DashboardWidget.currentOutbound => appLocalizations.status,
      DashboardWidget.announcement => appLocalizations.announcement,
      DashboardWidget.networkSpeed => appLocalizations.networkSpeed,
      DashboardWidget.outboundMode => appLocalizations.outboundMode,
      DashboardWidget.vpnButton => 'VPN',
      DashboardWidget.networkTakeover => appLocalizations.networkTakeover,
      DashboardWidget.serviceStatus => appLocalizations.serviceStatus,
      DashboardWidget.profiles => appLocalizations.profile,
      DashboardWidget.proxyGroups => appLocalizations.proxyGroup,
      DashboardWidget.connectionStats => appLocalizations.connectionStats,
      DashboardWidget.intranetIp => appLocalizations.intranetIP,
      DashboardWidget.memoryInfo => appLocalizations.memoryInfo,
      DashboardWidget.zapret => 'Zapret',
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

  /// The status card holds the start button, which has nowhere else to go
  /// unless [providerMode] puts it at the foot of the page, and the
  /// announcement comes and goes with the subscription.
  bool removable({
    required bool providerMode,
    SupportPlatform? platform,
  }) =>
      (providerMode || this != DashboardWidget.currentOutbound) &&
      this != DashboardWidget.announcement &&
      !(platform == SupportPlatform.Windows && !providerMode &&
          this == DashboardWidget.zapret);
}

/// The status card, or under `providermode` the server's location.
class _StatusCard extends ConsumerWidget {
  const _StatusCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(providerModeProvider)
      ? (AdaptiveDashboardScope.of(context) ? const CompactServerGroupsCard() : const ServerLocationCard())
      : const CurrentOutboundCard();
}

class _GroupListCard extends StatelessWidget {
  const _GroupListCard();
  @override
  Widget build(BuildContext context) => AdaptiveDashboardScope.of(context)
    ? const CompactServerGroupsCard() : const ProxyGroupsCard();
}

/// The saved cards with the status card, unless [providerMode] lets it go,
/// and, while the subscription sends one, the announcement; a card the list
/// never placed goes on top.
List<DashboardWidget> withFixedCards(
  List<DashboardWidget> saved, {
  required bool announcement,
  bool providerMode = false,
  SupportPlatform? platform,
}) {
  final result = <DashboardWidget>[
    if (announcement && !saved.contains(DashboardWidget.announcement))
      DashboardWidget.announcement,
    if (!providerMode && !saved.contains(DashboardWidget.currentOutbound))
      DashboardWidget.currentOutbound,
    for (final card in saved)
      if (announcement || card != DashboardWidget.announcement) card,
  ];
  // The regular Windows dashboard always keeps Zapret as a standalone card.
  // ProviderMode gets it only through the flclashx-widgets header.
  if (!providerMode &&
      platform == SupportPlatform.Windows &&
      !result.contains(DashboardWidget.zapret)) {
    result.add(DashboardWidget.zapret);
  }
  return result;
}

/// Windows ProviderMode's historical status and group entries are aliases for
/// one compact group card. Keep the first saved position and do not render a
/// duplicate GlobalKey, even if imported settings contain repeated entries.
bool isCompactGroupAlias(DashboardWidget widget) =>
    widget == DashboardWidget.currentOutbound || widget == DashboardWidget.proxyGroups;

List<DashboardWidget> windowsDashboardCards(
  List<DashboardWidget> widgets, {required bool providerMode}
) {
  final seen = <DashboardWidget>{};
  var groupsSeen = false;
  final result = <DashboardWidget>[];
  for (final widget in widgets) {
    if (!seen.add(widget)) continue;
    if (providerMode && isCompactGroupAlias(widget)) {
      if (groupsSeen) continue;
      groupsSeen = true;
    }
    result.add(widget);
  }
  return result;
}
