import 'package:fl_clash/common/layout.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/typography.dart';
import 'package:flutter/widgets.dart';

double get listHeaderHeight {
  final measure = globalState.measure;
  return 20 +
      measure.textHeight(AppTextStyle.callout) +
      2 +
      measure.textHeight(AppTextStyle.caption1) +
      2;
}

/// The font size every metric on a normal card reads in. The three metrics —
/// download, upload, delay — stack in the card's right column, so the size is
/// the largest step the card can carry at its width: a wider card, which
/// fewer columns give it, reads a larger step.
double proxyMetricsFontSize(double cardWidth) => switch (cardWidth) {
  >= 330 => 14,
  >= 250 => 13,
  >= 190 => 12,
  _ => 11,
};

/// The leading one metric row takes at [fontSize]. The three rows and the
/// card height derive from it, so it stays a pure function of the size.
double proxyMetricsLineHeight(double fontSize) => fontSize * 1.4;

/// Compact and normal are both two rows — name, then detail/delay — and
/// `row` is one line. A normal card additionally stacks its three metrics in
/// a right column, which sets the card height once they outgrow the two left
/// rows at the card's [cardWidth]; compact and row keep their two rows (one)
/// whatever the width is.
double getItemHeight(
  ProxyCardType proxyCardType, {
  double cardWidth = proxyCardColumnWidth,
}) {
  final measure = globalState.measure;
  if (proxyCardType == ProxyCardType.row) {
    return 20 + measure.textHeight(AppTextStyle.subheadline);
  }
  final left =
      measure.textHeight(AppTextStyle.subheadline) +
      8 +
      measure.textHeight(AppTextStyle.footnote);
  if (proxyCardType == ProxyCardType.compact) {
    return 16 + left + 4;
  }
  final metrics =
      3 * proxyMetricsLineHeight(proxyMetricsFontSize(cardWidth));
  return 16 + (left > metrics ? left : metrics) + 4;
}

double getRowExtent(
  ProxyCardType proxyCardType, {
  double cardWidth = proxyCardColumnWidth,
}) => getItemHeight(proxyCardType, cardWidth: cardWidth) + proxiesGridSpacing;

class GroupOffsets {
  const GroupOffsets(this.groups, this.offsets);

  final List<Group> groups;
  final List<double> offsets;

  double offsetOf(String groupName) {
    final index = groups.indexWhere((group) => group.name == groupName);
    if (index < 0 || index >= offsets.length) {
      return 0;
    }
    return offsets[index];
  }
}

double? selectedRowOffset({
  required List<Proxy> proxies,
  required String? selectedProxyName,
  required int columns,
  required double rowExtent,
}) {
  final index = proxies.indexWhere((proxy) => proxy.name == selectedProxyName);
  if (index < 0) {
    return null;
  }
  return (index ~/ columns) * rowExtent;
}

void animateScrollTo(ScrollController controller, double offset) {
  if (!controller.hasClients) {
    return;
  }
  final position = controller.position;
  controller.animateTo(
    offset.clamp(position.minScrollExtent, position.maxScrollExtent),
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOutCubic,
  );
}
