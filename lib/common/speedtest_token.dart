import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// The bootstrap seal key: AES-256-GCM, shared between the speedtest server
/// (config.json `seal_key`) and this app build. The server seals the API
/// token with it on /bootstrap; only this client can open it, so the raw
/// token never travels in the clear and never lives in the client's
/// settings. Rotating the token on the server does not change this key.
const speedtestSealKeyHex =
    '7d5fb225741da8c96c1563565c25537e5acc9cf2898f131b69728df9b09bc06c';

/// The wire layout both sides agree on: a 96-bit nonce, then the AES-256-GCM
/// ciphertext, then the 16-byte tag — exactly the concatenation
/// [SecretBox.fromConcatenation] splits.
const speedtestNonceBytes = 12;
const speedtestTagBytes = 16;

/// Why obtaining the sealed token failed.
enum SpeedtestTokenError {
  /// /bootstrap answered with an error status or without the header: the
  /// server has no seal_key, or the endpoint is unreachable.
  unavailable,

  /// The header was not valid base64url or shorter than nonce plus tag.
  malformed,

  /// The GCM tag did not verify: a different key sealed it, or the seal
  /// was tampered with.
  tampered,
}

class SpeedtestTokenException implements Exception {
  const SpeedtestTokenException(this.error, {this.status = 0});

  final SpeedtestTokenError error;

  /// The HTTP status of the /bootstrap answer, when there was one.
  final int status;

  @override
  String toString() =>
      'SpeedtestTokenException(${error.name}, status: $status)';
}

/// Parses a hex string into bytes. Throws [FormatException] on odd length
/// or non-hex characters, like the rest of dart:convert.
Uint8List parseHexBytes(String hex) {
  if (hex.length.isOdd) {
    throw FormatException('odd hex length', hex);
  }
  final out = Uint8List(hex.length ~/ 2);
  for (var index = 0; index < out.length; index++) {
    out[index] = int.parse(hex.substring(index * 2, index * 2 + 2), radix: 16);
  }
  return out;
}

/// The endpoint URL under the server's base path, e.g. .../ping. A trailing
/// slash on the base is trimmed, so the result never doubles it.
Uri speedtestEndpoint(String serverUrl, String name) {
  final base = Uri.parse(serverUrl.trim());
  final path = base.path.endsWith('/')
      ? base.path.substring(0, base.path.length - 1)
      : base.path;
  return base.replace(path: '$path/$name');
}

/// Decodes the server's base64url wire string. The server strips the
/// padding, while dart:convert's decoder insists on a multiple of four,
/// so the remainder is padded back here. An invalid remainder makes the
/// decoder throw [FormatException], which callers map to malformed.
Uint8List decodeSpeedtestWire(String wire) {
  final trimmed = wire.trim();
  final remainder = trimmed.length % 4;
  final padded = remainder == 0 ? trimmed : trimmed + '=' * (4 - remainder);
  return base64Url.decode(padded);
}

/// Opens the wire bytes — base64url-decoded `nonce(12) || ciphertext ||
/// tag(16)` — with [keyBytes]. Pure, so the cross-check vectors can run
/// without any network. Throws [SpeedtestTokenException] with
/// [SpeedtestTokenError.tampered] when the tag does not verify.
Future<String> openSealedToken(List<int> wire, List<int> keyBytes) async {
  if (wire.length < speedtestNonceBytes + speedtestTagBytes) {
    throw const SpeedtestTokenException(SpeedtestTokenError.malformed);
  }
  final box = SecretBox.fromConcatenation(
    wire,
    nonceLength: speedtestNonceBytes,
    macLength: speedtestTagBytes,
  );
  final List<int> plain;
  try {
    plain = await AesGcm.with256bits().decrypt(
      box,
      secretKey: SecretKey(keyBytes),
    );
  } on SecretBoxAuthenticationError {
    throw const SpeedtestTokenException(SpeedtestTokenError.tampered);
  }
  return utf8.decode(plain, allowMalformed: true);
}

/// Fetches the API token the server sealed on /bootstrap and opens it with
/// the embedded [speedtestSealKeyHex]. The raw token never appears in the
/// response body — only in the encrypted `X-Bootstrap-Token` header.
///
/// The caller owns [client] and its routing; this function only reads the
/// response. Throws [SpeedtestTokenException] for every failure mode.
Future<String> openSpeedtestToken(
  HttpClient client,
  String serverUrl, {
  Duration? timeout,
}) async {
  final uri = speedtestEndpoint(serverUrl, 'bootstrap');
  final HttpClientRequest request;
  try {
    request = timeout == null
        ? await client.getUrl(uri)
        : await client.getUrl(uri).timeout(timeout);
  } on TimeoutException {
    throw const SpeedtestTokenException(SpeedtestTokenError.unavailable);
  }
  final HttpClientResponse response;
  try {
    response = timeout == null
        ? await request.close()
        : await request.close().timeout(timeout);
  } on TimeoutException {
    throw const SpeedtestTokenException(SpeedtestTokenError.unavailable);
  }
  final wire = response.headers.value('X-Bootstrap-Token');
  // Drain so the connection can be reused instead of torn down.
  await response.drain<void>();
  if (response.statusCode < 200 ||
      response.statusCode >= 300 ||
      wire == null ||
      wire.trim().isEmpty) {
    throw SpeedtestTokenException(
      SpeedtestTokenError.unavailable,
      status: response.statusCode,
    );
  }
  final Uint8List raw;
  try {
    raw = decodeSpeedtestWire(wire);
  } on FormatException {
    throw const SpeedtestTokenException(SpeedtestTokenError.malformed);
  }
  final token = await openSealedToken(raw, parseHexBytes(speedtestSealKeyHex));
  if (token.trim().isEmpty) {
    // A sealed empty token means the server sealed nothing useful; treat
    // it like a bad seal instead of sending an empty header later.
    throw const SpeedtestTokenException(SpeedtestTokenError.tampered);
  }
  return token;
}