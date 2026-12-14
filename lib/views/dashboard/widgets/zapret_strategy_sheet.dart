import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/managed_settings.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'zapret_custom_profile_editor.dart';

Future<void> showZapretStrategiesSheet(BuildContext context) {
  return showSheet<void>(
    context: context,
    builder: (_) => const _ZapretStrategySheet(),
  );
}

class _ZapretStrategySheet extends ConsumerWidget {
  const _ZapretStrategySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(zapretControllerProvider);
    // The simple client picks strategies from the builtin families and the
    // mode section only: custom profiles are an engineering feature and
    // their editor stays out of the minimal client's sheet.
    final simple = ref.watch(simpleModeProvider);
    final controller = ref.read(zapretControllerProvider.notifier);
    final families = {
      'Flowseal 2': state.strategies.where((s) => s.category == 'flowseal2'),
      'Дополнительные Lua': state.strategies.where(
        (s) => s.engine == 'winws2' && s.category == 'zapret2' && !s.id.startsWith('kinlay0-'),
      ),
      'kinlay0': state.strategies.where((s) => s.id.startsWith('kinlay0-')),
    };
    return CommonScaffold(
      title: AppLocalizations.of(context).forkZapretStrategies,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
          top: context.sectionsTopPadding,
          bottom: 16 + context.bottomInset,
        ),
        children: [
          if (state.supportsSplitMode)
            generateSection(
              title: AppLocalizations.of(context).forkMode,
              items: [
                ManagedSetting(
                  settingKey: zapretModeSetting,
                  child: ListItem<ZapretMode>.options(
                  leading: const GlyphIcon(AppGlyphs.split),
                  title: Text(AppLocalizations.of(context).forkProcessingMode),
                  options: ZapretMode.values,
                  value: state.mode,
                  textBuilder: (mode) => mode.label,
                  onChanged: (mode) async {
                    try {
                      await controller.setMode(mode);
                    } catch (error) {
                      if (context.mounted) dialogs.showNotifier(error.toString(), level: MessageLevel.error);
                    }
                  },
                  ),
                ),
              ],
              footer: AppLocalizations.of(context).forkModeRestartHint,
            ),
          if (state.strategies.isEmpty)
            generateSection(
              title: AppLocalizations.of(context).forkStrategies,
              items: [
                ListItem(
                  leading: const GlyphIcon(AppGlyphs.warning),
                  title: Text(AppLocalizations.of(context).forkCatalogUnavailable),
                  subtitle: Text(state.error ?? AppLocalizations.of(context).loading),
                  onTap: controller.loadStrategies,
                ),
              ],
            ),
          for (final family in families.entries)
            if (family.value.isNotEmpty) ...[
              const ListSectionGap(),
              generateSection(
                title: family.key,
                items: [
                  for (final strategy in family.value)
                    ListItem(
                      leading: const GlyphIcon(AppGlyphs.sliders),
                      title: Text(strategy.name),
                      subtitle: Text(strategy.description),
                      trailing: strategy.id == state.activeStrategyId
                          ? GlyphIcon(AppGlyphs.playCircle, color: context.colorScheme.success)
                          : strategy.id == state.selectedStrategyId
                              ? GlyphIcon(AppGlyphs.checkCircle, color: context.colorScheme.primary)
                              : null,
                      onTap: state.busy ? null : () async {
                        try {
                          await controller.selectStrategy(strategy.id);
                        } catch (error) {
                          if (context.mounted) dialogs.showNotifier(error.toString(), level: MessageLevel.error);
                        }
                      },
                    ),
                ],
              ),
            ],
          if (!simple) ...[
            const ListSectionGap(),
            generateSection(
              title: AppLocalizations.of(context).forkCustomProfiles,
              footer: AppLocalizations.of(context).forkCustomProfilesHint,
              items: [
                ListItem(
                  leading: const GlyphIcon(AppGlyphs.add),
                  title: Text(AppLocalizations.of(context).forkAddCustomProfile),
                  onTap: state.busy
                      ? null
                      : () async {
                          final saved = await showZapretCustomProfileEditor(context);
                          if (saved == null || !context.mounted) return;
                          try {
                            await controller.loadStrategies();
                            await controller.selectStrategy(saved.id);
                          } catch (error) {
                            if (context.mounted) dialogs.showNotifier(error.toString(), level: MessageLevel.error);
                          }
                        },
                ),
                for (final strategy
                    in state.strategies.where((s) => s.category == 'custom'))
                  ListItem(
                    leading: const GlyphIcon(AppGlyphs.sliders),
                    title: Text(strategy.name),
                    subtitle: Text(
                      strategy.description.isEmpty ? strategy.id : strategy.description,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (strategy.id == state.activeStrategyId)
                          GlyphIcon(AppGlyphs.playCircle,
                              color: context.colorScheme.success)
                        else if (strategy.id == state.selectedStrategyId)
                          GlyphIcon(AppGlyphs.checkCircle,
                              color: context.colorScheme.primary),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: state.busy
                              ? null
                              : () async {
                                  final edited =
                                      await showZapretCustomProfileEditor(
                                    context,
                                    existing: HelperZapretCustomProfile(
                                      id: strategy.id,
                                      name: strategy.name,
                                      description: strategy.description,
                                      file: strategy.filename,
                                    ),
                                  );
                                  if (edited == null) return;
                                  try {
                                    await controller.loadStrategies();
                                  } catch (error) {
                                    if (context.mounted) dialogs.showNotifier(error.toString(), level: MessageLevel.error);
                                  }
                                },
                          child: const GlyphIcon(AppGlyphs.edit),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: state.busy
                              ? null
                              : () => _deleteCustomProfile(context, ref, strategy.id),
                          child: GlyphIcon(AppGlyphs.delete,
                              color: context.colorScheme.error),
                        ),
                      ],
                    ),
                    onTap: state.busy ? null : () async {
                      try {
                        await controller.selectStrategy(strategy.id);
                      } catch (error) {
                        if (context.mounted) dialogs.showNotifier(error.toString(), level: MessageLevel.error);
                      }
                    },
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> _deleteCustomProfile(
  BuildContext context,
  WidgetRef ref,
  String id,
) async {
  final l = AppLocalizations.of(context);
  final confirmed = await dialogs.showMessage(
    title: l.forkDeleteCustomProfile,
    message: TextSpan(text: l.forkDeleteCustomProfileConfirm),
    destructive: true,
    confirmText: l.delete,
  );
  if (confirmed != true || !context.mounted) return;
  try {
    await helperClient.deleteZapretCustomProfile(id);
    if (context.mounted) {
      await ref.read(zapretControllerProvider.notifier).loadStrategies();
    }
  } catch (error) {
    if (context.mounted) {
      dialogs.showNotifier(error.toString(), level: MessageLevel.error);
    }
  }
}
