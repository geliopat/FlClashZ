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

/// Compact and normal are both two rows — name, then detail/delay — and the
/// normal card keeps its speed inside the name row's corner, so no third row
/// is reserved for an unmeasured speed either. `row` is one line.
double getItemHeight(ProxyCardType proxyCardType) {
  final measure = globalState.measure;
  if (proxyCardType != ProxyCardType.row) {
    return 16 +
        measure.textHeight(AppTextStyle.subheadline) +
        measure.textHeight(AppTextStyle.footnote) +
        8 +
        4;
  }
  return 20 + measure.textHeight(AppTextStyle.subheadline);
}

double getRowExtent(
  ProxyCardType proxyCardType,
  ProxiesLayout layout,
) => getItemHeight(proxyCardType) + proxyGridSpacingOf(layout);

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
