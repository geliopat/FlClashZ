import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/models/managed_settings.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Explains the dimmed rows of a page, shown only while the subscription
/// speaks for at least one of [keys].
class ManagedSettingsHint extends ConsumerWidget {
  const ManagedSettingsHint({super.key, required this.keys});

  final Set<String> keys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final managed = ref.watch(managedSettingsProvider).where(keys.contains);
    if (managed.isEmpty) {
      return const SizedBox.shrink();
    }
    final owned = ref.watch(
      appSettingProvider.select((state) => state.ownedSettings),
    );
    final appLocalizations = context.appLocalizations;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlyphIcon(
            AppGlyphs.info,
            size: 18,
            color: context.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              managed.any(owned.contains)
                  ? '${appLocalizations.managedSettingsHint} '
                        '${appLocalizations.managedSettingsOwnedHint}'
                  : appLocalizations.managedSettingsHint,
              style: context.listCaptionStyle,
            ),
          ),
        ],
      ),
    );
  }
}

/// A settings row the subscription speaks for: dimmed and asking before the
/// user takes it over, then offering to hand it back from its context menu.
class ManagedSetting extends ConsumerWidget {
  const ManagedSetting({
    super.key,
    required this.settingKey,
    required this.child,
    this.onTakenOver,
    this.dimsWhenLocked = true,
    this.showsLock = true,
  });

  final String settingKey;
  final Widget child;
  final VoidCallback? onTakenOver;

  /// False for a control that asks before its own change, so a tap both
  /// takes the setting over and makes the change.
  final bool dimsWhenLocked;

  /// False for a dashboard card, which has no title to carry the lock.
  final bool showsLock;

  Future<void> _takeOver(WidgetRef ref) async {
    final taken = await ref
        .read(managedSettingsActionProvider.notifier)
        .confirmTakeOver(settingKey);
    if (taken && ref.context.mounted) {
      onTakenOver?.call();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isYaml = isClashOwnershipKey(settingKey) && Theme.of(context).platform == TargetPlatform.windows;
    final caption = isYaml && showsLock ? yamlSettingDescription(
      settingKey, russian: Localizations.localeOf(context).languageCode == 'ru',
    ) : null;
    return ManagedSettingRegion(
      caption: caption,
      locked: ref.watch(settingLockedProvider(settingKey)),
      releasable: ref.watch(settingReleasableProvider(settingKey)) ||
          (isClashOwnershipKey(settingKey) && ref.watch(appSettingProvider.select(
            (state) => state.ownedSettings.contains(settingKey)))),
      dimsWhenLocked: dimsWhenLocked,
      showsLock: showsLock,
      onTakeOver: () => _takeOver(ref),
      onRelease: () => ref
          .read(managedSettingsActionProvider.notifier)
          .release(settingKey),
      child: child,
    );
  }
}

/// Explain the option rather than repeating the provider value. A stable
/// config key is the fallback when a translated explanation is unavailable.
String yamlSettingDescription(String key, {required bool russian}) {
  final path = key.startsWith('clash.') ? key.substring(6) : key;
  return switch (path) {
    'allow-lan' => russian ? 'Разрешить подключения из локальной сети' : 'Allow connections from the local network',
    'authentication' => russian ? 'Логин и пароль для локального порта прокси' : 'Username and password for the local proxy port',
    'ipv6' => russian ? 'Разрешить IPv6 в ядре' : 'Enable IPv6 in the core',
    'tcp-concurrent' => russian ? 'Параллельно подключаться к адресам назначения' : 'Connect to destination addresses concurrently',
    'unified-delay' => russian ? 'Унифицировать измерение задержки' : 'Use consistent latency measurement',
    'disable-keep-alive' => russian ? 'Отключить TCP keepalive' : 'Disable TCP keepalive',
    'keep-alive-idle' => russian ? 'Ожидание до первого TCP keepalive, секунды' : 'Idle time before TCP keepalive, seconds',
    'keep-alive-interval' => russian ? 'Интервал TCP keepalive, секунды' : 'TCP keepalive interval, seconds',
    'geodata-loader' => russian ? 'Способ загрузки географических баз в память' : 'How geographic databases are loaded into memory',
    'find-process-mode' => russian ? 'Определение процессов сетевых соединений' : 'Identify processes behind network connections',
    'external-controller' => russian ? 'Адрес внешнего контролера ядра' : 'Address of the core external controller',
    'secret' => russian ? 'Ключ внешнего контролера ядра' : 'Secret key of the core external controller',
    'interface-name' => russian ? 'Сетевой интерфейс для исходящих соединений' : 'Network interface outbound connections use',
    'routing-mark' => russian ? 'Метка маршрутизации для пакетов ядра' : 'Routing mark applied to core packets',
    'tun.enable' => russian ? 'Включить виртуальный сетевой интерфейс TUN' : 'Enable the TUN virtual network interface',
    'tun.stack' => russian ? 'Сетевой стек обработки пакетов TUN' : 'Network stack used to process TUN packets',
    'tun.mtu' => russian ? 'Максимальный размер пакета TUN' : 'Maximum TUN packet size',
    'tun.congestion-controller' => russian ? 'Алгоритм управления перегрузкой TCP' : 'TCP congestion control algorithm',
    'tun.route-exclude-address' => russian ? 'Адреса вне маршрутизации TUN' : 'Addresses excluded from TUN routing',
    'tun.route-address' => russian ? 'Адреса, направляемые в TUN' : 'Addresses routed into TUN',
    'tun.gso' => russian ? 'Ускорение TUN универсальной сегментацией пакетов (GSO)' : 'Speed up TUN with Generic Segmentation Offload',
    'log-level' => russian ? 'Подробность журнала ядра' : 'Core log verbosity',
    _ => path,
  };
}

/// The caption is deliberately separate from the effective setting value.
String? yamlSourceCaption(Map<String, Object>? references, String key, {
  required bool owned, required bool russian,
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
    final bool b => russian ? (b ? 'включено' : 'выключено') : (b ? 'enabled' : 'disabled'),
    final String s when s.isEmpty => russian ? 'пусто' : 'empty',
    final List l when l.isEmpty => russian ? 'пустой список' : 'empty list',
    final List l => l.join(', '),
    _ => value.toString(),
  };
  final source = russian ? 'Из подписки' : 'From subscription';
  return owned ? '$source: $display' : source;
}

/// The same ownership affordance also serves draft/profile-scoped settings.
class ManagedSettingRegion extends StatelessWidget {
  const ManagedSettingRegion({
    super.key,
    required this.locked,
    required this.releasable,
    required this.onTakeOver,
    required this.onRelease,
    required this.child,
    this.dimsWhenLocked = true,
    this.showsLock = true,
    this.caption,
  });

  final String? caption;
  final bool locked;
  final bool releasable;
  final VoidCallback onTakeOver;
  final VoidCallback onRelease;
  final Widget child;
  final bool dimsWhenLocked;
  final bool showsLock;

  Widget _withLock(BuildContext context, {required bool locked}) => showsLock
      ? TitleBadge(badge: SettingLock(locked: locked), caption: caption,
          titleColor: locked ? null : context.colorScheme.primary, child: child)
      : child;

  Widget _withoutLock() => caption == null ? child
      : TitleBadge(badge: null, caption: caption, child: child);

  @override
  Widget build(BuildContext context) {
    if (locked) {
      if (!dimsWhenLocked) return _withoutLock();
      return _LockedSetting(
        onTakeOver: onTakeOver,
        child: _withLock(context, locked: true),
      );
    }
    if (!releasable) return _withoutLock();
    return ContextMenuRegion(
      menuItems: [
        CommonPopupMenuItem(
          glyph: AppGlyphs.lock,
          label: context.appLocalizations.returnToProvider,
          onPressed: onRelease,
        ),
      ],
      child: Semantics(
        hint: context.appLocalizations.managedByYou,
        child: _withLock(context, locked: false),
      ),
    );
  }
}

/// Closed while the subscription speaks for a setting, open once it is the
/// user's.
class SettingLock extends StatelessWidget {
  const SettingLock({super.key, required this.locked});

  final bool locked;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return ExcludeSemantics(
      child: GlyphIcon(
        locked ? AppGlyphs.lock : AppGlyphs.lockOpen,
        size: 16,
        color: locked ? colorScheme.onSurfaceVariant : colorScheme.primary,
      ),
    );
  }
}

/// Keyboard and remote focus stop at the row itself, so Enter asks before a
/// takeover as a tap does rather than reaching the control under the dimming.
class _LockedSetting extends StatefulWidget {
  const _LockedSetting({required this.onTakeOver, required this.child});

  final VoidCallback onTakeOver;
  final Widget child;

  @override
  State<_LockedSetting> createState() => _LockedSettingState();
}

class _LockedSettingState extends State<_LockedSetting> {
  bool _focused = false;

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (_) {
        widget.onTakeOver();
        return null;
      },
    ),
  };

  RoundedSuperellipseBorder _shape(BuildContext context) {
    final position = ItemPositionProvider.of(context)?.position;
    if (position == null) {
      return AppShape.xl;
    }
    final isStart =
        position == ItemPosition.start || position == ItemPosition.startAndEnd;
    final isEnd =
        position == ItemPosition.end || position == ItemPosition.startAndEnd;
    return AppShape.of(
      AppRadius.vertical(
        top: isStart ? AppCorner.xl : AppCorner.none,
        bottom: isEnd ? AppCorner.xl : AppCorner.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      actions: _actions,
      mouseCursor: SystemMouseCursors.click,
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      child: Semantics(
        button: true,
        label: context.appLocalizations.managedByProvider,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTakeOver,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: ShapeDecoration(
              shape: _shape(context).copyWith(
                side: _focused
                    ? focusRingSide(context.colorScheme)
                    : BorderSide.none,
              ),
            ),
            child: Opacity(
              opacity: 0.85,
              child: ExcludeFocus(child: IgnorePointer(child: widget.child)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Show the effective value separately from its source and description.
/// A read-only boolean is a real disabled switch, never a fake enabled control.
class SettingValue extends StatelessWidget {
  const SettingValue({super.key, required this.value, required this.label});

  final Object? value;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (value is bool) {
      return CommonSwitch(value: value as bool, onChanged: null,
        semanticLabel: label, readOnlyState: true);
    }
    return ConstrainedBox(
      // A quarter wider than the old 28%/180-dp box, so a long server list
      // reads on one line; the tooltip still carries the full text.
      constraints: BoxConstraints(
        maxWidth: (MediaQuery.sizeOf(context).width * .35).clamp(90.0, 225.0).toDouble(),
      ),
      child: Tooltip(
        message: label,
        child: Text(label, style: context.listTitleStyle,
          textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
