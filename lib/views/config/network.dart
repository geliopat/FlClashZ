import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/views/config/override.dart';
import 'package:fl_clash/views/config/tun.dart';
import 'package:fl_clash/views/config/additional_mihomo_settings.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show dirname, join;

typedef _VpnUpdate<T> = VpnProps Function(VpnProps state, T value);

typedef _NetworkUpdate<T> = NetworkProps Function(NetworkProps state, T value);

typedef _TunUpdate<T> =
    PatchClashConfig Function(PatchClashConfig state, T value);

ConfigWriter<T> _vpnWriter<T>(_VpnUpdate<T> update) {
  return (ref, value) => ref
      .read(vpnSettingProvider.notifier)
      .update((state) => update(state, value));
}

ConfigWriter<T> _networkWriter<T>(_NetworkUpdate<T> update) {
  return (ref, value) => ref
      .read(networkSettingProvider.notifier)
      .update((state) => update(state, value));
}

ConfigWriter<T> _tunWriter<T>(_TunUpdate<T> update) {
  return (ref, value) => ref
      .read(patchClashConfigProvider.notifier)
      .update((state) => update(state, value));
}

ConfigToggleItem _vpnToggle({
  required ConfigLabel title,
    Widget? leading,
  required bool Function(VpnProps state) select,
  required _VpnUpdate<bool> update,
}) {
  return ConfigToggleItem(
    title: title,
      leading: leading,
    selector: vpnSettingProvider.select(select),
    onChanged: _vpnWriter(update),
  );
}

ConfigToggleItem _networkToggle({
  required ConfigLabel title,
    Widget? leading,
  required bool Function(NetworkProps state) select,
  required _NetworkUpdate<bool> update,
}) {
  return ConfigToggleItem(
    title: title,
      leading: leading,
    selector: networkSettingProvider.select(select),
    onChanged: _networkWriter(update),
  );
}

class VPNItem extends ConsumerWidget {
  const VPNItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return _vpnToggle(
      leading: const GlyphIcon(AppGlyphs.vpn),
      title: (l) => 'VPN',
      select: (state) => state.enable,
      update: (state, value) => state.copyWith(enable: value),
    );
  }
}

class TUNItem extends ConsumerWidget {
  const TUNItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigToggleItem(
      leading: const GlyphIcon(AppGlyphs.network),
      managedKey: 'clash.tun.enable',
      title: (l) => l.tun,
      selector: patchClashConfigProvider.select((state) => state.tun.enable),
      onChanged: _tunWriter(
        (state, value) => state.copyWith.tun(enable: value),
      ),
    );
  }
}

class AllowBypassItem extends ConsumerWidget {
  const AllowBypassItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return _vpnToggle(
      leading: const GlyphIcon(AppGlyphs.split),
      title: (l) => l.allowBypass,
      select: (state) => state.allowBypass,
      update: (state, value) => state.copyWith(allowBypass: value),
    );
  }
}

class VpnSystemProxyItem extends ConsumerWidget {
  const VpnSystemProxyItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    if (!ref.watch(systemProxyAllowedProvider)) {
      return const _LockedSystemProxyItem();
    }
    return _vpnToggle(
      leading: const GlyphIcon(AppGlyphs.devices),
      title: (l) => l.systemProxy,
      select: (state) => state.systemProxy,
      update: (state, value) => state.copyWith(systemProxy: value),
    );
  }
}

class SystemProxyItem extends ConsumerWidget {
  const SystemProxyItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    if (!ref.watch(systemProxyAllowedProvider)) {
      return const _LockedSystemProxyItem();
    }
    return _networkToggle(
      leading: const GlyphIcon(AppGlyphs.devices),
      title: (l) => l.systemProxy,
      select: (state) => state.systemProxy,
      update: (state, value) => state.copyWith(systemProxy: value),
    );
  }
}

/// Under the panel's onlytun, which leaves TUN as the only takeover.
class _LockedSystemProxyItem extends StatelessWidget {
  const _LockedSystemProxyItem();

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return ListItem.toggle(
      leading: const GlyphIcon(AppGlyphs.devices),
      title: Text(appLocalizations.systemProxy),
      subtitle: Text(appLocalizations.managedByProvider),
      value: false,
    );
  }
}

class Ipv6Item extends ConsumerWidget {
  const Ipv6Item({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return _vpnToggle(
      leading: const GlyphIcon(AppGlyphs.network),
      title: (l) => 'IPv6',
      select: (state) => state.ipv6,
      update: (state, value) => state.copyWith(ipv6: value),
    );
  }
}

class AutoSetSystemDnsItem extends ConsumerWidget {
  const AutoSetSystemDnsItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return _networkToggle(
      leading: const GlyphIcon(AppGlyphs.dns),
      title: (l) => l.autoSetSystemDns,
      select: (state) => state.autoSetSystemDns,
      update: (state, value) => state.copyWith(autoSetSystemDns: value),
    );
  }
}

class DNSHijackingItem extends ConsumerWidget {
  const DNSHijackingItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return _vpnToggle(
      leading: const GlyphIcon(AppGlyphs.swap),
      title: (l) => l.dnsHijacking,
      select: (state) => state.dnsHijacking,
      update: (state, value) => state.copyWith(dnsHijacking: value),
    );
  }
}

class TunStackItem extends ConsumerWidget {
  const TunStackItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigOptionsItem<TunStack>(
      leading: const GlyphIcon(AppGlyphs.layers),
      managedKey: 'clash.tun.stack',
      title: (l) => l.stackMode,
      options: TunStack.values,
      textBuilder: (stack) => stack.name,
      selector: patchClashConfigProvider.select((state) => state.tun.stack),
      onChanged: _tunWriter((state, value) => state.copyWith.tun(stack: value)),
    );
  }
}

class InterfaceNameModeItem extends ConsumerWidget {
  const InterfaceNameModeItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final appLocalizations = context.appLocalizations;
    return ConfigOptionsItem<InterfaceNameMode>(
      leading: const GlyphIcon(AppGlyphs.textShort),
      managedKey: 'clash.interface-name',
      title: (l) => l.interfaceNameMode,
      options: InterfaceNameMode.values,
      textBuilder: (mode) => switch (mode) {
        InterfaceNameMode.clear => appLocalizations.interfaceNameModeClear,
        InterfaceNameMode.follow => appLocalizations.interfaceNameModeFollow,
        InterfaceNameMode.custom => appLocalizations.interfaceNameModeCustom,
      },
      selector: patchClashConfigProvider.select(
        (state) => state.interfaceNameMode,
      ),
      onChanged: _tunWriter(
        (state, value) => state.copyWith(interfaceNameMode: value),
      ),
    );
  }
}

class InterfaceNameItem extends ConsumerWidget {
  const InterfaceNameItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigTextItem(
      leading: const GlyphIcon(AppGlyphs.edit),
      managedKey: 'clash.interface-name',
      title: (l) => l.interfaceName,
      maxLength: TextInputLimits.name,
      selector: patchClashConfigProvider.select((state) => state.interfaceName),
      onChanged: _tunWriter(
        (state, value) => state.copyWith(interfaceName: value.trim()),
      ),
    );
  }
}

class BypassPrivateRouteItem extends ConsumerWidget {
  const BypassPrivateRouteItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return _networkToggle(
      leading: const GlyphIcon(AppGlyphs.wifi),
      title: (l) => l.bypassPrivateRoute,
      select: (state) => state.bypassPrivateRoute,
      update: (state, value) => state.copyWith(bypassPrivateRoute: value),
    );
  }
}

class BypassDomainItem extends ConsumerWidget {
  const BypassDomainItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigListEditItem(
      leading: const GlyphIcon(AppGlyphs.globe),
      title: (l) => l.bypassDomain,
      itemMaxLength: TextInputLimits.domain,
      selector: networkSettingProvider.select((state) => state.bypassDomain),
      onChanged: _networkWriter(
        (state, value) => state.copyWith(bypassDomain: value),
      ),
    );
  }
}

class RouteAddressItem extends ConsumerWidget {
  const RouteAddressItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigListEditItem(
        leading: const GlyphIcon(AppGlyphs.network),
        managedKey: 'clash.tun.route-address',
        title: (l) => l.routeAddress,
        itemMaxLength: TextInputLimits.cidr,
        itemValidator: validateCidr,
        selector: patchClashConfigProvider.select(
          (state) => state.tun.routeAddress,
        ),
        onChanged: _tunWriter(
          (state, value) => state.copyWith.tun(routeAddress: value),
        ),
    );
  }
}

class LoopbackItem extends StatelessWidget {
  const LoopbackItem({super.key});

  @override
  Widget build(BuildContext context) {
    return ListItem(
      leading: const GlyphIcon(AppGlyphs.lockOpen),
      title: Text(context.appLocalizations.loopback),
      onTap: () {
        windows?.runas(
          '"${join(dirname(Platform.resolvedExecutable), "EnableLoopback.exe")}"',
          '',
        );
      },
    );
  }
}

const _maxUint32 = 0xFFFFFFFF;

class _NumberItem extends ConsumerWidget {
  const _NumberItem({
    required this.leading,
    required this.title,
    required this.select,
    required this.update,
    this.isSeconds = false,
    this.min = 0,
    this.max = _maxUint32,
    this.managedKey,
  });

  final Widget leading;
  final ConfigLabel title;
  final String? managedKey;
  final int Function(PatchClashConfig state) select;
  final _TunUpdate<int> update;
  final bool isSeconds;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final label = title(appLocalizations);
    final value = ref.watch(patchClashConfigProvider.select(select));
    final managedKey = this.managedKey;
    final item = ListItem.input(
      leading: leading,
      title: Text(label),
      subtitle: Text(
        isSeconds ? appLocalizations.secondsCount(value) : '$value',
      ),
      dialogTitle: label,
      value: '$value',
      resetValue: '${select(defaultClashConfig)}',
      suffixText: isSeconds ? appLocalizations.seconds : null,
      maxLength: TextInputLimits.number,
      keyboardType: TextInputType.number,
      validator: (value) {
        final number = int.tryParse(value?.trim() ?? '');
        if (number == null) {
          return appLocalizations.numberTip(label);
        }
        return number < min || number > max
            ? appLocalizations.numberRangeTip(label, '$min', '$max')
            : null;
      },
      onChanged: (value) {
        if (value == null) {
          return;
        }
        if (managedKey != null) {
          ref.read(managedSettingsActionProvider.notifier).takeOver(managedKey);
        }
        ref
            .read(patchClashConfigProvider.notifier)
            .update((state) => update(state, int.parse(value.trim())));
      },
    );
    return managedKey == null
        ? item
        : ManagedSetting(settingKey: managedKey, child: item);
  }
}

// Android's VPN service starts from these rows; the desktop TUN takes the
// same keys as overrides, so a profile's own values apply unless picked.
List<Widget> tunItems({required bool isMipsStack}) {
  return [
    _NumberItem(
      leading: const GlyphIcon(AppGlyphs.network),
      managedKey: 'clash.tun.mtu',
      title: (l) => 'MTU',
      min: minTunMtu,
      max: maxTunMtu,
      select: (state) => state.tun.mtu,
      update: (state, value) => state.copyWith.tun(mtu: value),
    ),
    if (isMipsStack)
      ConfigOptionsItem<String>(
        leading: const GlyphIcon(AppGlyphs.sliders),
        managedKey: 'clash.tun.congestion-controller',
        title: (l) => l.congestionController,
        options: congestionControllers,
        textBuilder: (value) => value,
        selector: patchClashConfigProvider.select(
          (state) => state.tun.congestionController,
        ),
        onChanged: _tunWriter(
          (state, value) => state.copyWith.tun(congestionController: value),
        ),
      ),
    const BypassPrivateRouteItem(),
    const RouteAddressItem(),
    ConfigListEditItem(
        leading: const GlyphIcon(AppGlyphs.network),
        managedKey: 'clash.tun.route-exclude-address',
        title: (l) => l.routeExcludeAddress,
        itemMaxLength: TextInputLimits.cidr,
        itemValidator: validateCidr,
        selector: patchClashConfigProvider.select(
          (state) => state.tun.routeExcludeAddress,
        ),
        onChanged: _tunWriter(
          (state, value) => state.copyWith.tun(routeExcludeAddress: value),
        ),
    ),
  ];
}

class TunSection extends ConsumerWidget {
  const TunSection({
    super.key,
    required this.isDesktop,
    required this.isLinux,
    required this.isWindows,
  });

  final bool isDesktop;
  final bool isLinux;
  final bool isWindows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    if (!isDesktop) {
      final isMipsStack = ref.watch(
        patchClashConfigProvider.select(
          (state) => state.tun.stack == TunStack.mips,
        ),
      );
      return generateSection(
        title: appLocalizations.tun,
        items: tunItems(isMipsStack: isMipsStack),
        footer: appLocalizations.bypassPrivateRouteDesc,
      );
    }
    final spec = appTunOverrideSpec(isLinux: isLinux, isWindows: isWindows);
    final picked = spec.listedKeys(ref, watch: true);
    final sourcePending = spec.sourcePending(ref, watch: true);
    final sources = isWindows ? ref.watch(yamlSectionSourcesProvider) : null;
    final activeId = isWindows ? ref.watch(currentProfileIdProvider) : null;
    final rawTun = sources?.profileId == activeId ? sources?.explicit['tun'] : null;
    final additional = activeId == null ? null : AdditionalMihomoEditor(
      profileId: activeId, destination: AdditionalMihomoDestination.tun);
    final additionalState = additional?.snapshot(ref, watch: true);
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    // The protected rows read with the plain-language name of the key, never
    // the raw YAML key: the subtitle keeps what the row states — that the
    // application owns it and what the subscription pinned — while the
    // description of each key lives in the section footer with the others.
    Widget protectedRow(String field, Object effective, {required String title}) {
      final raw = rawTun;
      final description = ru ? 'Защищено приложением' : 'Managed by the application';
      final source = raw is Map && raw.containsKey(field)
          ? '$description · ${ru ? 'Из подписки' : 'From subscription'}: ${inheritedOverrideValueLabel(raw[field], russian: ru)}'
          : description;
      return TitleBadge(
        key: ValueKey('protected-$field'),
        badge: const SettingLock(locked: true),
        child: ListItem(
          // A boolean read-out is a switch and takes the control padding,
          // so it stays on the same line as the other switches on the page.
          padding: effective is bool
              ? listControlRowPadding
              : const EdgeInsets.symmetric(horizontal: 16),
          leading: const GlyphIcon(AppGlyphs.vpn),
          title: Text(title),
          subtitle: Text(source),
          trailing: SettingValue(value: effective,
            label: inheritedOverrideValueLabel(effective, russian: ru)),
        ),
      );
    }
    final listed = [
      for (final key in spec.values)
        if (picked.contains(key)) key,
    ];
    final defaultHijackVisible = isWindows && !picked.contains(TunOverrideKey.dnsHijack);
    // The Network page owns tun.dns-mode as a first-class row rather than a
    // protected default plus an additional-parameter duplicate: it shows the
    // value the subscription pinned, the value the profile owns, or the
    // application default, and the row itself locks, takes over, edits and
    // hands back. Storing into a profile requires a selected one, matching the
    // other profile-scoped TUN settings.
    final dnsModeSubscriptionValue = rawTun is Map ? rawTun['dns-mode'] : null;
    final dnsModeSubscriptionStated =
        rawTun is Map && rawTun.containsKey('dns-mode');
    final extraEntries = {
      if (additional != null && additionalState != null)
        for (final path in additionalState.absent)
          path: '${additional.description(path, appLocalizations)} '
              '${additional.identifierOf(path)}',
    };
    final extraLabels = {
      if (additional != null && additionalState != null)
        for (final path in additionalState.absent)
          path: additional.title(path, appLocalizations),
    };
    void handleAdd() => showOverrideAddSheet(context, ref, spec,
      alreadyDisplayed: {if (defaultHijackVisible) TunOverrideKey.dnsHijack},
      additionalEntries: extraEntries,
      additionalLabels: extraLabels,
      onAdditionalSelected: additional == null ? null :
          (path) => additional.addDefault(context, ref, path),
    );
    return generateAnimatedSection(
      title: appLocalizations.tun,
      items: [
        const BypassPrivateRouteItem(key: ValueKey(#bypassPrivateRoute)),
        if (isWindows) ...[
          protectedRow(
            'auto-route',
            true,
            title: ru ? 'Автомаршрутизация' : 'Automatic routing',
          ),
          protectedRow(
            'auto-detect-interface',
            true,
            title: ru
                ? 'Автоопределение выходного интерфейса'
                : 'Outbound interface auto-detection',
          ),
          if (additional != null && additionalState != null)
            additional.dnsModeRow(
              context,
              ref,
              additionalState,
              subscriptionStated: dnsModeSubscriptionStated,
              subscriptionValue: dnsModeSubscriptionValue,
            ),
          if (defaultHijackVisible)
            TitleBadge(
              key: const ValueKey('default-dns-hijack'),
              badge: const SettingLock(locked: true),
              child: ConfigListEditItem(
                leading: const GlyphIcon(AppGlyphs.swap),
                title: (l) => l.dnsHijacking,
                subtitle: (l) {
                  final effective = defaultDnsHijack.join(', ');
                  final raw = rawTun is Map ? rawTun['dns-hijack'] : null;
                  return raw == null
                      ? effective
                      : '$effective · ${ru ? 'Из подписки' : 'From subscription'}: ${inheritedOverrideValueLabel(raw, russian: ru)}';
                },
                selector: patchClashConfigProvider.select((state) => defaultDnsHijack),
                itemMaxLength: TextInputLimits.dnsListen,
                onChanged: (ref, value) {
                  if (value.isEmpty) return;
                  ref.read(patchClashConfigProvider.notifier).update((state) =>
                    state.copyWith(
                      tunOverride: state.tunOverride.copyWith(dnsHijack: value),
                      tunOverrideKeys: {...state.tunOverrideKeys, TunOverrideKey.dnsHijack},
                    ));
                },
              ),
            ),
        ],
        for (final key in listed)
          OverrideEntry(key: ValueKey(key), spec: spec, overrideKey: key),
        if (additional != null && additionalState != null)
          ...additional.rows(
            context,
            ref,
            additionalState,
            // This section owns both the add sheet and the pending note.
            addRow: false,
            pendingRow: false,
          ),
        if (!sourcePending &&
            (listed.length + (defaultHijackVisible ? 1 : 0) < spec.values.length ||
                extraEntries.isNotEmpty))
          FormRow(
            key: const ValueKey(#add),
            leading: EntryButton.add(onPressed: handleAdd),
            title: spec.target.addEntry(appLocalizations),
            titleStyle: TextStyle(color: context.colorScheme.primary),
            onPressed: handleAdd,
          ),
      ],
      footer: [
        appLocalizations.bypassPrivateRouteDesc,
        // The protected keys' descriptions, beside the rows that are always
        // present on Windows.
        if (isWindows) ...[
          ru
              ? 'Автомаршрутизация: ядро само направляет весь трафик через TUN-интерфейс.'
              : 'Automatic routing: the core routes all traffic through the TUN interface by itself.',
          ru
              ? 'Автоопределение выходного интерфейса: ядро само выбирает выходной сетевой интерфейс; при нескольких выходах его лучше задать вручную.'
              : 'Outbound interface auto-detection: the core picks the outbound network interface by itself; with several exits it is best set by hand.',
        ],
        appLocalizations.tunOverrideDesc,
        if (sourcePending) Localizations.localeOf(context).languageCode == 'ru'
            ? 'Параметры подписки пока недоступны.' : 'Subscription settings are not available yet.',
        ?spec.footerOf(listed, appLocalizations),
        if (additionalState != null && additionalState.listed.isNotEmpty)
          ru ? 'Параметры с префиксом tun. сохраняются в выбранном профиле.'
             : 'Settings prefixed with tun. are stored in the selected profile.',
      ].join('\n'),
    );
  }
}

// mihomo keeps TCP keep-alive off on Android whatever the config says
// (component/keepalive), and only Linux honours a routing mark.
List<Widget> outboundItems({required bool isDesktop, required bool isLinux}) {
  return [
    if (isDesktop) ...[
      ConfigToggleItem(
        leading: const GlyphIcon(AppGlyphs.connections),
        title: (l) => l.disableKeepAlive,
        managedKey: 'clash.disable-keep-alive',
        selector: patchClashConfigProvider.select(
          (state) => state.disableKeepAlive,
        ),
        onChanged: _tunWriter(
          (state, value) => state.copyWith(disableKeepAlive: value),
        ),
      ),
      _NumberItem(
        leading: const GlyphIcon(AppGlyphs.heartPulse),
        title: (l) => l.keepAliveIdle,
        managedKey: 'clash.keep-alive-idle',
        isSeconds: true,
        select: (state) => state.keepAliveIdle,
        update: (state, value) => state.copyWith(keepAliveIdle: value),
      ),
      _NumberItem(
        leading: const GlyphIcon(AppGlyphs.heartPulse),
        title: (l) => l.keepAliveIntervalDesc,
        managedKey: 'clash.keep-alive-interval',
        isSeconds: true,
        select: (state) => state.keepAliveInterval,
        update: (state, value) => state.copyWith(keepAliveInterval: value),
      ),
    ],
    if (isLinux)
      _NumberItem(
        leading: const GlyphIcon(AppGlyphs.network),
        title: (l) => l.routingMark,
        managedKey: 'clash.routing-mark',
        select: (state) => state.routingMark,
        update: (state, value) => state.copyWith(routingMark: value),
      ),
  ];
}

List<Widget> networkOptionsItems({
  required bool isDesktop,
  required bool isMacOS,
  required bool isCustomInterfaceName,
}) {
  return [
    if (isDesktop) const TUNItem(),
    if (isMacOS) const AutoSetSystemDnsItem(),
    const TunStackItem(),
    // mihomo's DefaultSocketHook ignores interface-name on Android
    // (core/lib.go installHooks, vendored dialer.go), so these rows only
    // apply on desktop.
    if (isDesktop) ...[
      const InterfaceNameModeItem(),
      if (isCustomInterfaceName) const InterfaceNameItem(),
    ],
  ];
}

class VpnSections extends ConsumerWidget {
  const VpnSections({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final authenticationEnable = ref.watch(
      networkSettingProvider.select((state) => state.authentication.enable),
    );
    return Column(
      children: [
        generateSection(
          items: const [VPNItem()],
          footer: appLocalizations.vpnEnableDesc,
        ),
        generateSection(
          title: 'VPN',
          items: const [
            VpnSystemProxyItem(),
            BypassDomainItem(),
            AllowBypassItem(),
            Ipv6Item(),
            DNSHijackingItem(),
          ],
          footer: [
            if (authenticationEnable)
              appLocalizations.authenticationSystemProxyDesc,
            appLocalizations.bypassDomainDesc,
            appLocalizations.ipv6InboundDesc,
          ].join('\n'),
        ),
      ],
    );
  }
}

class SystemProxySection extends StatelessWidget {
  const SystemProxySection({super.key});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return generateSection(
      title: appLocalizations.system,
      items: [
        const SystemProxyItem(),
        const BypassDomainItem(),
        if (system.isWindows) const LoopbackItem(),
      ],
      footer: appLocalizations.bypassDomainDesc,
    );
  }
}

class NetworkOptionsSection extends ConsumerWidget {
  const NetworkOptionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCustomInterfaceName = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.interfaceNameMode == InterfaceNameMode.custom,
      ),
    );
    final appLocalizations = context.appLocalizations;
    final footer = [
      if (system.isDesktop) ...[
        appLocalizations.tunDesc,
        if (isCustomInterfaceName) appLocalizations.interfaceNameDesc,
      ],
    ];
    return generateSection(
      title: appLocalizations.options,
      items: networkOptionsItems(
        isDesktop: system.isDesktop,
        isMacOS: system.isMacOS,
        isCustomInterfaceName: isCustomInterfaceName,
      ),
      footer: footer.isEmpty ? null : footer.join('\n'),
    );
  }
}

class NetworkListView extends StatelessWidget {
  const NetworkListView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
        top: context.sectionsTopPadding,
        bottom: 16 + context.bottomInset,
      ),
      children: [
        const ManagedSettingsHint(keys: networkPageKeys),
        if (system.isAndroid) const VpnSections(),
        if (system.isDesktop) const SystemProxySection(),
        const NetworkOptionsSection(),
        // The core's transport and LAN-ACL fields belong to the network page.
        const AdditionalMihomoSection(
          destination: AdditionalMihomoDestination.network,
        ),
        TunSection(
          isDesktop: system.isDesktop,
          isLinux: system.isLinux,
          isWindows: system.isWindows,
        ),
        generateSection(
          title: context.appLocalizations.outbound,
          items: outboundItems(
            isDesktop: system.isDesktop,
            isLinux: system.isLinux,
          ),
        ),
      ],
    );
  }
}
