import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:test/test.dart';

void main() {
  test('original and private requests use disjoint ownership and keys', () {
    final original = ScopedGeoRequest(resource: GeoResource.GEOIP,
      originalUrl: 'https://client.invalid/ip', requestId: 'a');
    final profile = ScopedGeoRequest(resource: GeoResource.GEOIP,
      profileId: 7, requestId: 'b');
    expect(original.toJson(), {'scope':'original','type':'GEOIP','url':'https://client.invalid/ip','request-id':'a'});
    expect(profile.toJson(), {'scope':'profile','type':'GEOIP','profile-id':7,'request-id':'b'});
    expect(scopedGeoKey(GeoResource.GEOIP), isNot(scopedGeoKey(GeoResource.GEOIP, profileId: 7)));
    expect(() => ScopedGeoRequest(resource: GeoResource.GEOIP, profileId: 7,
      originalUrl:'https://override.invalid', requestId:'c'), throwsArgumentError);
  });
  test('scoped event retains correlation and pending state', () {
    final event = CoreEvent.fromJson({'type':'scopedGeoUpdate','data':{
      'scope':'profile','profile-id':7,'type':'MMDB','request-id':'b',
      'updating':false,'pending':true,
    }});
    expect(event.type, CoreEventType.scopedGeoUpdate);
    final status = ScopedGeoStatus.fromJson(Map<String,dynamic>.from(event.data as Map));
    expect(status.profileId, 7);
    expect(status.requestId, 'b');
    expect(status.pending, isTrue);
    expect(() => ScopedGeoStatus.fromJson({'scope':'profile','type':'MMDB','updating':false}), throwsFormatException);
  });
  test('metadata refuses inactive format and duplicates', () {
    final item = {'type':'MMDB','path':'geoip.metadb','url':'https://example.invalid','pending':false};
    expect(() => ProfileGeoDataInfo.fromJson({'profile-id':7,'geodata-mode':true,'resources':[item]}), throwsFormatException);
    expect(() => ProfileGeoDataInfo.fromJson({'profile-id':7,'geodata-mode':false,'resources':[item,item]}), throwsFormatException);
    expect(ProfileGeoDataInfo.fromJson({'profile-id':7,'geodata-mode':false,'resources':[item]}).resources.single.resource, GeoResource.MMDB);
  });
}
