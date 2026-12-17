import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/models/managed_settings.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'managed_setting_yaml.dart';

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
              appLocalizations.managedSettingsHint,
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
    // The open lock is an honest claim only while the subscription still
    // speaks for the key; an owned key it dropped wears the hand-back menu
    // without a lock.
    final providerReleasable = ref.watch(settingReleasableProvider(settingKey));
    return ManagedSettingRegion(
      caption: caption,
      locked: ref.watch(settingLockedProvider(settingKey)),
      releasable: providerReleasable ||
          (isClashOwnershipKey(settingKey) && ref.watch(appSettingProvider.select(
            (state) => state.ownedSettings.contains(settingKey)))),
      showsOpenLock: providerReleasable,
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
    this.showsOpenLock = true,
    this.caption,
    this.releaseLabel,
    this.releaseGlyph,
  });

  /// The hand-back item's wording and glyph. The override page swaps them for
  /// a row the subscription never named, where "return to provider" would be
  /// a lie and the row is simply removed.
  final String? releaseLabel;
  final Glyph? releaseGlyph;

  final String? caption;
  final bool locked;
  final bool releasable;

  /// The open half of the lock pair: a subscription-derived row wears it once
  /// the user's value overrides the subscription's. A row the subscription
  /// never named clears it, so only provider settings ever show one.
  final bool showsOpenLock;
  final VoidCallback onTakeOver;
  final VoidCallback onRelease;
  final Widget child;
  final bool dimsWhenLocked;
  final bool showsLock;

  // A subscription-derived row wears its lock in both states: closed while
  // the subscription speaks for it, open once the user's value overrides it.
  // The accent title color backs both states; a row the subscription never
  // named wears no badge at all, however it is styled.
  Widget _withLock(BuildContext context, {required bool locked}) => showsLock
      ? TitleBadge(
          badge: locked
              ? const SettingLock(locked: true)
              : (showsOpenLock ? const SettingLock(locked: false) : null),
          caption: caption,
          titleColor: locked ? null : context.colorScheme.primary,
          child: child,
        )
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
          glyph: releaseGlyph ?? AppGlyphs.lock,
          label:
              releaseLabel ?? context.appLocalizations.returnToProvider,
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
              opacity: 0.6,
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
