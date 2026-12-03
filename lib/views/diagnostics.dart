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
        Tooltip(
          message: 'Watchdog Mihomo',
          child: TextButton.icon(
            onPressed: () => ref
                .read(mihomoWatchdogProvider.notifier)
                .setEnabled(!mihomoWatchdog),
            icon: GlyphIcon(
              mihomoWatchdog ? AppGlyphs.eye : AppGlyphs.eyeOff,
            ),
            label: const Text('Watchdog Mihomo'),
          ),
        ),
        Tooltip(
          message: 'Watchdog Zapret',
          child: TextButton.icon(
            onPressed: zapret.busy
                ? null
                : () => ref
                    .read(zapretControllerProvider.notifier)
                    .setWatchdog(!zapret.watchdog),
            icon: GlyphIcon(zapret.watchdog ? AppGlyphs.eye : AppGlyphs.eyeOff),
            label: const Text('Watchdog Zapret'),
          ),
        ),
        Tooltip(
          message: l.forkReinstallHelper,
          child: TextButton.icon(
            onPressed: zapret.busy || helperReinstalling
                ? null
                : _updateHelperService,
            icon: const GlyphIcon(AppGlyphs.vpn),
            label: Text(l.forkReinstallHelper),
          ),
        ),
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
