import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/config/override.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The standalone Mihomo page is gone. One storage, lock and edit machinery
/// stays here and hands each destination its own rows, so a key keeps writing
/// the same profile YAML from the page that owns its subject.
typedef AdditionalMihomoSnapshot = ({
  bool sourcePending,
  bool invalid,
  Map<String, Object> local,
  Map<String, dynamic> explicit,
  Map<String, dynamic> defaults,
  List<String> listed,
  List<String> absent,
});

class AdditionalMihomoEditor {
  const AdditionalMihomoEditor({
    required this.profileId,
    this.destination,
  });
  final int profileId;
  /// The destination whose keys the add-parameter rows enumerate. A host page
  /// that only renders a first-class row of one key passes none: the machinery
  /// still reads ownership and writes the same profile YAML.
  final AdditionalMihomoDestination? destination;

  /// The plain-language name of a field. Every option row carries a name a
  /// user understands; the identifier travels in the description line.
  String title(String path, AppLocalizations l) => switch (path) {
    'inbound-tfo' => l.forkInboundTfo,
    'lan-allowed-ips' => l.forkLanAllowedIps,
    'lan-disallowed-ips' => l.forkLanDisallowedIps,
    'bind-address' => l.forkBindAddress,
    'geosite-matcher' => l.forkGeositeMatcher,
    'etag-support' => l.forkEtagSupport,
    'profile.store-fake-ip' => l.forkStoreFakeIp,
    'experimental.dialer-ip4p-convert' => l.forkDialerIp4pConvert,
    'tun.inet6-address' => l.forkTunInet6Address,
    'tun.loopback-address' => l.forkTunLoopbackAddress,
    'tun.endpoint-independent-nat' => l.forkTunEndpointIndependentNat,
    'tun.icmp-timeout' => l.forkTunIcmpTimeout,
    'tun.dns-mode' => l.dnsMode,
    _ => path,
  };

  /// The second line of a row, shown in the list caption style and closed by
  /// the setting's own identifier in parentheses.
  String description(String path, AppLocalizations l) => switch (path) {
    'inbound-tfo' => l.forkInboundTfoDesc,
    'lan-allowed-ips' => l.forkLanAllowedIpsDesc,
    'lan-disallowed-ips' => l.forkLanDisallowedIpsDesc,
    'bind-address' => l.forkBindAddressDesc,
    'geosite-matcher' => l.forkGeositeMatcherDesc,
    'etag-support' => l.forkEtagSupportDesc,
    'profile.store-fake-ip' => l.forkStoreFakeIpDesc,
    'experimental.dialer-ip4p-convert' => l.forkDialerIp4pConvertDesc,
    'tun.inet6-address' => l.forkTunInet6AddressDesc,
    'tun.loopback-address' => l.forkTunLoopbackAddressDesc,
    'tun.endpoint-independent-nat' => l.forkTunEndpointIndependentNatDesc,
    'tun.icmp-timeout' => l.forkTunIcmpTimeoutDesc,
    'tun.dns-mode' => l.forkTunDnsModeDesc,
    _ => path,
  };

  /// The line a row's description ends with: the YAML path for a core field.
  String identifierOf(String path) => '($path)';

  bool _belongs(String path) =>
      destination != null && additionalMihomoDestinations[path] == destination;

  void _save(WidgetRef ref, String path, Object? value, {bool remove = false}) {
    ref.read(profilesProvider.notifier).updateProfile(profileId, (profile) {
      final next = decodeAdditionalSettings(profile.overrides.additionalSettingsYaml);
      if (remove) {
        next.remove(path);
      } else {
        next[path] = validateAdditionalValue(path, value);
      }
      return profile.copyWith(overrides: profile.overrides.copyWith(
        additionalSettingsYaml: next.isEmpty ? '' : yaml.encode(next),
      ));
    });
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, String path, Object? value) async {
    final l = context.appLocalizations;
    final kind = additionalMihomoKeys[path]!;
    if (kind == MihomoValueKind.boolean) {
      // The boolean pick opens as the side sheet every other choice in the
      // app carries, instead of a centered dialog.
      final selected = await showSheet<bool>(context: context, builder: (ctx) =>
        SelectionSheet<bool>(
          title: title(path, l),
          sections: [
            const SelectionSection<bool>(items: [true, false]),
          ],
          labelBuilder: (option) => inheritedOverrideValueLabel(option,
            russian: Localizations.localeOf(ctx).languageCode == 'ru'),
          selectedOf: (_) => null,
          onSelected: (option) => Navigator.of(ctx).pop(option),
        ));
      if (selected != null && context.mounted) _save(ref, path, selected);
      return;
    }

    // geosite-matcher never reaches here: the DNS page owns the matcher as a
    // first-class dropdown row, so the generic editors have no path to it.
    final controller = TextEditingController(text: value is List ? value.join('\n') : value?.toString() ?? '');
    try {
      final result = await showDialog<Object>(context: context, builder: (ctx) {
        String? error;
        return StatefulBuilder(builder: (ctx, setState) => AlertDialog(
          title: Text(title(path, l)),
          content: SizedBox(width: 360, child: TextField(controller: controller,
            autofocus: true, maxLines: kind == MihomoValueKind.strings ? 5 : 1,
            decoration: InputDecoration(errorText: error))),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(ctx.appLocalizations.cancel)),
            TextButton(onPressed: () {
              try {
                final raw = controller.text;
                final parsed = switch (kind) {
                  MihomoValueKind.integer => int.tryParse(raw.trim()),
                  MihomoValueKind.strings => raw.split('\n').map((v) => v.trim()).where((v) => v.isNotEmpty).toList(),
                  _ => raw.trim(),
                };
                Navigator.pop(ctx, validateAdditionalValue(path, parsed));
              } catch (_) {
                setState(() => error = ctx.appLocalizations.forkInvalidValue);
              }
            }, child: Text(ctx.appLocalizations.confirm)),
          ],
        ));
      });
      if (result != null && context.mounted) _save(ref, path, result);
    } finally {
      controller.dispose();
    }
  }

  Future<void> _takeOver(
    BuildContext context,
    WidgetRef ref,
    String path, {
    void Function(WidgetRef ref, Object? value)? onAgreed,
  }) async {
    final agreed = await dialogs.showMessage(
      title: context.appLocalizations.managedByProvider,
      message: TextSpan(text: context.appLocalizations.managedByProviderTip),
      confirmText: context.appLocalizations.takeOver,
    );
    if (agreed != true || !context.mounted) return;
    if (ref.read(currentProfileIdProvider) != profileId) return;
    final latest = snapshot(ref, watch: false);
    if (latest.invalid ||
        latest.sourcePending ||
        latest.local.containsKey(path)) {
      return;
    }
    final source = additionalSourceOf(latest.explicit, path);
    if (!source.present) return;
    // A row that already owns its control - the DNS mode dropdown - claims the
    // subscription's value as the profile's own instead of opening a separate
    // editor; every other key still picks its value through the editor.
    if (onAgreed == null) {
      await _edit(context, ref, path, source.value);
    } else {
      onAgreed(ref, source.value);
    }
  }

  AdditionalMihomoSnapshot snapshot(WidgetRef ref, {required bool watch}) {
    final profile = watch ? ref.watch(profileProvider(profileId)) : ref.read(profileProvider(profileId));
    final sources = watch ? ref.watch(yamlSectionSourcesProvider) : ref.read(yamlSectionSourcesProvider);
    final sameSource = sources?.profileId == profileId;
    final sourcePending = profile == null || (profile.type != ProfileType.custom &&
        profile.extendType != ExtendType.script && !sameSource);
    final explicit = sameSource ? sources!.explicit : const <String, dynamic>{};
    final defaults = sameSource ? sources!.defaults : const <String, dynamic>{};
    Map<String, Object> local;
    try {
      local = decodeAdditionalSettings(profile?.overrides.additionalSettingsYaml ?? '');
    } catch (_) {
      return (sourcePending: sourcePending, invalid: true, local: const {},
        explicit: explicit, defaults: defaults, listed: const [], absent: const []);
    }
    final available = additionalMihomoKeys.keys.where(_belongs).toList();
    final listed = available.where((path) =>
      local.containsKey(path) || additionalSourceOf(explicit, path).present).toList();
    return (sourcePending: sourcePending, invalid: false, local: local,
      explicit: explicit, defaults: defaults, listed: listed,
      absent: sourcePending ? const [] : available.where((path) => !listed.contains(path)).toList());
  }

  Object _initial(AdditionalMihomoSnapshot state, String path) {
    final fallback = additionalSourceOf(state.defaults, path);
    var value = fallback.value ?? additionalDefault(additionalMihomoKeys[path]!);
    // The core's own default for dns-mode can be the empty string (its legacy
    // behaviour), which the pinned whitelist rejects. Fall back to the
    // application default instead of refusing to open the editor with a
    // FormatException the user never asked for.
    if (path == 'tun.dns-mode' && !tunDnsModes.contains(value)) {
      value = defaultTunDnsMode;
    }
    return validateAdditionalValue(path, value);
  }

  /// Add the validated default for a missing profile-scoped field.
  /// Read current ownership again rather than trusting a stale open sheet.
  void addDefault(BuildContext context, WidgetRef ref, String path) {
    if (!context.mounted || ref.read(currentProfileIdProvider) != profileId) return;
    final state = snapshot(ref, watch: false);
    if (state.invalid || !state.absent.contains(path)) return;
    try {
      _save(ref, path, _initial(state, path));
    } catch (error) {
      dialogs.showNotifier(compactError(error), level: MessageLevel.error);
    }
  }

  /// Every row of [destination]: the inherited and owned values, the note while
  /// a subscription source is still loading, and the row that adds a missing
  /// field. Owned rows keep the lock, the takeover question and the hand-back.
  /// A host page that already renders its own add sheet and its own pending
  /// note passes [addRow] and [pendingRow] as false so nothing appears twice.
  List<Widget> rows(
    BuildContext context,
    WidgetRef ref,
    AdditionalMihomoSnapshot state, {
    bool addRow = true,
    bool pendingRow = true,
  }) {
    final l = context.appLocalizations;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    if (state.invalid) {
      return [ListItem(
        leading: const GlyphIcon(AppGlyphs.warning),
        title: Text(l.forkMihomoInvalidNote))];
    }
    // The add control carries the same look the TUN section's add row
    // carries — the round plus and the accented title — and the choice
    // opens as the side sheet every other pick in the app carries.
    final Future<void> Function()? handleAdd =
        addRow && !state.sourcePending && state.absent.isNotEmpty
        ? () async {
            final selected = await showSheet<String>(
              context: context,
              builder: (ctx) => SelectionSheet<String>(
                title: ctx.appLocalizations.forkMihomoAddParameter,
                sections: [
                  SelectionSection<String>(
                    items: state.absent,
                    subtitleBuilder: (context, path) =>
                        description(path, context.appLocalizations),
                  ),
                ],
                labelBuilder: (path) => title(path, context.appLocalizations),
                selectedOf: (_) => null,
                onSelected: (path) => Navigator.of(ctx).pop(path),
              ),
            );
            if (selected == null || !context.mounted) return;
            final latest = snapshot(ref, watch: false);
            if (latest.invalid || !latest.absent.contains(selected)) return;
            try {
              await _edit(context, ref, selected, _initial(latest, selected));
            } catch (error) {
              if (context.mounted) {
                dialogs.showNotifier(compactError(error), level: MessageLevel.error);
              }
            }
          }
        : null;
    return [
      for (final path in state.listed)
        Builder(key: ValueKey(path), builder: (context) {
          final source = additionalSourceOf(state.explicit, path);
          final owned = state.local.containsKey(path);
          final value = owned ? state.local[path] : source.value;
          final label = inheritedOverrideValueLabel(value, russian: ru);
          // An owned boolean flips in place with the shared switch, the
          // same control every other boolean row carries; only the add
          // flow still asks for the value through a dialog.
          final flipsInPlace =
              owned && additionalMihomoKeys[path] == MihomoValueKind.boolean;
          final row = ListItem(
            // A boolean value carries a switch, live or read-only; the row
            // takes the control padding so that switch lines up with the
            // switches of every other settings page.
            padding: value is bool
                ? listControlRowPadding
                : const EdgeInsets.symmetric(horizontal: 16),
            leading: const GlyphIcon(AppGlyphs.sliders),
            title: Text(title(path, l)),
            subtitle: Text('${description(path, l)} ${identifierOf(path)}'),
            trailing: flipsInPlace
                ? CommonSwitch(
                    value: value == true,
                    onChanged: (next) => _save(ref, path, next),
                  )
                : SettingValue(value: value, label: label),
            onTap: source.present && !owned
                ? () => _takeOver(context, ref, path)
                : flipsInPlace
                    ? () => _save(ref, path, value != true)
                    : () => _edit(context, ref, path, value),
          );
          if (source.present && !owned) {
            return TitleBadge(badge: const SettingLock(locked: true), child: row);
          }
          return ManagedSettingRegion(
            locked: false, releasable: owned,
            showsOpenLock: source.present,
            onTakeOver: () {}, onRelease: () => _save(ref, path, null, remove: true),
            child: row,
          );
        }),
      if (pendingRow && state.sourcePending)
        ListItem(
          leading: const GlyphIcon(AppGlyphs.info),
          title: Text(l.forkMihomoPendingNote)),
      if (handleAdd != null)
        FormRow(
          key: const ValueKey('additional-add'),
          leading: EntryButton.add(onPressed: handleAdd),
          title: l.forkMihomoAddParameter,
          titleStyle: TextStyle(color: context.colorScheme.primary),
          onPressed: handleAdd,
        ),
    ];
  }

  /// The TUN DNS mode row. The Network page owns this as a first-class setting
  /// rather than an additional parameter: it shows the value the subscription
  /// pinned, the value the profile owns, or the application default, and the
  /// free row offers the three values the pinned core accepts as the dropdown
  /// every other options row carries. A subscription's own declaration locks
  /// the row behind the standard takeover question - taking it over claims the
  /// subscription's mode as the profile's first value - and an owned row hands
  /// the value back to the application default through the context menu. The
  /// key has no second home in the additional editor, so this is the single
  /// place it is edited.
  Widget dnsModeRow(
    BuildContext context,
    WidgetRef ref,
    AdditionalMihomoSnapshot state, {
    required bool subscriptionStated,
    required Object? subscriptionValue,
  }) {
    const path = 'tun.dns-mode';
    final l = context.appLocalizations;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final owned = state.local.containsKey(path);
    final value = owned
        ? state.local[path]
        : (subscriptionStated ? subscriptionValue : defaultTunDnsMode);
    // The pinned core accepts exactly three modes, so the free row offers them
    // through the dropdown every other options row carries. A value outside
    // the set (a legacy empty string) falls back to the application default so
    // the picker always shows a checked entry.
    final current =
        tunDnsModes.contains(value) ? value as String : defaultTunDnsMode;
    final row = subscriptionStated && !owned
        ? ListItem(
            leading: const GlyphIcon(AppGlyphs.sliders),
            title: Text(title(path, l)),
            subtitle: Text('${description(path, l)} ${identifierOf(path)}'),
            trailing: SettingValue(
              value: value,
              label: inheritedOverrideValueLabel(value, russian: ru),
            ),
            // Taking the mode over claims the subscription's own mode as the
            // profile's first value; the dropdown then refines it in place, so
            // no separate editor opens.
            onTap: () => _takeOver(
              context,
              ref,
              path,
              onAgreed: (ref, inherited) => _save(
                ref,
                path,
                tunDnsModes.contains(inherited)
                    ? inherited as String
                    : defaultTunDnsMode,
              ),
            ),
          )
        : ListItem<String>.options(
            leading: const GlyphIcon(AppGlyphs.sliders),
            title: Text(title(path, l)),
            subtitle: Text('${description(path, l)} ${identifierOf(path)}'),
            options: tunDnsModes,
            value: current,
            textBuilder: (mode) =>
                inheritedOverrideValueLabel(mode, russian: ru),
            onChanged: (next) {
              if (state.invalid) {
                // The stored additional YAML cannot be decoded; point at the
                // invalid-value notice rather than letting _save throw mid-edit.
                dialogs.showNotifier(
                  l.forkMihomoInvalidNote,
                  level: MessageLevel.error,
                );
                return;
              }
              _save(ref, path, next);
            },
          );
    if (subscriptionStated && !owned) {
      return TitleBadge(
        key: const ValueKey('dns-mode'),
        badge: const SettingLock(locked: true),
        child: row,
      );
    }
    return ManagedSettingRegion(
      key: const ValueKey('dns-mode'),
      locked: false,
      releasable: owned,
      showsOpenLock: subscriptionStated,
      onTakeOver: () {},
      onRelease: () => _save(ref, path, null, remove: true),
      child: row,
    );
  }

  /// The DNS domain matching algorithm as a first-class row on the DNS page.
  /// A subscription that states the key locks it behind the standard takeover
  /// question — taking it over claims the subscription's own matcher as the
  /// profile's first value — the free row refines it through the two-name
  /// dropdown every other options row carries, and the owned row hands the
  /// value back to the application default through the context menu. The key
  /// has no home in the additional editor anymore, so this is the single
  /// place it is edited.
  Widget geositeMatcherRow(
    BuildContext context,
    WidgetRef ref,
    AdditionalMihomoSnapshot state,
  ) {
    const path = 'geosite-matcher';
    final l = context.appLocalizations;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final owned = state.local.containsKey(path);
    final source = additionalSourceOf(state.explicit, path);
    // The pinned core accepts exactly two matchers and starts on succinct, so
    // a value outside the set (a legacy oddity) falls back to the core's own
    // default and the dropdown always shows a checked entry.
    final raw = owned ? state.local[path] : source.value;
    final current = raw is String && geositeMatchers.contains(raw)
        ? raw
        : defaultGeositeMatcher;
    final row = source.present && !owned
        ? ListItem(
            leading: const GlyphIcon(AppGlyphs.sliders),
            title: Text(title(path, l)),
            subtitle: Text('${description(path, l)} ${identifierOf(path)}'),
            trailing: SettingValue(
              value: raw,
              label: inheritedOverrideValueLabel(raw, russian: ru),
            ),
            // Taking the matcher over claims the subscription's own choice as
            // the profile's first value; the dropdown then refines it in
            // place, so no separate editor opens.
            onTap: () => _takeOver(
              context,
              ref,
              path,
              onAgreed: (ref, inherited) => _save(
                ref,
                path,
                inherited is String && geositeMatchers.contains(inherited)
                    ? inherited
                    : defaultGeositeMatcher,
              ),
            ),
          )
        : ListItem<String>.options(
            leading: const GlyphIcon(AppGlyphs.sliders),
            title: Text(title(path, l)),
            subtitle: Text('${description(path, l)} ${identifierOf(path)}'),
            options: geositeMatchers,
            value: current,
            textBuilder: (matcher) => matcher,
            onChanged: (next) {
              if (state.invalid) {
                // The stored additional YAML cannot be decoded; point at the
                // invalid-value notice rather than letting _save throw.
                dialogs.showNotifier(
                  l.forkMihomoInvalidNote,
                  level: MessageLevel.error,
                );
                return;
              }
              _save(ref, path, next);
            },
          );
    if (source.present && !owned) {
      return TitleBadge(
        key: const ValueKey('geosite-matcher'),
        badge: const SettingLock(locked: true),
        child: row,
      );
    }
    return ManagedSettingRegion(
      key: const ValueKey('geosite-matcher'),
      locked: false,
      releasable: owned,
      showsOpenLock: source.present,
      onTakeOver: () {},
      onRelease: () => _save(ref, path, null, remove: true),
      child: row,
    );
  }

  /// The DNS fake-ip store row. Like the DNS mode and the matching algorithm
  /// rows it is a first-class setting rather than an additional parameter: a
  /// subscription that states the key locks it behind the standard takeover
  /// question, a profile-owned value flips in place with the shared switch,
  /// and an unset row flips the application's own false default.
  Widget storeFakeIpRow(
    BuildContext context,
    WidgetRef ref,
    AdditionalMihomoSnapshot state,
  ) {
    const path = 'profile.store-fake-ip';
    final l = context.appLocalizations;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final owned = state.local.containsKey(path);
    final source = additionalSourceOf(state.explicit, path);
    final locked = source.present && !owned;
    final value = owned
        ? state.local[path]
        : source.present
            ? source.value
            : false;
    final row = locked
        ? ListItem(
            // The boolean read-out keeps the switch padding so it lines up
            // with the switch of the free row it turns into after takeover.
            padding: listControlRowPadding,
            leading: const GlyphIcon(AppGlyphs.sliders),
            title: Text(title(path, l)),
            subtitle: Text('${description(path, l)} ${identifierOf(path)}'),
            trailing: SettingValue(
              value: value,
              label: inheritedOverrideValueLabel(value, russian: ru),
            ),
            // Taking the store over claims the subscription's own value as
            // the profile's first value; the switch then flips it in place.
            onTap: () => _takeOver(
              context,
              ref,
              path,
              onAgreed: (ref, inherited) =>
                  _save(ref, path, inherited is bool ? inherited : false),
            ),
          )
        : ListItem(
            padding: listControlRowPadding,
            leading: const GlyphIcon(AppGlyphs.sliders),
            title: Text(title(path, l)),
            subtitle: Text('${description(path, l)} ${identifierOf(path)}'),
            trailing: CommonSwitch(
              value: value == true,
              onChanged: (next) {
                if (state.invalid) {
                  dialogs.showNotifier(
                    l.forkMihomoInvalidNote,
                    level: MessageLevel.error,
                  );
                  return;
                }
                _save(ref, path, next);
              },
            ),
            onTap: () {
              if (state.invalid) {
                dialogs.showNotifier(
                  l.forkMihomoInvalidNote,
                  level: MessageLevel.error,
                );
                return;
              }
              _save(ref, path, value != true);
            },
          );
    if (locked) {
      return TitleBadge(
        key: const ValueKey('store-fake-ip'),
        badge: const SettingLock(locked: true),
        child: row,
      );
    }
    return ManagedSettingRegion(
      key: const ValueKey('store-fake-ip'),
      locked: false,
      releasable: owned,
      showsOpenLock: source.present,
      onTakeOver: () {},
      onRelease: () => _save(ref, path, null, remove: true),
      child: row,
    );
  }

  /// The core's ICMP timeout row on the network tests page. Like the DNS mode
  /// row it is a first-class setting rather than an additional parameter: a
  /// subscription that states the key locks it behind the standard takeover
  /// question, a profile-owned value hands back through the context menu, and
  /// an unset row shows the core's own ten seconds over a picker.
  Widget icmpTimeoutRow(
    BuildContext context,
    WidgetRef ref,
    AdditionalMihomoSnapshot state,
  ) {
    const path = 'tun.icmp-timeout';
    final l = context.appLocalizations;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final owned = state.local.containsKey(path);
    final source = additionalSourceOf(state.explicit, path);
    final stated = source.present && source.value is int;
    final locked = source.present && !owned;
    final value = owned && state.local[path] is int
        ? state.local[path]! as int
        : stated
        ? source.value! as int
        : defaultTunIcmpTimeout;
    String seconds(int next) => ru ? '$next сек.' : '$next s';
    final row = locked
        ? ListItem(
            leading: const GlyphIcon(AppGlyphs.clock),
            title: Text(title(path, l)),
            subtitle: Text('${description(path, l)} ${identifierOf(path)}'),
            trailing: SettingValue(value: value, label: seconds(value)),
            onTap: () => _takeOver(context, ref, path),
          )
        : ListItem<int>.options(
            leading: const GlyphIcon(AppGlyphs.clock),
            title: Text(title(path, l)),
            subtitle: Text('${description(path, l)} ${identifierOf(path)}'),
            options: tunIcmpTimeouts,
            value: value,
            textBuilder: seconds,
            onChanged: (next) {
              if (state.invalid) {
                // The stored additional YAML cannot be decoded; point at the
                // invalid-value notice rather than letting _save throw.
                dialogs.showNotifier(
                  l.forkMihomoInvalidNote,
                  level: MessageLevel.error,
                );
                return;
              }
              _save(ref, path, next);
            },
          );
    if (locked) {
      return TitleBadge(
        key: const ValueKey('icmp-timeout'),
        badge: const SettingLock(locked: true),
        child: row,
      );
    }
    return ManagedSettingRegion(
      key: const ValueKey('icmp-timeout'),
      locked: false,
      releasable: owned,
      showsOpenLock: source.present,
      onTakeOver: () {},
      onRelease: () => _save(ref, path, null, remove: true),
      child: row,
    );
  }
}

/// The DNS page's core-field section: the matching algorithm and the fake-ip
/// store are first-class rows here — the matcher over its two-name dropdown,
/// the store behind the usual switch, each with the lock, takeover and
/// hand-back of every managed row — so the section carries no add-parameter
/// button and no pending dialog: the two keys have no home in the additional
/// lists anymore, which would leave nothing to add.
class DnsCoreFieldsSection extends ConsumerWidget {
  const DnsCoreFieldsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileId = ref.watch(currentProfileIdProvider);
    // Renders nothing until a profile is selected to store into, matching the
    // other additional-field hosts.
    if (profileId == null) return const SizedBox.shrink();
    final l = context.appLocalizations;
    final editor = AdditionalMihomoEditor(profileId: profileId);
    final state = editor.snapshot(ref, watch: true);
    if (state.invalid) {
      return generateSection(
        title: l.forkAdditionalCoreSettings,
        items: editor.rows(context, ref, state),
        footer: l.forkMihomoProfileNote,
      );
    }
    if (state.sourcePending) {
      return generateSection(
        title: l.forkAdditionalCoreSettings,
        items: [
          ListItem(
            leading: const GlyphIcon(AppGlyphs.info),
            title: Text(l.forkMihomoPendingNote),
          ),
        ],
      );
    }
    return generateSection(
      title: l.forkAdditionalCoreSettings,
      items: [
        editor.geositeMatcherRow(context, ref, state),
        editor.storeFakeIpRow(context, ref, state),
      ],
      footer: l.forkMihomoProfileNote,
    );
  }
}

/// One destination's rows as a section inside the page that owns its subject.
/// Renders nothing until a profile is selected to store into, so a page that
/// hosts one of these never has to think about ownership.
class AdditionalMihomoSection extends ConsumerWidget {
  const AdditionalMihomoSection({
    super.key,
    required this.destination,
  });

  final AdditionalMihomoDestination destination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileId = ref.watch(currentProfileIdProvider);
    if (profileId == null) return const SizedBox.shrink();
    final l = context.appLocalizations;
    final editor = AdditionalMihomoEditor(
      profileId: profileId, destination: destination);
    final state = editor.snapshot(ref, watch: true);
    final rows = editor.rows(context, ref, state);
    if (rows.isEmpty) return const SizedBox.shrink();
    return generateSection(
      title: l.forkAdditionalCoreSettings,
      items: rows,
      footer: l.forkMihomoProfileNote,
    );
  }
}
