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

/// Windows draws its caption buttons over the page at every width, so the
/// title row stays one piece with the window from a compact window up: the
/// page reserves the buttons' slot through IntegratedWindowHeaderScope's
/// clearance, which shifts toolbar actions left instead of letting them
/// compete for the same corner.
bool useIntegratedWindowHeader({required bool isWindows}) => isWindows;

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

/// The grid spacing every proxy grid shares. The retired dense preset packed
/// rows tighter; the column settings now carry the density instead, so the
/// spacing stays at the medium value every layout except dense used.
const proxiesGridSpacing = 12.0;

/// The count bounds both column settings share.
const proxiesColumnCountMin = 1;
const proxiesColumnCountMax = 6;

/// The ceilings the auto choice keeps: what the standard layout capped the
/// card and group grids at, so auto reproduces the look the app shipped with
/// before the column settings existed.
const _autoCardColumnCap = 2;
const _autoGroupColumnCap = 4;

/// The width a single card column occupies inside a group, the unit
/// [getProxiesColumns] divides a group's usable width by.
const proxyCardColumnWidth = 250.0;

/// The card columns a width fits on its own: as many columns of
/// [proxyCardColumnWidth] as it holds within the auto ceiling, never
/// dropping below one column.
int autoProxiesCardColumns(double viewWidth) =>
    (viewWidth / proxyCardColumnWidth).floor().clamp(
      proxiesColumnCountMin,
      _autoCardColumnCap,
    );

/// The card grid's column count: a positive setting pins it, zero lets the
/// width decide; either way the count stays within one and six.
int getProxiesColumns(double viewWidth, int cardColumns) =>
    cardColumns > 0
    ? cardColumns.clamp(proxiesColumnCountMin, proxiesColumnCountMax)
    : autoProxiesCardColumns(viewWidth);

/// The outer group masonry. The card columns inside a group are the
/// priority: a group column is only packed when it is wide enough for the
/// card column count in force — never below `minGroupWidth` — so the grid of
/// groups gives columns up instead of starving the cards inside them. A
/// positive group setting pins the masonry; the mobile view always keeps a
/// single column.
int getProxiesGroupColumns({
  required double viewWidth,
  required int cardColumns,
  required int groupColumns,
  required bool isMobile,
  required double spacing,
  required double groupInset,
  required double cardInset,
  required double minGroupWidth,
}) {
  if (isMobile) return 1;
  if (groupColumns > 0) {
    return groupColumns.clamp(proxiesColumnCountMin, proxiesColumnCountMax);
  }
  final width = max(viewWidth - groupInset * 2, 0.0);
  final cards = cardColumns > 0 ? cardColumns : _autoCardColumnCap;
  final minWidth = max(
    minGroupWidth,
    cards * proxyCardColumnWidth + cardInset * 2,
  );
  return ((width + spacing) / (minWidth + spacing)).floor().clamp(
    proxiesColumnCountMin,
    _autoGroupColumnCap,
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
