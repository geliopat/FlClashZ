import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core.dart';
import 'network_probe_settings.dart';
import 'route_state.dart';
import 'routed_probe.dart';

part 'generated/outbound_ip.g.dart';

/// Keyed by the outbound a lookup pins: a node name, `DIRECT`, or
/// [routedOutbound] for whatever the rules pick right now.
@Riverpod(keepAlive: true)
class OutboundIpProbe extends _$OutboundIpProbe
    with RoutedProbe<String, IpInfo> {
  /// The dashboard widget's exit address and country are asked again on this
  /// cadence while watched, so a load balancer moving between members is
  /// followed even though the route itself never moves.
  @override
  Duration? get refreshInterval => const Duration(seconds: 120);

  @override
  RoutedProbeState<String, IpInfo> build() {
    final initial = buildProbe();
    ref.listen(networkProbeSettingsProvider.select((s) => s.ipKey), (_, _) => probeSettingsChanged());
    return initial;
  }

  @override
  Future<Map<String, ProbeAnswer<IpInfo>>> probe(
    String target,
    RouteState route,
  ) async {
    final proxyName = target == routedOutbound && !route.proxied
        ? directOutbound
        : target;
    final settings = ref.read(networkProbeSettingsProvider);
    final fetched = await fetchOutboundIp(
      ref.read(coreHandlerProvider),
      proxyName,
      selectedUrl: settings.selectedIpUrl,
      customUrl: settings.customIpUrl,
      fallback: settings.ipFallback,
      timeout: Duration(seconds: settings.ipTimeout),
    );
    final result = fetched.result;
    final value = fetched.info;
    final hits = result?.hits ?? const <RouteHit>[];
    final exit = result?.chains.firstOrNull;
    return {
      target: ProbeAnswer(
        value: value,
        coreEpoch: result?.coreEpoch,
        routeVersion: result?.routeVersion,
        hits: hits,
      ),
      // A node leaves through the same address whatever it is asked for.
      if (value != null && exit != null && exit != target)
        exit: ProbeAnswer(
          value: value,
          coreEpoch: result?.coreEpoch,
          routeVersion: result?.routeVersion,
          hits: result?.nodeHits ?? const [],
        ),
    };
  }
}
