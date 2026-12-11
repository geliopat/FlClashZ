/// Adaptive speed display, shared by the proxy cards and the group menu so
/// both speak the same unit for the same number.
library;

/// The display units a throughput can be shown in.
enum SpeedUnit { kbps, mbps, gbps }

/// Splits a Mbps rate into a display value and the unit it belongs to:
/// below 1 Mbps the number only speaks in kilobits, above 1 Gbps the
/// megabit form just grows digits. NaN and non-positive rates are pinned
/// to zero kilobits — the core never reports a negative rate, but a broken
/// one should not draw a minus sign.
({double value, SpeedUnit unit}) scaleSpeed(double mbps) {
  if (mbps.isNaN || mbps <= 0) return (value: 0, unit: SpeedUnit.kbps);
  if (mbps < 1) return (value: mbps * 1000, unit: SpeedUnit.kbps);
  if (mbps < 1000) return (value: mbps, unit: SpeedUnit.mbps);
  return (value: mbps / 1000, unit: SpeedUnit.gbps);
}

/// Renders [mbps] with an adaptive unit and localized labels. A null rate
/// becomes [empty]; one decimal is kept below 100 of the chosen unit, so
/// the column stays narrow.
String formatSpeedMbps(
  double? mbps, {
  required String kbpsLabel,
  required String mbpsLabel,
  required String gbpsLabel,
  String empty = '—',
}) {
  if (mbps == null) return empty;
  final scaled = scaleSpeed(mbps);
  final value = scaled.value.toStringAsFixed(scaled.value >= 100 ? 0 : 1);
  return switch (scaled.unit) {
    SpeedUnit.kbps => '$value $kbpsLabel',
    SpeedUnit.mbps => '$value $mbpsLabel',
    SpeedUnit.gbps => '$value $gbpsLabel',
  };
}