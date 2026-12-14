import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/models/managed_settings.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:fl_clash/views/dashboard/widgets/zapret_strategy_sheet.dart';
import 'package:fl_clash/views/zapret_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ZapretView extends ConsumerWidget {
  const ZapretView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zapret = ref.watch(zapretControllerProvider);
    // The simple client keeps the Zapret controls a minimal user needs —
    // the switch, restart, start-with-Mihomo, the strategy sheet, the
    // selected mode, the error row, the refresh action and the auto-tuning
    // start/cancel/result — and drops the engineering extras: the QUIC
    // override, the process and filter details, the settings sections and
    // the auto-tuning history and tuning knobs.
    final simple = ref.watch(simpleModeProvider);
    final active = zapret.strategies.where(
      (item) => item.id == zapret.activeStrategyId,
    );
    final activeName = active.isEmpty ? null : active.first.name;
    final selected = zapret.strategies.where(
      (item) => item.id == zapret.selectedStrategyId,
    );
    final selectedName = selected.isEmpty ? null : selected.first.name;

    final confirmedTrials = zapret.trials.where((trial) => trial.confirmed).length;
    final errors = zapret.trials.where((trial) => trial.error != null).length;
    final screened = zapret.trials.where((trial) =>
        trial.screenedOnly && trial.error == null && trial.passedTargets > 0).length;
    final partial = zapret.trials.where((trial) =>
        !trial.confirmed && !trial.screenedOnly && trial.error == null && trial.score > 0).length;
    final failed = zapret.trials.length - confirmedTrials - errors - screened - partial;
    Future<void> showAllTrials() async {
      await BaseNavigator.push<void>(context, const ZapretResultsView());
    }

    Future<void> chooseTestMode() async {
      final mode = await showDialog<ZapretAutoTuneMode>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppLocalizations.of(context).forkAutoTuneMode),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final mode in ZapretAutoTuneMode.values)
                ListItem(
                  leading: const GlyphIcon(AppGlyphs.vpn),
                  title: Text(mode.localizedLabel(AppLocalizations.of(context))),
                  subtitle: Text(mode.localizedDescription(AppLocalizations.of(context))),
                  onTap: () => Navigator.of(ctx).pop(mode),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(AppLocalizations.of(context).cancel)),
          ],
        ),
      );
      if (mode != null && context.mounted) {
        await ref.read(zapretControllerProvider.notifier).testStrategies(tuneMode: mode);
      }
    }

    Widget details(String title, List<String> values, Glyph glyph) => ListItem(
      leading: GlyphIcon(glyph),
      title: Text(title),
      subtitle: Text(values.isEmpty ? AppLocalizations.of(context).forkUnavailable : '${values.length} · ${AppLocalizations.of(context).view}'),
      onTap: values.isEmpty ? null : () => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: SizedBox(width: 650, child: SingleChildScrollView(
            child: SelectableText(values.join('\n\n'), style: const TextStyle(fontFamily: 'monospace')),
          )),
          actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(AppLocalizations.of(context).close))],
        ),
      ),
    );

    final sections = <Widget>[
      const ManagedSettingsHint(keys: zapretPageKeys),
      generateSection(
        title: AppLocalizations.of(context).forkStateZapret,
        items: [
          ListItem.toggle(
            leading: zapret.busy || zapret.dashboardRestarting
                ? const SizedBox.square(
                    dimension: 18,
                    child: CommonCircleLoading(size: 18),
                  )
                : Tooltip(
                    message: zapret.running
                        ? AppLocalizations.of(context).forkStopZapret
                        : AppLocalizations.of(context).forkStartZapret,
                    child: GlyphIcon(
                      zapret.running
                          ? AppGlyphs.stopCircle
                          : AppGlyphs.playCircle,
                      color: zapret.running
                          ? context.colorScheme.primary
                          : context.colorScheme.onSurfaceVariant,
                    ),
                  ),
            title: const Text('Zapret'),
            subtitle: Text(
              zapret.running
                  ? AppLocalizations.of(context).forkStarted
                  : AppLocalizations.of(context).forkStopped,
            ),
            value: zapret.running,
            onChanged: zapret.busy || zapret.dashboardRestarting || !zapret.available
                ? null
                : (value) async {
                    try {
                      await ref.read(zapretControllerProvider.notifier)
                          .setEnabled(value);
                    } catch (_) {
                      // The controller exposes the failure in the error row.
                    }
                  },
          ),
          if (zapret.running)
            ListItem(
              leading: const GlyphIcon(AppGlyphs.restart),
              title: Text(AppLocalizations.of(context).forkRestartZapret),
              onTap: zapret.busy ? null : () => ref.read(zapretControllerProvider.notifier).restart(),
            ),
          ManagedSetting(
            settingKey: zapretStartSetting,
            onTakenOver: zapret.busy
                ? null
                : () => ref
                    .read(zapretControllerProvider.notifier)
                    .setStartWithMihomo(!zapret.startWithMihomo),
            child: ListItem(
              leading: const GlyphIcon(AppGlyphs.enginePlay),
              title: Text(AppLocalizations.of(context).forkStartWithMihomo),
              subtitle: Text(AppLocalizations.of(context).forkStopWithMihomo),
              trailing: Switch(
                value: zapret.startWithMihomo,
                onChanged: zapret.busy
                    ? null
                    : ref.read(zapretControllerProvider.notifier).setStartWithMihomo,
              ),
            ),
          ),
          ListItem(
            leading: const GlyphIcon(AppGlyphs.listChecks),
            title: Text(AppLocalizations.of(context).forkStrategy),
            onTap: zapret.busy ? null : () => showZapretStrategiesSheet(context),
            subtitle: Text(
              zapret.running && zapret.activeStrategyId != zapret.selectedStrategyId
                  ? '${AppLocalizations.of(context).forkSelectedStrategy}: ${selectedName ?? zapret.selectedStrategyId}\n${AppLocalizations.of(context).forkActiveStrategy}: ${activeName ?? zapret.activeStrategyId ?? AppLocalizations.of(context).forkUndefined}'
                  : selectedName ?? AppLocalizations.of(context).forkNotSelected,
              maxLines: 3,
            ),
          ),
          if (zapret.supportsSplitMode)
            ManagedSetting(
              settingKey: zapretModeSetting,
              child: ListItem<ZapretMode>.options(
                leading: const GlyphIcon(AppGlyphs.split),
                title: Text(AppLocalizations.of(context).forkSelectedMode),
                options: ZapretMode.values,
                value: zapret.mode,
                textBuilder: (mode) => mode.label,
                onChanged: (mode) => ref.read(zapretControllerProvider.notifier).setMode(mode),
              ),
            ),
          if (!simple)
            ListItem.toggle(
              leading: const GlyphIcon(AppGlyphs.globe),
              title: Text(AppLocalizations.of(context).forkQuicToTcp),
              subtitle: Text(AppLocalizations.of(context).forkQuicToTcpHint),
              value: zapret.quicToTcp,
              onChanged: zapret.busy
                  ? null
                  : (value) async {
                      try {
                        await ref.read(zapretControllerProvider.notifier)
                            .setQuicToTcp(value);
                      } catch (_) {
                        // The controller exposes the failure in the error row.
                      }
                    },
            ),
          if (!simple && zapret.running) ...[
            ListItem(
              leading: const GlyphIcon(AppGlyphs.cpu),
              title: Text(AppLocalizations.of(context).forkEngineProcess),
              subtitle: Text(
                '${zapret.activeEngine ?? '—'} · PID ${zapret.pid ?? '—'}',
              ),
            ),
            details(AppLocalizations.of(context).forkWinDivertFilters, zapret.winDivertFilters, AppGlyphs.filter),
            details(AppLocalizations.of(context).forkTrafficLists, zapret.processingLists, AppGlyphs.clipboardList),
          ],
          if (zapret.error != null)
            ListItem(
              leading: GlyphIcon(AppGlyphs.error, color: context.colorScheme.error),
              title: Text(AppLocalizations.of(context).forkHelperError),
              subtitle: Text(
                zapret.error!,
                style: TextStyle(color: context.colorScheme.error),
              ),
            ),
          ListItem(
            leading: const GlyphIcon(AppGlyphs.refresh),
            title: Text(AppLocalizations.of(context).forkRefreshStatus),
            onTap: zapret.busy
                ? null
                : () => ref
                    .read(zapretControllerProvider.notifier)
                    .refresh(),
          ),
        ],
      ),
      if (!simple) ...[
        const ListSectionGap(),
        const ZapretSettingsSections(),
        const ListSectionGap(),
      ],
      generateSection(
        title: AppLocalizations.of(context).forkAutoTune,
        items: [
          ListItem(
            leading: const GlyphIcon(AppGlyphs.search),
            title: Text(zapret.testProgress ?? AppLocalizations.of(context).forkStartAutoTune),
            subtitle: Text(AppLocalizations.of(context).forkTuneModesHint),
            onTap: zapret.busy ? null : chooseTestMode,
          ),
          if (zapret.testProgress != null)
            ListItem(
              leading: const GlyphIcon(AppGlyphs.stop),
              title: Text(AppLocalizations.of(context).forkCancelTest), onTap: ref.read(zapretControllerProvider.notifier).cancelTrials),
          if (zapret.testSummary != null || zapret.trials.isNotEmpty)
            ListItem(
              leading: const GlyphIcon(AppGlyphs.verified),
              title: Text(AppLocalizations.of(context).forkTestResult),
              subtitle: Text([
                if (zapret.testSummary != null) zapret.testSummary!,
                '${AppLocalizations.of(context).forkSuccess}: $confirmedTrials · ${AppLocalizations.of(context).forkPartialSuccess}: $partial',
                '${AppLocalizations.of(context).forkTestFailed}: $failed · ${AppLocalizations.of(context).forkErrors}: $errors',
                '${AppLocalizations.of(context).forkScreenOnly}: $screened · ${AppLocalizations.of(context).forkNoVerifiedResult}: ${(zapret.strategies.length - zapret.trials.length).clamp(0, zapret.strategies.length)}',
                AppLocalizations.of(context).forkTuneResults,
              ].join('\n'), maxLines: 8),
              trailing: const GlyphIcon(AppGlyphs.chevronForward),
              onTap: showAllTrials,
            ),
          // The history page and the four tuning knobs are engineering
          // controls; the simple client keeps only the start, cancel and
          // result rows of the auto-tuning above.
          if (!simple) ...[
            ListItem(
              leading: const GlyphIcon(AppGlyphs.clock),
              title: Text(AppLocalizations.of(context).forkAutoTuneHistory),
              subtitle: Text(AppLocalizations.of(context).forkLastThirtyRuns),
              trailing: const GlyphIcon(AppGlyphs.chevronForward),
              onTap: () => BaseNavigator.push<void>(context, const _ZapretHistoryView()),
            ),
            ManagedSetting(
              settingKey: zapretFallbackSetting,
              onTakenOver: zapret.busy ? null : () => ref
                  .read(zapretControllerProvider.notifier)
                  .setAutoFallback(!zapret.autoFallback),
              child: ListItem(
                leading: const GlyphIcon(AppGlyphs.undo),
                title: Text(AppLocalizations.of(context).forkAutoFallback),
                subtitle: Text(AppLocalizations.of(context).forkFallbackHint),
                trailing: Switch(value: zapret.autoFallback,
                  onChanged: zapret.busy ? null : ref.read(zapretControllerProvider.notifier).setAutoFallback),
              ),
            ),
            ManagedSetting(
              settingKey: zapretAutoTuneSetting,
              onTakenOver: zapret.busy ? null : () => ref
                  .read(zapretControllerProvider.notifier)
                  .setAutoTune(!zapret.autoTune),
              child: ListItem(
                leading: const GlyphIcon(AppGlyphs.wrench),
                title: Text(AppLocalizations.of(context).forkAutoTuneOnFailureWithoutResults),
                trailing: Switch(value: zapret.autoTune,
                  onChanged: zapret.busy ? null : ref.read(zapretControllerProvider.notifier).setAutoTune),
              ),
            ),
            ManagedSetting(
              settingKey: zapretTuneOnFailSetting,
              onTakenOver: zapret.busy ? null : () => ref
                  .read(zapretControllerProvider.notifier)
                  .setTuneOnFail(!zapret.tuneOnFail),
              child: ListItem(
                leading: const GlyphIcon(AppGlyphs.sync),
                title: Text(AppLocalizations.of(context).forkRetuneOnFailure),
                trailing: Switch(value: zapret.tuneOnFail,
                  onChanged: zapret.busy ? null : ref.read(zapretControllerProvider.notifier).setTuneOnFail),
              ),
            ),
            ManagedSetting(
              settingKey: zapretTuneModeSetting,
              child: ListItem<ZapretAutoTuneMode>.options(
                leading: const GlyphIcon(AppGlyphs.sliders),
                title: Text(AppLocalizations.of(context).forkAutoTuneMode),
                options: ZapretAutoTuneMode.values,
                value: zapret.tuneMode,
                textBuilder: (mode) => mode.localizedLabel(AppLocalizations.of(context)),
                onChanged: (mode) => ref.read(zapretControllerProvider.notifier).setTuneMode(mode),
              ),
            ),
          ],
        ],
      ),
    ];
    return CommonScaffold(
      title: 'Zapret',
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
          top: context.sectionsTopPadding,
          bottom: 16 + context.bottomInset,
        ),
        children: sections,
      ),
    );
  }
}

String _runDate(DateTime at) => at.toLocal().toString().split('.').first;

class _ZapretHistoryView extends StatefulWidget {
  const _ZapretHistoryView();

  @override
  State<_ZapretHistoryView> createState() => _ZapretHistoryViewState();
}

class _ZapretHistoryViewState extends State<_ZapretHistoryView> {
  late final Future<List<ZapretTuneRun>> _runs = loadZapretTuneHistory();

  @override
  Widget build(BuildContext context) => CommonScaffold(
    title: AppLocalizations.of(context).forkAutoTuneHistory,
    body: FutureBuilder<List<ZapretTuneRun>>(
      future: _runs,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CommonCircleLoading.page());
        }
        if (snapshot.hasError) {
          return Center(child: Text('${AppLocalizations.of(context).forkCheckFailed}: ${snapshot.error}'));
        }
        final runs = snapshot.data ?? const <ZapretTuneRun>[];
        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
            top: context.sectionsTopPadding,
            bottom: 16 + context.bottomInset,
          ),
          children: [
            if (runs.isEmpty) Center(child: Text(AppLocalizations.of(context).forkEmptyHistory)),
            for (final run in runs)
              ListItem(
                leading: const GlyphIcon(AppGlyphs.clock),
                title: Text(_runDate(run.at)),
                subtitle: Text([
                  run.tuneMode?.localizedLabel(AppLocalizations.of(context)) ?? AppLocalizations.of(context).forkPreviousRun,
                  if (run.duration != null) '${AppLocalizations.of(context).duration}: ${run.duration!.inSeconds} ${AppLocalizations.of(context).seconds}',
                  '${AppLocalizations.of(context).forkResults}: ${run.trials.length}${run.totalStrategies == null ? '' : '/${run.totalStrategies}'} · ${AppLocalizations.of(context).forkSuccess}: ${run.trials.where((trial) => trial.confirmed).length}',
                  if (run.failure != null) AppLocalizations.of(context).forkCompletedWithError,
                ].join('\n')),
                trailing: const GlyphIcon(AppGlyphs.chevronForward),
                onTap: () => BaseNavigator.push<void>(context, ZapretResultsView(run: run)),
              ),
          ],
        );
      },
    ),
  );
}

class ZapretResultsView extends ConsumerWidget {
  const ZapretResultsView({super.key, this.run});
  final ZapretTuneRun? run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zapret = ref.watch(zapretControllerProvider);
    final trials = run?.trials ?? zapret.trials;
    final ranked = shortlistZapretTrials(trials, limit: trials.length);
    final top = shortlistZapretTrials(ranked.where((trial) =>
        !trial.screenedOnly && trial.error == null && trial.score > 0), limit: 5);
    final ranks = {for (final (index, trial) in top.indexed) trial.id: index + 1};

    String nameOf(ZapretTrial trial) => zapret.strategies
        .where((item) => item.id == trial.id).firstOrNull?.name ?? trial.id;

    Future<void> apply(ZapretTrial trial) async {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppLocalizations.of(context).forkApplyStrategy),
          content: Text('${nameOf(trial)} · ${trial.delay} ms'),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(AppLocalizations.of(context).cancel)),
            TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(AppLocalizations.of(context).submit)),
          ],
        ),
      );
      if (accepted != true || !context.mounted) return;
      try {
        await ref.read(zapretControllerProvider.notifier).applyTrial(trial);
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    }

    Widget trialCard(ZapretTrial trial) {
      return Padding(
        padding: const EdgeInsets.all(4),
        child: CardSurface(
          // A result card is a card: its fill follows the card material
          // setting like every other card, sampled through the card pane
          // instead of a pane of its own. The ranked card keeps the
          // selection tint, and with no material the fill stays the plain
          // layer colour of the approved Stable 1.2.1 rollback.
          color: ranks.containsKey(trial.id)
              ? context.colorScheme.primaryContainer
              : governedFill(
                  context,
                  context.raisedSurfaceLevel.colorOf(context.colorScheme),
                  surface: AppearanceSurface.card,
                ),
          radius: AppRadius.xl,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(
                    '${ranks.containsKey(trial.id) ? '#${ranks[trial.id]} · ' : ''}${nameOf(trial)}',
                    style: AppTextStyle.headline.of(context),
                  )),
                  if (run == null && zapret.activeStrategyId == trial.id)
                    const GlyphIcon(AppGlyphs.checkCircle),
                  if (run == null && trial.confirmed)
                    TextButton(onPressed: zapret.busy ? null : () => apply(trial), child: Text(AppLocalizations.of(context).submit)),
                ]),
                Text('${trial.localizedResultLabel(AppLocalizations.of(context))} · ${trial.score}/${trial.screenedOnly ? 2 : 6} · '
                    '${trial.delay > 0 ? '${trial.delay} ms (${AppLocalizations.of(context).forkAverage})' : '—'}'),
                if (trial.screenedOnly)
                  Text(AppLocalizations.of(context).forkScreeningHint),
                if (trial.error != null)
                  Text(trial.error!, style: TextStyle(color: context.colorScheme.error)),
                for (final detail in trial.details)
                  SelectableText(detail),
                if (trial.details.isEmpty)
                  Text(AppLocalizations.of(context).forkNoVerifiedResult),
              ],
            ),
          ),
        ),
      );
    }

    return CommonScaffold(
      title: AppLocalizations.of(context).forkTuneResults,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
          top: context.sectionsTopPadding,
          bottom: 16 + context.bottomInset,
        ),
        children: [
          if (run != null) ...[
            Text(_runDate(run!.at)),
            if (run!.summary != null) Text(run!.summary!),
            if (run!.failure != null) Text(run!.failure!, style: TextStyle(color: context.colorScheme.error)),
          ],
          Text('${AppLocalizations.of(context).forkResults}: ${ranked.length}/${run == null ? zapret.strategies.length : run!.totalStrategies ?? '—'}',
            style: AppTextStyle.headline.of(context)),
          const SizedBox(height: 8),
          Text(top.isEmpty
              ? AppLocalizations.of(context).forkNoFinalists
              : run == null ? AppLocalizations.of(context).forkLiveTopFive : AppLocalizations.of(context).forkHistoryTopFive),
          Text(AppLocalizations.of(context).forkScoringHint),
          const SizedBox(height: 12),
          for (final trial in ranked) trialCard(trial),
        ],
      ),
    );
  }
}
