import 'package:fl_clash/enum/enum.dart';

/// Which release series the updater accepts. The pair is what `manifest.dart`
/// and `asset.dart` already match tags with: `pre` plus `dev` is the `-dev`
/// series, `pre` alone the `-pre.N` series, neither the plain stable tags.
typedef UpdateRoute = ({bool pre, bool dev});

/// The series this binary was cut from. `APP_ENV` is `stable`, `dev` or `pre`;
/// a Windows build defaults to `stable`, every other platform to `pre`.
UpdateRoute routeOfBuild(String appEnv) => (
  pre: appEnv != 'stable',
  dev: appEnv == 'dev',
);

/// What the updater follows: the series the person using the app picked, else
/// the build's own. Nothing else about the installation changes - the core
/// crash policy and the rest of `appEnv` keep naming this binary's build.
UpdateRoute updateRoute({
  required String appEnv,
  required UpdateChannel channel,
}) => switch (channel) {
  UpdateChannel.stable => (pre: false, dev: false),
  UpdateChannel.dev => (pre: true, dev: true),
  UpdateChannel.followBuild => routeOfBuild(appEnv),
};
