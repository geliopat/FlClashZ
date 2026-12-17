/// The YAML key catalog and the source captions of the managed settings, kept
/// apart from the widget plumbing of managed_setting.dart: these are plain
/// data answers the rows and the TUN panel ask for, with no Flutter of their
/// own. The explanations are deliberately inline instead of ARB keys, because
/// they describe the core's own option names.
///
/// Explain the option rather than repeating the provider value. A stable
/// config key is the fallback when a translated explanation is unavailable.
String yamlSettingDescription(String key, {required bool russian}) {
  final path = key.startsWith('clash.') ? key.substring(6) : key;
  return switch (path) {
    'allow-lan' =>
      russian
          ? 'Разрешить подключения из локальной сети'
          : 'Allow connections from the local network',
    'authentication' =>
      russian
          ? 'Логин и пароль для локального порта прокси'
          : 'Username and password for the local proxy port',
    'ipv6' => russian ? 'Разрешить IPv6 в ядре' : 'Enable IPv6 in the core',
    'tcp-concurrent' =>
      russian
          ? 'Параллельно подключаться к адресам назначения'
          : 'Connect to destination addresses concurrently',
    'unified-delay' =>
      russian
          ? 'Унифицировать измерение задержки'
          : 'Use consistent latency measurement',
    'disable-keep-alive' =>
      russian ? 'Отключить TCP keepalive' : 'Disable TCP keepalive',
    'keep-alive-idle' =>
      russian
          ? 'Ожидание до первого TCP keepalive, секунды'
          : 'Idle time before TCP keepalive, seconds',
    'keep-alive-interval' =>
      russian
          ? 'Интервал TCP keepalive, секунды'
          : 'TCP keepalive interval, seconds',
    'geodata-loader' =>
      russian
          ? 'Способ загрузки географических баз в память'
          : 'How geographic databases are loaded into memory',
    'find-process-mode' =>
      russian
          ? 'Определение процессов сетевых соединений'
          : 'Identify processes behind network connections',
    'external-controller' =>
      russian
          ? 'Адрес внешнего контролера ядра'
          : 'Address of the core external controller',
    'secret' =>
      russian
          ? 'Ключ внешнего контролера ядра'
          : 'Secret key of the core external controller',
    'interface-name' =>
      russian
          ? 'Сетевой интерфейс для исходящих соединений'
          : 'Network interface outbound connections use',
    'routing-mark' =>
      russian
          ? 'Метка маршрутизации для пакетов ядра'
          : 'Routing mark applied to core packets',
    'tun.enable' =>
      russian
          ? 'Включить виртуальный сетевой интерфейс TUN'
          : 'Enable the TUN virtual network interface',
    'tun.stack' =>
      russian
          ? 'Сетевой стек обработки пакетов TUN'
          : 'Network stack used to process TUN packets',
    'tun.mtu' =>
      russian ? 'Максимальный размер пакета TUN' : 'Maximum TUN packet size',
    'tun.congestion-controller' =>
      russian
          ? 'Алгоритм управления перегрузкой TCP'
          : 'TCP congestion control algorithm',
    'tun.route-exclude-address' =>
      russian
          ? 'Адреса вне маршрутизации TUN'
          : 'Addresses excluded from TUN routing',
    'tun.route-address' =>
      russian ? 'Адреса, направляемые в TUN' : 'Addresses routed into TUN',
    'tun.gso' =>
      russian
          ? 'Ускорение TUN универсальной сегментацией пакетов (GSO)'
          : 'Speed up TUN with Generic Segmentation Offload',
    'log-level' => russian ? 'Подробность журнала ядра' : 'Core log verbosity',
    'dns' => russian
        ? 'Вся секция DNS: резолверы и режим из подписки'
        : 'The whole DNS section: resolvers and mode from the subscription',
    _ => path,
  };
}

/// The caption is deliberately separate from the effective setting value.
String? yamlSourceCaption(
  Map<String, Object>? references,
  String key, {
  required bool owned,
  required bool russian,
}) {
  if (references == null) {
    return owned ? (russian ? 'Локальная настройка' : 'Local setting') : null;
  }
  if (!references.containsKey(key)) {
    return owned
        ? (russian ? 'Локальная настройка' : 'Local setting')
        : (russian ? 'По умолчанию' : 'Default');
  }
  final value = references[key];
  final display = switch (value) {
    final bool b =>
      russian ? (b ? 'включено' : 'выключено') : (b ? 'enabled' : 'disabled'),
    final String s when s.isEmpty => russian ? 'пусто' : 'empty',
    final List l when l.isEmpty => russian ? 'пустой список' : 'empty list',
    final List l => l.join(', '),
    _ => value.toString(),
  };
  final source = russian ? 'Из подписки' : 'From subscription';
  return owned ? '$source: $display' : source;
}
