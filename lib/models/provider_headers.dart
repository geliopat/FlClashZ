import 'dart:convert';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/color.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import 'config.dart';
import 'profile.dart';

const maxAnnouncementLength = 200;

/// The one separator every list-shaped header value uses: a semicolon.
/// Splits into trimmed, non-empty items; a comma is just another character
/// of an item, never a separator, so one syntax rules all headers.
List<String> headerItems(String raw) => raw
    .split(';')
    .map((item) => item.trim())
    .where((item) => item.isNotEmpty)
    .toList();

/// A panel's subscription headers, off [Profile.providerHeaders]; a new
/// header is a getter here and nothing else.
class ProviderHeaders {
  const ProviderHeaders(this._headers);

  final Map<String, String> _headers;

  String? text(String name) {
    // Prefer the new header even when it is empty. Never merge policies.
    final raw = name.startsWith(providerHeaderPrefix) &&
            name != 'flclashz-zapret'
        ? _headers[name] ??
            _headers['$legacyProviderHeaderPrefix${name.substring(providerHeaderPrefix.length)}']
        : _headers[name];
    final value = raw?.trim();
    return value == null || value.isEmpty ? null : value;
  }

  String? get supportUrl => text('support-url');

  String? get title => _plainOrBase64(text('profile-title'));

  String? get webPageUrl {
    final url = text('profile-web-page-url');
    return url != null && url.isUrl ? url : null;
  }

  bool get deviceLimitReached => _flag('x-hwid-max-devices-reached');

  bool get deviceIdUnsupported => _flag('x-hwid-not-supported');

  bool _flag(String name) => text(name)?.toLowerCase() == 'true';

  /// Hours between automatic updates, when the panel names them.
  Duration? get updateInterval {
    final hours = int.tryParse(text('profile-update-interval') ?? '');
    return hours != null && hours > 0 && hours <= maxUpdateIntervalHours
        ? Duration(hours: hours)
        : null;
  }

  /// `flclashz-testurl: <URL>` — the delay test endpoint the panel speaks
  /// for. Only a probeable HTTP(S) endpoint means anything; anything else is
  /// ignored like a malformed value everywhere.
  String? get testUrl {
    final url = text('flclashz-testurl');
    return url != null && validTestEndpoint(url) ? url : null;
  }

  static const maxUpdateIntervalHours = 24 * 366;

  ViewRequest? get view => ViewRequest.parse(text('flclashz-view'));

  /// The standard dashboard's cards, semicolon-separated; null when none
  /// exists.
  List<DashboardWidget>? get dashboardWidgets {
    final raw = text('flclashz-widgets');
    if (raw == null) {
      return null;
    }
    final widgets = dashboardWidgetsNamed(headerItems(raw));
    return widgets.isEmpty ? null : widgets;
  }

  PanelBackground? get background =>
      PanelBackground.parse(text('flclashz-background'));

  /// Which of the app switches the panel turns on; the rest it turns off.
  Set<String>? get appSwitches {
    final raw = text('flclashz-settings');
    if (raw == null) {
      return null;
    }
    return {
      for (final item in headerItems(raw)) item.toLowerCase(),
    };
  }

  /// `flclashz-settings: bootvpn:off|logon|boot` — when the VPN comes up on
  /// its own, replacing the old `autorun` and `autostart` flags. The last
  /// valid pair wins; unknown values and the retired flags are ignored.
  BootVpnMode? get bootVpnMode {
    BootVpnMode? mode;
    for (final item in headerItems(text('flclashz-settings') ?? '')) {
      final value = item.toLowerCase();
      if (!value.startsWith('bootvpn:')) {
        continue;
      }
      final name = value.substring('bootvpn:'.length).trim();
      mode = BootVpnMode.values.asNameMap()[name] ?? mode;
    }
    return mode;
  }

  /// A present header controls all four flags, even if its value is empty.
  ZapretHeaderSettings? get zapret => parseZapretHeader(
    _headers['flclashz-zapret'],
  );

  /// Flags of `flclashz-special`, the panel's one-off behaviours.
  Set<String>? get specials {
    final raw = text('flclashz-special');
    if (raw == null) {
      return null;
    }
    return {
      for (final item in headerItems(raw)) item.toLowerCase(),
    };
  }

  bool get widgetEditingDenied => specials?.contains('denywidgets') ?? false;

  /// `flclashz-special: noglobal` takes the Global outbound mode away.
  bool get globalModeAllowed => !(specials?.contains('noglobal') ?? false);

  /// `flclashz-special: onlytun` leaves TUN as the only takeover: the system
  /// proxy is off and locked.
  bool get onlyTun => specials?.contains('onlytun') ?? false;

  bool get hideIp => specials?.contains('hideip') ?? false;

  bool get noVibration => specials?.contains('novibrate') ?? false;

  /// `flclashz-special: onegroup` shows the proxies page as the server group's
  /// proxies alone, without group headers or delay tests.
  bool get oneGroup => specials?.contains('onegroup') ?? false;

  /// `flclashz-special: clientmode:full|simple` — the shape of the client the
  /// panel mandates: `full` runs the provider client, `simple` the minimal
  /// one. Any other value, or no such special, leaves the choice to the user.
  /// A repeated pair behaves like a repeated `flclashz-view` key: the last
  /// valid value wins. The former standalone `flclashz-clientmode` header is
  /// gone; panels send the pair inside `flclashz-special` now.
  String? get clientMode {
    String? mode;
    for (final item in headerItems(text('flclashz-special') ?? '')) {
      final value = item.toLowerCase();
      if (!value.startsWith('clientmode:')) {
        continue;
      }
      final name = value.substring('clientmode:'.length).trim();
      if (name == 'full' || name == 'simple') {
        mode = name;
      }
    }
    return mode;
  }

  /// The panel's mandatory provider-mode policy behind [clientMode], or null
  /// when the user may choose: `full` turns the provider mode on and
  /// `simple` off, and either locks the local switch.
  bool? get providerModePolicy => switch (clientMode) {
    'full' => true,
    'simple' => false,
    _ => null,
  };

  /// Whether the subscription explicitly enables provider mode.
  bool get providerMode => providerModePolicy == true;

  /// `flclashz-special: nologo` leaves the logo out of [providerMode]'s top line.
  bool get noLogo => specials?.contains('nologo') ?? false;

  /// `flclashz-special: noservice` leaves that whole line out.
  bool get noService => specials?.contains('noservice') ?? false;

  /// A provider's own update manifest, replacing GitHub as the update source.
  String? get updateManifestUrl => _httpsUrl(text('flclashz-update'));

  String? get preUpdateManifestUrl => _httpsUrl(text('flclashz-update-pre'));

  /// Independent Windows core release source; never changes the signing key.
  String? get coreUpdateManifestUrl {
    final value = text('flclashz-update-core');
    final uri = value == null ? null : Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty ||
        uri.userInfo.isNotEmpty || uri.hasFragment ||
        (uri.hasPort && uri.port != 443)) {
      return null;
    }
    return value;
  }

  String? _httpsUrl(String? value) =>
      value != null && Uri.tryParse(value)?.isScheme('https') == true
      ? value
      : null;

  String? get serviceName => _plainOrBase64(text('flclashz-servicename'));

  String? get serviceLogo {
    final url = _plainOrBase64(text('flclashz-servicelogo'));
    return url != null && url.isUrl ? url : null;
  }

  String? get serverGroup => _plainOrBase64(text('flclashz-serverinfo'));

  /// Plain or base64 (optionally `base64:`-prefixed), whole.
  String? get fullAnnouncement {
    final raw = text('announce');
    if (raw == null) {
      return null;
    }
    final decoded = _decodeAnnouncement(raw).trim();
    return decoded.isEmpty ? null : decoded;
  }

  /// [fullAnnouncement] cut to [maxAnnouncementLength] characters.
  String? get announcement {
    final decoded = fullAnnouncement;
    if (decoded == null) {
      return null;
    }
    final runes = decoded.runes;
    if (runes.length <= maxAnnouncementLength) {
      return decoded;
    }
    final cut = String.fromCharCodes(runes.take(maxAnnouncementLength));
    return '${cut.trimRight()}…';
  }

  LinkOffer? get buyPlan => LinkOffer.parse(text('flclashz-buyplan'));

  LinkOffer? get buyTraffic => LinkOffer.parse(text('flclashz-buytraffic'));

  /// The panel's other hosts in the order to try them, each a host,
  /// `host:port` or a full origin, semicolon-separated.
  List<String> get fallbackHosts => headerItems(text('flclashz-newdomain') ?? '')
      .take(maxFallbackHosts)
      .toList();

  /// [url] on each fallback host, keeping its path, query and credentials;
  /// the scheme and port follow the host when it names them.
  List<Uri> fallbackUrlsOf(Uri url) {
    final urls = <Uri>[];
    for (final host in fallbackHosts) {
      final moved = _moveHost(url, host);
      if (moved == null) {
        continue;
      }
      if (_sameOrigin(moved, url) || urls.any((u) => _sameOrigin(u, moved))) {
        continue;
      }
      urls.add(moved);
    }
    return urls;
  }
}

/// Profile-local Zapret policy. Values are normalized without importing the
/// controller or permitting any commands, files or executable arguments.
typedef ZapretHeaderSettings = ({
  bool autostart,
  bool autofallback,
  bool autotune,
  bool tuneonfail,
  String? mode,
  String? tunemode,
});

ZapretHeaderSettings? parseZapretHeader(String? raw) {
  if (raw == null) return null;
  final flags = <String>{};
  String? mode;
  String? tunemode;
  for (final part in headerItems(raw)) {
    final value = part.toLowerCase();
    final colon = value.indexOf(':');
    if (colon < 0) {
      flags.add(value);
      continue;
    }
    final key = value.substring(0, colon).trim();
    final argument = value.substring(colon + 1).trim();
    if (key == 'mode' &&
        const {'strictsplit', 'fullbypass', 'game'}.contains(argument)) {
      mode = argument;
    } else if (key == 'tunemode' &&
        const {'veryfast', 'fast', 'full'}.contains(argument)) {
      tunemode = argument;
    }
  }
  return (
    autostart: flags.contains('autostart'),
    autofallback: flags.contains('autofallback'),
    autotune: flags.contains('autotune'),
    tuneonfail: flags.contains('tuneonfail'),
    mode: mode,
    tunemode: tunemode,
  );
}

const maxFallbackHosts = 5;

final _hostName = RegExp(r'^[A-Za-z0-9.\-]+$');

Uri? _moveHost(Uri url, String host) {
  if (!url.hasScheme || url.host.isEmpty) {
    return null;
  }
  final origin = Uri.tryParse(
    host.contains('://') ? host : '${url.scheme}://$host',
  );
  if (origin == null ||
      origin.host.isEmpty ||
      !_hostName.hasMatch(origin.host) ||
      origin.path.isNotEmpty && origin.path != '/' ||
      origin.hasQuery) {
    return null;
  }
  final sameScheme = origin.scheme == url.scheme;
  return url.replace(
    scheme: origin.scheme,
    host: origin.host,
    port: origin.hasPort
        ? origin.port
        : sameScheme
        ? url.port
        : null,
  );
}

bool _sameOrigin(Uri a, Uri b) =>
    a.scheme == b.scheme && a.host == b.host && a.port == b.port;

/// Base64 when it decodes to text, else the value as given.
String? _plainOrBase64(String? raw) {
  if (raw == null) {
    return null;
  }
  const prefix = 'base64:';
  final encoded = raw.startsWith(prefix) ? raw.substring(prefix.length) : raw;
  try {
    final decoded = utf8
        .decode(base64.decode(base64.normalize(encoded.trim())))
        .trim();
    return decoded.isEmpty ? null : decoded;
  } on FormatException {
    return raw;
  }
}

String _decodeAnnouncement(String raw) {
  const prefix = 'base64:';
  final encoded = raw.startsWith(prefix) ? raw.substring(prefix.length) : raw;
  try {
    return utf8.decode(base64.decode(base64.normalize(encoded.trim())));
  } on FormatException {
    return raw.startsWith(prefix) ? '' : raw;
  }
}

/// `key:value;...` over the look of the app. `proxies.*` keys shape the
/// proxies page: `type` list|tab, `sort` none|delay|name,
/// `card-columns` auto|1-6, `group-columns` auto|1-6, `icon`
/// filled|plain|hidden, `card` compact|normal|row, `hidetimeout`
/// true|false. `app.*` keys
/// shape the app: `navbar` floating|docked, `tabs` slide|fade,
/// `color` RRGGBB|AARRGGBB, `style`
/// vivid|tinted|soft|monochrome, `black` true|false, `theme` auto|light|dark,
/// `dashboard-columns` auto|1-3.
class ViewRequest {
  const ViewRequest({
    this.type,
    this.sort,
    this.cardColumns,
    this.groupColumns,
    this.dashboardColumns,
    this.icon,
    this.card,
    this.hideTimeout,
    this.themeMode,
    this.floatingNavigationBar,
    this.tabAnimation,
    this.color,
    this.colorStyle,
    this.pureBlack,
  });

  final ProxiesType? type;
  final ProxiesSortType? sort;
  /// The card grid's columns, `0` meaning auto; null when the header is
  /// silent about it.
  final int? cardColumns;
  /// The group masonry's columns, `0` meaning auto; null when the header is
  /// silent about it.
  final int? groupColumns;
  /// The dashboard grid's columns, `0` meaning auto; null when the header is
  /// silent about it.
  final int? dashboardColumns;
  final ProxiesIconStyle? icon;
  final ProxyCardType? card;
  final bool? hideTimeout;
  final ThemeMode? themeMode;
  final bool? floatingNavigationBar;
  final TabAnimation? tabAnimation;
  final int? color;
  final ColorStyle? colorStyle;
  final bool? pureBlack;

  static const proxiesPrefix = 'proxies.';
  static const appPrefix = 'app.';

  static const themeModeNames = {
    'auto': ThemeMode.system,
    'light': ThemeMode.light,
    'dark': ThemeMode.dark,
  };

  static final _hex = RegExp(r'^[0-9A-F]{6}([0-9A-F]{2})?$');

  static int? colorOf(String value) {
    final hex = value.replaceFirst('#', '').toUpperCase();
    if (!_hex.hasMatch(hex)) {
      return null;
    }
    return int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16);
  }

  static bool? _boolOf(String value) => switch (value) {
    'true' || 'yes' || '1' => true,
    'false' || 'no' || '0' => false,
    _ => null,
  };

  /// A column count: `auto` or a number within the [min]–[max] bounds;
  /// anything else is ignored like an unknown enum name.
  static int? columnsOf(
    String value, {
    int min = proxiesColumnCountMin,
    int max = proxiesColumnCountMax,
  }) {
    if (value == 'auto') {
      return 0;
    }
    final count = int.tryParse(value);
    return count != null && count >= min && count <= max ? count : null;
  }

  static ViewRequest? parse(String? raw) {
    if (raw == null) {
      return null;
    }
    ProxiesType? type;
    ProxiesSortType? sort;
    int? cardColumns;
    int? groupColumns;
    int? dashboardColumns;
    ProxiesIconStyle? icon;
    ProxyCardType? card;
    bool? hideTimeout;
    ThemeMode? themeMode;
    bool? floatingNavigationBar;
    TabAnimation? tabAnimation;
    int? color;
    ColorStyle? colorStyle;
    bool? pureBlack;
    T? named<T extends Enum>(List<T> values, String value) =>
        values.firstWhereOrNull((item) => item.name == value);
    for (final entry in raw.split(';')) {
      final colon = entry.indexOf(':');
      if (colon == -1) {
        continue;
      }
      final key = entry.substring(0, colon).trim().toLowerCase();
      final value = entry.substring(colon + 1).trim().toLowerCase();
      final app = key.startsWith(appPrefix);
      if (!app && !key.startsWith(proxiesPrefix)) {
        continue;
      }
      final name = key.substring(app ? appPrefix.length : proxiesPrefix.length);
      switch ((app, name)) {
        case (false, 'type'):
          type = named(ProxiesType.values, value) ?? type;
        case (false, 'sort'):
          sort = named(ProxiesSortType.values, value) ?? sort;
        case (false, 'card-columns'):
          cardColumns = columnsOf(value) ?? cardColumns;
        case (false, 'group-columns'):
          groupColumns = columnsOf(value) ?? groupColumns;
        case (true, 'dashboard-columns'):
          dashboardColumns = columnsOf(
            value,
            min: dashboardColumnCountMin,
            max: dashboardColumnCountMax,
          ) ?? dashboardColumns;
        case (false, 'icon'):
          icon = named(ProxiesIconStyle.values, value) ?? icon;
        case (false, 'card'):
          card = named(ProxyCardType.values, value) ?? card;
        case (false, 'hidetimeout'):
          hideTimeout = _boolOf(value) ?? hideTimeout;
        case (true, 'theme'):
          themeMode = themeModeNames[value] ?? themeMode;
        case (true, 'navbar'):
          floatingNavigationBar = switch (value) {
            'floating' => true,
            'docked' => false,
            _ => floatingNavigationBar,
          };
        case (true, 'tabs'):
          tabAnimation = named(TabAnimation.values, value) ?? tabAnimation;
        case (true, 'color'):
          color = colorOf(value) ?? color;
        case (true, 'style'):
          colorStyle = named(ColorStyle.values, value) ?? colorStyle;
        case (true, 'black'):
          pureBlack = _boolOf(value) ?? pureBlack;
      }
    }
    final view = ViewRequest(
      type: type,
      sort: sort,
      cardColumns: cardColumns,
      groupColumns: groupColumns,
      dashboardColumns: dashboardColumns,
      icon: icon,
      card: card,
      hideTimeout: hideTimeout,
      themeMode: themeMode,
      floatingNavigationBar: floatingNavigationBar,
      tabAnimation: tabAnimation,
      color: color,
      colorStyle: colorStyle,
      pureBlack: pureBlack,
    );
    return view.isEmpty ? null : view;
  }

  List<Object?> get _fields => [
    type,
    sort,
    cardColumns,
    groupColumns,
    dashboardColumns,
    icon,
    card,
    hideTimeout,
    themeMode,
    floatingNavigationBar,
    tabAnimation,
    color,
    colorStyle,
    pureBlack,
  ];

  bool get isEmpty => _fields.every((field) => field == null);

  bool get touchesTheme =>
      themeMode != null ||
      color != null ||
      colorStyle != null ||
      pureBlack != null;

  bool get touchesApp => floatingNavigationBar != null || tabAnimation != null;

  @override
  bool operator ==(Object other) =>
      other is ViewRequest &&
      const ListEquality<Object?>().equals(other._fields, _fields);

  @override
  int get hashCode => Object.hashAll(_fields);
}

/// `<url>[;<visibility 1-100>]`: a picture behind every page and how much
/// of it to let through.
class PanelBackground {
  const PanelBackground({required this.url, this.visibility});

  final String url;
  final int? visibility;

  static PanelBackground? parse(String? raw) {
    if (raw == null) {
      return null;
    }
    final split = raw.lastIndexOf(';');
    final url = (split == -1 ? raw : raw.substring(0, split)).trim();
    final visibility = split == -1
        ? null
        : int.tryParse(raw.substring(split + 1).trim());
    if (!url.isUrl) {
      return null;
    }
    return PanelBackground(url: url, visibility: visibility?.clamp(1, 100));
  }

  @override
  bool operator ==(Object other) =>
      other is PanelBackground &&
      other.url == url &&
      other.visibility == visibility;

  @override
  int get hashCode => Object.hash(url, visibility);
}

/// A link with the number after the semicolon that says when to show it.
class LinkOffer {
  const LinkOffer({required this.url, this.threshold});

  final String url;
  final double? threshold;

  static LinkOffer? parse(String? raw) {
    if (raw == null) {
      return null;
    }
    final split = raw.lastIndexOf(';');
    final url = (split == -1 ? raw : raw.substring(0, split)).trim();
    if (!url.isUrl) {
      return null;
    }
    final threshold = split == -1
        ? null
        : double.tryParse(raw.substring(split + 1).trim());
    // NaN and Infinity parse too, and no day count can be compared with them.
    return LinkOffer(
      url: url,
      threshold: threshold != null && threshold.isFinite ? threshold : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LinkOffer && other.url == url && other.threshold == threshold;

  @override
  int get hashCode => Object.hash(url, threshold);
}

enum ProfileOfferKind { buyPlan, buyTraffic }

class ProfileOffer {
  const ProfileOffer({required this.kind, required this.url});

  final ProfileOfferKind kind;
  final String url;

  @override
  bool operator ==(Object other) =>
      other is ProfileOffer && other.kind == kind && other.url == url;

  @override
  int get hashCode => Object.hash(kind, url);
}

/// The offers [profile]'s plan has reached, renewal first.
/// When the renewal [visibleOffersOf] hides at [now] crosses its threshold;
/// nothing in the profile changes then.
DateTime? nextOfferChange(Profile? profile, DateTime now) {
  final threshold = profile?.headers.buyPlan?.threshold;
  final expire = profile?.subscriptionInfo?.expire ?? 0;
  if (threshold == null || expire <= 0) {
    return null;
  }
  final days =
      threshold.clamp(-_dateTimeRangeDays, _dateTimeRangeDays).floor() + 1;
  final shows = expire * 1000 - days * Duration.millisecondsPerDay;
  if (shows.abs() > _dateTimeRangeDays * Duration.millisecondsPerDay) {
    return null;
  }
  final at = DateTime.fromMillisecondsSinceEpoch(shows);
  return at.isAfter(now) ? at : null;
}

const _dateTimeRangeDays = 100000000;

List<ProfileOffer> visibleOffersOf(Profile? profile, {DateTime? now}) {
  if (profile == null) {
    return const [];
  }
  final headers = profile.headers;
  final info = profile.subscriptionInfo;
  final offers = <ProfileOffer>[];
  final plan = headers.buyPlan;
  if (plan != null) {
    final threshold = plan.threshold;
    final expire = info?.expire ?? 0;
    final show = threshold == null
        ? true
        : expire > 0 &&
              DateTime.fromMillisecondsSinceEpoch(
                    expire * 1000,
                  ).difference(now ?? DateTime.now()).inDays <=
                  threshold;
    if (show) {
      offers.add(ProfileOffer(kind: ProfileOfferKind.buyPlan, url: plan.url));
    }
  }
  final traffic = headers.buyTraffic;
  if (traffic != null) {
    final threshold = traffic.threshold;
    final total = info?.total ?? 0;
    final show = threshold == null
        ? true
        : total > 0 &&
              math.max(0, total - (info!.upload + info.download)) /
                      total *
                      100 <=
                  threshold;
    if (show) {
      offers.add(
        ProfileOffer(kind: ProfileOfferKind.buyTraffic, url: traffic.url),
      );
    }
  }
  return offers;
}

extension ProfileHeaders on Profile {
  ProviderHeaders get headers => ProviderHeaders(providerHeaders);

  String? get announcement => headers.announcement;
}
