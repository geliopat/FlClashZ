import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProxiesSetting extends ConsumerWidget {
  const ProxiesSetting({super.key});

  static ConfigWriter<T> _writer<T>(
    ProxiesStyleProps Function(ProxiesStyleProps state, T value) update,
  ) {
    return (ref, value) => ref
        .read(proxiesStyleSettingProvider.notifier)
        .update((state) => update(state, value));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final isList = ref.watch(
      proxiesStyleSettingProvider.select(
        (state) => state.type == ProxiesType.list,
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
        top: context.contentTopPadding,
        bottom: 32 + context.bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ManagedSettingsHint(keys: proxiesPageKeys),
          if (ref.watch(managedSettingsProvider).any((key) =>
              proxiesPageKeys.contains(key) && ref.watch(appSettingProvider).ownedSettings.contains(key)))
            Align(alignment: AlignmentDirectional.centerEnd, child: TextButton(
              onPressed: () async {
                final confirmed = await dialogs.showMessage(
                  title: appLocalizations.returnAllToProvider,
                  message: TextSpan(text: appLocalizations.returnAllToProviderTip),
                );
                if (confirmed != true || !context.mounted) return;
                final owned = ref.read(appSettingProvider).ownedSettings;
                final managed = ref.read(managedSettingsProvider);
                for (final key in proxiesPageKeys.where((k) => owned.contains(k) && managed.contains(k))) {
                  ref.read(managedSettingsActionProvider.notifier).release(key);
                }
              },
              child: Text(appLocalizations.returnAllToProvider),
            )),
          // The sheet groups by meaning: everything that shapes how the
          // proxies look sits under View, the ordering control under Order,
          // and the timeout filter under Filter, so a person looking for one
          // knob reads one heading instead of scanning five rows.
          generateSection(
            title: appLocalizations.view,
            items: [
              ConfigOptionsItem<ProxiesType>(
                leading: const GlyphIcon(AppGlyphs.iconTile),
                title: (l) => l.style,
                managedKey: 'view.proxies.type',
                options: ProxiesType.values,
                textBuilder: (type) => type.label,
                selector: proxiesStyleSettingProvider.select(
                  (state) => state.type,
                ),
                onChanged: _writer(
                  (state, value) => state.copyWith(type: value),
                ),
              ),
              ConfigOptionsItem<int>(
                leading: const GlyphIcon(AppGlyphs.layers),
                title: (l) => l.forkGroupColumns,
                managedKey: 'view.proxies.group-columns',
                options: [
                  for (var count = 0; count <= proxiesColumnCountMax; count++)
                    count,
                ],
                textBuilder: (count) =>
                    count == 0 ? appLocalizations.auto : '$count',
                selector: proxiesStyleSettingProvider.select(
                  (state) => state.groupColumns,
                ),
                onChanged: _writer(
                  (state, value) => state.copyWith(groupColumns: value),
                ),
              ),
              ConfigOptionsItem<int>(
                leading: const GlyphIcon(AppGlyphs.iconTile),
                title: (l) => l.forkCardColumns,
                managedKey: 'view.proxies.card-columns',
                options: [
                  for (var count = 0; count <= proxiesColumnCountMax; count++)
                    count,
                ],
                textBuilder: (count) =>
                    count == 0 ? appLocalizations.auto : '$count',
                selector: proxiesStyleSettingProvider.select(
                  (state) => state.cardColumns,
                ),
                onChanged: _writer(
                  (state, value) => state.copyWith(cardColumns: value),
                ),
              ),
              ConfigOptionsItem<ProxyCardType>(
                leading: const GlyphIcon(AppGlyphs.dashboard),
                title: (l) => l.size,
                managedKey: 'view.proxies.card',
                options: ProxyCardType.values,
                textBuilder: (type) => type.label,
                selector: proxiesStyleSettingProvider.select(
                  (state) => state.cardType,
                ),
                onChanged: _writer(
                  (state, value) => state.copyWith(cardType: value),
                ),
              ),
              if (isList)
                ConfigOptionsItem<ProxiesIconStyle>(
                  leading: const GlyphIcon(AppGlyphs.paintbrush),
                  title: (l) => l.iconStyle,
                  managedKey: 'view.proxies.icon',
                  options: ProxiesIconStyle.values,
                  textBuilder: (style) => switch (style) {
                    ProxiesIconStyle.filled => appLocalizations.iconStyleFilled,
                    ProxiesIconStyle.plain => appLocalizations.iconStylePlain,
                    ProxiesIconStyle.hidden => appLocalizations.iconStyleHidden,
                  },
                  selector: proxiesStyleSettingProvider.select(
                    (state) => state.iconStyle,
                  ),
                  onChanged: _writer(
                    (state, value) => state.copyWith(iconStyle: value),
                  ),
                ),
            ],
          ),
          generateSection(
            title: appLocalizations.forkOrder,
            items: [
              ConfigOptionsItem<ProxiesSortType>(
                leading: const GlyphIcon(AppGlyphs.sort),
                title: (l) => l.sort,
                managedKey: 'view.proxies.sort',
                options: ProxiesSortType.values,
                textBuilder: (type) => switch (type) {
                  ProxiesSortType.none => appLocalizations.defaultText,
                  ProxiesSortType.delay => appLocalizations.delay,
                  ProxiesSortType.name => appLocalizations.name,
                },
                selector: proxiesStyleSettingProvider.select(
                  (state) => state.sortType,
                ),
                onChanged: _writer(
                  (state, value) => state.copyWith(sortType: value),
                ),
              ),
            ],
          ),
          generateSection(
            title: appLocalizations.filter,
            footer: appLocalizations.hideTimeoutProxiesDesc,
            items: [
              ConfigToggleItem(
                leading: const GlyphIcon(AppGlyphs.eyeOff),
                title: (l) => l.hideTimeoutProxies,
                managedKey: 'view.proxies.hidetimeout',
                selector: proxiesStyleSettingProvider.select(
                  (state) => state.hideTimeoutProxies,
                ),
                onChanged: _writer(
                  (state, value) => state.copyWith(hideTimeoutProxies: value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
