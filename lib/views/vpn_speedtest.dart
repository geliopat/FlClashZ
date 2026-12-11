import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/vpn_speedtest.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/network_palette.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The built-in speedtest page for the user's own streaming server:
/// run the measurement, watch it live, tune the server below. The entry
/// point in the tools list is Windows-only, like the other network tools.
class SpeedtestView extends ConsumerWidget {
  const SpeedtestView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final state = ref.watch(vpnSpeedtestProvider);
    final settings = ref.watch(vpnSpeedtestSettingsProvider);
    final controller = ref.read(vpnSpeedtestProvider.notifier);
    final settingsController = ref.read(
      vpnSpeedtestSettingsProvider.notifier,
    );
    return CommonScaffold(
      title: ru ? 'Speedtest через VPN' : 'Speedtest over VPN',
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          context.sectionsTopPadding,
          16,
          16 + context.bottomInset,
        ),
        children: [
          generateSection(
            title: ru ? 'Измерение' : 'Measurement',
            items: [
              _SpeedtestRunCard(
                state: state,
                ru: ru,
                onStart: controller.start,
                onCancel: controller.stop,
              ),
            ],
            footer: ru
                ? 'Порядок: проверка API → Ping → Download → Upload. Весь трафик идёт через активный VPN-туннель.'
                : 'Order: API check → Ping → Download → Upload. All traffic goes through the active VPN tunnel.',
          ),
          if (_hasResults(state))
            generateSection(
              title: ru ? 'Результаты' : 'Results',
              items: _resultRows(context, state, ru),
            ),
          generateSection(
            title: ru ? 'Сервер' : 'Server',
            items: [
              ListItem.input(
                leading: const GlyphIcon(AppGlyphs.link),
                title: Text(ru ? 'Адрес сервера' : 'Server address'),
                subtitle: Text(
                  ru
                      ? 'Публичный HTTPS-адрес вашего speedtest-сервера (Caddy → Python API).'
                      : 'The public HTTPS address of your speedtest server (Caddy → Python API).',
                ),
                dialogTitle: ru ? 'Адрес сервера' : 'Server address',
                value: settings.serverUrl,
                maxLength: TextInputLimits.url,
                validator: (value) =>
                    validTestEndpoint(value?.trim() ?? '')
                    ? null
                    : (ru ? 'Некорректный URL' : 'Invalid URL'),
                onChanged: (value) {
                  final text = value?.trim() ?? '';
                  if (validTestEndpoint(text)) {
                    settingsController.update(
                      (current) => current.copyWith(serverUrl: text),
                    );
                  }
                },
              ),
              ListItem.input(
                leading: const GlyphIcon(AppGlyphs.key),
                title: const Text('API token'),
                subtitle: Text(
                  ru
                      ? 'Секретный токен из config.json на сервере (заголовок X-API-Token).'
                      : 'The secret token from the server config.json (the X-API-Token header).',
                ),
                dialogTitle: 'API token',
                value: settings.apiToken,
                maxLength: TextInputLimits.name,
                onChanged: (value) => settingsController.update(
                  (current) =>
                      current.copyWith(apiToken: value?.trim() ?? ''),
                ),
              ),
              ListItem<int>.options(
                leading: const GlyphIcon(AppGlyphs.download),
                title: Text(
                  ru ? 'Объём теста загрузки' : 'Download test size',
                ),
                subtitle: Text(
                  ru
                      ? 'Сколько данных запросить у сервера при замере загрузки.'
                      : 'How much data to request from the server for the download test.',
                ),
                options: VpnSpeedtestSettings.sizeOptions,
                value: settings.downloadSizeMb,
                textBuilder: (value) => '$value MB',
                onChanged: (value) => settingsController.update(
                  (current) => current.copyWith(downloadSizeMb: value),
                ),
              ),
              ListItem<int>.options(
                leading: const GlyphIcon(AppGlyphs.upload),
                title: Text(ru ? 'Объём теста отправки' : 'Upload test size'),
                subtitle: Text(
                  ru
                      ? 'Сколько данных отправить серверу при замере отправки.'
                      : 'How much data to send to the server for the upload test.',
                ),
                options: VpnSpeedtestSettings.sizeOptions,
                value: settings.uploadSizeMb,
                textBuilder: (value) => '$value MB',
                onChanged: (value) => settingsController.update(
                  (current) => current.copyWith(uploadSizeMb: value),
                ),
              ),
              ListItem<int>.options(
                leading: const GlyphIcon(AppGlyphs.latency),
                title: Text(
                  ru ? 'Число замеров задержки' : 'Latency samples',
                ),
                subtitle: Text(
                  ru
                      ? 'Сколько последовательных запросов отправить для Ping и Jitter.'
                      : 'How many sequential requests to send for Ping and Jitter.',
                ),
                options: VpnSpeedtestSettings.pingOptions,
                value: settings.pingCount,
                textBuilder: (value) => '$value',
                onChanged: (value) => settingsController.update(
                  (current) => current.copyWith(pingCount: value),
                ),
              ),
              ListItem<int>.options(
                leading: const GlyphIcon(AppGlyphs.clock),
                title: Text(ru ? 'Тайм-аут' : 'Timeout'),
                subtitle: Text(
                  ru
                      ? 'Сколько секунд ждать ответ или данные до отмены замера.'
                      : 'How many seconds to wait for an answer or data before giving up.',
                ),
                options: VpnSpeedtestSettings.timeoutOptions,
                value: settings.timeoutSeconds,
                textBuilder: (value) => ru ? '$value сек.' : '$value s',
                onChanged: (value) => settingsController.update(
                  (current) => current.copyWith(timeoutSeconds: value),
                ),
              ),
              ListItem<int>.options(
                leading: const GlyphIcon(AppGlyphs.split),
                title: Text(ru ? 'Потоки загрузки' : 'Download streams'),
                subtitle: Text(
                  ru
                      ? 'Параллельных соединений для замера загрузки. Маленький объём теста автоматически уменьшает их число.'
                      : 'Parallel connections for the download test. A small test size lowers the count automatically.',
                ),
                options: VpnSpeedtestSettings.streamOptions,
                value: settings.streams,
                textBuilder: (value) => '$value',
                onChanged: (value) => settingsController.update(
                  (current) => current.copyWith(streams: value),
                ),
              ),
            ],
            footer: ru
                ? 'Адрес и токен — из вывода установочного скрипта на сервере.'
                : 'The address and the token come from the installer output on the server.',
          ),
        ],
      ),
    );
  }

  static bool _hasResults(VpnSpeedtestState state) =>
      state.downloadMbps != null ||
      state.uploadMbps != null ||
      state.ping != null ||
      state.observedIp != null;

  static List<Widget> _resultRows(
    BuildContext context,
    VpnSpeedtestState state,
    bool ru,
  ) {
    final downloadTone = NetworkTone.download.of(context);
    final uploadTone = NetworkTone.upload.of(context);
    final ping = state.ping;
    String mbps(double? value) => value == null
        ? '—'
        : '${value.toStringAsFixed(value >= 100 ? 0 : 1)} Mbps';
    String ms(double? value) => value == null ? '—' : '${value.toStringAsFixed(1)} ms';
    return [
      ListItem(
        leading: const GlyphIcon(AppGlyphs.download),
        title: const Text('Download'),
        trailing: Text(
          mbps(state.downloadMbps),
          style: TextStyle(color: downloadTone),
        ),
      ),
      ListItem(
        leading: const GlyphIcon(AppGlyphs.upload),
        title: const Text('Upload'),
        trailing: Text(
          mbps(state.uploadMbps),
          style: TextStyle(color: uploadTone),
        ),
      ),
      ListItem(
        leading: const GlyphIcon(AppGlyphs.latency),
        title: const Text('Ping'),
        subtitle: ping == null
            ? null
            : Text(
                ru
                    ? 'мин ${ms(ping.minMs)} / макс ${ms(ping.maxMs)}'
                    : 'min ${ms(ping.minMs)} / max ${ms(ping.maxMs)}',
              ),
        trailing: Text(ms(ping?.avgMs)),
      ),
      ListItem(
        leading: const GlyphIcon(AppGlyphs.swap),
        title: Text(ru ? 'Джиттер' : 'Jitter'),
        subtitle: Text(
          ru ? 'Колебание задержки между запросами' : 'Delay variation between requests',
        ),
        trailing: Text(ms(ping?.jitterMs)),
      ),
      if (state.observedIp != null)
        ListItem(
          leading: const GlyphIcon(AppGlyphs.globe),
          title: Text(
            ru ? 'IP, который видит сервер' : 'IP seen by the server',
          ),
          trailing: Text(state.observedIp!),
        ),
    ];
  }
}

/// The run card: phase, live speed, progress and the single Start/Cancel
/// action. Everything the measurement does shows up here.
class _SpeedtestRunCard extends StatelessWidget {
  const _SpeedtestRunCard({
    required this.state,
    required this.ru,
    required this.onStart,
    required this.onCancel,
  });

  final VpnSpeedtestState state;
  final bool ru;
  final VoidCallback onStart;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final transferring =
        state.phase == VpnSpeedtestPhase.download ||
        state.phase == VpnSpeedtestPhase.upload;
    final phaseText = switch (state.phase) {
      VpnSpeedtestPhase.idle => ru ? 'Готов к запуску' : 'Ready to run',
      VpnSpeedtestPhase.checking =>
        ru ? 'Проверка VPN и сервера...' : 'Checking the VPN and the server...',
      VpnSpeedtestPhase.ping =>
        ru ? 'Замер задержки...' : 'Measuring latency...',
      VpnSpeedtestPhase.download =>
        ru ? 'Загрузка...' : 'Downloading...',
      VpnSpeedtestPhase.upload => ru ? 'Отправка...' : 'Uploading...',
      VpnSpeedtestPhase.done => ru ? 'Готово' : 'Done',
      VpnSpeedtestPhase.failed => ru ? 'Ошибка' : 'Failed',
      VpnSpeedtestPhase.cancelled => ru ? 'Отменено' : 'Cancelled',
    };
    final progress = state.plannedBytes > 0
        ? (state.transferredBytes / state.plannedBytes).clamp(0.0, 1.0)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(phaseText, style: AppTextStyle.headline.of(context)),
          if (transferring && state.busy) ...[
            const SizedBox(height: 4),
            Text(
              '${state.liveMbps.toStringAsFixed(state.liveMbps >= 100 ? 0 : 1)} Mbps',
              style: AppTextStyle.display.of(context),
            ),
            if (progress != null) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progress),
              const SizedBox(height: 4),
              Text(
                _formatBytes(state.transferredBytes),
                style: AppTextStyle.footnote.of(context),
              ),
            ],
          ] else if (state.phase == VpnSpeedtestPhase.ping && state.busy) ...[
            const SizedBox(height: 4),
            Text(
              ru
                  ? 'Запрос ${state.transferredBytes + 1} из ${state.plannedBytes}'
                  : 'Request ${state.transferredBytes + 1} of ${state.plannedBytes}',
              style: AppTextStyle.subheadline.of(context),
            ),
          ],
          if (state.failure != null) ...[
            const SizedBox(height: 6),
            Text(
              _failureText(state, ru),
              style: TextStyle(color: NetworkTone.reject.of(context)),
            ),
          ],
          const SizedBox(height: 12),
          if (state.busy)
            FilledButton(
              onPressed: onCancel,
              child: Text(ru ? 'Отменить' : 'Cancel'),
            )
          else
            FilledButton(
              onPressed: onStart,
              child: Text(ru ? 'Начать тест' : 'Start test'),
            ),
        ],
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes >= 1000000000) {
      return '${(bytes / 1000000000).toStringAsFixed(2)} GB';
    }
    if (bytes >= 1000000) {
      return '${(bytes / 1000000).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1000).toStringAsFixed(0)} kB';
  }
}

/// One human sentence per failure; the view owns the wording so the
/// controller stays free of localizations.
String _failureText(VpnSpeedtestState state, bool ru) {
  final observed = state.observedIp;
  final expected = state.expectedOutboundIp;
  final detail = state.failureDetail;
  return switch (state.failure) {
    VpnSpeedtestFailure.vpnOff =>
      ru
          ? 'VPN не запущен. Включите туннель и повторите тест.'
          : 'The VPN is not running. Start the tunnel and repeat the test.',
    VpnSpeedtestFailure.missingToken =>
      ru
          ? 'Не указан API token. Вставьте токен из config.json сервера в настройках ниже.'
          : 'No API token. Paste the token from the server config.json in the settings below.',
    VpnSpeedtestFailure.unauthorized =>
      ru
          ? 'Сервер отклонил API token (401). Проверьте токен в настройках ниже.'
          : 'The server rejected the API token (401). Check the token in the settings below.',
    VpnSpeedtestFailure.ipMismatch =>
      ru
          ? 'Трафик к серверу идёт мимо VPN: сервер видит IP $observed, а текущий выход VPN — $expected. Проверьте маршруты для этого домена.'
          : 'Traffic to the server bypasses the VPN: the server sees IP $observed, while the current VPN exit is $expected. Check the routing rules for this domain.',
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
