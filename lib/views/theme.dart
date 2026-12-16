import 'dart:async';
import 'dart:math';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/appearance.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/material_appearance.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/ui/button.dart';
import 'package:fl_clash/ui/card_surface.dart';
import 'package:fl_clash/ui/hover_glow.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:fl_clash/views/font_family.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ThemeView extends StatelessWidget {
  const ThemeView({super.key});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return BaseScaffold(
      title: appLocalizations.theme,
      body: ListView(
        padding: EdgeInsets.only(
          top: context.appBarInset,
          bottom: 32 + context.bottomInset,
        ),
        children: [
          const SizedBox(height: 16),
          const ManagedSettingsHint(keys: themePageKeys),
          // The sections run from the general to the specific: the mode and
          // the accent first, the surfaces they colour next, then the type
          // and the interface behaviour.
          ListHeader(title: appLocalizations.forkSectionAppearance),
          const ManagedSetting(
            settingKey: 'view.app.theme',
            child: _ThemeModeItem(),
          ),
          const SizedBox(height: 16),
          const ManagedSetting(
            settingKey: 'view.app.color',
            child: _PrimaryColorItem(key: ValueKey('theme-primary-color')),
          ),
          if (system.isWindows && !safeModeBuild) ...const [
            SizedBox(height: 16),
            _AppearanceSettingsCard(
              key: ValueKey('theme-window-appearance-card'),
              child: _WindowAppearanceItem(),
            ),
            SizedBox(height: 16),
            _AppearanceSettingsCard(
              key: ValueKey('theme-card-appearance-card'),
              child: _PaneAppearanceItem(AppearanceSurface.card),
            ),
            SizedBox(height: 16),
            _AppearanceSettingsCard(
              key: ValueKey('theme-button-appearance-card'),
              child: _PaneAppearanceItem(AppearanceSurface.button),
            ),
            SizedBox(height: 16),
            _AppearanceSettingsCard(
              key: ValueKey('theme-glow-card'),
              child: _GlowIntensityItem(),
            ),
          ],
          ListHeader(title: appLocalizations.forkSectionText),
          const _FontFamilyItem(key: ValueKey('theme-font-family')),
          const SizedBox(height: 16),
          const _TextScaleFactorItem(key: ValueKey('theme-text-scale')),
          ListHeader(title: appLocalizations.forkSectionInterface),
          const ManagedSetting(
            settingKey: 'view.app.navbar',
            child: _NavigationBarItem(),
          ),
          const SizedBox(height: 16),
          const ManagedSetting(
            settingKey: 'view.app.tabs',
            child: _TabAnimationItem(),
          ),
        ],
      ),
    );
  }
}

/// A passive settings surface, rather than a disabled or nested button.
/// The selected card material is shared with the rest of the application.
class _AppearanceSettingsCard extends StatelessWidget {
  const _AppearanceSettingsCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final level = context.raisedSurfaceLevel;
    final appearance = MaterialAppearanceTheme.of(context)
        ?.pane(AppearanceSurface.card) ?? defaultPaneAppearance;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: LocalMaterialPane(
        appearance: appearance,
        color: level.colorOf(context.colorScheme),
        shape: AppShape.lg,
        child: SurfaceScope(
          level: level,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    );
  }
}

/// The window's own card: the owner picks the window's colour apart from
/// the accent and sets how strongly the colour mixes over the mode's base.
class _WindowAppearanceItem extends ConsumerStatefulWidget {
  const _WindowAppearanceItem();

  @override
  ConsumerState<_WindowAppearanceItem> createState() =>
      _WindowAppearanceItemState();
}

class _WindowAppearanceItemState extends ConsumerState<_WindowAppearanceItem> {
  double? _intensityDraft;

  void _update(ThemeProps Function(ThemeProps state) update) {
    setState(() => _intensityDraft = null);
    ref
        .read(themeSettingProvider.notifier)
        .update(update);
  }

  void _pickColor(Color initial) {
    showSheet<void>(
      context: context,
      props: const SheetProps(detents: [0.9]),
      builder: (_) => _CustomColorSheet(
        initialColor: initial,
        onConfirmed: (color) {
          if (context.mounted) {
            _update((state) => state.copyWith(windowColor: color));
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    final props = ref.watch(themeSettingProvider);
    final color = props.windowColor;
    // The swatch shows the colour the window paints now: the mode base
    // while no colour is picked, otherwise the mix the intensity writes.
    final effective = SurfaceLevel.page.colorOf(context.colorScheme);
    final intensity = _intensityDraft ?? props.windowColorIntensity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoHeader(
          info: Info(
            label: l.forkWindowParameters,
            glyph: AppGlyphs.pureBlack,
          ),
          actions: [
            _ResetButton(
              onPressed: () => _update(
                (state) => state.copyWith(windowColor: null, windowColorIntensity: 1.0),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WindowColorRow(
                selected: color,
                baseColor: effective,
                onSelect: (value) => _update(
                  (state) => state.copyWith(windowColor: value),
                ),
                onAdd: () => _pickColor(
                  color != null ? Color(color) : effective,
                ),
              ),
              Text('${l.forkWindowColorIntensity}: ${(intensity * 100).round()}%'),
              SliderTheme(
                data: SliderDefaultsM3(context),
                child: Slider(
                  value: intensity,
                  max: 1,
                  divisions: 20,
                  // The intensity only paints while a colour is picked;
                  // without one the window keeps the mode base and the
                  // slider rests.
                  onChanged: color == null
                      ? null
                      : (value) => setState(() => _intensityDraft = value),
                  onChangeEnd: color == null
                      ? null
                      : (value) => _update(
                          (state) => state.copyWith(windowColorIntensity: value),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The row that picks the window's colour: the mode base first, then the
/// preset accents and any exact colour the owner picked, and the button
/// that opens the sheet for a colour of their own.
class _WindowColorRow extends StatelessWidget {
  const _WindowColorRow({
    required this.selected,
    required this.baseColor,
    required this.onSelect,
    required this.onAdd,
  });

  final int? selected;
  final Color baseColor;
  final ValueChanged<int?> onSelect;
  final VoidCallback onAdd;

  static const double _minGap = 6;

  @override
  Widget build(BuildContext context) {
    final l = context.appLocalizations;
    // A picked colour outside the presets earns its own swatch beside
    // them, so the check always lands on the colour the window paints.
    final colors = [
      ...defaultPrimaryColors,
      if (selected != null && !defaultPrimaryColors.contains(selected))
        selected!,
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (_, constraints) {
          const cell = _ColorSwatch.size;
          final width = constraints.maxWidth;
          final columns = max(
            1,
            ((width + _minGap) / (cell + _minGap)).floor(),
          );
          final gap = columns > 1
              ? ((width - columns * cell) / (columns - 1)).floorToDouble()
              : 0.0;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              _ColorSwatch(
                key: const ValueKey('window-color-base'),
                color: null,
                systemColor: baseColor,
                isSelected: selected == null,
                label: l.forkWindowColor,
                onPressed: () => onSelect(null),
              ),
              for (final color in colors)
                _ColorSwatch(
                  key: ValueKey('window-color-$color'),
                  color: Color(color),
                  systemColor: baseColor,
                  isSelected: selected == color,
                  label: '${l.forkWindowColor} ${Color(color).hex}',
                  onPressed: () => onSelect(color),
                ),
              _AddColorButton(
                key: const ValueKey('window-color-add'),
                onPressed: onAdd,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A card's or a button's card: the owner walks the surface toward light or
/// dark and sets how strongly the accent leans into it.
class _PaneAppearanceItem extends ConsumerWidget {
  const _PaneAppearanceItem(this.surface);
  final AppearanceSurface surface;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(materialAppearanceProvider);
    final controller = ref.read(materialAppearanceProvider.notifier);
    final l = context.appLocalizations;
    final pane = surface == AppearanceSurface.card
        ? settings.card ?? defaultPaneAppearance
        : settings.button ?? defaultPaneAppearance;
    MaterialAppearance updatePane(PaneAppearance? value) => (
      card: surface == AppearanceSurface.card ? value : settings.card,
      button: surface == AppearanceSurface.button ? value : settings.button,
    );
    Future<void> save(MaterialAppearance value) async {
      try {
        await controller.save(value);
      } catch (error) {
        if (context.mounted) {
          dialogs.showNotifier(error.toString(), level: MessageLevel.error);
        }
      }
    }
    Widget slider({
      required String name,
      required double value,
      required double min,
      required double max,
      required String Function(double) label,
      required MaterialAppearance Function(double) change,
    }) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('$name: ${label(value)}'),
      SliderTheme(
        data: SliderDefaultsM3(context),
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: 20,
          onChanged: (value) => controller.preview(change(value)),
          onChangeEnd: (value) => unawaited(save(change(value))),
        ),
      ),
    ]);
    String percent(double value) => '${(value.abs() * 100).round()}%';
    final heading = switch (surface) {
      AppearanceSurface.card => l.forkCards,
      AppearanceSurface.button => l.forkButtons,
      _ => '',
    };
    final glyph = switch (surface) {
      AppearanceSurface.card => AppGlyphs.zashboard,
      AppearanceSurface.button => AppGlyphs.toggle,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoHeader(
          info: Info(label: heading, glyph: glyph),
          actions: [
            _ResetButton(onPressed: () => unawaited(save(updatePane(null)))),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              slider(
                name: l.forkPaneLighten,
                value: pane.lighten,
                min: -1,
                max: 1,
                label: (value) =>
                    value == 0 ? '0%' : '${value > 0 ? '+' : '-'}${percent(value)}',
                change: (value) => updatePane((lighten: value, effect: pane.effect)),
              ),
              slider(
                name: l.forkPaneEffectLevel,
                value: pane.effect,
                min: 0,
                max: 1,
                label: percent,
                change: (value) => updatePane((lighten: pane.lighten, effect: value)),
              ),
              Text(l.forkAccentBlendNote, style: context.listCaptionStyle),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlowIntensityItem extends ConsumerWidget {
  const _GlowIntensityItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(glowIntensityProvider);
    final l = context.appLocalizations;
    Future<void> save(double value) async {
      try {
        await ref.read(glowIntensityProvider.notifier).save(value);
      } catch (error) {
        if (context.mounted) {
          dialogs.showNotifier(error.toString(), level: MessageLevel.error);
        }
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoHeader(
          info: Info(label: l.forkGlowIntensity, glyph: AppGlyphs.sparkle),
          actions: [
            Text('${(value * 100).round()}%'),
            _ResetButton(onPressed: () => unawaited(save(defaultGlowIntensity))),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SliderTheme(
                data: SliderDefaultsM3(context),
                child: Slider(
                  value: value,
                  divisions: 20,
                  label: '${(value * 100).round()}%',
                  onChanged: ref.read(glowIntensityProvider.notifier).preview,
                  onChangeEnd: (value) => unawaited(save(value)),
                ),
              ),
              Text(l.forkGlowNote, style: context.listCaptionStyle),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeChoiceCard<T> extends StatelessWidget {
  const _ThemeChoiceCard({
    super.key,
    required this.info,
    required this.value,
    required this.segments,
    required this.onChanged,
  });

  final Info info;
  final T value;
  final List<(T, String)> segments;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return _AppearanceSettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoHeader(info: info),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedControl<T>(
              segments: segments,
              value: value,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeModeItem extends ConsumerWidget {
  const _ThemeModeItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final setting = ref.watch(
      themeSettingProvider.select(
        (state) => (themeMode: state.themeMode, pureBlack: state.pureBlack),
      ),
    );
    // The pure black preset rides the theme mode: black is the dark theme on
    // the true black base, so each segment names a (theme mode, pure black)
    // pair and picking one writes the whole pair.
    final value = switch ((setting.themeMode, setting.pureBlack)) {
      (ThemeMode.dark, true) => (ThemeMode.dark, true),
      (ThemeMode.dark, false) => (ThemeMode.dark, false),
      (ThemeMode.light, _) => (ThemeMode.light, false),
      _ => (ThemeMode.system, false),
    };
    return _ThemeChoiceCard<(ThemeMode, bool)>(
      key: const ValueKey('theme-choice-themeMode'),
      info: Info(label: appLocalizations.themeMode, glyph: AppGlyphs.sun),
      value: value,
      segments: [
        ((ThemeMode.system, false), appLocalizations.auto),
        ((ThemeMode.light, false), appLocalizations.light),
        ((ThemeMode.dark, false), appLocalizations.dark),
        ((ThemeMode.dark, true), appLocalizations.pureBlack),
      ],
      onChanged: (segment) {
        ref
            .read(themeSettingProvider.notifier)
            .update(
              (state) => state.copyWith(
                themeMode: segment.$1,
                pureBlack: segment.$2,
              ),
            );
      },
    );
  }
}

class _PrimaryColorItem extends ConsumerWidget {
  const _PrimaryColorItem({super.key});

  Future<void> _handleReset(BuildContext context, WidgetRef ref) async {
    final res = await dialogs.showMessage(
      message: TextSpan(text: context.appLocalizations.resetTip),
      destructive: true,
      confirmText: context.appLocalizations.reset,
    );
    if (res != true || !context.mounted) {
      return;
    }
    ref.read(themeSettingProvider.notifier).update((state) {
      return state.copyWith(
        primaryColors: defaultPrimaryColors,
        primaryColor: defaultPrimaryColor,
        colorStyle: ColorStyle.vivid,
      );
    });
  }

  Future<void> _handleDelete(
    BuildContext context,
    WidgetRef ref,
    int color,
  ) async {
    final appLocalizations = context.appLocalizations;
    final res = await dialogs.showMessage(
      message: TextSpan(
        text: appLocalizations.deleteTip(appLocalizations.color),
      ),
      destructive: true,
      confirmText: appLocalizations.delete,
    );
    if (res != true || !context.mounted) {
      return;
    }
    ref.read(themeSettingProvider.notifier).update((state) {
      final primaryColors = List<int>.from(state.primaryColors)..remove(color);
      var primaryColor = state.primaryColor;
      if (primaryColor == color) {
        primaryColor = primaryColors.contains(defaultPrimaryColor)
            ? defaultPrimaryColor
            : null;
      }
      return state.copyWith(
        primaryColors: primaryColors,
        primaryColor: primaryColor,
      );
    });
  }

  void _showColorSheet(
    BuildContext context,
    Color initialColor,
    ValueChanged<int> onConfirmed,
  ) {
    showSheet<void>(
      context: context,
      props: const SheetProps(detents: [0.9]),
      builder: (_) => _CustomColorSheet(
        initialColor: initialColor,
        onConfirmed: (color) {
          if (context.mounted) {
            onConfirmed(color);
          }
        },
      ),
    );
  }

  void _handleAdd(BuildContext context, WidgetRef ref) {
    final primaryColor = ref.read(themeSettingProvider).primaryColor;
    _showColorSheet(
      context,
      primaryColor != null
          ? Color(primaryColor)
          : ref.read(dynamicColorProvider).accentColor,
      (color) => _update(
        ref,
        (state) => state.copyWith(
          primaryColors: state.primaryColors.contains(color)
              ? state.primaryColors
              : [...state.primaryColors, color],
          primaryColor: color,
        ),
      ),
    );
  }

  void _handleEdit(BuildContext context, WidgetRef ref, int color) {
    _showColorSheet(
      context,
      Color(color),
      (edited) => _update(ref, (state) {
        final index = state.primaryColors.indexOf(color);
        if (edited == color || index == -1) {
          return state;
        }
        final primaryColors = List<int>.from(state.primaryColors);
        if (primaryColors.contains(edited)) {
          primaryColors.removeAt(index);
        } else {
          primaryColors[index] = edited;
        }
        return state.copyWith(
          primaryColors: primaryColors,
          primaryColor: state.primaryColor == color
              ? edited
              : state.primaryColor,
        );
      }),
    );
  }

  void _update(WidgetRef ref, ThemeProps Function(ThemeProps state) update) {
    ref.read(themeSettingProvider.notifier).update(update);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final themeColors = ref.watch(
      themeSettingProvider.select(
        (state) => ThemeColorsSelectorState(
          primaryColor: state.primaryColor,
          primaryColors: state.primaryColors,
          colorStyle: state.colorStyle,
          isDefault:
              state.primaryColor == defaultPrimaryColor &&
              intListEquality.equals(
                state.primaryColors,
                defaultPrimaryColors,
              ) &&
              state.colorStyle == ColorStyle.vivid,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(
            label: appLocalizations.themeColor,
            glyph: AppGlyphs.palette,
          ),
          actions: [
            if (!themeColors.isDefault)
              _ResetButton(onPressed: () => _handleReset(context, ref)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              _ColorSwatches(
                colors: [null, ...themeColors.primaryColors],
                selected: themeColors.primaryColor,
                onSelect: (color) => _update(
                  ref,
                  (state) => state.copyWith(primaryColor: color),
                ),
                onEdit: (color) => _handleEdit(context, ref, color),
                onDelete: (color) => _handleDelete(context, ref, color),
                onAdd: () => _handleAdd(context, ref),
              ),
              TitleBadge(
                badge: null,
                child: generateSection(
                  items: [
                    ListItem<ColorStyle>.options(
                      leading: const GlyphIcon(AppGlyphs.palette),
                      title: Text(appLocalizations.colorStyle),
                      options: ColorStyle.values,
                      value: themeColors.colorStyle,
                      textBuilder: (style) => style.label,
                      onChanged: (style) => _update(
                        ref,
                        (state) => state.copyWith(colorStyle: style),
                      ),
                      additionalItems: [
                        if (ref.watch(settingReleasableProvider('view.app.color')))
                          CommonPopupMenuItem(
                            glyph: AppGlyphs.lock,
                            label: appLocalizations.returnToProvider,
                            section: const CommonPopupMenuSection(),
                            onPressed: () => ref
                                .read(managedSettingsActionProvider.notifier)
                                .release('view.app.color'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorSwatches extends ConsumerWidget {
  const _ColorSwatches({
    required this.colors,
    required this.selected,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
    required this.onAdd,
  });

  static const double _minGap = 6;

  // Lines the dots, not their selection rings, up with the rows' text.
  static const double _inset = 16 - (_ColorSwatch.size - _ColorSwatch.dot) / 2;

  final List<int?> colors;
  final int? selected;
  final ValueChanged<int?> onSelect;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final level = context.raisedSurfaceLevel;
    final releasable = ref.watch(settingReleasableProvider('view.app.color'));
    final systemColor = ref
        .watch(dynamicColorProvider)
        .seedOf(Theme.of(context).brightness);
    return CardSurface(
      color: level.colorOf(colorScheme),
      radius: AppRadius.xl,
      child: Padding(
        padding: const EdgeInsets.all(_inset),
        child: SurfaceScope(
          level: level,
          child: LayoutBuilder(
            builder: (_, constraints) {
              const cell = _ColorSwatch.size;
              final width = constraints.maxWidth;
              final columns = max(
                1,
                ((width + _minGap) / (cell + _minGap)).floor(),
              );
              final gap = columns > 1
                  ? ((width - columns * cell) / (columns - 1)).floorToDouble()
                  : 0.0;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final color in colors)
                    _ColorSwatch(
                      color: color == null ? null : Color(color),
                      systemColor: systemColor,
                      isSelected: color == selected,
                      label: color == null
                          ? appLocalizations.followSystem
                          : Color(color).hex,
                      onPressed: () => onSelect(color),
                      menuItems: [
                        if (color != null) ...[
                              CommonPopupMenuItem(
                                glyph: AppGlyphs.edit,
                                label: appLocalizations.edit,
                                onPressed: () => onEdit(color),
                              ),
                              CommonPopupMenuItem(
                                danger: true,
                                glyph: AppGlyphs.delete,
                                label: appLocalizations.delete,
                                onPressed: () => onDelete(color),
                              ),
                        ],
                        if (releasable)
                          CommonPopupMenuItem(
                            glyph: AppGlyphs.lock,
                            label: appLocalizations.returnToProvider,
                            onPressed: () => ref
                                .read(managedSettingsActionProvider.notifier)
                                .release('view.app.color'),
                          ),
                      ],
                    ),
                  _AddColorButton(onPressed: onAdd),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatefulWidget {
  const _ColorSwatch({
    super.key,
    required this.color,
    required this.systemColor,
    required this.isSelected,
    required this.label,
    required this.onPressed,
    this.menuItems,
  });

  static const double size = 44;
  static const double dot = 32;
  static const double _ring = 2.5;
  static const _duration = Duration(milliseconds: 200);

  static const double _badge = 20;

  /// Null follows the system's accent color, [systemColor].
  final Color? color;
  final Color systemColor;
  final bool isSelected;
  final String label;
  final VoidCallback onPressed;
  final List<CommonPopupMenuItem>? menuItems;

  @override
  State<_ColorSwatch> createState() => _ColorSwatchState();
}

class _ColorSwatchState extends State<_ColorSwatch> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    final fill = color ?? widget.systemColor;
    final selected = widget.isSelected;
    final check = ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final swatch = Semantics(
      button: true,
      selected: selected,
      label: widget.label,
      child: SizedBox.square(
        dimension: _ColorSwatch.size,
        child: Material(
          type: MaterialType.transparency,
          shape: AppShape.circle,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            mouseCursor: clickableCursor,
            customBorder: AppShape.circle,
            onTap: widget.onPressed,
            onFocusChange: (value) => setState(() => _focused = value),
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  opacity: selected || _focused ? 1 : 0,
                  duration: _ColorSwatch._duration,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: AppShape.circle.copyWith(
                        side: BorderSide(
                          color: selected ? fill : context.colorScheme.primary,
                          width: _ColorSwatch._ring,
                        ),
                      ),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
                SizedBox.square(
                  dimension: _ColorSwatch.dot,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      color: fill,
                      shape: AppShape.circle,
                    ),
                  ),
                ),
                if (color == null)
                  const Positioned(
                    right: 0,
                    bottom: 0,
                    child: _EyedropperBadge(size: _ColorSwatch._badge),
                  ),
                AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: _ColorSwatch._duration,
                  curve: Curves.easeOutBack,
                  child: GlyphIcon(
                    AppGlyphs.check,
                    size: 18,
                    fill: 1,
                    color: check,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final menuItems = widget.menuItems;
    if (menuItems == null) {
      return swatch;
    }
    return ContextMenuRegion(menuItems: menuItems, child: swatch);
  }
}

class _EyedropperBadge extends StatelessWidget {
  const _EyedropperBadge({required this.size});

  static const double _gap = 2;

  final double size;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(_gap),
      decoration: ShapeDecoration(
        color: context.surfaceLevel.colorOf(colorScheme),
        shape: AppShape.circle,
      ),
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: context.raisedSurfaceLevel.colorOf(colorScheme),
          shape: AppShape.circle,
        ),
        child: Center(
          child: GlyphIcon(
            AppGlyphs.eyedropper,
            size: size - _gap * 2 - 4,
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}

class _AddColorButton extends StatelessWidget {
  const _AddColorButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final background = context.raisedSurfaceLevel.colorOf(colorScheme);
    return Tooltip(
      message: context.appLocalizations.add,
      child: Semantics(
        button: true,
        child: SizedBox.square(
          dimension: _ColorSwatch.size,
          child: Material(
            type: MaterialType.transparency,
            shape: AppShape.circle,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              mouseCursor: clickableCursor,
              customBorder: AppShape.circle,
              onTap: onPressed,
              child: Center(
                child: Container(
                  width: _ColorSwatch.dot,
                  height: _ColorSwatch.dot,
                  decoration: ShapeDecoration(
                    color: background,
                    shape: AppShape.circle,
                  ),
                  child: GlyphIcon(
                    AppGlyphs.add,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationBarItem extends ConsumerWidget {
  const _NavigationBarItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final floatingBar = ref.watch(
      appSettingProvider.select((state) => state.floatingNavigationBar),
    );
    return _ThemeChoiceCard<bool>(
      key: const ValueKey('theme-choice-floatingNavigationBar'),
      info: Info(label: appLocalizations.navigationBarStyle, glyph: AppGlyphs.layers),
      value: floatingBar,
      segments: [
        (true, appLocalizations.floating),
        (false, appLocalizations.docked),
      ],
      onChanged: (value) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(floatingNavigationBar: value));
      },
    );
  }
}

class _TabAnimationItem extends ConsumerWidget {
  const _TabAnimationItem();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final tabAnimation = ref.watch(
      appSettingProvider.select((state) => state.tabAnimation),
    );
    return _ThemeChoiceCard<TabAnimation>(
      key: const ValueKey('theme-choice-tabAnimation'),
      info: Info(label: appLocalizations.tabAnimation, glyph: AppGlyphs.motion),
      value: tabAnimation,
      segments: [
        (TabAnimation.slide, appLocalizations.slide),
        (TabAnimation.fade, appLocalizations.fade),
      ],
      onChanged: (value) {
        ref
            .read(appSettingProvider.notifier)
            .update((state) => state.copyWith(tabAnimation: value));
      },
    );
  }
}

class _FontFamilyItem extends ConsumerWidget {
  const _FontFamilyItem({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final fontFamily = ref.watch(
      themeSettingProvider.select((state) => state.fontFamily),
    );
    final selectedFont = Padding(
      key: const ValueKey('theme-font-selection'),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(
              fontFamily ?? appLocalizations.defaultText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.subheadline
                  .of(context)
                  .copyWith(
                    fontFamily: fontFamily,
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          GlyphIcon(
            AppGlyphs.chevronForward,
            size: 20,
            color: colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
    final cardColor = context.raisedSurfaceLevel.colorOf(colorScheme);
    Widget card(VoidCallback onTap) => CardSurface(
      color: cardColor,
      radius: AppRadius.lg,
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        shape: AppShape.lg,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          mouseCursor: clickableCursor,
          customBorder: AppShape.lg,
          onTap: onTap,
          child: selectedFont,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(label: appLocalizations.fontFamily, glyph: AppGlyphs.font),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: context.isMobileView
              ? OpenContainer<void>(
                  closedShape: AppShape.lg,
                  closedColor: cardColor,
                  closedBuilder: (_, open) => card(open),
                  openBuilder: (_, _) => const FontFamilyView(),
                )
              : card(
                  () => showSheet<void>(
                    context: context,
                    builder: (_) => const FontFamilyView(),
                  ),
                ),
        ),
      ],
    );
  }
}

class _TextScaleFactorItem extends ConsumerStatefulWidget {
  const _TextScaleFactorItem({super.key});

  static const _step = 0.05;

  @override
  ConsumerState<_TextScaleFactorItem> createState() =>
      _TextScaleFactorItemState();
}

class _TextScaleFactorItemState extends ConsumerState<_TextScaleFactorItem> {
  double? _draft;

  void _update(TextScale Function(TextScale textScale) update) {
    setState(() => _draft = null);
    ref
        .read(themeSettingProvider.notifier)
        .update((state) => state.copyWith(textScale: update(state.textScale)));
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    final colorScheme = context.colorScheme;
    final textScale = ref.watch(
      themeSettingProvider.select((state) => state.textScale),
    );
    final systemScale = systemTextScaleOf(
      context,
    ).clamp(minTextScale, maxTextScale).toDouble();
    final scale = _draft ?? (textScale.enable ? textScale.scale : systemScale);
    final percent = '${(scale * 100).round()}%';
    final level = context.raisedSurfaceLevel;
    final divisions =
        ((maxTextScale - minTextScale) / _TextScaleFactorItem._step).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InfoHeader(
          info: Info(
            label: appLocalizations.textScale,
            glyph: AppGlyphs.textSize,
          ),
          actions: [
            if (textScale.enable && textScale.scale != 1)
              _ResetButton(
                onPressed: () => _update((state) => state.copyWith(scale: 1)),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            spacing: 8,
            children: [
              SegmentedControl<bool>(
                segments: [
                  (false, appLocalizations.followSystem),
                  (true, appLocalizations.custom),
                ],
                value: textScale.enable,
                onChanged: (value) =>
                    _update((state) => state.copyWith(enable: value)),
              ),
              CardSurface(
                color: level.colorOf(colorScheme),
                radius: AppRadius.lg,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          percent,
                          style: AppTextStyle.subheadline
                              .of(context, emphasized: true)
                              .copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      MediaQuery.withNoTextScaling(
                        child: Row(
                          spacing: 12,
                          children: [
                            ExcludeSemantics(
                              child: Text(
                                'A',
                                style: AppTextStyle.footnote
                                    .of(context)
                                    .copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                            Expanded(
                              child: SliderTheme(
                                data: SliderDefaultsM3(context),
                                child: Slider(
                                  padding: EdgeInsets.zero,
                                  min: minTextScale,
                                  max: maxTextScale,
                                  divisions: divisions,
                                  value: scale,
                                  label: percent,
                                  onChanged: textScale.enable
                                      ? (value) => setState(() => _draft = value)
                                      : null,
                                  onChangeEnd: (value) => _update(
                                    (state) => state.copyWith(scale: value),
                                  ),
                                ),
                              ),
                            ),
                            ExcludeSemantics(
                              child: Text(
                                'A',
                                style: AppTextStyle.title2
                                    .of(context)
                                    .copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResetButton extends StatelessWidget {
  const _ResetButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TonalButtonTheme(
      size: TonalButtonSize.section,
      child: ElasticPress(
        child: IconButton(
          tooltip: context.appLocalizations.reset,
          onPressed: onPressed,
          icon: const GlyphIcon(AppGlyphs.reset),
        ),
      ),
    );
  }
}

class _CustomColorSheet extends StatefulWidget {
  const _CustomColorSheet({
    required this.initialColor,
    required this.onConfirmed,
  });

  final Color initialColor;

  /// Runs once the sheet has closed, so retheming every page cannot stall it.
  final ValueChanged<int> onConfirmed;

  @override
  State<_CustomColorSheet> createState() => _CustomColorSheetState();
}

class _CustomColorSheetState extends State<_CustomColorSheet> {
  late final _controller = ValueNotifier<Color>(widget.initialColor);

  void _confirm() {
    final color = _controller.value.toARGB32();
    final onConfirmed = widget.onConfirmed;
    unawaited(
      ModalRoute.of(context)!.completed.whenComplete(() => onConfirmed(color)),
    );
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    // Clears Android's edge back-swipe zone; exclusion rects stop at 200 dp.
    final gestureInsets = MediaQuery.systemGestureInsetsOf(context);
    return CommonScaffold(
      title: appLocalizations.customColor,
      confirmationAction: IconButtonData(
        glyph: AppGlyphs.check,
        tooltip: appLocalizations.confirm,
        onPressed: _confirm,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          max(16, gestureInsets.left),
          context.contentTopPadding,
          max(16, gestureInsets.right),
          20 + context.bottomInset,
        ),
        children: [
          ValueListenableBuilder(
            valueListenable: _controller,
            builder: (_, color, _) => HexColorField(
              color: color,
              onChanged: (color) => _controller.value = color,
            ),
          ),
          const SizedBox(height: 16),
          Palette(controller: _controller),
        ],
      ),
    );
  }
}
