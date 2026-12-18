import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/pages/editor.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef OverrideState<K extends OverrideKey, M> = ({M model, Set<K> keys});

abstract interface class OverrideModel<M> {
  ProviderListenable<T> selectModel<T>(T Function(M model) select);

  ConfigWriter<T> modelWriter<T>(M Function(M model, T value) update);

  bool get emptyCancels;
}

/// Where an override page keeps its model and the keys picked from it.
abstract class OverrideTarget<K extends OverrideKey, M>
    implements OverrideModel<M> {
  const OverrideTarget();

  ConfigLabel get description;

  ConfigLabel get entries;

  ConfigLabel get addEntry;

  ProviderListenable<List<CustomIssue>>? get issues => null;

  ProviderListenable<T> select<T>(T Function(OverrideState<K, M> state) select);

  OverrideState<K, M> read(WidgetRef ref);

  void update(
    WidgetRef ref,
    OverrideState<K, M> Function(OverrideState<K, M> state) update,
  );

  @override
  ProviderListenable<T> selectModel<T>(T Function(M model) select) =>
      this.select((state) => select(state.model));

  @override
  ConfigWriter<T> modelWriter<T>(M Function(M model, T value) update) =>
      (ref, value) => this.update(
        ref,
        (state) => (model: update(state.model, value), keys: state.keys),
      );

  @override
  bool get emptyCancels => true;
}

class PatchOverrideTarget<K extends OverrideKey, M>
    extends OverrideTarget<K, M> {
  const PatchOverrideTarget({
    required this.get,
    required this.set,
    required this.description,
  });

  final OverrideState<K, M> Function(PatchClashConfig config) get;
  final PatchClashConfig Function(
    PatchClashConfig config,
    OverrideState<K, M> state,
  )
  set;

  @override
  final ConfigLabel description;

  @override
  ConfigLabel get entries =>
      (l) => l.overrideEntries;

  @override
  ConfigLabel get addEntry =>
      (l) => l.addOverrideEntry;

  /// An emptied entry overrides the profile's own value with nothing.
  @override
  bool get emptyCancels => false;

  @override
  ProviderListenable<T> select<T>(
    T Function(OverrideState<K, M> state) select,
  ) => patchClashConfigProvider.select((config) => select(get(config)));

  @override
  OverrideState<K, M> read(WidgetRef ref) =>
      get(ref.read(patchClashConfigProvider));

  @override
  void update(
    WidgetRef ref,
    OverrideState<K, M> Function(OverrideState<K, M> state) update,
  ) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((config) => set(config, update(get(config))));
  }
}

class ProfileOverrideTarget<K extends OverrideKey, M>
    extends OverrideTarget<K, M> {
  const ProfileOverrideTarget(
    this.profileId, {
    required this.get,
    required this.set,
    this.issues,
    ConfigLabel? description,
    this.preserveEmpty = false,
  }) : _description = description;

  final bool preserveEmpty;

  @override
  bool get emptyCancels => !preserveEmpty;

  final int profileId;

  @override
  final ProviderListenable<List<CustomIssue>>? issues;
  final OverrideState<K, M> Function(ProfileOverrides overrides) get;
  final ProfileOverrides Function(
    ProfileOverrides overrides,
    OverrideState<K, M> state,
  )
  set;

  final ConfigLabel? _description;

  @override
  ConfigLabel get description => _description ?? _profileSettingsDesc;

  static String _profileSettingsDesc(AppLocalizations l) =>
      l.profileSettingsDesc;

  @override
  ConfigLabel get entries =>
      (l) => l.settingEntries;

  @override
  ConfigLabel get addEntry =>
      (l) => l.addSettingEntry;

  ProfileOverrides _of(Profile? profile) =>
      profile?.overrides ?? const ProfileOverrides();

  @override
  ProviderListenable<T> select<T>(
    T Function(OverrideState<K, M> state) select,
  ) =>
      profileProvider(profileId).select((profile) => select(get(_of(profile))));

  @override
  OverrideState<K, M> read(WidgetRef ref) =>
      get(_of(ref.read(profileProvider(profileId))));

  @override
  void update(
    WidgetRef ref,
    OverrideState<K, M> Function(OverrideState<K, M> state) update,
  ) {
    ref
        .read(profilesProvider.notifier)
        .updateProfile(
          profileId,
          (profile) => profile.copyWith(
            overrides: set(profile.overrides, update(get(profile.overrides))),
          ),
        );
  }
}

abstract class OverrideField<M> {
  const OverrideField();

  Widget build(
    OverrideModel<M> model, {
    required ConfigLabel title,
    Widget? leading,
  });

  M reset(M model, M defaults);
}

abstract class ValueOverrideField<M, T> extends OverrideField<M> {
  const ValueOverrideField(this.select, this.update);

  final T Function(M model) select;
  final M Function(M model, T value) update;

  @override
  M reset(M model, M defaults) => update(model, select(defaults));
}

class ToggleOverrideField<M> extends ValueOverrideField<M, bool> {
  const ToggleOverrideField(super.select, super.update);

  @override
  Widget build(
    OverrideModel<M> model, {
    required ConfigLabel title,
    Widget? leading,
  }) {
    return ConfigToggleItem(
      leading: leading,
      title: title,
      selector: model.selectModel(select),
      onChanged: model.modelWriter(update),
    );
  }
}

class OptionsOverrideField<M, T extends Object>
    extends ValueOverrideField<M, T> {
  const OptionsOverrideField(
    this.options,
    super.select,
    super.update, {
    this.labelOf = _nameOf,
  });

  final List<T> options;
  final String Function(T value) labelOf;

  static String _nameOf(Object value) => value is Enum ? value.name : '$value';

  @override
  Widget build(
    OverrideModel<M> model, {
    required ConfigLabel title,
    Widget? leading,
  }) {
    return ConfigOptionsItem<T>(
      leading: leading,
      title: title,
      options: options,
      textBuilder: labelOf,
      selector: model.selectModel(select),
      onChanged: model.modelWriter(update),
    );
  }
}

class NumberOverrideField<M> extends ValueOverrideField<M, int> {
  const NumberOverrideField(
    super.select,
    super.update, {
    this.min = 0,
    this.max = 0x7fffffff,
    this.maxLength = TextInputLimits.number,
  });

  final int min;
  final int max;
  final int maxLength;

  String? _validate(String? value, ConfigLabel title) {
    final label = title(currentAppLocalizations);
    final number = int.tryParse(value?.trim() ?? '');
    if (number == null) {
      return currentAppLocalizations.numberTip(label);
    }
    return number < min || number > max
        ? currentAppLocalizations.numberRangeTip(label, '$min', '$max')
        : null;
  }

  @override
  Widget build(
    OverrideModel<M> model, {
    required ConfigLabel title,
    Widget? leading,
  }) {
    return ConfigTextItem(
      leading: leading,
      title: title,
      selector: model.selectModel((model) => '${select(model)}'),
      onChanged: model.modelWriter<String>(
        (model, value) => update(model, int.parse(value)),
      ),
      maxLength: maxLength,
      keyboardType: TextInputType.number,
      normalize: (value) => value.trim(),
      validator: (value, _) => _validate(value, title),
      allowEmpty: model.emptyCancels,
    );
  }
}

class TextOverrideField<M> extends ValueOverrideField<M, String> {
  const TextOverrideField(
    super.select,
    super.update, {
    required this.maxLength,
    this.validator,
  });

  final int maxLength;
  final ConfigValidator? validator;

  @override
  Widget build(
    OverrideModel<M> model, {
    required ConfigLabel title,
    Widget? leading,
  }) {
    return ConfigTextItem(
      leading: leading,
      title: title,
      selector: model.selectModel(select),
      onChanged: model.modelWriter(update),
      maxLength: maxLength,
      normalize: (value) => value.trim(),
      validator: validator,
      allowEmpty: true,
    );
  }
}

class ListOverrideField<M> extends ValueOverrideField<M, List<String>> {
  const ListOverrideField(
    super.select,
    super.update, {
    required this.itemMaxLength,
    this.itemValidator,
  });

  final int itemMaxLength;
  final ConfigValidator? itemValidator;

  @override
  Widget build(
    OverrideModel<M> model, {
    required ConfigLabel title,
    Widget? leading,
  }) {
    return ConfigListEditItem(
      leading: leading,
      title: title,
      selector: model.selectModel(select),
      onChanged: model.modelWriter(update),
      itemMaxLength: itemMaxLength,
      itemValidator: itemValidator,
    );
  }
}

abstract class OverrideSpec<K extends OverrideKey, M> {
  const OverrideSpec();

  OverrideTarget<K, M> get target;

  String title(AppLocalizations l);

  List<K> get values;

  /// The icon a row of this key wears; null leaves the row plain. The pages
  /// pick the icons, the row machinery only places them.
  Glyph? glyphOf(K key) => null;

  /// Subscription source for the existing typed editors. Profile targets
  /// must match the selected profile; custom/script profiles have no snapshot.
  String? get yamlSection => null;

  Map<String, Object?> _source(YamlSectionSources? sources, int? activeId) {
    if (sources == null || sources.profileId != activeId) return const {};
    final target = this.target;
    if (target is ProfileOverrideTarget<K, M> && target.profileId != activeId) return const {};
    return switch (yamlSection) {
      'dns' => sources.dns,
      'tun' => sources.tun,
      'sniffer' => sources.sniffer,
      'ntp' => sources.ntp,
      _ => const <String, Object?>{},
    };
  }

  Map<String, Object?> source(WidgetRef ref, {required bool watch}) {
    if (yamlSection == null) return const {};
    final sources = watch ? ref.watch(yamlSectionSourcesProvider) : ref.read(yamlSectionSourcesProvider);
    final id = watch ? ref.watch(currentProfileIdProvider) : ref.read(currentProfileIdProvider);
    return _source(sources, id);
  }

  bool sourcePending(WidgetRef ref, {required bool watch}) {
    if (yamlSection == null) return false;
    final profile = watch ? ref.watch(currentProfileProvider) : ref.read(currentProfileProvider);
    if (profile == null || profile.type == ProfileType.custom ||
        profile.extendType == ExtendType.script) {
      return false;
    }
    final target = this.target;
    if (target is ProfileOverrideTarget<K, M> && target.profileId != profile.id) return false;
    final sources = watch ? ref.watch(yamlSectionSourcesProvider) : ref.read(yamlSectionSourcesProvider);
    return sources?.profileId != profile.id;
  }

  Set<K> listedKeys(WidgetRef ref, {required bool watch}) {
    final local = watch ? ref.watch(target.select((state) => state.keys)) : target.read(ref).keys;
    final inherited = source(ref, watch: watch);
    return {...local, for (final key in values) if (inherited.containsKey(key.path)) key};
  }

  M inheritedModel(K key, Object? value) {
    final fragment = overrideFieldDocument(key, value);
    final M result = switch (defaults) {
      Dns() => defaultDns.applyOverrideYaml(yaml.encode(fragment)).dns as M,
      ProfileTun() => ProfileTun.fromJson(fragment) as M,
      Sniffer() => defaultSniffer.applyOverrideYaml(yaml.encode(fragment)).sniffer as M,
      Ntp() => defaultNtp.applyOverrideYaml(yaml.encode(fragment)).ntp as M,
      _ => throw const FormatException('Unsupported inherited field'),
    };
    return result;
  }

  NullStatusIllustration get illustration;

  /// What a newly added key starts from.
  M get defaults;

  String sectionOf(K key, AppLocalizations l) => l.options;

  String label(K key, AppLocalizations l);

  ConfigLabel? description(K key);

  OverrideField<M> fieldOf(K key);

  /// Also resets the values of [keys], so a profile with no keys is untouched.
  OverrideState<K, M> withoutKeys(OverrideState<K, M> state, Set<K> keys) {
    var model = state.model;
    for (final key in keys) {
      model = fieldOf(key).reset(model, defaults);
    }
    return (model: model, keys: state.keys.difference(keys));
  }

  String? footerOf(Iterable<K> keys, AppLocalizations l) {
    final lines = [for (final key in keys) ?description(key)?.call(l)];
    return lines.isEmpty ? null : lines.join('\n');
  }

  List<(String, List<K>)> sectionsOf(AppLocalizations l, Iterable<K> keys) {
    final sections = <String, List<K>>{};
    for (final key in keys) {
      sections.putIfAbsent(sectionOf(key, l), () => []).add(key);
    }
    return [
      for (final MapEntry(:key, :value) in sections.entries) (key, value),
    ];
  }

  /// Widgets hosted directly under the row of [key], so a page can anchor a
  /// hub beside the rows it belongs to.
  List<Widget> underKey(K key, AppLocalizations l) => const [];

  /// Widgets hosted under the whole list, given the keys the page lists: a
  /// page may own core fields the override model does not describe, and a
  /// hub anchored through [underKey] falls back to here when the key it
  /// anchors under is not listed.
  List<Widget> hostedRows(Set<K> listed, AppLocalizations l) => const [];
}

mixin OverrideQuickEdit<K extends OverrideKey, M> on OverrideSpec<K, M> {
  String overrideYaml(M model, Set<K> keys);

  /// Throws when [content] names a key outside [values] or a value the model
  /// cannot hold.
  OverrideState<K, M> applyOverrideYaml(M model, String content);

  EditorSchema get schema;
}

void showOverrideAddSheet<K extends OverrideKey, M>(
  BuildContext context,
  WidgetRef ref,
  OverrideSpec<K, M> spec, {
  Set<K> alreadyDisplayed = const {},
  Map<String, String> additionalEntries = const {},
  /// Plain-language names for the string keys of [additionalEntries]. Without
  /// them the sheet would list raw core paths as the row titles.
  Map<String, String> additionalLabels = const {},
  ValueChanged<String>? onAdditionalSelected,
}) {
  final appLocalizations = context.appLocalizations;
  if (spec.sourcePending(ref, watch: false)) return;
  final openedProfile = ref.read(currentProfileIdProvider);
  bool sourceStillCurrent() => context.mounted &&
      (spec.yamlSection == null ||
          openedProfile == ref.read(currentProfileIdProvider)) &&
      !spec.sourcePending(ref, watch: false);
  final added = {...spec.listedKeys(ref, watch: false), ...alreadyDisplayed};
  final remaining = spec.values.where((key) => !added.contains(key));
  void pickKey(K key) {
    if (!sourceStillCurrent() ||
        alreadyDisplayed.contains(key) ||
        spec.listedKeys(ref, watch: false).contains(key)) {
      return;
    }
    spec.target.update(
      ref,
      (state) => (
        model: spec.fieldOf(key).reset(state.model, spec.defaults),
        keys: {...state.keys, key},
      ),
    );
  }
  if (additionalEntries.isNotEmpty && onAdditionalSelected != null) {
    // Keep the existing selection sheet and its pick/remove interaction.
    // The string keys belong to the existing profile-scoped additional store.
    // Both kinds list together in one undivided block: the section headers
    // split the same pick into two looks at once, and the owner asked for
    // the whole choice as a single list.
    showSheet<void>(
      context: context,
      builder: (_) => SelectionSheet<Object>(
        title: spec.target.addEntry(appLocalizations),
        sections: [
          SelectionSection<Object>(
            items: [...remaining, ...additionalEntries.keys],
            subtitleBuilder: (context, key) => switch (key) {
              final String path => additionalEntries[path],
              final K typed =>
                spec.description(typed)?.call(context.appLocalizations),
              _ => null,
            },
          ),
        ],
        labelBuilder: (key) {
          if (key is String) return additionalLabels[key] ?? key;
          return key is K ? spec.label(key, appLocalizations) : key.toString();
        },
        selectedOf: (_) => null,
        removeOnSelect: true,
        onSelected: (key) {
          if (!sourceStillCurrent()) return;
          if (key is K) {
            pickKey(key);
          } else if (key is String) {
            onAdditionalSelected(key);
          }
        },
      ),
    );
    return;
  }
  showSheet<void>(
    context: context,
    builder: (_) => SelectionSheet<K>(
      title: spec.target.addEntry(appLocalizations),
      sections: [
        for (final (label, keys) in spec.sectionsOf(
          appLocalizations,
          remaining,
        ))
          SelectionSection(
            label: label,
            items: keys,
            subtitleBuilder: (context, key) =>
                spec.description(key)?.call(context.appLocalizations),
          ),
      ],
      labelBuilder: (key) => spec.label(key, appLocalizations),
      selectedOf: (_) => null,
      removeOnSelect: true,
      onSelected: pickKey,
    ),
  );
}

class OverrideView<K extends OverrideKey, M> extends ConsumerWidget {
  const OverrideView({
    super.key,
    required this.spec,
  });

  final OverrideSpec<K, M> spec;

  void _handleAdd(BuildContext context, WidgetRef ref) =>
      showOverrideAddSheet(context, ref, spec);

  Future<void> _handleQuickEdit(
    BuildContext context,
    WidgetRef ref,
    OverrideQuickEdit<K, M> quickEdit,
  ) {
    final state = spec.target.read(ref);
    final raw = quickEdit.overrideYaml(state.model, state.keys);
    final page = EditorPage(
      title: spec.title(context.appLocalizations),
      content: raw,
      schema: quickEdit.schema,
      readOnly: false,
      onPop: (_, _, content) async =>
          _handleQuickEditPop(ref, quickEdit, await content.readText(), raw),
    );
    return sheetNavigatorOf(context).push(
      context.isMobileView
          ? CommonRoute(builder: (_) => page)
          : CommonDesktopRoute(builder: (_) => page),
    );
  }

  Future<bool> _handleQuickEditPop(
    WidgetRef ref,
    OverrideQuickEdit<K, M> quickEdit,
    String content,
    String raw,
  ) async {
    if (content == raw) {
      return true;
    }
    try {
      spec.target.update(ref, (state) {
        final original = quickEdit.applyOverrideYaml(state.model, raw);
        final next = readRelaxed(
          content,
          quickEdit.schema,
          (content) => quickEdit.applyOverrideYaml(state.model, content),
        );
        final stillSet = quickEdit
            .applyOverrideYaml(
              next.model,
              quickEdit.overrideYaml(next.model, next.keys),
            )
            .keys;
        final removed = original.keys.difference(stillSet);
        // Merge only keys changed in this editor. Reapplying its entire
        // opening snapshot would overwrite unrelated, more recent edits.
        var model = state.model;
        final keys = {...state.keys};
        for (final key in next.keys.difference(removed)) {
          if (original.keys.contains(key) &&
              quickEdit.overrideYaml(original.model, {key}) ==
                  quickEdit.overrideYaml(next.model, {key})) {
            continue;
          }
          model = spec.fieldOf(key).reset(model, next.model);
          keys.add(key);
        }
        return spec.withoutKeys((model: model, keys: keys), removed);
      });
      return true;
    } catch (error) {
      final res = await dialogs.showMessage(
        message: TextSpan(
          text:
              '${compactError(error)}\n\n'
              '${currentAppLocalizations.discardChanges}',
        ),
        destructive: true,
      );
      return res == true;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final spec = this.spec;
    final target = spec.target;
    final listed = spec.listedKeys(ref, watch: true);
    final sourcePending = spec.sourcePending(ref, watch: true);
    final canAdd = !sourcePending && spec.values.any((key) => !listed.contains(key));
    final addEntry = target.addEntry(appLocalizations);
    // Fields the spec hosts beside the list keep the page from going empty.
    final isEmpty =
        !spec.values.any(listed.contains) &&
        spec.hostedRows(listed, appLocalizations).isEmpty;
    return CommonScaffold(
      title: spec.title(appLocalizations),
      iconActions: [
        if (!isEmpty)
          IconButtonData(
            glyph: AppGlyphs.addCircle,
            onPressed: canAdd ? () => _handleAdd(context, ref) : null,
            tooltip: addEntry,
          ),
        if (spec is OverrideQuickEdit<K, M>)
          IconButtonData(
            glyph: AppGlyphs.compose,
            onPressed: () => _handleQuickEdit(context, ref, spec),
            tooltip: appLocalizations.quickEdit,
          ),
      ],
      body: NullStatusSwitcher(
        isEmpty: isEmpty,
        nullStatus: NullStatus(
          label: spec.yamlSection != null
              ? (sourcePending
                    ? appLocalizations.forkLoadingProfileParams
                    : appLocalizations.forkNoExplicitParams)
              : appLocalizations.nullTip(target.entries(appLocalizations)),
          description: target.description(appLocalizations),
          illustration: spec.illustration,
          action: TonalButton(
            size: TonalButtonSize.bar,
            glyph: AppGlyphs.addCircle,
            label: addEntry,
            onPressed: canAdd ? () => _handleAdd(context, ref) : null,
          ),
        ),
        child: _OverrideList(spec: spec),
      ),
    );
  }
}

class _OverrideList<K extends OverrideKey, M> extends ConsumerWidget {
  const _OverrideList({required this.spec});

  final OverrideSpec<K, M> spec;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appLocalizations = context.appLocalizations;
    final keys = spec.listedKeys(ref, watch: true);
    final entries = spec.values.where(keys.contains);
    // The spec owns everything hosted beside the list: rows anchored under a
    // listed key, and the rows that follow the whole list.
    final hosted = spec.hostedRows(keys, appLocalizations);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(
        top: context.sectionsTopPadding,
        bottom: 16 + context.bottomInset,
      ),
      children: [
        if (spec.target.issues case final issues?)
          CustomIssuesBanner(issues: ref.watch(issues)),
        AnimatedEntries(
          children: [
            for (final (title, keys) in spec.sectionsOf(
              appLocalizations,
              entries,
            ))
              KeyedSubtree(
                key: ValueKey(title),
                child: generateAnimatedSection(
                  title: title,
                  footer: spec.yamlSection != null ? null : spec.footerOf(keys, appLocalizations),
                  items: [
                    for (final key in keys) ...[
                      OverrideEntry(
                        key: ValueKey(key),
                        spec: spec,
                        overrideKey: key,
                      ),
                      ...spec.underKey(key, appLocalizations),
                    ],
                  ],
                ),
              ),
          ],
        ),
        if (hosted.isNotEmpty) const ListSectionGap(),
        ...hosted,
        Padding(
          padding: EdgeInsets.only(top: 16.mAp(context)),
          child: ListFooter(text: spec.target.description(appLocalizations)),
        ),
      ],
    );
  }
}

/// A picked key's row, led by the button that takes it off the list.
class OverrideEntry<K extends OverrideKey, M> extends ConsumerWidget {
  const OverrideEntry({
    super.key,
    required this.spec,
    required this.overrideKey,
  });

  final OverrideSpec<K, M> spec;
  final K overrideKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final field = spec.fieldOf(overrideKey);
    final target = spec.target;
    final source = spec.source(ref, watch: true);
    final owned = ref.watch(target.select((state) => state.keys.contains(overrideKey)));
    final inherited = source.containsKey(overrideKey.path);
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final label = spec.label(overrideKey, context.appLocalizations);
    final glyph = spec.glyphOf(overrideKey);
    final leading = glyph == null ? null : GlyphIcon(glyph);
    final value = source[overrideKey.path];
    final protectedHijack = overrideKey == TunOverrideKey.dnsHijack && !owned;
    final effective = protectedHijack ? defaultDnsHijack : value;
    final valueText = inheritedOverrideValueLabel(effective, russian: ru);
    final description = spec.description(overrideKey)?.call(context.appLocalizations)
        ?? '${spec.yamlSection ?? ''}.${overrideKey.path}';
    final inheritedText = protectedHijack
        ? '$description · ${ru ? 'Из подписки' : 'From subscription'}: ${inheritedOverrideValueLabel(value, russian: ru)}'
        : description;
    void release() => target.update(ref, (state) => spec.withoutKeys(state, {overrideKey}));
    if (inherited && !owned) {
      // Inherited rows are never written into the stored override set by
      // rendering. Taking ownership seeds the existing typed editor. The row
      // stays dimmed behind the closed lock until the takeover is agreed,
      // like every other provider-managed row in the program.
      Future<void> takeOver() async {
        final openedProfile = ref.read(currentProfileIdProvider);
        final agreed = await dialogs.showMessage(
          title: context.appLocalizations.managedByProvider,
          message: TextSpan(text: context.appLocalizations.managedByProviderTip),
          confirmText: context.appLocalizations.takeOver,
        );
        if (agreed != true || !context.mounted ||
            openedProfile != ref.read(currentProfileIdProvider) ||
            spec.sourcePending(ref, watch: false)) {
          return;
        }
        final latest = spec.source(ref, watch: false);
        if (!latest.containsKey(overrideKey.path)) return;
        try {
          final model = spec.inheritedModel(overrideKey,
              protectedHijack ? defaultDnsHijack : latest[overrideKey.path]);
          target.update(ref, (state) => state.keys.contains(overrideKey) ? state : (
            model: field.reset(state.model, model),
            keys: {...state.keys, overrideKey},
          ));
        } catch (_) {
          await dialogs.showMessage(message: TextSpan(text: ru
              ? 'Значение не поддерживается этим редактором. Исходный YAML сохранён.'
              : 'This value is not supported by the editor. The source YAML is unchanged.'));
        }
      }
      return ManagedSettingRegion(
        locked: true,
        releasable: false,
        onTakeOver: takeOver,
        onRelease: () {},
        // A boolean read-out is a switch and takes the control padding,
        // so it stays on the same line as the other switches on the page.
        child: ListItem(
          padding: effective is bool
              ? listControlRowPadding
              : const EdgeInsets.symmetric(horizontal: 16),
          leading: leading,
          title: Text(label),
          subtitle: Text(inheritedText, maxLines: 3, overflow: TextOverflow.ellipsis),
          trailing: SettingValue(value: effective, label: valueText),
        ),
      );
    }
    // The row wears the spec's glyph when it has one; taking a key off the
    // list lives in the row context menu. A row the subscription named wears
    // the open half of the lock pair and the accent title, because the user's
    // value overrides the subscription's; a row the user added on their own
    // wears neither, and the menu says honestly what the action does.
    final handBack = inherited
        ? context.appLocalizations.returnToProvider
        : context.appLocalizations.resetOverride;
    final handBackGlyph =
        inherited ? AppGlyphs.lock : AppGlyphs.removeCircle;
    final child = field.build(
      field is ValueOverrideField && target.emptyCancels
          ? _ListedValue(spec, overrideKey)
          : target,
      title: (l) => spec.label(overrideKey, l),
      leading: leading,
    );
    if (spec.yamlSection == null) {
      return TitleBadge(
        badge: inherited ? const SettingLock(locked: false) : null,
        titleColor: inherited ? context.colorScheme.primary : null,
        child: ContextMenuRegion(
          menuItems: [
            CommonPopupMenuItem(
              glyph: handBackGlyph,
              label: handBack,
              onPressed: release,
            ),
          ],
          child: child,
        ),
      );
    }
    if (!owned) return child;
    return ManagedSettingRegion(
      locked: false, releasable: true,
      onTakeOver: () {}, onRelease: release,
      caption: description,
      showsOpenLock: inherited,
      releaseLabel: handBack,
      releaseGlyph: handBackGlyph,
      child: child,
    );
  }
}

/// A key's own value; emptying it takes the key off the list.
class _ListedValue<K extends OverrideKey, M> implements OverrideModel<M> {
  const _ListedValue(this.spec, this.overrideKey);

  final OverrideSpec<K, M> spec;
  final K overrideKey;

  OverrideTarget<K, M> get target => spec.target;

  @override
  bool get emptyCancels => true;

  static bool _isEmpty(Object? value) => switch (value) {
    String() => value.isEmpty,
    Iterable() => value.isEmpty,
    Map() => value.isEmpty,
    _ => false,
  };

  @override
  ProviderListenable<T> selectModel<T>(T Function(M model) select) =>
      target.selectModel(select);

  @override
  ConfigWriter<T> modelWriter<T>(M Function(M model, T value) update) =>
      (ref, value) => target.update(
        ref,
        (state) => _isEmpty(value)
            ? spec.withoutKeys(state, {overrideKey})
            : (model: update(state.model, value), keys: state.keys),
      );
}




String inheritedOverrideValueLabel(Object? value, {required bool russian}) => switch (value) {
  final bool b => russian ? (b ? 'включено' : 'выключено') : (b ? 'enabled' : 'disabled'),
  null => 'null',
  final String s when s.isEmpty => russian ? 'пусто' : 'empty',
  final List l when l.isEmpty => '[]',
  final Map m when m.isEmpty => '{}',
  final List l => l.map((v) => inheritedOverrideValueLabel(v, russian: russian)).join(', '),
  final Map m => m.entries.map((e) => '${e.key}: ${inheritedOverrideValueLabel(e.value, russian: russian)}').join('; '),
  _ => value.toString(),
};
