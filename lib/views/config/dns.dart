import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/pages/editor.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/config/additional_mihomo_settings.dart';
import 'package:fl_clash/views/config/override.dart';
import 'package:fl_clash/views/config/smart_hosts.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/foundation.dart' show mapEquals;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

extension on DnsOverrideKey {
  String label(AppLocalizations l) => switch (this) {
    DnsOverrideKey.enable => l.status,
    DnsOverrideKey.listen => l.listen,
    DnsOverrideKey.listenRoutingMark => l.listenRoutingMark,
    DnsOverrideKey.useHosts => l.useHosts,
    DnsOverrideKey.useSystemHosts => l.useSystemHosts,
    DnsOverrideKey.ipv6 => 'IPv6',
    DnsOverrideKey.ipv6Timeout => l.ipv6Timeout,
    DnsOverrideKey.respectRules => l.respectRules,
    DnsOverrideKey.preferH3 => 'Prefer H3',
    DnsOverrideKey.cacheAlgorithm => l.cacheAlgorithm,
    DnsOverrideKey.cacheMaxSize => l.cacheMaxSize,
    DnsOverrideKey.enhancedMode => l.dnsMode,
    DnsOverrideKey.fakeIpRange => l.fakeipRange,
    DnsOverrideKey.fakeIpRange6 => l.fakeipRange6,
    DnsOverrideKey.fakeIpFilter => l.fakeipFilter,
    DnsOverrideKey.fakeIpFilterMode => l.fakeipFilterMode,
    DnsOverrideKey.fakeIpTtl => l.fakeipTtl,
    DnsOverrideKey.fakeIpDisableMapping => l.fakeipDisableMapping,
    DnsOverrideKey.defaultNameserver => 'Default Nameserver',
    DnsOverrideKey.nameserverPolicy => 'Nameserver Policy',
    DnsOverrideKey.nameserver => 'Nameserver',
    DnsOverrideKey.fallback => 'Fallback',
    DnsOverrideKey.fallbackLazyQuery => 'Fallback Lazy Query',
    DnsOverrideKey.proxyServerNameserver => 'Proxy Server Nameserver',
    DnsOverrideKey.proxyServerNameserverPolicy =>
      'Proxy Server Nameserver Policy',
    DnsOverrideKey.directNameserver => 'Direct Nameserver',
    DnsOverrideKey.directNameserverFollowPolicy =>
      'Direct Nameserver Follow Policy',
    DnsOverrideKey.fallbackFilterGeoip => 'GeoIP',
    DnsOverrideKey.fallbackFilterGeoipCode => 'GeoIP Code',
    DnsOverrideKey.fallbackFilterGeosite => 'GeoSite',
    DnsOverrideKey.fallbackFilterIpcidr => 'IP-CIDR',
    DnsOverrideKey.fallbackFilterDomain => l.domain,
  };

  ConfigLabel get description => switch (this) {
    DnsOverrideKey.enable => (l) => l.statusDesc,
    DnsOverrideKey.listenRoutingMark => (l) => l.listenRoutingMarkDesc,
    DnsOverrideKey.respectRules => (l) => l.respectRulesDesc,
    DnsOverrideKey.fakeIpFilterMode => (l) => l.fakeipFilterModeDesc,
    DnsOverrideKey.defaultNameserver => (l) => l.dnsDefaultNameserverDesc,
    DnsOverrideKey.nameserverPolicy => (l) => l.dnsNameserverPolicyDesc,
    DnsOverrideKey.nameserver => (l) => l.dnsNameserverDesc,
    DnsOverrideKey.fallback => (l) => l.dnsFallbackDesc,
    DnsOverrideKey.fallbackLazyQuery => (l) => l.dnsFallbackLazyQueryDesc,
    DnsOverrideKey.proxyServerNameserver =>
      (l) => l.dnsProxyServerNameserverDesc,
    DnsOverrideKey.proxyServerNameserverPolicy =>
      (l) => l.dnsProxyServerNameserverPolicyDesc,
    DnsOverrideKey.directNameserver => (l) => l.dnsDirectNameserverDesc,
    DnsOverrideKey.directNameserverFollowPolicy =>
      (l) => l.dnsDirectNameserverFollowPolicyDesc,
    DnsOverrideKey.listen => (l) => l.dnsListenDesc,
    DnsOverrideKey.useHosts => (l) => l.dnsUseHostsDesc,
    DnsOverrideKey.useSystemHosts => (l) => l.dnsUseSystemHostsDesc,
    DnsOverrideKey.ipv6 => (l) => l.dnsIpv6Desc,
    DnsOverrideKey.ipv6Timeout => (l) => l.dnsIpv6TimeoutDesc,
    DnsOverrideKey.preferH3 => (l) => l.dnsPreferH3Desc,
    DnsOverrideKey.cacheAlgorithm => (l) => l.dnsCacheAlgorithmDesc,
    DnsOverrideKey.cacheMaxSize => (l) => l.dnsCacheMaxSizeDesc,
    DnsOverrideKey.enhancedMode => (l) => l.dnsEnhancedModeDesc,
    DnsOverrideKey.fakeIpRange => (l) => l.dnsFakeIpRangeDesc,
    DnsOverrideKey.fakeIpRange6 => (l) => l.dnsFakeIpRange6Desc,
    DnsOverrideKey.fakeIpFilter => (l) => l.dnsFakeIpFilterDesc,
    DnsOverrideKey.fakeIpTtl => (l) => l.dnsFakeIpTtlDesc,
    DnsOverrideKey.fakeIpDisableMapping => (l) => l.dnsFakeIpDisableMappingDesc,
    DnsOverrideKey.fallbackFilterDomain => (l) => l.dnsFallbackFilterDomainDesc,
    DnsOverrideKey.fallbackFilterGeoip => (l) => l.dnsFallbackFilterGeoipDesc,
    DnsOverrideKey.fallbackFilterGeoipCode =>
      (l) => l.dnsFallbackFilterGeoipCodeDesc,
    DnsOverrideKey.fallbackFilterGeosite =>
      (l) => l.dnsFallbackFilterGeositeDesc,
    DnsOverrideKey.fallbackFilterIpcidr =>
      (l) => l.dnsFallbackFilterIpcidrDesc,
  };

  String section(AppLocalizations l) => switch (this) {
    DnsOverrideKey.enable ||
    DnsOverrideKey.listen ||
    DnsOverrideKey.listenRoutingMark ||
    DnsOverrideKey.useHosts ||
    DnsOverrideKey.useSystemHosts ||
    DnsOverrideKey.ipv6 ||
    DnsOverrideKey.ipv6Timeout ||
    DnsOverrideKey.respectRules ||
    DnsOverrideKey.preferH3 ||
    DnsOverrideKey.cacheAlgorithm ||
    DnsOverrideKey.cacheMaxSize ||
    DnsOverrideKey.enhancedMode => l.options,
    DnsOverrideKey.fakeIpRange ||
    DnsOverrideKey.fakeIpRange6 ||
    DnsOverrideKey.fakeIpFilter ||
    DnsOverrideKey.fakeIpFilterMode ||
    DnsOverrideKey.fakeIpTtl ||
    DnsOverrideKey.fakeIpDisableMapping => 'Fake-IP',
    DnsOverrideKey.defaultNameserver ||
    DnsOverrideKey.nameserverPolicy ||
    DnsOverrideKey.nameserver ||
    DnsOverrideKey.fallback ||
    DnsOverrideKey.fallbackLazyQuery ||
    DnsOverrideKey.proxyServerNameserver ||
    DnsOverrideKey.proxyServerNameserverPolicy ||
    DnsOverrideKey.directNameserver ||
    DnsOverrideKey.directNameserverFollowPolicy => 'Nameserver',
    DnsOverrideKey.fallbackFilterGeoip ||
    DnsOverrideKey.fallbackFilterGeoipCode ||
    DnsOverrideKey.fallbackFilterGeosite ||
    DnsOverrideKey.fallbackFilterIpcidr ||
    DnsOverrideKey.fallbackFilterDomain => l.fallbackFilter,
  };
}

// mihomo reports `hosts` in connection metadata but rejects it as an
// enhanced-mode.
const _enhancedModes = [DnsMode.normal, DnsMode.fakeIp, DnsMode.redirHost];

String _enhancedModeValue(DnsMode mode) => switch (mode) {
  DnsMode.normal => 'normal',
  DnsMode.fakeIp => 'fake-ip',
  DnsMode.redirHost => 'redir-host',
  DnsMode.hosts => 'hosts',
};

typedef _DnsState = OverrideState<DnsOverrideKey, Dns>;

_DnsState _patchDns(PatchClashConfig config) =>
    (model: config.dns, keys: config.dnsOverrideKeys);

PatchClashConfig _setPatchDns(PatchClashConfig config, _DnsState state) =>
    config.copyWith(dns: state.model, dnsOverrideKeys: state.keys);

_DnsState _profileDns(ProfileOverrides overrides) =>
    (model: overrides.dns, keys: overrides.dnsOverrideKeys);

ProfileOverrides _setProfileDns(ProfileOverrides overrides, _DnsState state) =>
    overrides.copyWith(dns: state.model, dnsOverrideKeys: state.keys);

String _patchDnsDescription(AppLocalizations l) => l.dnsOverrideDesc;

/// The DNS page's single Hosts entry: it opens the full hub — the record
/// editor, the smart hosts management and the sources — and reads as a plain
/// open row, the hub stating the record counts inside itself. It anchors
/// under the two hosts toggles, and the Mihomo additional-parameter section
/// exists only where the app owns a Mihomo core.
class _HostsHubItem extends StatelessWidget {
  const _HostsHubItem();

  @override
  Widget build(BuildContext context) => ListItem.open(
    leading: const GlyphIcon(AppGlyphs.fileText),
    title: const Text('Hosts'),
    widget: const SmartHostsView(),
  );
}

class DnsView extends OverrideView<DnsOverrideKey, Dns> {
  /// The keys written over the DNS of every subscription and file profile.
  const DnsView({super.key})
    : super(
        spec: const _DnsOverrideSpec(
          PatchOverrideTarget(
            get: _patchDns,
            set: _setPatchDns,
            description: _patchDnsDescription,
          ),
        ),
      );

  DnsView.profile(int profileId, {super.key, bool preserveEmpty = false})
    : super(
        spec: _ProfileDnsOverrideSpec(
          ProfileOverrideTarget(
            profileId,
            get: _profileDns,
            set: _setProfileDns,
            preserveEmpty: preserveEmpty,
            issues: customProfileIssuesProvider(
              profileId,
            ).select((state) => state.dns),
          ),
        ),
      );
}

class _DnsOverrideSpec extends OverrideSpec<DnsOverrideKey, Dns> {
  const _DnsOverrideSpec(this.target);

  @override
  final OverrideTarget<DnsOverrideKey, Dns> target;

  @override
  String title(AppLocalizations l) => 'DNS';

  // The listen routing mark is not a DNS row of this view; the network page
  // owns the routing mark.
  @override
  List<DnsOverrideKey> get values => [
    for (final key in DnsOverrideKey.values)
      if (key != DnsOverrideKey.listenRoutingMark) key,
  ];

  @override
  String get yamlSection => 'dns';

  @override
  NullStatusIllustration get illustration => NullStatusIllustration.dns;

  @override
  Dns get defaults => defaultDns;

  @override
  String sectionOf(DnsOverrideKey key, AppLocalizations l) => key.section(l);

  // Every DNS row wears the icon that says what it touches: the DNS mark
  // for the resolution itself, the network ones for addresses and routes,
  // the file ones for the hosts, and the control ones for the modes.
  @override
  Glyph? glyphOf(DnsOverrideKey key) => switch (key) {
    DnsOverrideKey.enable => AppGlyphs.dns,
    DnsOverrideKey.listen => AppGlyphs.network,
    DnsOverrideKey.listenRoutingMark => AppGlyphs.network,
    DnsOverrideKey.useHosts => AppGlyphs.fileText,
    DnsOverrideKey.useSystemHosts => AppGlyphs.files,
    DnsOverrideKey.ipv6 => AppGlyphs.globe,
    DnsOverrideKey.ipv6Timeout => AppGlyphs.clock,
    DnsOverrideKey.respectRules => AppGlyphs.rules,
    DnsOverrideKey.preferH3 => AppGlyphs.bolt,
    DnsOverrideKey.cacheAlgorithm => AppGlyphs.cpu,
    DnsOverrideKey.cacheMaxSize => AppGlyphs.dataUsage,
    DnsOverrideKey.enhancedMode => AppGlyphs.shuffle,
    DnsOverrideKey.fakeIpRange => AppGlyphs.target,
    DnsOverrideKey.fakeIpRange6 => AppGlyphs.target,
    DnsOverrideKey.fakeIpFilter => AppGlyphs.filter,
    DnsOverrideKey.fakeIpFilterMode => AppGlyphs.sliders,
    DnsOverrideKey.fakeIpTtl => AppGlyphs.clock,
    DnsOverrideKey.fakeIpDisableMapping => AppGlyphs.block,
    DnsOverrideKey.defaultNameserver => AppGlyphs.dns,
    DnsOverrideKey.nameserverPolicy => AppGlyphs.rules,
    DnsOverrideKey.nameserver => AppGlyphs.dns,
    DnsOverrideKey.fallback => AppGlyphs.shuffle,
    DnsOverrideKey.fallbackLazyQuery => AppGlyphs.latency,
    DnsOverrideKey.proxyServerNameserver => AppGlyphs.vpn,
    DnsOverrideKey.proxyServerNameserverPolicy => AppGlyphs.vpn,
    DnsOverrideKey.directNameserver => AppGlyphs.wifi,
    DnsOverrideKey.directNameserverFollowPolicy => AppGlyphs.wifi,
    DnsOverrideKey.fallbackFilterGeoip => AppGlyphs.locate,
    DnsOverrideKey.fallbackFilterGeoipCode => AppGlyphs.matchCase,
    DnsOverrideKey.fallbackFilterGeosite => AppGlyphs.globe,
    DnsOverrideKey.fallbackFilterIpcidr => AppGlyphs.target,
    DnsOverrideKey.fallbackFilterDomain => AppGlyphs.textShort,
  };

  @override
  String label(DnsOverrideKey key, AppLocalizations l) => key.label(l);

  @override
  ConfigLabel? description(DnsOverrideKey key) => key.description;

  @override
  List<Widget> underKey(DnsOverrideKey key, AppLocalizations l) =>
      // The hub anchors under the second hosts toggle, beside the two rows
      // that decide whether hosts resolution runs at all.
      key == DnsOverrideKey.useSystemHosts
          ? const [_HostsHubItem()]
          : const [];

  @override
  List<Widget> hostedRows(Set<DnsOverrideKey> listed, AppLocalizations l) => [
    // With the anchor key not listed there is nothing to hang the hub under,
    // and it falls back to the bottom of the list.
    if (!listed.contains(DnsOverrideKey.useSystemHosts))
      generateSection(items: const [_HostsHubItem()]),
    if (system.isWindows)
      // The matching algorithm and the fake-ip store live here as first-class
      // rows — dropdown and switch — with no add-parameter button.
      const DnsCoreFieldsSection(),
  ];

  @override
  OverrideField<Dns> fieldOf(DnsOverrideKey key) => switch (key) {
    DnsOverrideKey.enable => ToggleOverrideField(
      (dns) => dns.enable,
      (dns, value) => dns.copyWith(enable: value),
    ),
    DnsOverrideKey.listen => TextOverrideField(
      (dns) => dns.listen,
      (dns, value) => dns.copyWith(listen: value),
      maxLength: TextInputLimits.dnsListen,
      validator: validateListenAddress,
    ),
    DnsOverrideKey.listenRoutingMark => NumberOverrideField(
      (dns) => dns.listenRoutingMark,
      (dns, value) => dns.copyWith(listenRoutingMark: value),
    ),
    DnsOverrideKey.useHosts => ToggleOverrideField(
      (dns) => dns.useHosts,
      (dns, value) => dns.copyWith(useHosts: value),
    ),
    DnsOverrideKey.useSystemHosts => ToggleOverrideField(
      (dns) => dns.useSystemHosts,
      (dns, value) => dns.copyWith(useSystemHosts: value),
    ),
    DnsOverrideKey.ipv6 => ToggleOverrideField(
      (dns) => dns.ipv6,
      (dns, value) => dns.copyWith(ipv6: value),
    ),
    DnsOverrideKey.ipv6Timeout => NumberOverrideField(
      (dns) => dns.ipv6Timeout,
      (dns, value) => dns.copyWith(ipv6Timeout: value),
    ),
    DnsOverrideKey.respectRules => ToggleOverrideField(
      (dns) => dns.respectRules,
      (dns, value) => dns.copyWith(respectRules: value),
    ),
    DnsOverrideKey.preferH3 => ToggleOverrideField(
      (dns) => dns.preferH3,
      (dns, value) => dns.copyWith(preferH3: value),
    ),
    DnsOverrideKey.cacheAlgorithm => OptionsOverrideField(
      DnsCacheAlgorithm.values,
      (dns) => dns.cacheAlgorithm,
      (dns, value) => dns.copyWith(cacheAlgorithm: value),
    ),
    DnsOverrideKey.cacheMaxSize => NumberOverrideField(
      (dns) => dns.cacheMaxSize,
      (dns, value) => dns.copyWith(cacheMaxSize: value),
    ),
    DnsOverrideKey.enhancedMode => OptionsOverrideField(
      _enhancedModes,
      (dns) => dns.enhancedMode,
      (dns, value) => dns.copyWith(enhancedMode: value),
      labelOf: _enhancedModeValue,
    ),
    DnsOverrideKey.fakeIpRange => TextOverrideField(
      (dns) => dns.fakeIpRange,
      (dns, value) => dns.copyWith(fakeIpRange: value),
      maxLength: TextInputLimits.cidr,
      validator: validateCidr,
    ),
    DnsOverrideKey.fakeIpRange6 => TextOverrideField(
      (dns) => dns.fakeIpRange6,
      (dns, value) => dns.copyWith(fakeIpRange6: value),
      maxLength: TextInputLimits.cidr,
      validator: validateCidr,
    ),
    DnsOverrideKey.fakeIpFilter => ListOverrideField(
      (dns) => dns.fakeIpFilter,
      (dns, value) => dns.copyWith(fakeIpFilter: value),
      itemMaxLength: TextInputLimits.domain,
    ),
    DnsOverrideKey.fakeIpFilterMode => OptionsOverrideField(
      FakeIpFilterMode.values,
      (dns) => dns.fakeIpFilterMode,
      (dns, value) => dns.copyWith(fakeIpFilterMode: value),
    ),
    DnsOverrideKey.fakeIpTtl => NumberOverrideField(
      (dns) => dns.fakeIpTtl,
      (dns, value) => dns.copyWith(fakeIpTtl: value),
    ),
    DnsOverrideKey.fakeIpDisableMapping => ToggleOverrideField(
      (dns) => dns.fakeIpDisableMapping,
      (dns, value) => dns.copyWith(fakeIpDisableMapping: value),
    ),
    DnsOverrideKey.defaultNameserver => ListOverrideField(
      (dns) => dns.defaultNameserver,
      (dns, value) => dns.copyWith(defaultNameserver: value),
      itemMaxLength: TextInputLimits.dnsServer,
    ),
    DnsOverrideKey.nameserverPolicy => _PolicyField(
      (dns) => dns.nameserverPolicy,
      (dns, value) => dns.copyWith(nameserverPolicy: value),
    ),
    DnsOverrideKey.nameserver => ListOverrideField(
      (dns) => dns.nameserver,
      (dns, value) => dns.copyWith(nameserver: value),
      itemMaxLength: TextInputLimits.dnsServer,
    ),
    DnsOverrideKey.fallback => ListOverrideField(
      (dns) => dns.fallback,
      (dns, value) => dns.copyWith(fallback: value),
      itemMaxLength: TextInputLimits.dnsServer,
    ),
    DnsOverrideKey.fallbackLazyQuery => ToggleOverrideField(
      (dns) => dns.fallbackLazyQuery,
      (dns, value) => dns.copyWith(fallbackLazyQuery: value),
    ),
    DnsOverrideKey.proxyServerNameserver => ListOverrideField(
      (dns) => dns.proxyServerNameserver,
      (dns, value) => dns.copyWith(proxyServerNameserver: value),
      itemMaxLength: TextInputLimits.dnsServer,
    ),
    DnsOverrideKey.proxyServerNameserverPolicy => _PolicyField(
      (dns) => dns.proxyServerNameserverPolicy,
      (dns, value) => dns.copyWith(proxyServerNameserverPolicy: value),
    ),
    DnsOverrideKey.directNameserver => ListOverrideField(
      (dns) => dns.directNameserver,
      (dns, value) => dns.copyWith(directNameserver: value),
      itemMaxLength: TextInputLimits.dnsServer,
    ),
    DnsOverrideKey.directNameserverFollowPolicy => ToggleOverrideField(
      (dns) => dns.directNameserverFollowPolicy,
      (dns, value) => dns.copyWith(directNameserverFollowPolicy: value),
    ),
    DnsOverrideKey.fallbackFilterGeoip => ToggleOverrideField(
      (dns) => dns.fallbackFilter.geoip,
      (dns, value) => dns.copyWith.fallbackFilter(geoip: value),
    ),
    DnsOverrideKey.fallbackFilterGeoipCode => TextOverrideField(
      (dns) => dns.fallbackFilter.geoipCode,
      (dns, value) => dns.copyWith.fallbackFilter(geoipCode: value),
      maxLength: TextInputLimits.geoIpCode,
    ),
    DnsOverrideKey.fallbackFilterGeosite => ListOverrideField(
      (dns) => dns.fallbackFilter.geosite,
      (dns, value) => dns.copyWith.fallbackFilter(geosite: value),
      itemMaxLength: TextInputLimits.geoSite,
    ),
    DnsOverrideKey.fallbackFilterIpcidr => ListOverrideField(
      (dns) => dns.fallbackFilter.ipcidr,
      (dns, value) => dns.copyWith.fallbackFilter(ipcidr: value),
      itemMaxLength: TextInputLimits.cidr,
      itemValidator: validateCidr,
    ),
    DnsOverrideKey.fallbackFilterDomain => ListOverrideField(
      (dns) => dns.fallbackFilter.domain,
      (dns, value) => dns.copyWith.fallbackFilter(domain: value),
      itemMaxLength: TextInputLimits.domain,
    ),
  };
}

class _ProfileDnsOverrideSpec extends _DnsOverrideSpec
    with OverrideQuickEdit<DnsOverrideKey, Dns> {
  const _ProfileDnsOverrideSpec(super.target);

  // The custom profile's DNS page hosts neither the hub nor the additional
  // parameters: both belong to the app-wide page.
  @override
  List<Widget> underKey(DnsOverrideKey key, AppLocalizations l) => const [];

  @override
  List<Widget> hostedRows(Set<DnsOverrideKey> listed, AppLocalizations l) =>
      const [];

  @override
  String overrideYaml(Dns model, Set<DnsOverrideKey> keys) =>
      model.overrideYaml(keys, keepEmpty: !target.emptyCancels);

  @override
  _DnsState applyOverrideYaml(Dns model, String content) {
    final result = model.applyOverrideYaml(content);
    return (model: result.dns, keys: result.keys);
  }

  @override
  EditorSchema get schema => EditorSchema.dns;
}

class _PolicyField extends ValueOverrideField<Dns, Map<String, String>> {
  const _PolicyField(super.select, super.update);

  @override
  Widget build(
    OverrideModel<Dns> model, {
    required ConfigLabel title,
    Widget? leading,
  }) {
    return _PolicyItem(
      model: model,
      title: title,
      leading: leading,
      select: select,
      update: update,
    );
  }
}

class _PolicyItem extends ConsumerWidget {
  const _PolicyItem({
    required this.model,
    required this.title,
    this.leading,
    required this.select,
    required this.update,
  });

  final OverrideModel<Dns> model;
  final ConfigLabel title;
  final Widget? leading;
  final Map<String, String> Function(Dns dns) select;
  final Dns Function(Dns dns, Map<String, String> value) update;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final title = this.title(appLocalizations);
    final policy = ref.watch(model.selectModel(select));
    return ListItem.open(
      leading: leading,
      title: Text(title),
      subtitle: Text(
        policy.isEmpty
            ? appLocalizations.none
            : appLocalizations.itemsCount(policy.length),
      ),
      widget: MapEditView(
        title: title,
        entries: policy,
        keyMaxLength: TextInputLimits.domain,
        valueMaxLength: TextInputLimits.dnsServer,
        titleBuilder: (item) => Text(item.key),
        subtitleBuilder: (item) => Text(item.value),
      ),
      onChanged: (value) {
        if (value is! Map) {
          return;
        }
        final next = Map<String, String>.from(value);
        if (!mapEquals(next, policy)) {
          model.modelWriter(update)(ref, next);
        }
      },
    );
  }
}
