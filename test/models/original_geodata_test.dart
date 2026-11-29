import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/profile_geodata.dart';
import 'package:test/test.dart';

void main() {
  test('original checks use source identity and successful check time', () {
    final plan = OriginalGeoCheckPlan();
    final now = DateTime(2026, 11, 29);
    const interval = Duration(hours: 24);
    const source = 'https://client.invalid/geo';
    expect(plan.isDue(GeoResource.GEOIP, source, now, interval), isTrue);
    plan.record(GeoResource.GEOIP, source, now, ok: true);
    expect(plan.isDue(GeoResource.GEOIP, source, now.add(const Duration(hours: 23)), interval), isFalse);
    expect(plan.isDue(GeoResource.GEOIP, source, now.add(interval), interval), isTrue);
    expect(plan.isDue(GeoResource.GEOIP, 'https://new.invalid/geo', now, interval), isTrue);
    expect(plan.isDue(GeoResource.MMDB, source, now, interval), isTrue);
  });
  test('failed checks retry with a bounded delay and tolerate clock rollback', () {
    final plan = OriginalGeoCheckPlan();
    final now = DateTime(2026, 11, 29);
    const interval = Duration(hours: 24);
    const source = 'https://client.invalid/geo';
    plan.record(GeoResource.ASN, source, now, ok: false);
    expect(plan.isDue(GeoResource.ASN, source, now.add(const Duration(minutes: 4)), interval), isFalse);
    expect(plan.isDue(GeoResource.ASN, source, now.add(const Duration(minutes: 5)), interval), isTrue);
    expect(plan.isDue(GeoResource.ASN, source, now.subtract(const Duration(seconds: 1)), interval), isTrue);
  });
  test('original metadata preserves the path chosen by native alias resolution', () {
    final info = OriginalGeoResourceInfo.fromJson({'type':'MMDB','path':'Country.mmdb','pending':true});
    expect(info.resource, GeoResource.MMDB);
    expect(info.path, 'Country.mmdb');
    expect(info.pending, isTrue);
    expect(() => OriginalGeoResourceInfo.fromJson({'type':'MMDB','path':'','pending':false}), throwsFormatException);
  });
}
