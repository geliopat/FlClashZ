import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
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
  const AdditionalMihomoSettingsView({
    super.key,
    required this.profileId,
    this.section = AdditionalMihomoSection.general,
  });
  final int profileId;
  final AdditionalMihomoSection section;

  String _description(String path, bool ru) => switch (path) {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final profile = ref.watch(profileProvider(profileId));
    final sources = ref.watch(yamlSectionSourcesProvider);
    final sameSource = sources?.profileId == profileId;
    final sourcePending = profile != null && profile.type != ProfileType.custom &&
        profile.extendType != ExtendType.script && !sameSource;
    final explicit = sameSource ? sources!.explicit : const <String, dynamic>{};
    final defaults = sameSource ? sources!.defaults : const <String, dynamic>{};
    Map<String, Object> local;
    try {
      local = decodeAdditionalSettings(profile?.overrides.additionalSettingsYaml ?? '');
    } catch (_) {
      return BaseScaffold(title: 'Mihomo', body: Center(child: Text(ru
          ? 'Сохранённые переопределения не прочитаны. Данные сохранены.'
          : 'Saved overrides could not be read. Data has been retained.')));
    }
    final available = additionalMihomoKeys.keys.where(_belongs).toList();
    final listed = available.where((path) =>
      local.containsKey(path) || additionalSourceOf(explicit, path).present).toList();
    final absent = available.where((path) => !listed.contains(path)).toList();
    String label(Object? value) => inheritedOverrideValueLabel(value, russian: ru);
    return BaseScaffold(
      title: switch (section) {
        AdditionalMihomoSection.general => ru ? 'Дополнительные параметры Mihomo' : 'Additional Mihomo settings',
        AdditionalMihomoSection.tun => ru ? 'Дополнительные параметры TUN' : 'Additional TUN settings',
      },
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, context.sectionsTopPadding, 16, 16 + context.bottomInset),
        children: [
          generateSection(items: [
            for (final path in listed)
              Builder(builder: (context) {
                final source = additionalSourceOf(explicit, path);
                final owned = local.containsKey(path);
                final value = owned ? local[path] : source.value;
                return ManagedSettingRegion(
                  locked: false, releasable: owned,
                  onTakeOver: () {}, onRelease: () => _save(ref, path, null, remove: true),
                  child: ListItem(
                    title: Text(path, style: owned ? TextStyle(color: Theme.of(context).colorScheme.primary) : null),
                    subtitle: Text(_description(path, ru)),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (source.present && !owned) const GlyphIcon(AppGlyphs.lock, size: 16),
                      const SizedBox(width: 8),
                      if (value is bool) IgnorePointer(child: Switch(value: value, onChanged: (_) {}))
                      else ConstrainedBox(constraints: const BoxConstraints(maxWidth: 140),
                        child: Text(label(value), maxLines: 2, overflow: TextOverflow.ellipsis)),
                    ]),
                    onTap: () => _edit(context, ref, path, value),
                  ),
                );
              }),
            if (sourcePending)
              ListItem(title: Text(ru ? 'Параметры подписки пока недоступны' : 'Subscription settings are not available yet')),
            if (!sourcePending && absent.isNotEmpty)
              ListItem(title: Text(ru ? 'Добавить параметр' : 'Add parameter'),
                onTap: () async {
                  final selected = await showDialog<String>(context: context, builder: (ctx) => SimpleDialog(
                    title: Text(ru ? 'Добавить параметр' : 'Add parameter'),
                    children: [for (final path in absent)
                      SimpleDialogOption(onPressed: () => Navigator.of(ctx).pop(path), child: Text(path))],
                  ));
                  if (selected == null || !context.mounted) return;
                  final latest = ref.read(yamlSectionSourcesProvider);
                  if (latest?.profileId == profileId && additionalSourceOf(latest!.explicit, selected).present) return;
                  final current = ref.read(profileProvider(profileId));
                  if (current == null || decodeAdditionalSettings(current.overrides.additionalSettingsYaml).containsKey(selected)) return;
                  final fallback = additionalSourceOf(defaults, selected);
                  final initial = fallback.value ?? additionalDefault(additionalMihomoKeys[selected]!);
                  // Do not add a local override until the editor saves it.
                  if (context.mounted) await _edit(context, ref, selected, initial);
                }),
          ]),
          if (section == AdditionalMihomoSection.general)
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
