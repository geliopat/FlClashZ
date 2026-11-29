import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/foundation.dart' show ValueNotifier;

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/features/update/asset.dart';
import 'package:fl_clash/features/update/controller.dart';
import 'package:fl_clash/features/update/platform.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

class UpdateDialog extends StatefulWidget {
  final UpdateController Function() createController;
  final String version;
  final InlineSpan notes;
  final bool approved;

  /// Offered in place of a plain close on a reminder the app raised itself:
  /// later automatic checks skip this release, not the ones after it.
  final VoidCallback? onHide;
  final VoidCallback onOpenReleasePage;

  const UpdateDialog({
    super.key,
    required this.createController,
    required this.version,
    required this.notes,
    required this.onOpenReleasePage,
    this.onHide,
    this.approved = false,
  });

  @override
  State<UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<UpdateDialog> {
  late final UpdateController _controller = widget.createController();

  @override
  void initState() {
    super.initState();
    if (widget.approved) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.canDownload) unawaited(_downloadApproved());
      });
    }
  }

  Future<void> _downloadApproved() async {
    await _controller.download();
    if (mounted && widget.approved && _controller.value.phase == UpdatePhase.ready) {
      await _controller.install();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  Widget _action(String label, VoidCallback onPressed) =>
      TextButton(onPressed: onPressed, child: Text(label));

  /// Stacked with the first at the bottom, so the step forward sits on top.
  List<Widget> _actions(AppLocalizations l10n, UpdateState state) {
    final close = _action(l10n.close, _close);
    return switch (state.phase) {
      UpdatePhase.idle => [
        if (widget.onHide case final hide?)
          _action(l10n.updateHide, () {
            hide();
            _close();
          })
        else
          close,
        if (_controller.canDownload)
          _action(l10n.goDownload, _downloadApproved),
      ],
      UpdatePhase.downloading => [
        _action(l10n.cancel, _controller.cancel),
        switch (state.total) {
          final total? when total > 0 => _ProgressAction(
            progress: state.received / total,
            label: '${(state.received * 100 / total).floor()}%',
          ),
          _ => _ProgressAction(
            progress: null,
            label: state.received.traffic.show,
          ),
        },
      ],
      UpdatePhase.verifying => [
        _action(l10n.cancel, _controller.cancel),
        _ProgressAction(progress: 1, label: l10n.updateVerifying),
      ],
      UpdatePhase.ready => [
        close,
        _action(l10n.updateInstall, _controller.install),
      ],
      UpdatePhase.installing => const [],
      UpdatePhase.done => [close],
      UpdatePhase.failed => [close, _action(l10n.retry, _downloadApproved)],
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return ValueListenableBuilder<UpdateState>(
      valueListenable: _controller,
      builder: (context, state, _) => PopScope(
        canPop: state.phase != UpdatePhase.installing,
        child: CommonDialog(
          title: widget.approved ? l10n.updateInstall : l10n.discoverNewVersion,
          stackActions: true,
          actions: _actions(l10n, state),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              _VersionHeading(
                version: widget.version,
                onOpenReleasePage: widget.onOpenReleasePage,
              ),
              SelectableText.rich(
                TextSpan(children: [widget.notes]),
                style: const TextStyle(overflow: TextOverflow.visible),
              ),
              _UpdateStatus(
                state: state,
                kind: _controller.platform.target.kind,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A core update cannot use the OS installer controller: Helper staging and
/// transactional activation are separate from downloading the executable.
/// Share the existing progress state and visual components instead.
class CoreUpdateProgress extends ValueNotifier<UpdateState> {
  CoreUpdateProgress() : super(const UpdateState(UpdatePhase.downloading));

  final token = CancelToken();
  bool get cancelled => token.isCancelled;
  bool get canCancel => !cancelled &&
      (value.phase == UpdatePhase.downloading || value.phase == UpdatePhase.verifying);

  void cancel() {
    if (!canCancel) return;
    token.cancel('core update cancelled');
    notifyListeners();
  }

  void received(int bytes, int? total) {
    if (canCancel && value.phase == UpdatePhase.downloading &&
        (value.received == 0 || bytes == total || bytes - value.received >= 128 * 1024)) {
      value = UpdateState(UpdatePhase.downloading, received: bytes, total: total);
    }
  }

  void verifying() {
    if (canCancel) value = const UpdateState(UpdatePhase.verifying);
  }

  /// No asynchronous gap between cancellation admission and the point of no
  /// return. The lifecycle owner must finish activation or rollback.
  bool beginInstall() {
    if (!canCancel) return false;
    value = const UpdateState(UpdatePhase.installing);
    return true;
  }

  void finish({required bool success, UpdateException? error}) {
    value = cancelled
        ? const UpdateState(UpdatePhase.idle)
        : success
            ? const UpdateState(UpdatePhase.done)
            : UpdateState(UpdatePhase.failed,
                error: error ?? const UpdateException(UpdateErrorKind.installFailed));
  }
}

class CoreUpdateProgressDialog extends StatelessWidget {
  const CoreUpdateProgressDialog({super.key, required this.progress,
    required this.version, required this.russian, required this.hasClientUpdate});

  final CoreUpdateProgress progress;
  final String version;
  final bool russian;
  final bool hasClientUpdate;

  String tr(String ru, String en) => russian ? ru : en;

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    return ValueListenableBuilder<UpdateState>(
      valueListenable: progress,
      builder: (context, state, _) {
        final terminal = !state.isWorking;
        final status = progress.cancelled
            ? (terminal ? tr('Обновление отменено', 'Update cancelled')
                : tr('Отмена и очистка файлов…', 'Cancelling and cleaning up…'))
            : switch (state.phase) {
                UpdatePhase.downloading => tr('Загрузка ядра', 'Downloading core'),
                UpdatePhase.verifying => l10n.updateVerifying,
                UpdatePhase.installing => tr('Активация ядра и проверка запуска', 'Activating core and checking startup'),
                UpdatePhase.done => tr('Ядро обновлено', 'Core updated'),
                UpdatePhase.failed => updateErrorText(l10n, state.error!.kind),
                _ => '',
              };
        final total = state.total;
        final fraction = state.phase == UpdatePhase.downloading && total != null && total > 0
            ? (state.received / total).clamp(0.0, 1.0).toDouble() : null;
        return PopScope(
          canPop: terminal,
          child: CommonDialog(
            title: tr('Обновление ядра', 'Core update'),
            stackActions: true,
            actions: [
              if (terminal)
                TextButton(onPressed: () => Navigator.of(context).pop(),
                  child: Text(hasClientUpdate && !progress.cancelled
                      ? tr('Продолжить', 'Continue') : l10n.close))
              else if (progress.canCancel)
                TextButton(onPressed: progress.cancel, child: Text(l10n.cancel)),
              if (!terminal && !progress.cancelled && state.phase == UpdatePhase.downloading)
                _ProgressAction(progress: fraction,
                  label: fraction == null ? state.received.traffic.show : '${(fraction * 100).floor()}%'),
            ],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text('FlClashZ Core $version', style: AppTextStyle.title2.of(context)),
                Text(status),
                if (state.error?.detail case final detail?) SelectableText(detail),
                if (!terminal && (progress.cancelled || state.phase != UpdatePhase.downloading))
                  const LinearProgressIndicator(minHeight: 4),
                if (terminal && state.phase == UpdatePhase.failed)
                  Text(tr('Для повторной попытки снова проверьте обновления.',
                      'Check for updates again to retry.')),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _VersionHeading extends StatelessWidget {
  final String version;
  final VoidCallback onOpenReleasePage;

  const _VersionHeading({
    required this.version,
    required this.onOpenReleasePage,
  });

  @override
  Widget build(BuildContext context) {
    final link = context.appLocalizations.updateViewOnGitHub;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      children: [
        Flexible(
          child: SelectableText(
            version,
            style: AppTextStyle.title2.of(context),
          ),
        ),
        Semantics(
          link: true,
          button: true,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onOpenReleasePage,
              child: Text(
                link,
                style: AppTextStyle.subheadline
                    .of(context)
                    .copyWith(color: context.colorScheme.primary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UpdateStatus extends StatelessWidget {
  final UpdateState state;
  final UpdateInstallKind kind;

  const _UpdateStatus({required this.state, required this.kind});

  @override
  Widget build(BuildContext context) {
    final l10n = context.appLocalizations;
    final error = state.error;
    final String? text;
    switch (state.phase) {
      case UpdatePhase.idle:
        text = switch (kind) {
          UpdateInstallKind.packageManager => l10n.updatePackageManager,
          UpdateInstallKind.unsupported => l10n.updateUnsupported,
          _ => null,
        };
      case UpdatePhase.downloading || UpdatePhase.verifying:
        text = null;
      case UpdatePhase.installing:
        text = l10n.updateInstalling;
      case UpdatePhase.ready:
        text = error == null ? l10n.updateReady : null;
      case UpdatePhase.done:
        text = switch (state.result) {
          UpdateInstallResult.openedImage => l10n.updateOpenedImage,
          UpdateInstallResult.handedOff => l10n.updateHandedOff,
          _ => l10n.updateExiting,
        };
      case UpdatePhase.failed:
        text = null;
    }
    final installing = state.phase == UpdatePhase.installing;
    if (text == null && error == null && !installing) {
      return const SizedBox.shrink();
    }
    final colorScheme = context.colorScheme;
    final style = AppTextStyle.subheadline.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (installing) const LinearProgressIndicator(minHeight: 4),
          if (text != null) Text(text, style: style),
          if (error != null) ...[
            Text(
              updateErrorText(l10n, error.kind),
              style: style.copyWith(color: colorScheme.error),
            ),
            if (error.detail != null && _showsDetail(error.kind))
              Text(
                error.detail!,
                style: AppTextStyle.caption1
                    .of(context)
                    .copyWith(color: colorScheme.onSurfaceVariant),
              ),
          ],
        ],
      ),
    );
  }

  bool _showsDetail(UpdateErrorKind kind) =>
      kind == UpdateErrorKind.network || kind == UpdateErrorKind.installFailed;
}

/// The primary action while a download runs: its fill sweeps across the
/// button as the bytes arrive.
class _ProgressAction extends StatelessWidget {
  final double? progress;
  final String label;

  const _ProgressAction({required this.progress, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final progress = this.progress;
    return TextButton(
      onPressed: null,
      clipBehavior: Clip.antiAlias,
      style: ButtonStyle(
        backgroundColor: WidgetStatePropertyAll(colorScheme.primary),
        foregroundColor: WidgetStatePropertyAll(colorScheme.onPrimary),
        backgroundBuilder: progress == null
            ? null
            : (context, _, child) => Stack(
                fit: StackFit.passthrough,
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: AnimatedFractionallySizedBox(
                      duration: const Duration(milliseconds: 200),
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: progress.clamp(0, 1),
                      child: ColoredBox(
                        color: colorScheme.onPrimary.withValues(alpha: 0.24),
                      ),
                    ),
                  ),
                  ?child,
                ],
              ),
      ),
      child: Text(label),
    );
  }
}

String updateErrorText(AppLocalizations l10n, UpdateErrorKind kind) =>
    switch (kind) {
      UpdateErrorKind.noAsset => l10n.updateErrorNoAsset,
      UpdateErrorKind.noChecksum => l10n.updateErrorNoChecksum,
      UpdateErrorKind.untrustedHost => l10n.updateErrorUntrustedHost,
      UpdateErrorKind.tooLarge => l10n.updateErrorTooLarge,
      UpdateErrorKind.incomplete => l10n.updateErrorIncomplete,
      UpdateErrorKind.network => l10n.updateErrorNetwork,
      UpdateErrorKind.checksumMismatch => l10n.updateErrorChecksum,
      UpdateErrorKind.identityMismatch => l10n.updateErrorIdentity,
      UpdateErrorKind.notNewer => l10n.updateErrorNotNewer,
      UpdateErrorKind.busy => l10n.updateErrorBusy,
      UpdateErrorKind.safeMode => l10n.updateErrorSafeMode,
      UpdateErrorKind.installPermission => l10n.updateErrorPermission,
      UpdateErrorKind.installFailed => l10n.updateErrorInstall,
    };
