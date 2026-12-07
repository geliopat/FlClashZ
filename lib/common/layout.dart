import 'dart:math' show max;
import 'dart:ui' show Size;

import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/ui/ui.dart';
import 'package:flutter/widgets.dart' show BuildContext;

import 'constant.dart';

double getWindowHeaderHeight({required bool isDesktop, required bool isMacOS}) {
  if (!isDesktop) return 0;
  return isMacOS ? 28 : 32;
}

/// Windows 11 draws its caption buttons 46 wide over a 32 tall title bar.
const captionButtonWidth = 46.0;

/// The pin is not a caption button: it keeps the round Material button in a
/// square slot the height of the bar, with a regular icon size.
const pinIconSize = 16.0;

/// At narrow widths keep the compact separate caption so page actions and
/// search fields never compete for the same horizontal space.
bool useIntegratedWindowHeader({required bool isWindows, required double width}) =>
    isWindows && width >= 1000;

double integratedCaptionWidth(double height) => height + captionButtonWidth * 3;

Size getCaptionButtonSize(double headerHeight) =>
    Size(captionButtonWidth, headerHeight);

bool showsWindowHeader({
  required bool isDesktop,
  required bool isMacOS,
  required int version,
  required bool isMobileView,
}) {
  if (!isDesktop) return false;
  return !(isMacOS && (version <= 10 || !isMobileView));
}

ViewMode getViewMode(double viewWidth) {
  if (viewWidth <= maxMobileWidth) return ViewMode.mobile;
  if (viewWidth <= maxLaptopWidth) return ViewMode.laptop;
  return ViewMode.desktop;
}

/// An expanded sidebar in the laptop range would leave the content narrower
/// than the mobile layout one breakpoint below, so labels wait for desktop.
bool canExpandSidebar(ViewMode viewMode) => viewMode == ViewMode.desktop;

/// Measured on macOS 27, the traffic lights span 9 to 69 from the left edge
/// of the hidden 32 tall title bar; macOS 10 keeps its title bar instead.
const macOSTrafficLightsArea = Size(78, 32);

Size windowControlsOverSidebar({required bool isMacOS, required int version}) {
  return isMacOS && version > 10 ? macOSTrafficLightsArea : Size.zero;
}

/// The mobile view holds the traffic lights in its window header, so only a
/// page filling a wider window meets them.
Size windowControlsOverPage({
  required bool isMacOS,
  required int version,
  required bool isMobileView,
}) {
  if (isMobileView) return Size.zero;
  return windowControlsOverSidebar(isMacOS: isMacOS, version: version);
}

/// Grid spacing belongs to the layout, not to the card size: `dense` packs
/// the rows and columns tighter, `standard` and `spacious` share the medium
/// spacing and differ by their column limits instead.
double proxyGridSpacingOf(ProxiesLayout layout) => switch (layout) {
  ProxiesLayout.dense => 8.0,
  ProxiesLayout.standard || ProxiesLayout.spacious => 12.0,
};

/// Card columns the layout allows: three, two or one.
int proxiesCardColumnLimit(ProxiesLayout layout) => switch (layout) {
  ProxiesLayout.dense => 3,
  ProxiesLayout.standard => 2,
  ProxiesLayout.spacious => 1,
};

/// Group columns the layout allows: up to five, four or three.
int proxiesGroupColumnLimit(ProxiesLayout layout) => switch (layout) {
  ProxiesLayout.dense => 5,
  ProxiesLayout.standard => 4,
  ProxiesLayout.spacious => 3,
};

/// The width a single card column occupies inside a group, the unit
/// [getProxiesColumns] divides a group's usable width by.
const proxyCardColumnWidth = 250.0;

/// The layout's column limit for the card grid, shrunk by the window width:
/// a narrow window always wins, never dropping below one column.
int getProxiesColumns(double viewWidth, ProxiesLayout proxiesLayout) =>
    (viewWidth / proxyCardColumnWidth).floor().clamp(
      1,
      proxiesCardColumnLimit(proxiesLayout),
    );

/// The outer group masonry. The card columns inside a group are the
/// priority: a group column is only packed when it is wide enough for the
/// layout's full card column count — never below `minGroupWidth` — so the
/// grid of groups gives columns up instead of starving the cards inside
/// them. The mobile view always keeps a single column.
int getProxiesGroupColumns({
  required double viewWidth,
  required ProxiesLayout proxiesLayout,
  required bool isMobile,
  required double spacing,
  required double groupInset,
  required double cardInset,
  required double minGroupWidth,
}) {
  if (isMobile) return 1;
  final width = max(viewWidth - groupInset * 2, 0.0);
  final minWidth = max(
    minGroupWidth,
    proxiesCardColumnLimit(proxiesLayout) * proxyCardColumnWidth +
        cardInset * 2,
  );
  return ((width + spacing) / (minWidth + spacing)).floor().clamp(
    1,
    proxiesGroupColumnLimit(proxiesLayout),
  );
}

double cardSpacingOf(BuildContext context, ViewMode viewMode) =>
    switch (viewMode) {
      ViewMode.mobile => 8.0,
      ViewMode.laptop => 12.0,
      ViewMode.desktop => 16.0,
    }.mAp(context);

const profileItemMinWidth = 300.0;
const _profilesMaxColumns = 3;

int getProfilesColumns(
  double viewWidth, {
  double spacing = 0,
  double minItemWidth = profileItemMinWidth,
}) {
  final columns = (viewWidth + spacing) / (minItemWidth + spacing);
  return columns.floor().clamp(1, _profilesMaxColumns);
}
