/// The speed measurement uses a named outbound without changing the selected
/// group. DIRECT is always resolved by the core using Yandex Internetometer.
/// Non-DIRECT targets measure the user's own speedtest server: the Go core
/// receives the sealed token opened from /bootstrap and sends it as
/// X-API-Token.
class ProxySpeedRequest {
  const ProxySpeedRequest({
    required this.proxyName,
    required this.service,
    this.requestId = '',
    this.downloadUrl = '',
    this.uploadUrl = '',
    this.streams = 4,
    this.seconds = 8,
    this.maxMB = 100,
    this.direction = 'both',
    this.token = '',
  });
  final String proxyName;
  final String service;
  final String requestId;
  final String downloadUrl;
  final String uploadUrl;
  final int streams, seconds, maxMB;
  final String direction;

  /// The sealed API token for the user's speedtest server; empty for
  /// every other service, which never sees it.
  final String token;
  Map<String, Object?> toJson() => {
    'proxy-name': proxyName,
    if (requestId.isNotEmpty) 'request-id': requestId,
    'service': service,
    'download-url': downloadUrl,
    'upload-url': uploadUrl,
    'streams': streams,
    'seconds': seconds,
    'max-mb': maxMB,
    'direction': direction,
    if (token.isNotEmpty) 'token': token,
  };
}

class ProxySpeedResult {
  const ProxySpeedResult({
    this.download,
    this.upload,
    this.downloadError = '',
    this.uploadError = '',
    this.downloadBytes = 0,
    this.uploadBytes = 0,
  });
  final double? download;
  final double? upload;
  final String downloadError;
  final String uploadError;
  final int downloadBytes, uploadBytes;
  factory ProxySpeedResult.fromJson(Map<String, dynamic> json) =>
      ProxySpeedResult(
        download: (json['download'] as num?)?.toDouble(),
        upload: (json['upload'] as num?)?.toDouble(),
        downloadError: json['download-error'] as String? ?? '',
        uploadError: json['upload-error'] as String? ?? '',
        downloadBytes: (json['download-bytes'] as num?)?.toInt() ?? 0,
        uploadBytes: (json['upload-bytes'] as num?)?.toInt() ?? 0,
      );
}
