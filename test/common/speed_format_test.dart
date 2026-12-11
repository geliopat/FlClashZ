import 'package:fl_clash/common/speed_format.dart';
import 'package:test/test.dart';

void main() {
  group('scaleSpeed', () {
    test('rescales sub-megabyte rates to kilobytes', () {
      // Half a megabit is 62 500 bytes per second, not five hundred of
      // anything bit-shaped: the display speaks in bytes.
      final scaled = scaleSpeed(0.5);
      expect(scaled.unit, SpeedUnit.kbytes);
      expect(scaled.value, closeTo(62.5, 1e-9));
    });

    test('keeps the megabyte band as-is', () {
      expect(scaleSpeed(8).unit, SpeedUnit.mbytes);
      expect(scaleSpeed(8).value, 1);
      expect(scaleSpeed(7999).unit, SpeedUnit.mbytes);
      expect(scaleSpeed(999).value, closeTo(124.875, 1e-9));
    });

    test('rescales gigabyte rates down', () {
      final scaled = scaleSpeed(16000);
      expect(scaled.unit, SpeedUnit.gbytes);
      expect(scaled.value, closeTo(2, 1e-9));
    });

    test('pins zero, negative and NaN to zero kilobytes', () {
      for (final rate in [0.0, -5.0, double.nan]) {
        final scaled = scaleSpeed(rate);
        expect(scaled.unit, SpeedUnit.kbytes);
        expect(scaled.value, 0);
      }
    });

    test('the band edges belong to the higher unit', () {
      expect(scaleSpeed(8).unit, SpeedUnit.mbytes);
      expect(scaleSpeed(8000).unit, SpeedUnit.gbytes);
    });
  });

  group('formatSpeed', () {
    const kb = 'КБ/с';
    const mb = 'МБ/с';
    const gb = 'ГБ/с';

    test('a null rate becomes the empty placeholder', () {
      expect(
        formatSpeed(null, kbLabel: kb, mbLabel: mb, gbLabel: gb),
        '—',
      );
    });

    test('a null rate honours a custom placeholder', () {
      expect(
        formatSpeed(
          null,
          kbLabel: kb,
          mbLabel: mb,
          gbLabel: gb,
          empty: 'n/a',
        ),
        'n/a',
      );
    });

    test('formats each band with its own label', () {
      expect(
        formatSpeed(0.5, kbLabel: kb, mbLabel: mb, gbLabel: gb),
        '62.5 $kb',
      );
      expect(
        formatSpeed(12.34, kbLabel: kb, mbLabel: mb, gbLabel: gb),
        '1.5 $mb',
      );
      expect(
        formatSpeed(2000, kbLabel: kb, mbLabel: mb, gbLabel: gb),
        '250 $mb',
      );
      expect(
        formatSpeed(16000, kbLabel: kb, mbLabel: mb, gbLabel: gb),
        '2.0 $gb',
      );
    });

    test('drops the decimal at or above 100 of the chosen unit', () {
      expect(
        formatSpeed(800, kbLabel: kb, mbLabel: mb, gbLabel: gb),
        '100 $mb',
      );
      expect(
        formatSpeed(0.8, kbLabel: kb, mbLabel: mb, gbLabel: gb),
        '100 $kb',
      );
    });
  });
}