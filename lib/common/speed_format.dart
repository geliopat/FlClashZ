/// Adaptive speed display, shared by the proxy cards, the group menu and the
/// speedtest page so all of them speak the same unit for the same number.
library;

/// The display units a throughput can be shown in, counted in bytes per
/// second: the owner reads his speeds in kilobytes, megabytes and gigabytes.
enum SpeedUnit { kbytes, mbytes, gbytes }

/// The bytes one megabit per second carries: a million bits over eight. The
/// measurement pipeline stays in megabits because the core and the server
/// speak it; only the display converts.
const double bytesPerMbps = 125000;

/// Splits a megabit-per-second rate into a display value and the byte unit it
/// belongs to: below one megabyte per second the number only speaks in
/// kilobytes, above a gigabyte the megabyte form just grows digits. NaN and
/// non-positive rates are pinned to zero kilobytes — the core never reports a
/// negative rate, but a broken one should not draw a minus sign.
({double value, SpeedUnit unit}) scaleSpeed(double mbps) {
  final bytesPerSecond = mbps * bytesPerMbps;
  if (mbps.isNaN || bytesPerSecond <= 0) {
    return (value: 0, unit: SpeedUnit.kbytes);
  }
  if (bytesPerSecond < 1e6) {
    return (value: bytesPerSecond / 1e3, unit: SpeedUnit.kbytes);
  }
  if (bytesPerSecond < 1e9) {
    return (value: bytesPerSecond / 1e6, unit: SpeedUnit.mbytes);
  }
  return (value: bytesPerSecond / 1e9, unit: SpeedUnit.gbytes);
}

/// Renders [mbps] with an adaptive byte unit and localized labels. A null
/// rate becomes [empty]; one decimal is kept below 100 of the chosen unit, so
/// the column stays narrow.
String formatSpeed(
  double? mbps, {
  required String kbLabel,
  required String mbLabel,
  required String gbLabel,
  String empty = '—',
}) {
  if (mbps == null) return empty;
  final scaled = scaleSpeed(mbps);
  final value = scaled.value.toStringAsFixed(scaled.value >= 100 ? 0 : 1);
  return switch (scaled.unit) {
    SpeedUnit.kbytes => '$value $kbLabel',
    SpeedUnit.mbytes => '$value $mbLabel',
    SpeedUnit.gbytes => '$value $gbLabel',
  };
}