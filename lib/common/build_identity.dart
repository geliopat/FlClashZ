import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

typedef HashFile = Future<String> Function(String path);
typedef FileExists = Future<bool> Function(String path);

/// Hashing the core executable on the main isolate would stall frames, so the
/// default hasher runs on an isolate of its own, the pattern the update
/// pipeline already uses.
Future<String> _sha256OfFile(String path) => Isolate.run(() async {
      final digest = await sha256.bind(File(path).openRead()).first;
      return digest.toString();
    });

Future<bool> _fileExists(String path) => File(path).exists();

/// The installed build's identity: what the machine actually runs, tied to
/// what the release shipped. The application log carries it as one line at
/// startup and the About page shows the core digest, so tying an installation
/// to a release no longer means hashing files by hand every round.
class BuildIdentity {
  const BuildIdentity({
    required this.appVersion,
    required this.buildNumber,
    required this.guiSha256,
    required this.coreSha256,
  });

  final String appVersion;
  final String buildNumber;

  /// SHA256 of the running GUI executable.
  final String guiSha256;

  /// SHA256 of the bundled core executable; empty when it is not on disk.
  final String coreSha256;

  /// The one line the application log carries.
  String toLogLine() =>
      'build identity: version=$appVersion+$buildNumber '
      'gui=$guiSha256 core=$coreSha256';
}

/// Computes [BuildIdentity] from the two files this installation runs. The
/// hasher and the existence check are injectable so a gate can assert the
/// mechanism without real executables.
Future<BuildIdentity> computeBuildIdentity({
  required String appVersion,
  required String buildNumber,
  required String guiPath,
  required String corePath,
  @visibleForTesting HashFile hashFile = _sha256OfFile,
  @visibleForTesting FileExists fileExists = _fileExists,
}) async {
  final guiSha256 = await hashFile(guiPath);
  final coreSha256 =
      await fileExists(corePath) ? await hashFile(corePath) : '';
  return BuildIdentity(
    appVersion: appVersion,
    buildNumber: buildNumber,
    guiSha256: guiSha256,
    coreSha256: coreSha256,
  );
}
