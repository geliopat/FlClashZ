import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/providers/app_diagnostics.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/zapret_list_updater.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/material_appearance.dart';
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
    final mihomoWatchdog = ref.watch(mihomoWatchdogProvider);
    final zapret = ref.watch(zapretControllerProvider);
    final helperReinstalling = ref.watch(zapretHelperReinstallingProvider);

    return CommonScaffold(
      title: l.forkDiagnostics,
      isLoading: diagnostics.isRunning,
      actions: [
        IconButton(
          tooltip: l.forkRunDiagnostics,
          onPressed: diagnostics.isRunning
              ? null
              : () => ref.read(appDiagnosticsProvider.notifier).run(),
          icon: const GlyphIcon(AppGlyphs.playCircle),
        ),
        IconButton(
          tooltip: l.forkCopyReport,
          onPressed: diagnostics.isRunning || diagnostics.results.isEmpty
              ? null
              : _copyReport,
          icon: const GlyphIcon(AppGlyphs.copy),
        ),
        IconButton(
          tooltip: l.openLogsFolder,
          onPressed: () async =>
              system.openDirectory(await appFileLogger.directoryPath),
          icon: const GlyphIcon(AppGlyphs.openExternal),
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
              ListItem(
                title: const Text('Watchdog Mihomo'),
                leading: GlyphIcon(
                  mihomoWatchdog ? AppGlyphs.eye : AppGlyphs.eyeOff,
                ),
                onTap: () => ref
                    .read(mihomoWatchdogProvider.notifier)
                    .setEnabled(!mihomoWatchdog),
              ),
              ListItem(
                title: const Text('Watchdog Zapret'),
                leading: GlyphIcon(
                  zapret.watchdog ? AppGlyphs.eye : AppGlyphs.eyeOff,
                ),
                onTap: zapret.busy
                    ? null
                    : () => ref
                        .read(zapretControllerProvider.notifier)
                        .setWatchdog(!zapret.watchdog),
              ),
              ListItem(
                title: Text(l.forkReinstallHelper),
                leading: const GlyphIcon(AppGlyphs.vpn),
                onTap: zapret.busy || helperReinstalling
                    ? null
                    : _updateHelperService,
              ),
              ListItem(
                title: Text(l.forkSaveDiagnosticReport),
                leading: const GlyphIcon(AppGlyphs.download),
                onTap: diagnostics.isRunning || diagnostics.results.isEmpty
                    ? null
                    : _saveReport,
              ),
            ],
          ),
          generateSection(
            title: l.forkResults,
            items: [
              if (diagnostics.observedAt != null)
                ListItem(
                  leading: const GlyphIcon(AppGlyphs.clock),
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
                  leading: const GlyphIcon(AppGlyphs.sync),
                  title: Text(l.forkRunDiagnostics),
                  trailing: const CommonCircleLoading(),
                ),
              for (final entry in diagnostics.results.entries)
                ListItem(
                  leading: _resultMark(context, entry.value),
                  title: Text(entry.key),
                  subtitle: entry.value.detail == null
                      ? null
                      : Text(entry.value.detail!),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A result row keeps the data it measured and shows what it decided as a mark:
/// the word only survives in the saved report and in the mark's tooltip, so a
/// person scanning the list reads shapes rather than the same words twice.
Widget _resultMark(BuildContext context, DiagnosticResult result) {
  final colorScheme = context.colorScheme;
  // The row sits on a card, so its ink is resolved against that card, not
  // against the window behind it.
  final backdrop = PaneBackdropEstimate.maybeOf(context);
  Color ink(Color preferred) =>
      backdrop == null ? preferred : readableForeground(preferred, backdrop);
  final glyph = switch (result.tone) {
    DiagnosticTone.pass => AppGlyphs.check,
    DiagnosticTone.active => AppGlyphs.playCircle,
    DiagnosticTone.warn => AppGlyphs.warning,
    DiagnosticTone.fail => AppGlyphs.error,
    DiagnosticTone.info => AppGlyphs.info,
    DiagnosticTone.muted => AppGlyphs.stopCircle,
  };
  final tint = switch (result.tone) {
    DiagnosticTone.pass => colorScheme.success,
    DiagnosticTone.active => colorScheme.primary,
    DiagnosticTone.warn => colorScheme.warning,
    DiagnosticTone.fail => colorScheme.error,
    DiagnosticTone.info => colorScheme.onSurfaceVariant,
    DiagnosticTone.muted => colorScheme.onSurfaceVariant,
  };
  return Tooltip(
    message: result.label,
    child: GlyphIcon(
      glyph,
      size: 20,
      color: ink(tint),
    ),
  );
}
