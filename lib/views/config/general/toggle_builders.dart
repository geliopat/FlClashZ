part of '../general.dart';

ConfigToggleItem _clashToggle({
  required ConfigLabel title,
  Widget? leading,
  ConfigLabel? subtitle,
  required bool Function(PatchClashConfig state) select,
  required PatchClashConfig Function(PatchClashConfig state, bool value) update,
  String? managedKey,
}) {
  return ConfigToggleItem(
    title: title,
    leading: leading,
    subtitle: subtitle,
    managedKey: managedKey,
    selector: patchClashConfigProvider.select(select),
    onChanged: (ref, value) => ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => update(state, value)),
  );
}

ConfigToggleItem _appSettingToggle({
  required ConfigLabel title,
  Widget? leading,
  ConfigLabel? subtitle,
  required bool Function(AppSettingProps state) select,
  required AppSettingProps Function(AppSettingProps state, bool value) update,
  String? managedKey,
}) {
  return ConfigToggleItem(
    title: title,
    leading: leading,
    subtitle: subtitle,
    managedKey: managedKey,
    selector: appSettingProvider.select(select),
    onChanged: (ref, value) => ref
        .read(appSettingProvider.notifier)
        .update((state) => update(state, value)),
  );
}
