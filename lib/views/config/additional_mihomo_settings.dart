import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/config/override.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The existing editors retain ownership of their modeled fields. This page
/// lists only remaining fields from the pinned core, using the same profile
/// storage/refresh pipeline and YAML editor rather than a second DNS/TUN UI.
enum AdditionalMihomoSection { general, tun }

class AdditionalMihomoSettingsView extends ConsumerWidget {
  const AdditionalMihomoSettingsView({super.key, required this.profileId});
  final int profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      AdditionalMihomoEditor(profileId: profileId,
        section: AdditionalMihomoSection.general).buildPage(context, ref);
}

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
  const AdditionalMihomoEditor({required this.profileId, required this.section});
  final int profileId;
  final AdditionalMihomoSection section;

  String description(String path, bool ru, AppLocalizations l) => switch (path) {
    'geodata-mode' => ru ? 'Использовать базы DAT вместо MMDB' : 'Use DAT databases instead of MMDB',
    'profile.store-fake-ip' => ru ? 'Сохранять Fake IP между перезапусками' : 'Retain fake IP mappings across restarts',
    'geosite-matcher' => ru ? 'Алгоритм сопоставления доменов' : 'Domain matching algorithm',
    'etag-support' => ru ? 'Проверять изменения удалённых ресурсов' : 'Check remote resource changes',
    'inbound-tfo' => ru ? 'TCP Fast Open для входящих подключений' : 'TCP Fast Open for inbound connections',
    'lan-allowed-ips' => ru ? 'Разрешённые адреса локальной сети' : 'Allowed LAN addresses',
    'lan-disallowed-ips' => ru ? 'Запрещённые адреса локальной сети' : 'Blocked LAN addresses',
    'bind-address' => ru ? 'Адрес прослушивания локальных портов' : 'Bind address for local listeners',
    'experimental.quic-go-disable-gso' => ru ? 'Отключить QUIC GSO (требуется перезапуск ядра)' : 'Disable QUIC GSO (core restart required)',
    'experimental.quic-go-disable-ecn' => ru ? 'Отключить QUIC ECN (требуется перезапуск ядра)' : 'Disable QUIC ECN (core restart required)',
    'experimental.dialer-ip4p-convert' => ru ? 'Преобразовывать адреса IP4P' : 'Convert IP4P addresses',
    'tun.inet6-address' => ru ? 'IPv6-адреса интерфейса TUN' : 'TUN IPv6 addresses',
    'tun.loopback-address' => ru ? 'Адреса loopback для TUN' : 'TUN loopback addresses',
    'tun.endpoint-independent-nat' => ru ? 'NAT UDP независимо от адреса назначения' : 'Endpoint-independent UDP NAT',
    'tun.icmp-timeout' => ru ? 'Время ожидания ICMP' : 'ICMP timeout',
    'tun.dns-mode' => l.dnsMode,
    _ => path,
  };

  bool _belongs(String path) => switch (section) {
    AdditionalMihomoSection.general =>
        !path.startsWith('tun.') && path != 'geodata-mode',
    AdditionalMihomoSection.tun => path.startsWith('tun.'),
  };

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
    final kind = additionalMihomoKeys[path]!;
    if (kind == MihomoValueKind.boolean) {
      final selected = await showDialog<bool>(context: context, builder: (ctx) =>
        SimpleDialog(title: Text(path), children: [
          for (final option in [true, false])
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, option),
              child: Text(inheritedOverrideValueLabel(option,
                russian: Localizations.localeOf(ctx).languageCode == 'ru'))),
        ]));
      if (selected != null && context.mounted) _save(ref, path, selected);
      return;
    }
    if (path == 'tun.dns-mode') {
      final selected = await showDialog<String>(context: context, builder: (ctx) =>
        SimpleDialog(title: Text(path), children: [
          for (final option in tunDnsModes)
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, option),
              child: Text(option)),
        ]));
      if (selected != null && context.mounted) _save(ref, path, selected);
      return;
    }

    if (path == 'geosite-matcher') {
      final selected = await showDialog<String>(context: context, builder: (ctx) =>
        SimpleDialog(title: Text(path), children: [
          for (final option in ['succinct', 'mph'])
            SimpleDialogOption(onPressed: () => Navigator.pop(ctx, option), child: Text(option)),
        ]));
      if (selected != null && context.mounted) _save(ref, path, selected);
      return;
    }
    final controller = TextEditingController(text: value is List ? value.join('\n') : value?.toString() ?? '');
    try {
      final result = await showDialog<Object>(context: context, builder: (ctx) {
        String? error;
        return StatefulBuilder(builder: (ctx, setState) => AlertDialog(
          title: Text(path),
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
                setState(() => error = Localizations.localeOf(ctx).languageCode == 'ru'
                  ? 'Недопустимое значение' : 'Invalid value');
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
    String path,
  ) async {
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
    await _edit(context, ref, path, source.value);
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
    return validateAdditionalValue(path,
        fallback.value ?? (path == 'tun.dns-mode' ? defaultTunDnsMode : additionalDefault(additionalMihomoKeys[path]!)));
  }

  /// Add the validated default for a missing profile-scoped TUN field.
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

  List<Widget> rows(BuildContext context, WidgetRef ref, AdditionalMihomoSnapshot state) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    if (state.invalid) {
      return [ListItem(
        leading: const GlyphIcon(AppGlyphs.warning),
        title: Text(ru
          ? 'Сохранённые переопределения не прочитаны. Данные сохранены.'
          : 'Saved overrides could not be read. Data has been retained.'))];
    }
    return [
      for (final path in state.listed)
        Builder(key: ValueKey(path), builder: (context) {
          final source = additionalSourceOf(state.explicit, path);
          final owned = state.local.containsKey(path);
          final value = owned ? state.local[path] : source.value;
          final label = inheritedOverrideValueLabel(value, russian: ru);
          final row = ListItem(
            leading: const GlyphIcon(AppGlyphs.sliders),
            title: Text(path),
            subtitle: Text(description(path, ru, context.appLocalizations)),
            trailing: SettingValue(value: value, label: label),
            onTap: source.present && !owned
                ? () => _takeOver(context, ref, path)
                : () => _edit(context, ref, path, value),
          );
          if (source.present && !owned) {
            return TitleBadge(badge: const SettingLock(locked: true), child: row);
          }
          return ManagedSettingRegion(
            locked: false, releasable: owned,
            onTakeOver: () {}, onRelease: () => _save(ref, path, null, remove: true),
            child: row,
          );
        }),
    ];
  }

  Widget buildPage(BuildContext context, WidgetRef ref) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final state = snapshot(ref, watch: true);
    return BaseScaffold(
      title: ru ? 'Дополнительные параметры Mihomo' : 'Additional Mihomo settings',
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, context.sectionsTopPadding, 16, 16 + context.bottomInset),
        children: [
          generateSection(items: [
            ...rows(context, ref, state),
            if (state.sourcePending)
              ListItem(
                leading: const GlyphIcon(AppGlyphs.info),
                title: Text(ru ? 'Параметры подписки пока недоступны' : 'Subscription settings are not available yet')),
            if (!state.invalid && state.absent.isNotEmpty)
              ListItem(
                leading: const GlyphIcon(AppGlyphs.add),
                title: Text(ru ? 'Добавить параметр' : 'Add parameter'),
                onTap: () async {
                  final selected = await showDialog<String>(context: context, builder: (ctx) => SimpleDialog(
                    title: Text(ru ? 'Добавить параметр' : 'Add parameter'),
                    children: [for (final path in state.absent)
                      SimpleDialogOption(onPressed: () => Navigator.of(ctx).pop(path), child: Text(path))],
                  ));
                  if (selected == null || !context.mounted) return;
                  final latest = snapshot(ref, watch: false);
                  if (latest.invalid || !latest.absent.contains(selected)) return;
                  try {
                    await _edit(context, ref, selected, _initial(latest, selected));
                  } catch (error) {
                    if (context.mounted) dialogs.showNotifier(compactError(error), level: MessageLevel.error);
                  }
                }),
          ]),
          Padding(padding: const EdgeInsets.all(8), child: Text(ru
            ? 'QUIC GSO/ECN: изменение или смена профиля не сбрасывает уже установленные параметры процесса Z3. Для гарантированного применения перезапусти ядро (не только VPN).'
            : 'QUIC GSO/ECN: changing or switching profiles does not reset existing Z3 process options. Restart the core process, not only the VPN, to apply them reliably.',
            style: context.listCaptionStyle)),
          Padding(padding: const EdgeInsets.all(8), child: Text(ru
            ? 'Параметры сохраняются только в выбранном профиле. Управляемые приложением, платформенные и секретные поля здесь не изменяются.'
            : 'Settings are stored only for this profile. App-managed, platform-specific and sensitive fields are not edited here.',
            style: context.listCaptionStyle)),
        ],
      ),
    );
  }
}
