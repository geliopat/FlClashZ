import 'dart:io';
import 'dart:convert';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/features/update/asset.dart';
import 'package:fl_clash/features/update/core_release_manifest.dart';
import 'package:fl_clash/features/update/download.dart';

final class CoreReleaseOffer {
  final CoreReleaseManifest manifest;
  final List<int> manifestBytes;

  CoreReleaseOffer._(this.manifest, List<int> bytes)
      : manifestBytes = List.unmodifiable(bytes);
}

final class PreparedCoreRelease {
  final CoreReleaseManifest manifest;
  final List<int> manifestBytes;
  final File binary;
  final bool downloaded;

  const PreparedCoreRelease._(this.manifest, this.manifestBytes, this.binary, this.downloaded);

  /// Only delete our private download directory, never a local import.
  Future<void> dispose() async {
    if (downloaded && await binary.parent.exists()) {
      final slot = binary.parent.parent;
      await binary.parent.delete(recursive: true);
      // Each core transfer has a random private slot. Remove it only if
      // empty; never recursively delete a shared cache or another transfer.
      try { await slot.delete(); } on FileSystemException { /* nonempty or absent */ }
    }
  }
}

/// Retrieval never changes the active core. The signed package is staged via
/// the owner-authenticated Helper, then activation goes through CoreAction.
final class CoreReleaseUpdater {
  final UpdateDownloader downloader;
  final HelperClient helper;

  const CoreReleaseUpdater({required this.downloader, required this.helper});

  Set<String> _hosts(Uri uri) => {...updateHosts, uri.host.toLowerCase()};

  Future<CoreReleaseOffer> check({
    String url = defaultCoreManifestUrl,
    CancelToken? cancelToken,
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !isAllowedUpdateUri(uri, hosts: _hosts(uri))) {
      throw const UpdateException(UpdateErrorKind.untrustedHost, 'Core manifest URL');
    }
    // Bound the whole manifest retrieval, including slow bodies and redirects.
    // Do not cancel a caller-owned token when this check alone times out.
    final token = CancelToken();
    if (cancelToken != null) {
      unawaited(cancelToken.whenCancel.then((error) => token.cancel(error)));
    }
    final deadline = Timer(const Duration(seconds: 20),
        () => token.cancel('core manifest deadline'));
    try {
      final bytes = await downloader.fetchBytes(
        uri, limit: coreManifestMaxBytes, hosts: _hosts(uri),
        cancelToken: token,
      );
      final manifest = await CoreReleaseManifest.verify(bytes);
      return CoreReleaseOffer._(manifest, bytes);
    } finally {
      deadline.cancel();
    }
  }

  Future<PreparedCoreRelease> download({
    String url = defaultCoreManifestUrl,
    CancelToken? cancelToken,
    UpdateProgress? onProgress,
  }) async => downloadOffer(
    await check(url: url, cancelToken: cancelToken),
    cancelToken: cancelToken, onProgress: onProgress,
  );

  Future<PreparedCoreRelease> downloadOffer(
    CoreReleaseOffer offer, {
    CancelToken? cancelToken,
    UpdateProgress? onProgress,
    void Function()? onVerifying,
  }) async {
    // Download the exact verified offer the user approved, not a second
    // potentially changed /latest manifest.
    final bytes = offer.manifestBytes;
    final manifest = await CoreReleaseManifest.verify(bytes);
    final file = await downloader.download(
      UpdateAsset(
        name: 'FlClashCore.exe', url: manifest.uri, checksum: manifest.hash,
        size: manifest.size, allowedHosts: _hosts(manifest.uri),
      ),
      cancelToken: cancelToken, onProgress: onProgress,
    );
    final prepared = PreparedCoreRelease._(manifest, bytes, file, true);
    try {
      onVerifying?.call();
      await manifest.verifyBinary(file, checkCancelled: () {
        if (cancelToken?.isCancelled == true) throw cancelToken!.cancelError!;
      });
      return prepared;
    } catch (_) {
      // Cleanup must not replace the original verification/cancellation
      // error (e.g. an antivirus is temporarily holding the partial file).
      try {
        await prepared.dispose();
      } on FileSystemException {
        // The normal stale-download cleanup can retry on a later start.
      }
      rethrow;
    }
  }

  Future<PreparedCoreRelease> importLocal({
    required File manifestFile,
    required File binary,
  }) async {
    if (await manifestFile.length() > coreManifestMaxBytes) {
      throw const FormatException('Oversized core manifest');
    }
    final bytes = <int>[];
    await for (final chunk in manifestFile.openRead()) {
      if (bytes.length + chunk.length > coreManifestMaxBytes) {
        throw const FormatException('Oversized core manifest');
      }
      bytes.addAll(chunk);
    }
    final manifest = await CoreReleaseManifest.verify(bytes);
    await manifest.verifyBinary(binary);
    return PreparedCoreRelease._(manifest, bytes, binary, false);
  }

  Future<CoreReleaseManifest> stage(PreparedCoreRelease package) async {
    await helper.stageCoreRelease(
      manifest: package.manifest, manifestBytes: package.manifestBytes,
      binary: package.binary,
    );
    return package.manifest;
  }
}


/// Notes are presentation only; the signed manifest remains the sole
/// authority for the downloadable binary. Fetch the exact approved tag.
Future<String?> fetchPublishedReleaseNotes({
  required String repository,
  required String tag,
  required UpdateDownloader downloader,
}) async {
  if (!RegExp(r'^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$').hasMatch(repository) ||
      !RegExp(r'^[A-Za-z0-9_.-]{1,128}$').hasMatch(tag)) {
    return null;
  }
  final cancel = CancelToken();
  final timer = Timer(const Duration(seconds: 10), () => cancel.cancel('notes deadline'));
  try {
    final bytes = await downloader.fetchBytes(
      Uri.https('api.github.com', '/repos/$repository/releases/tags/$tag'),
      limit: 512 * 1024, hosts: const {'api.github.com'}, cancelToken: cancel);
    final json = jsonDecode(utf8.decode(bytes));
    if (json is! Map || json['tag_name'] != tag || json['draft'] != false) return null;
    final body = json['body'];
    if (body is! String || body.trim().isEmpty) return null;
    return body.length > 16000 ? '${body.substring(0, 16000)}\n…' : body;
  } catch (_) {
    return null;
  } finally {
    timer.cancel();
  }
}
