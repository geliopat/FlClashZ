import 'package:fl_clash/common/speed_format.dart';
import 'package:test/test.dart';

void main() {
  group('scaleSpeed', () {
    test('rescales sub-megabit rates to kilobits', () {
      final scaled = scaleSpeed(0.5);
      expect(scaled.unit, SpeedUnit.kbps);
      expect(scaled.value, 500);
    });

    test('keeps the megabit band as-is', () {
      expect(scaleSpeed(1).unit, SpeedUnit.mbps);
      expect(scaleSpeed(1).value, 1);
      expect(scaleSpeed(999).unit, SpeedUnit.mbps);
      expect(scaleSpeed(999).value, 999);
    });

    test('rescales gigabit rates down', () {
      final scaled = scaleSpeed(2500);
      expect(scaled.unit, SpeedUnit.gbps);
      expect(scaled.value, 2.5);
    });

    test('pins zero, negative and NaN to zero kilobits', () {
      for (final rate in [0.0, -5.0, double.nan]) {
        final scaled = scaleSpeed(rate);
        expect(scaled.unit, SpeedUnit.kbps);
        expect(scaled.value, 0);
      }
    });

    test('the band edges belong to the higher unit', () {
      expect(scaleSpeed(1).unit, SpeedUnit.mbps);
      expect(scaleSpeed(1000).unit, SpeedUnit.gbps);
    });
  });

  group('formatSpeedMbps', () {
    const kbps = 'Кбит/с';
    const mbps = 'Мбит/с';
    const gbps = 'Гбит/с';

    test('a null rate becomes the empty placeholder', () {
      expect(
        formatSpeedMbps(null, kbpsLabel: kbps, mbpsLabel: mbps, gbpsLabel: gbps),
        '—',
      );
    });

    test('a null rate honours a custom placeholder', () {
      expect(
        formatSpeedMbps(
          null,
          kbpsLabel: kbps,
          mbpsLabel: mbps,
          gbpsLabel: gbps,
          empty: 'n/a',
        ),
        'n/a',
      );
    });

    test('formats each band with its own label', () {
      expect(
        formatSpeedMbps(0.5, kbpsLabel: kbps, mbpsLabel: mbps, gbpsLabel: gbps),
        '500 $kbps',
      );
      expect(
        formatSpeedMbps(12.34, kbpsLabel: kbps, mbpsLabel: mbps, gbpsLabel: gbps),
        '12.3 $mbps',
      );
      expect(
        formatSpeedMbps(2500, kbpsLabel: kbps, mbpsLabel: mbps, gbpsLabel: gbps),
        '2.5 $gbps',
      );
    });

    test('drops the decimal at or above 100 of the chosen unit', () {
      expect(
        formatSpeedMbps(100, kbpsLabel: kbps, mbpsLabel: mbps, gbpsLabel: gbps),
        '100 $mbps',
      );
      expect(
        formatSpeedMbps(0.25, kbpsLabel: kbps, mbpsLabel: mbps, gbpsLabel: gbps),
        '250 $kbps',
      );
    });
  });
}