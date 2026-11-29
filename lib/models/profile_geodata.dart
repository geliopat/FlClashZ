import 'package:fl_clash/enum/enum.dart';

/// Original resources preserve the existing Settings progress key.
String scopedGeoKey(GeoResource resource, {int? profileId}) => profileId == null
    ? resource.updatingKey : 'profile_geo_${profileId}_${resource.name}';

final class ScopedGeoRequest {
  ScopedGeoRequest({required this.resource, this.profileId, this.originalUrl,
    required this.requestId}) {
    if (requestId.isEmpty || (profileId == null
        ? originalUrl == null || originalUrl!.trim().isEmpty
        : profileId! <= 0 || originalUrl != null)) {
      throw ArgumentError('Invalid scoped geodata request');
    }
  }
  final GeoResource resource;
  final int? profileId;
  final String? originalUrl;
  final String requestId;

  Map<String, dynamic> toJson() => {
    'scope': profileId == null ? 'original' : 'profile',
    'type': resource.name,
    if (profileId != null) 'profile-id': profileId,
    if (originalUrl != null) 'url': originalUrl,
    'request-id': requestId,
  };
}

final class ScopedGeoStatus {
  const ScopedGeoStatus({required this.resource, required this.profileId,
    required this.requestId, required this.updating, required this.skipped,
    required this.pending, this.error});
  final GeoResource resource;
  final int? profileId;
  final String? requestId;
  final bool updating, skipped, pending;
  final String? error;

  factory ScopedGeoStatus.fromJson(Map<String, dynamic> json) {
    final scope = json['scope'];
    final id = json['profile-id'] as int?;
    if ((scope == 'original' && id != null) ||
        (scope == 'profile' && (id == null || id <= 0)) ||
        (scope != 'original' && scope != 'profile')) {
      throw const FormatException('Invalid geodata event scope');
    }
    final request = json['request-id'] as String?;
    if (request != null && request.isEmpty) throw const FormatException('Empty geodata request ID');
    return ScopedGeoStatus(
      resource: GeoResource.fromJson((json['type'] as String).toLowerCase()),
      profileId: id, requestId: request, updating: json['updating'] as bool,
      skipped: json['skipped'] as bool? ?? false,
      pending: json['pending'] as bool? ?? false, error: json['error'] as String?,
    );
  }
}

final class ProfileGeoResourceInfo {
  const ProfileGeoResourceInfo({required this.resource, required this.path,
    required this.url, required this.pending});
  final GeoResource resource;
  final String path, url;
  final bool pending;

  factory ProfileGeoResourceInfo.fromJson(Map<String, dynamic> json) =>
    ProfileGeoResourceInfo(
      resource: GeoResource.fromJson((json['type'] as String).toLowerCase()),
      path: json['path'] as String, url: json['url'] as String,
      pending: json['pending'] as bool,
    );
}

final class ProfileGeoDataInfo {
  ProfileGeoDataInfo({required this.profileId, required this.geodataMode,
    required List<ProfileGeoResourceInfo> resources}) : resources = List.unmodifiable(resources);
  final int profileId;
  final bool geodataMode;
  final List<ProfileGeoResourceInfo> resources;

  factory ProfileGeoDataInfo.fromJson(Map<String, dynamic> json) {
    final id = json['profile-id'] as int;
    final mode = json['geodata-mode'] as bool;
    final resources = (json['resources'] as List).map((item) =>
      ProfileGeoResourceInfo.fromJson(Map<String, dynamic>.from(item as Map))).toList();
    final kinds = <GeoResource>{};
    if (id <= 0 || resources.any((item) =>
        !kinds.add(item.resource) || item.path.isEmpty || item.url.isEmpty ||
        (item.resource == GeoResource.MMDB && mode) ||
        (item.resource == GeoResource.GEOIP && !mode))) {
      throw const FormatException('Invalid applied profile geodata metadata');
    }
    return ProfileGeoDataInfo(profileId: id, geodataMode: mode, resources: resources);
  }
}

final class OriginalGeoResourceInfo {
  const OriginalGeoResourceInfo({required this.resource, required this.path, required this.pending});
  final GeoResource resource;
  final String path;
  final bool pending;

  factory OriginalGeoResourceInfo.fromJson(Map<String, dynamic> json) {
    final path = json['path'] as String;
    if (path.isEmpty) throw const FormatException('Missing original geodata path');
    return OriginalGeoResourceInfo(
      resource: GeoResource.fromJson((json['type'] as String).toLowerCase()),
      path: path, pending: json['pending'] as bool,
    );
  }
}

/// The application owns the originals' timer, independently of the selected
/// profile and engine lifetime. A successful 304 is a completed check.
final class OriginalGeoCheckPlan {
  final _checks = <GeoResource, ({String source, DateTime at, bool ok})>{};

  bool isDue(GeoResource resource, String source, DateTime now, Duration interval) {
    final check = _checks[resource];
    if (check == null || check.source != source || now.isBefore(check.at)) return true;
    return now.difference(check.at) >= (check.ok ? interval : const Duration(minutes: 5));
  }

  void record(GeoResource resource, String source, DateTime now, {required bool ok}) {
    _checks[resource] = (source: source, at: now, ok: ok);
  }
}
