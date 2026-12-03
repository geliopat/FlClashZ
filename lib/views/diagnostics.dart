import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/app_diagnostics.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/zapret_list_updater.dart';
import 'package:fl_clash/ui/context.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/views/config/general.dart' show MihomoWatchdogItem;
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

class DiagnosticsView extends ConsumerStatefulWidget {
  const DiagnosticsView({super.key});

  @override
  ConsumerState<DiagnosticsView> createState() => _DiagnosticsViewState();
}

class _DiagnosticsViewState extends ConsumerState<DiagnosticsView> {
  @override
  void initState() {
    super.initState();
    scheduleMicrotask(() {
      if (!mounted) return;
      unawaited(ref.read(zapretControllerProvider.notifier).refresh());
      unawaited(ref.read(zapretDiagnosticsProvider.notifier).refresh());
    });
  }

  Future<void> _updateHelperService() async {
    if (ref.read(zapretHelperReinstallingProvider) ||
        ref.read(zapretControllerProvider).busy) {
      return;
    }
    final l = AppLocalizations.of(context);
    final confirmed = await showFloatingDialog<bool>(
      context: context,
      child: CommonDialog(
        title: l.forkReinstallHelperQuestion,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.confirm),
          ),
        ],
        child: Text(l.forkReinstallHelperHint),
      ),
    );
    if (confirmed != true || !mounted ||
        ref.read(zapretHelperReinstallingProvider) ||
        ref.read(zapretControllerProvider).busy) {
      return;
    }

    final reinstallState = ref.read(zapretHelperReinstallingProvider.notifier);
    final zapretController = ref.read(zapretControllerProvider.notifier);
    reinstallState.set(true);
    try {
      await zapretListUpdater.edit(
        () => zapretController.updateHelperService(),
      );
      if (mounted) dialogs.showNotifier(l.forkHelperReinstalled);
    } catch (error) {
      if (mounted) {
        dialogs.showNotifier(
          error is HelperException ? error.message : error.toString(),
          level: MessageLevel.error,
        );
      }
    } finally {
      reinstallState.set(false);
    }
  }

  Future<void> _saveReport() async {
    final report = ref.read(appDiagnosticsProvider).report;
    if (report.isEmpty) return;
    try {
      final file = File(
        p.join(
          await appPath.downloadDirPath,
          'FlClashZ-diagnostics-${DateTime.now().millisecondsSinceEpoch}.txt',
        ),
      );
      await file.writeAsString(report, flush: true);
      if (mounted) dialogs.showNotifier(file.path);
    } catch (_) {
      if (mounted) {
        dialogs.showNotifier(
          AppLocalizations.of(context).forkReportSaveFailed,
          level: MessageLevel.error,
        );
      }
    }
  }

  Future<void> _copyReport() async {
    final report = ref.read(appDiagnosticsProvider).report;
    if (report.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: report));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final diagnostics = ref.watch(appDiagnosticsProvider);
    final zapret = ref.watch(zapretControllerProvider);
    final helperReinstalling = ref.watch(zapretHelperReinstallingProvider);

    return CommonScaffold(
      title: l.forkDiagnostics,
      isLoading: diagnostics.isRunning,
      actions: [
        Tooltip(
          message: l.forkRunDiagnostics,
          child: TextButton.icon(
            onPressed: diagnostics.isRunning
                ? null
                : () => ref.read(appDiagnosticsProvider.notifier).run(),
            icon: const GlyphIcon(AppGlyphs.playCircle),
            label: Text(l.forkRunDiagnostics),
          ),
        ),
        Tooltip(
          message: l.forkSaveDiagnosticReport,
          child: TextButton.icon(
            onPressed: diagnostics.isRunning || diagnostics.results.isEmpty
                ? null
                : _saveReport,
            icon: const GlyphIcon(AppGlyphs.download),
            label: Text(l.forkSaveDiagnosticReport),
          ),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
          top: context.sectionsTopPadding,
          bottom: 16 + context.bottomInset,
        ),
        children: [
          generateSection(
            items: [
              const MihomoWatchdogItem(),
              ListItem(
                title: const Text('Watchdog Zapret'),
                subtitle: Text(l.forkWatchdogHint),
                trailing: Switch(
                  value: zapret.watchdog,
                  onChanged: zapret.busy
                      ? null
                      : ref.read(zapretControllerProvider.notifier).setWatchdog,
                ),
              ),
            ],
          ),
          const ListSectionGap(),
          generateSection(
            title: l.forkHelperService,
            items: [
              ListItem(
                leading: const GlyphIcon(AppGlyphs.vpn),
                title: Text(l.forkReinstallHelper),
                subtitle: Text(l.forkReinstallHelperDesc),
                trailing: helperReinstalling
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CommonCircleLoading(size: 18),
                      )
                    : null,
                onTap: zapret.busy || helperReinstalling
                    ? null
                    : _updateHelperService,
              ),
            ],
          ),
          const ListSectionGap(),
          generateSection(
            title: l.forkResults,
            items: [
              ListItem(
                title: Text(
                  Localizations.localeOf(context).languageCode == 'ru'
                      ? 'Журнал приложения'
                      : 'Application journal',
                ),
                leading: const GlyphIcon(AppGlyphs.openExternal),
                onTap: () async =>
                    system.openDirectory(await appFileLogger.directoryPath),
              ),
              ListItem(
                title: Text(l.forkCopyReport),
                leading: const GlyphIcon(AppGlyphs.copy),
                onTap: diagnostics.results.isEmpty || diagnostics.isRunning
                    ? null
                    : _copyReport,
              ),
              if (diagnostics.observedAt != null)
                ListItem(
                  title: Text(
                    Localizations.localeOf(context).languageCode == 'ru'
                        ? 'Начало проверки'
                        : 'Check started',
                  ),
                  subtitle: Text(
                    diagnostics.observedAt!.toLocal().toString().split('.').first,
                  ),
                ),
              if (diagnostics.isRunning && diagnostics.results.isEmpty)
                ListItem(
                  title: Text(l.forkRunDiagnostics),
                  trailing: const CommonCircleLoading(),
                ),
              for (final entry in diagnostics.results.entries)
                ListItem(
                  title: Text(entry.key),
                  subtitle: Text(entry.value),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
