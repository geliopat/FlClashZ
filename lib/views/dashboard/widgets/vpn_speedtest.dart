import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/vpn_speedtest.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/network_palette.dart';
import 'package:fl_clash/views/vpn_speedtest.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'card.dart';

/// The dashboard card for the built-in VPN speed test: it drives the very
/// measurement the tools page runs — the same [vpnSpeedtestProvider] with
/// the settings the test's own server section holds — so starting,
/// cancelling and the results read the same numbers on both surfaces. The
/// card is not on by default: the reader adds it through the dashboard
/// editor, and a panel can force it through the `flclashz-widgets` header.
class VpnSpeedtestCard extends ConsumerWidget {
  const VpnSpeedtestCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final l = context.appLocalizations;
    final state = ref.watch(vpnSpeedtestProvider);
    final controller = ref.read(vpnSpeedtestProvider.notifier);
    // The exit address stays off the card whenever the app hides it: the
    // hide-IP setting, the panel's hideip header or the simple client.
    final hidden = ref.watch(exitIpHiddenProvider);
    final title = l.forkVpnSpeedtest;
    final transferring =
        state.phase == VpnSpeedtestPhase.download ||
        state.phase == VpnSpeedtestPhase.upload;
    final footnote = AppTextStyle.footnote.of(context).copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    String speed(double? value) => formatSpeed(
      value,
      kbLabel: l.forkSpeedKbps,
      mbLabel: l.forkSpeedMbps,
      gbLabel: l.forkSpeedGbps,
    );
    final hasResults =
        state.downloadMbps != null ||
        state.uploadMbps != null ||
        state.ping != null ||
        (!hidden && state.observedIp != null);
    return DashboardCard(
      semanticLabel: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardCardHeader(
            glyph: AppGlyphs.latency,
            title: title,
            trailing: [
              // The measurement itself stays one tap away in the header, the
              // way the Zapret card keeps its Check now action.
              if (!state.busy)
                DashboardIconButton(
                  glyph: AppGlyphs.bolt,
                  tooltip: ru ? 'Запустить тест' : 'Run test',
                  onPressed: controller.start,
                ),
              DashboardIconButton(
                glyph: AppGlyphs.settings,
                tooltip: ru ? 'Настройки теста' : 'Test settings',
                onPressed: () => showExtend<dynamic>(
                  context,
                  props: const ExtendProps(forceFull: true),
                  builder: (_) => const SpeedtestView(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (state.busy) ...[
            // The run reads exactly like the tools page's run card: the
            // phase, the live rate while a transfer is in flight and the
            // progress of the bytes it planned.
            Text(
              switch (state.phase) {
                VpnSpeedtestPhase.checking => ru
                    ? 'Проверка VPN и сервера...'
                    : 'Checking the VPN and the server...',
                VpnSpeedtestPhase.direct => ru
                    ? 'Замер через Яндекс Интернетометр...'
                    : 'Measuring via Yandex Internetometer...',
                VpnSpeedtestPhase.ping =>
                  ru ? 'Замер задержки...' : 'Measuring latency...',
                VpnSpeedtestPhase.download =>
                  ru ? 'Загрузка...' : 'Downloading...',
                VpnSpeedtestPhase.upload => ru ? 'Отправка...' : 'Uploading...',
                _ => ru ? 'Ошибка' : 'Failed',
              },
              style: AppTextStyle.headline.of(context),
            ),
            if (transferring) ...[
              const SizedBox(height: 4),
              Text(
                speed(state.liveMbps),
                style: AppTextStyle.display.of(context),
              ),
            ],
            if (transferring && state.plannedBytes > 0) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (state.transferredBytes / state.plannedBytes).clamp(
                  0.0,
                  1.0,
                ),
              ),
            ],
            const SizedBox(height: 10),
            FilledButton(
              onPressed: controller.stop,
              child: Text(ru ? 'Отменить' : 'Cancel'),
            ),
          ] else if (hasResults) ...[
            // The last run's numbers, one row each, over the restart action.
            for (final (name, value) in <(String, String)>[
              if (state.downloadMbps case final download?) ('Download', speed(download)),
              if (state.uploadMbps case final upload?) ('Upload', speed(upload)),
              if (state.ping case final ping?)
                ('Ping', '${ping.avgMs.toStringAsFixed(1)} ms'),
              if (state.ping case final ping?)
                ('Jitter', '${ping.jitterMs.toStringAsFixed(1)} ms'),
              if (!hidden && state.observedIp != null)
                (
                  ru ? 'IP, который видит сервер' : 'IP seen by the server',
                  state.observedIp!,
                ),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(child: Text(name, style: footnote)),
                    Text(value, style: footnote),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: controller.start,
              child: Text(ru ? 'Повторить тест' : 'Run again'),
            ),
          ] else ...[
            // Nothing measured yet: the card offers the single action.
            Text(ru ? 'Готов к запуску' : 'Ready to run', textAlign: TextAlign.center, style: footnote),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: controller.start,
              child: Text(ru ? 'Начать тест' : 'Start test'),
            ),
          ],
          if (state.failure != null) ...[
            const SizedBox(height: 6),
            Text(
              _failureText(state, ru),
              style: AppTextStyle.footnote
                  .of(context)
                  .copyWith(color: NetworkTone.reject.of(context)),
            ),
          ],
        ],
      ),
    );
  }

  /// The same one-sentence failure wording the tools page uses.
  static String _failureText(VpnSpeedtestState state, bool ru) {
    final shared = state.sharedOutboundIp;
    final detail = state.failureDetail;
    return switch (state.failure) {
      VpnSpeedtestFailure.vpnOff =>
        ru
            ? 'VPN не запущен. Включите туннель и повторите тест.'
            : 'The VPN is not running. Start the tunnel and repeat the test.',
      VpnSpeedtestFailure.tokenUnavailable =>
        ru
            ? 'Сервер не выдал токен (/bootstrap). Обновите сервер до версии с seal_key и повторите тест.'
            : 'The server did not hand out a token (/bootstrap). Update the server to a version with a seal_key and repeat the test.',
      VpnSpeedtestFailure.unauthorized =>
        ru
            ? 'Сервер отклонил токен (401). Токен на сервере сменился — перезапустите инсталлятор, чтобы раздать новый запечатанный токен.'
            : 'The server rejected the token (401). The token on the server changed — run the installer again to hand out the new sealed token.',
      VpnSpeedtestFailure.ipMismatch =>
        ru
            ? 'Туннель не меняет выход: прямой IP и IP через маршрут совпали — $shared. Проверьте маршруты и выход туннеля.'
            : 'The tunnel does not change the exit: the direct IP and the routed IP match — $shared. Check the routing rules and the tunnel exit.',
      VpnSpeedtestFailure.directFailed =>
        ru
            ? 'Не удалось измерить прямое соединение через Яндекс Интернетометр. Проверьте интернет и повторите тест.'
            : 'The direct connection measurement through Yandex Internetometer failed. Check the internet connection and repeat the test.',
      VpnSpeedtestFailure.timeout =>
        ru
            ? 'Сервер перестал отвечать. Увеличьте тайм-аут в настройках или повторите тест.'
            : 'The server stopped responding. Raise the timeout in the settings or repeat the test.',
      VpnSpeedtestFailure.unreachable =>
        ru
            ? 'Сервер недоступен. Проверьте адрес, DNS и то, что Caddy работает.'
            : 'The server is unreachable. Check the address, the DNS and that Caddy is running.',
      VpnSpeedtestFailure.server =>
        ru
            ? 'Сервер ответил ошибкой${detail == null ? '' : ' $detail'}. Смотрите журнал на сервере.'
            : 'The server answered with an error${detail == null ? '' : ' $detail'}. Check the server log.',
      VpnSpeedtestFailure.cancelled =>
        ru ? 'Тест отменён.' : 'The test was cancelled.',
      null => '',
    };
  }
}