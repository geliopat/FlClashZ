import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/config/override.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:intl/intl.dart';

// The four keys below have no translated description yet, so their caption
// borrows the entry from the YAML key catalog, the single source of truth
// for these explanations. The label callback has no BuildContext, so the
// language comes from the locale the app loaded at startup.
String _yamlTunDescription(String path) => yamlSettingDescription(
  path, russian: (Intl.defaultLocale ?? '').startsWith('ru'),
);

extension on TunOverrideKey {
  String label(AppLocalizations l) => switch (this) {
    TunOverrideKey.mtu => 'MTU',
    TunOverrideKey.congestionController => l.congestionController,
    TunOverrideKey.strictRoute => l.strictRoute,
    TunOverrideKey.routeAddress => l.routeAddress,
    TunOverrideKey.routeExcludeAddress => l.routeExcludeAddress,
    TunOverrideKey.dnsHijack => l.dnsHijacking,
    TunOverrideKey.udpTimeout => l.udpTimeout,
    TunOverrideKey.disableIcmpForwarding => l.disableIcmpForwarding,
    TunOverrideKey.gso => 'GSO',
    TunOverrideKey.includeInterface => l.includeInterface,
    TunOverrideKey.excludeInterface => l.excludeInterface,
    TunOverrideKey.includeUid => l.includeUid,
    TunOverrideKey.excludeUid => l.excludeUid,
    TunOverrideKey.excludeSrcPort => l.excludeSrcPort,
    TunOverrideKey.excludeDstPort => l.excludeDstPort,
  };

  ConfigLabel? get description => switch (this) {
    TunOverrideKey.mtu => (l) => _yamlTunDescription('tun.mtu'),
    TunOverrideKey.routeAddress => (l) => _yamlTunDescription('tun.route-address'),
    TunOverrideKey.routeExcludeAddress => (l) => _yamlTunDescription('tun.route-exclude-address'),
    TunOverrideKey.gso => (l) => _yamlTunDescription('tun.gso'),
    TunOverrideKey.congestionController => (l) => l.congestionControllerDesc,
    TunOverrideKey.strictRoute => (l) => l.strictRouteDesc,
    TunOverrideKey.dnsHijack => (l) => l.dnsHijackDesc,
    TunOverrideKey.udpTimeout => (l) => l.udpTimeoutDesc,
    TunOverrideKey.disableIcmpForwarding => (l) => l.disableIcmpForwardingDesc,
    TunOverrideKey.includeInterface => (l) => l.includeInterfaceDesc,
    TunOverrideKey.excludeInterface => (l) => l.excludeInterfaceDesc,
    TunOverrideKey.includeUid => (l) => l.includeUidDesc,
    TunOverrideKey.excludeUid => (l) => l.excludeUidDesc,
    TunOverrideKey.excludeSrcPort => (l) => l.excludeSrcPortDesc,
    TunOverrideKey.excludeDstPort => (l) => l.excludeDstPortDesc,
  };
}

// Where sing-tun reads each key on Windows: the strict-route toggle belongs
// to its Windows routing; the Linux-only ones stay hidden behind its device
// setup and routing rules.
bool _isRead(TunOverrideKey key) => switch (key) {
  TunOverrideKey.gso ||
  TunOverrideKey.includeInterface ||
  TunOverrideKey.excludeInterface ||
  TunOverrideKey.includeUid ||
  TunOverrideKey.excludeUid ||
  TunOverrideKey.excludeSrcPort ||
  TunOverrideKey.excludeDstPort => false,
  _ => true,
};

const _maxUid = 0xFFFFFFFF;

const _maxPort = 65535;

List<TunOverrideKey> _tunOverrideKeys() => [
  for (final key in TunOverrideKey.values)
    if (_isRead(key)) key,
];

typedef _TunState = OverrideState<TunOverrideKey, ProfileTun>;

_TunState _patchTun(PatchClashConfig config) =>
    (model: config.tunOverride, keys: config.tunOverrideKeys);

PatchClashConfig _setPatchTun(PatchClashConfig config, _TunState state) =>
    config.copyWith(tunOverride: state.model, tunOverrideKeys: state.keys);

_TunState _profileTun(ProfileOverrides overrides) =>
    (model: overrides.tun, keys: overrides.tunOverrideKeys);

ProfileOverrides _setProfileTun(ProfileOverrides overrides, _TunState state) =>
    overrides.copyWith(tun: state.model, tunOverrideKeys: state.keys);

String _patchTunDescription(AppLocalizations l) => l.tunOverrideDesc;

String _profileTunDescription(AppLocalizations l) => l.profileTunSettingsDesc;

OverrideSpec<TunOverrideKey, ProfileTun> appTunOverrideSpec() =>
    const _TunOverrideSpec(
      PatchOverrideTarget(
        get: _patchTun,
        set: _setPatchTun,
        description: _patchTunDescription,
      ),
    );

class TunView extends OverrideView<TunOverrideKey, ProfileTun> {
  TunView(int profileId, {super.key})
    : super(
        spec: _TunOverrideSpec(
          ProfileOverrideTarget(
            profileId,
            get: _profileTun,
            set: _setProfileTun,
            description: _profileTunDescription,
          ),
        ),
      );
}

ListOverrideField<ProfileTun> _numbersField(
  List<int> Function(ProfileTun tun) select,
  ProfileTun Function(ProfileTun tun, List<int> value) update, {
  required ConfigLabel label,
  required int min,
  required int max,
}) {
  return ListOverrideField(
    (tun) => [for (final number in select(tun)) '$number'],
    (tun, value) =>
        update(tun, [for (final item in value) int.parse(item.trim())]),
    itemMaxLength: '$max'.length,
    itemValidator: (value, l) {
      final number = int.tryParse(value?.trim() ?? '');
      if (number == null) {
        return l.numberTip(label(l));
      }
      return number < min || number > max
          ? l.numberRangeTip(label(l), '$min', '$max')
          : null;
    },
  );
}

class _TunOverrideSpec extends OverrideSpec<TunOverrideKey, ProfileTun> {
  const _TunOverrideSpec(this.target);

  @override
  final OverrideTarget<TunOverrideKey, ProfileTun> target;

  @override
  String title(AppLocalizations l) => l.tun;

  @override
  String get yamlSection => 'tun';

  @override
  List<TunOverrideKey> get values => _tunOverrideKeys();

  @override
  NullStatusIllustration get illustration => NullStatusIllustration.tun;

  @override
  ProfileTun get defaults => defaultProfileTun;

  @override
  String label(TunOverrideKey key, AppLocalizations l) => key.label(l);

  @override
  ConfigLabel? description(TunOverrideKey key) => key.description;

  // Every TUN row wears the icon that says what it touches: the size and
  // speed marks for the packet fields, the lock for the strict route, the
  // interface and account pairs for the include and exclude lists.
  @override
  Glyph? glyphOf(TunOverrideKey key) => switch (key) {
    TunOverrideKey.mtu => AppGlyphs.textSize,
    TunOverrideKey.congestionController => AppGlyphs.speed,
    TunOverrideKey.strictRoute => AppGlyphs.lock,
    TunOverrideKey.routeAddress => AppGlyphs.locate,
    TunOverrideKey.routeExcludeAddress => AppGlyphs.block,
    TunOverrideKey.dnsHijack => AppGlyphs.swap,
    TunOverrideKey.udpTimeout => AppGlyphs.clock,
    TunOverrideKey.disableIcmpForwarding => AppGlyphs.wifiOff,
    TunOverrideKey.gso => AppGlyphs.cpu,
    TunOverrideKey.includeInterface => AppGlyphs.wifi,
    TunOverrideKey.excludeInterface => AppGlyphs.wifiOff,
    TunOverrideKey.includeUid => AppGlyphs.account,
    TunOverrideKey.excludeUid => AppGlyphs.account,
    TunOverrideKey.excludeSrcPort => AppGlyphs.connections,
    TunOverrideKey.excludeDstPort => AppGlyphs.connections,
  };

  @override
  OverrideField<ProfileTun> fieldOf(TunOverrideKey key) => switch (key) {
    TunOverrideKey.mtu => NumberOverrideField(
      (tun) => tun.mtu,
      (tun, value) => tun.copyWith(mtu: value),
      min: minTunMtu,
      max: maxTunMtu,
    ),
    TunOverrideKey.congestionController => OptionsOverrideField(
      congestionControllers,
      (tun) => tun.congestionController,
      (tun, value) => tun.copyWith(congestionController: value),
    ),
    TunOverrideKey.strictRoute => ToggleOverrideField(
      (tun) => tun.strictRoute,
      (tun, value) => tun.copyWith(strictRoute: value),
    ),
    TunOverrideKey.routeAddress => ListOverrideField(
      (tun) => tun.routeAddress,
      (tun, value) => tun.copyWith(routeAddress: value),
      itemMaxLength: TextInputLimits.cidr,
      itemValidator: validateCidr,
    ),
    TunOverrideKey.routeExcludeAddress => ListOverrideField(
      (tun) => tun.routeExcludeAddress,
      (tun, value) => tun.copyWith(routeExcludeAddress: value),
      itemMaxLength: TextInputLimits.cidr,
      itemValidator: validateCidr,
    ),
    TunOverrideKey.dnsHijack => ListOverrideField(
      (tun) => tun.dnsHijack,
      (tun, value) => tun.copyWith(dnsHijack: value),
      itemMaxLength: TextInputLimits.dnsListen,
    ),
    TunOverrideKey.udpTimeout => NumberOverrideField(
      (tun) => tun.udpTimeout,
      (tun, value) => tun.copyWith(udpTimeout: value),
      min: 1,
    ),
    TunOverrideKey.disableIcmpForwarding => ToggleOverrideField(
      (tun) => tun.disableIcmpForwarding,
      (tun, value) => tun.copyWith(disableIcmpForwarding: value),
    ),
    TunOverrideKey.gso => ToggleOverrideField(
      (tun) => tun.gso,
      (tun, value) => tun.copyWith(gso: value),
    ),
    TunOverrideKey.includeInterface => ListOverrideField(
      (tun) => tun.includeInterface,
      (tun, value) => tun.copyWith(includeInterface: value),
      itemMaxLength: TextInputLimits.name,
    ),
    TunOverrideKey.excludeInterface => ListOverrideField(
      (tun) => tun.excludeInterface,
      (tun, value) => tun.copyWith(excludeInterface: value),
      itemMaxLength: TextInputLimits.name,
    ),
    TunOverrideKey.includeUid => _numbersField(
      (tun) => tun.includeUid,
      (tun, value) => tun.copyWith(includeUid: value),
      label: key.label,
      min: 0,
      max: _maxUid,
    ),
    TunOverrideKey.excludeUid => _numbersField(
      (tun) => tun.excludeUid,
      (tun, value) => tun.copyWith(excludeUid: value),
      label: key.label,
      min: 0,
      max: _maxUid,
    ),
    TunOverrideKey.excludeSrcPort => _numbersField(
      (tun) => tun.excludeSrcPort,
      (tun, value) => tun.copyWith(excludeSrcPort: value),
      label: key.label,
      min: 1,
      max: _maxPort,
    ),
    TunOverrideKey.excludeDstPort => _numbersField(
      (tun) => tun.excludeDstPort,
      (tun, value) => tun.copyWith(excludeDstPort: value),
      label: key.label,
      min: 1,
      max: _maxPort,
    ),
  };
}
