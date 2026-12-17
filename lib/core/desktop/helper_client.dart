import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/desktop_channel.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/update/core_release_manifest.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:win32_registry/win32_registry.dart';

import 'core_manifest.dart';
import 'core_release_selection.dart';
import 'launcher.dart';
import 'model.dart';
import 'process_probe.dart';

/// [coreMismatch]: the Helper's hash of the Core on disk is not the bundled
/// manifest's, as when a packager strips the binary; reinstalling the Helper
/// cannot fix that.
enum HelperReadiness { ready, notReady, manifestMissing, coreMismatch }

final class HelperStartResponse {
  final String sessionId;
  final int pid;

  const HelperStartResponse({required this.sessionId, required this.pid});
}

final class HelperStopResponse {
  final bool stopped;

  const HelperStopResponse({required this.stopped});
}

/// The Helper's boot autostart state. [hasExport] says the app stored the
/// small per-session values the boot Core is replayed with; [bootCoreRunning]
/// says the service raised the boot Core and is holding its pipe connection.
final class HelperBootState {
  final BootVpnMode mode;
  final bool hasExport;
  final bool bootCoreRunning;

  const HelperBootState({
    required this.mode,
    required this.hasExport,
    required this.bootCoreRunning,
  });

  factory HelperBootState.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Boot state must be an object');
    }
    final map = Map<String, Object?>.from(value);
    final mode = switch (map['mode']) {
      'off' => BootVpnMode.off,
      'boot' => BootVpnMode.boot,
      'logon' => BootVpnMode.logon,
      _ => throw const FormatException('Boot autostart mode is invalid'),
    };
    final hasExport = map['hasExport'];
    final bootCoreRunning = map['bootCoreRunning'];
    if (hasExport is! bool || bootCoreRunning is! bool) {
      throw const FormatException('Boot state fields are invalid');
    }
    return HelperBootState(
      mode: mode,
      hasExport: hasExport,
      bootCoreRunning: bootCoreRunning,
    );
  }
}

final class HelperZapretStrategy {
  final String id;
  final String name;
  final String filename;
  final String description;
  final String engine;
  final String category;
  final bool supportsSplitMode;

  const HelperZapretStrategy({
    required this.id,
    required this.name,
    required this.filename,
    required this.description,
    required this.engine,
    required this.category,
    required this.supportsSplitMode,
  });

  factory HelperZapretStrategy.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Zapret strategy must be an object');
    }
    final map = Map<String, Object?>.from(value);
    String field(String key) {
      final item = map[key];
      if (item is! String || item.isEmpty) {
        throw FormatException('Zapret strategy field $key is invalid');
      }
      return item;
    }
    final engine = field('engine');
    final supportsSplitMode = map['supportsSplitMode'];
    if (engine != 'winws' && engine != 'winws2') {
      throw const FormatException('Unsupported Zapret engine');
    }
    if (supportsSplitMode is! bool) {
      throw const FormatException('Zapret strategy split-mode capability is invalid');
    }
    return HelperZapretStrategy(
      id: field('id'),
      name: field('name'),
      filename: field('filename'),
      // Display-only: custom profiles may ship without a description.
      description: map['description'] is String ? map['description'] as String : '',
      engine: engine,
      category: field('category'),
      supportsSplitMode: supportsSplitMode,
    );
  }
}

/// A user-defined Flowseal-style .bat profile stored in the Helper.
final class HelperZapretCustomProfile {
  final String id;
  final String name;
  final String description;
  final String file;

  const HelperZapretCustomProfile({
    required this.id,
    required this.name,
    required this.description,
    required this.file,
  });

  factory HelperZapretCustomProfile.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Custom Zapret profile must be an object');
    }
    final map = Map<String, Object?>.from(value);
    String field(String key) {
      final item = map[key];
      if (item is! String || item.isEmpty) {
        throw FormatException('Custom Zapret profile field $key is invalid');
      }
      return item;
    }
    return HelperZapretCustomProfile(
      id: field('id'),
      name: field('name'),
      description: map['description'] is String ? map['description'] as String : '',
      file: field('file'),
    );
  }
}

/// The stored profile plus its raw .bat text, for the editor.
final class HelperZapretCustomProfileContent {
  final String id;
  final String name;
  final String description;
  final String file;
  final String bat;

  const HelperZapretCustomProfileContent({
    required this.id,
    required this.name,
    required this.description,
    required this.file,
    required this.bat,
  });

  factory HelperZapretCustomProfileContent.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Custom Zapret profile must be an object');
    }
    final map = Map<String, Object?>.from(value);
    final profile = HelperZapretCustomProfile.fromJson(map);
    final bat = map['bat'];
    if (bat is! String) {
      throw const FormatException('Custom Zapret profile content is invalid');
    }
    return HelperZapretCustomProfileContent(
      id: profile.id,
      name: profile.name,
      description: profile.description,
      file: profile.file,
      bat: bat,
    );
  }
}

final class HelperZapretListInfo {
  final String filename;
  final int bytes;
  final int entries;
  final bool userManaged;

  const HelperZapretListInfo({
    required this.filename,
    required this.bytes,
    required this.entries,
    required this.userManaged,
  });

  factory HelperZapretListInfo.fromJson(Object? value) {
    if (value is! Map) throw const FormatException('Zapret list info must be an object');
    final map = Map<String, Object?>.from(value);
    final filename = map['filename'];
    final bytes = map['bytes'];
    final entries = map['entries'];
    final userManaged = map['userManaged'];
    if (filename is! String || bytes is! int || entries is! int || userManaged is! bool ||
        bytes < 0 || entries < 0) {
      throw const FormatException('Zapret list info fields are invalid');
    }
    return HelperZapretListInfo(
      filename: filename,
      bytes: bytes,
      entries: entries,
      userManaged: userManaged,
    );
  }
}

final class HelperZapretListContent {
  final String filename;
  final String content;

  const HelperZapretListContent({required this.filename, required this.content});
}

final class HelperZapretLog {
  final DateTime time;
  final String level;
  final String message;

  const HelperZapretLog(this.time, this.level, this.message);

  factory HelperZapretLog.fromJson(Object? value) {
    if (value is! Map || value['timestampMs'] is! int ||
        value['level'] is! String || value['message'] is! String) {
      throw const FormatException('Invalid Zapret log entry');
    }
    return HelperZapretLog(
      DateTime.fromMillisecondsSinceEpoch(value['timestampMs'] as int),
      value['level'] as String,
      value['message'] as String,
    );
  }
}

final class HelperZapretStatus {
  final bool running;
  final int uptimeMs;
  final int? pid;
  final String? strategyId;
  final String? engine;
  final String? mode;
  final List<String> winDivertFilters;
  final List<String> processingLists;
  final int cleanedProcesses;

  const HelperZapretStatus({
    required this.running,
    this.uptimeMs = 0,
    required this.pid,
    this.strategyId,
    this.engine,
    this.mode,
    this.winDivertFilters = const [],
    this.processingLists = const [],
    this.cleanedProcesses = 0,
  });
}

final class HelperZapretDoctorStep {
  final String id;
  final String status;
  final String message;

  const HelperZapretDoctorStep({
    required this.id,
    required this.status,
    required this.message,
  });

  factory HelperZapretDoctorStep.fromJson(Object? value) {
    if (value is! Map ||
        value['id'] is! String ||
        value['status'] is! String ||
        value['message'] is! String) {
      throw const FormatException('Invalid Zapret doctor step');
    }
    return HelperZapretDoctorStep(
      id: value['id'] as String,
      status: value['status'] as String,
      message: value['message'] as String,
    );
  }
}

final class HelperZapretDoctorReport {
  final bool success;
  final String summary;
  final List<HelperZapretDoctorStep> steps;

  const HelperZapretDoctorReport({
    required this.success,
    required this.summary,
    required this.steps,
  });

  factory HelperZapretDoctorReport.fromJson(Object? value) {
    if (value is! Map ||
        value['success'] is! bool ||
        value['summary'] is! String ||
        value['steps'] is! List) {
      throw const FormatException('Invalid Zapret doctor report');
    }
    return HelperZapretDoctorReport(
      success: value['success'] as bool,
      summary: value['summary'] as String,
      steps: [
        for (final step in value['steps'] as List)
          HelperZapretDoctorStep.fromJson(step),
      ],
    );
  }
}

final class HelperException implements Exception {
  final String code;
  final String message;
  final Object? details;

  const HelperException({
    required this.code,
    required this.message,
    this.details,
  });

  @override
  String toString() => 'HelperException($code, $message, $details)';
}

final class HelperClient {
  final Dio _dio;
  final String Function() _expectedHelperPath;
  final Future<String> Function() _readCoreSha256;
  final String Function() _baseUrl;
  String? _coreSha256Cache;
  final Future<CoreReleaseRef?> Function()? _selectedRelease;
  final Future<bool> Function(String)? _rejectCommittedRelease;

  HelperClient({
    Dio? dio,
    String Function()? expectedHelperPath,
    Future<String> Function()? readCoreSha256,
    String? baseUrl,
    Future<CoreReleaseRef?> Function()? selectedRelease,
    Future<bool> Function(String)? rejectCommittedRelease,
  }) : _selectedRelease = selectedRelease,
       _rejectCommittedRelease = rejectCommittedRelease,
       _dio = dio ?? _createDio(),
       _baseUrl = baseUrl == null ? _defaultBaseUrl : (() => baseUrl),
       _expectedHelperPath = expectedHelperPath ?? _defaultHelperPath,
       _readCoreSha256 = readCoreSha256 ?? _readBundledCoreSha256;

  // The bundled manifest.json is a fixed build artifact; a usable value is read
  // once. An empty result means it is unusable now, so the Helper is skipped.
  Future<String> _readCoreSha256Once() async {
    final cached = _coreSha256Cache;
    if (cached != null) {
      return cached;
    }
    String coreSha256;
    try {
      coreSha256 = await _readCoreSha256();
    } catch (_) {
      coreSha256 = '';
    }
    if (coreSha256.isNotEmpty) {
      _coreSha256Cache = coreSha256;
    }
    return coreSha256;
  }

  // The Helper protocol never leaves the machine; never route it through a
  // proxy.
  static Dio _createDio() {
    return Dio()
      ..httpClientAdapter = IOHttpClientAdapter(
        createHttpClient: () {
          final client = HttpClient();
          client.findProxy = (uri) => 'DIRECT';
          return client;
        },
      );
  }

  String get baseUrl => _baseUrl();

  static String _defaultBaseUrl() {
    final published = _readPublishedPort();
    final port = helperPortFor(
      published: published,
      pre: isPreDesktopApp,
      isWindows: true,
    );
    return 'http://$localhost:$port';
  }

  /// Both Windows channels use our service's published port. Never fall back
  /// to the upstream fixed port: it can belong to a different client.
  @visibleForTesting
  static int helperPortFor({
    required int? published,
    required bool pre,
    required bool isWindows,
  }) {
    if (published != null && published > 0 && published <= 65535) {
      return published;
    }
    if (isWindows || pre || published != null) {
      throw const HelperException(
        code: 'helperUnavailable',
        message: 'The Helper has not published a valid port',
      );
    }
    return helperPort;
  }

  static int? _readPublishedPort() {
    try {
      final key = LOCAL_MACHINE.open(helperPortKey);
      try {
        return key.getInt(helperPortValue);
      } finally {
        key.close();
      }
    } catch (_) {
      return null;
    }
  }

  static Future<String> _readBundledCoreSha256() async {
    return (await CoreManifest.readCoreSha256()) ?? '';
  }

  static p.Context get _pathContext {
    return p.Context(
      style: Platform.isWindows ? p.Style.windows : p.Style.posix,
    );
  }

  static String _defaultHelperPath() {
    final context = _pathContext;
    return context.join(
      context.dirname(Platform.resolvedExecutable),
      Platform.isWindows ? '$appHelperService.exe' : appHelperService,
    );
  }

  Future<HelperReadiness> readiness({
    Duration? timeout,
    bool logFailure = true,
    bool verifyHelperBinary = false,
  }) async {
    if (timeout != null && timeout <= Duration.zero) {
      return HelperReadiness.notReady;
    }
    final cancelToken = CancelToken();
    final operation = _checkReadiness(cancelToken,
      logFailure: logFailure, verifyHelperBinary: verifyHelperBinary);
    if (timeout == null) return operation;
    // Include manifest access and executable hashing in the deadline,
    // not just the HTTP request. A late file read cannot initiate a ping.
    return operation.timeout(timeout, onTimeout: () {
      cancelToken.cancel('helper readiness deadline exceeded');
      _logPingFailure('helper readiness deadline exceeded', logFailure);
      return HelperReadiness.notReady;
    });
  }

  Future<HelperReadiness> _checkReadiness(CancelToken cancelToken, {
    required bool logFailure,
    required bool verifyHelperBinary,
  }) async {
    try {
      final coreSha256 = await _readCoreSha256Once();
      if (cancelToken.isCancelled) return HelperReadiness.notReady;
      if (coreSha256.isEmpty) {
        _logPingFailure('Core manifest is missing or invalid', logFailure);
        return HelperReadiness.manifestMissing;
      }
      final response = await _dio.get<Object?>(
        '$baseUrl/ping',
        queryParameters: {'coreSha256': coreSha256},
        cancelToken: cancelToken,
        options: _options(ResponseType.plain, acceptAnyStatus: true),
      );
      if (cancelToken.isCancelled) return HelperReadiness.notReady;
      final readiness = response.statusCode == HttpStatus.ok
          ? _readyFromOk(response, logFailure)
          : _notReadyFromPing(response, logFailure);
      if (readiness == HelperReadiness.ready && verifyHelperBinary) {
        final runningHash = response.headers.value('x-flclashz-helper-sha256');
        if (runningHash == null || !RegExp(r'^[0-9a-f]{64}$').hasMatch(runningHash)) {
          _logPingFailure('Missing running Helper SHA256', logFailure);
          return HelperReadiness.notReady;
        }
        final bundledHash = await sha256.bind(File(_expectedHelperPath()).openRead()).first;
        if (cancelToken.isCancelled) return HelperReadiness.notReady;
        if (bundledHash.toString() != runningHash) {
          _logPingFailure('Running Helper binary differs from bundled Helper', logFailure);
          return HelperReadiness.notReady;
        }
      }
      return readiness;
    } catch (error) {
      if (!cancelToken.isCancelled) {
        _logPingFailure('helper ping failed: $error', logFailure);
      }
      return HelperReadiness.notReady;
    }
  }

  HelperReadiness _readyFromOk(Response<Object?> response, bool logFailure) {
    final protocolVersion = response.headers.value(helperProtocolVersionHeader);
    final helperPath = response.data;
    if (helperPath is! String) {
      _logPingFailure('helper ping returned invalid response', logFailure);
      return HelperReadiness.notReady;
    }
    if (protocolVersion != helperProtocolVersion) {
      _logPingFailure('helper protocol mismatch: $protocolVersion', logFailure);
      return HelperReadiness.notReady;
    }
    final matches = _pathContext.equals(
      helperPath.trim(),
      _expectedHelperPath(),
    );
    if (!matches) {
      _logPingFailure('helper executable path mismatch', logFailure);
      return HelperReadiness.notReady;
    }
    return HelperReadiness.ready;
  }

  HelperReadiness _notReadyFromPing(
    Response<Object?> response,
    bool logFailure,
  ) {
    final statusCode = response.statusCode;
    final protocolVersion = response.headers.value(helperProtocolVersionHeader);
    if (statusCode == HttpStatus.conflict) {
      final code = _mapFrom(response.data)?['code'];
      if (code == 'coreSha256Mismatch') {
        _logPingFailure('Helper Core SHA256 mismatch', logFailure);
        return HelperReadiness.coreMismatch;
      }
      if (protocolVersion == helperProtocolVersion) {
        _logPingFailure(
          'helper could not access the Core executable',
          logFailure,
        );
        return HelperReadiness.notReady;
      }
      _logPingFailure(
        'helper returned an unrecognized conflict '
        '(protocol $protocolVersion)',
        logFailure,
      );
      return HelperReadiness.notReady;
    }
    _logPingFailure(
      'helper ping returned HTTP $statusCode '
      '(protocol $protocolVersion)',
      logFailure,
    );
    return HelperReadiness.notReady;
  }

  void _logPingFailure(String message, bool enabled) {
    if (enabled) {
      commonPrint.log(message, logLevel: LogLevel.warning);
    }
  }

  /// /start hashes the whole Core binary before spawning it, and Smart App
  /// Control adds a cloud reputation lookup inside CreateProcess; the ping
  /// budget cut those off as a transport error and hid the Helper's answer.
  static const startTimeout = Duration(seconds: 15);

  /// Covers the Helper's graceful-exit wait plus its forced kill, so a Core
  /// slow to tear down its TUN reports as stopped rather than as a transport error.
  static const stopTimeout = Duration(seconds: 6);

  Future<HelperStartResponse> start({
    required String address,
    required String sessionId,
  }) async {
    _validateSessionId(sessionId);
    return _startSelected(address: address, sessionId: sessionId, remainingFallbacks: 2);
  }

  Future<HelperStartResponse> _startSelected({
    required String address,
    required String sessionId,
    required int remainingFallbacks,
  }) async {
    CoreReleaseRef? selected;
    try {
      selected = await _selectedRelease?.call();
      final response = await _dio.post<Object?>(
        '$baseUrl/${selected == null ? 'start' : 'core/start'}',
        data: {'address': address, 'sessionId': sessionId,
          if (selected != null) 'coreSha256': selected.hash},
        options: _options(ResponseType.json, receiveTimeout: startTimeout),
      );
      final data = _responseMap(response, operation: 'start');
      final returnedSession = data['sessionId'];
      final pid = data['pid'];
      if (returnedSession != sessionId || pid is! int || pid <= 0) {
        throw const HelperException(
          code: 'invalidResponse',
          message: 'Helper returned an invalid start response',
        );
      }
      return HelperStartResponse(
        sessionId: returnedSession as String,
        pid: pid,
      );
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      final failure = _mapDioException(error, operation: 'start');
      // Helper validates independent slots before disturbing a running core.
      // A failed *committed* slot can be abandoned; a candidate trial belongs
      // exclusively to CoreAction and is never silently substituted here.
      if (selected != null && remainingFallbacks > 0 &&
          failure.code == 'coreReleaseVerificationFailed' &&
          await (_rejectCommittedRelease?.call(selected.hash) ?? Future.value(false))) {
        return _startSelected(address: address, sessionId: sessionId,
          remainingFallbacks: remainingFallbacks - 1);
      }
      throw failure;
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Unable to start Core through Helper',
        details: error.toString(),
      );
    }
  }

  Future<void> stageCoreRelease({
    required CoreReleaseManifest manifest,
    required List<int> manifestBytes,
    required File binary,
  }) async {
    if (manifestBytes.isEmpty || manifestBytes.length > coreManifestMaxBytes) {
      throw const FormatException('Invalid core manifest length');
    }
    // Recheck signed bytes before upload; the privileged service verifies
    // independently and never receives a caller-supplied filesystem path.
    final verified = await CoreReleaseManifest.verify(manifestBytes);
    if (verified.hash != manifest.hash || verified.version.value != manifest.version.value) {
      throw const FormatException('Core manifest changed');
    }
    await verified.verifyBinary(binary);
    final prefix = ByteData(4)..setUint32(0, manifestBytes.length);
    Stream<List<int>> body() async* {
      yield prefix.buffer.asUint8List();
      yield manifestBytes;
      yield* binary.openRead();
    }
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/core/stage',
        data: body(),
        options: Options(
          contentType: 'application/octet-stream',
          headers: {HttpHeaders.contentLengthHeader: 4 + manifestBytes.length + manifest.size},
          connectTimeout: const Duration(seconds: 3),
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(minutes: 2),
          followRedirects: false,
          responseType: ResponseType.json,
        ),
      );
      final result = _responseMap(response, operation: 'stage core release');
      if (result['coreSha256'] != manifest.hash) {
        throw const HelperException(code: 'invalidResponse', message: 'Helper staged a different core');
      }
    } on DioException catch (error) {
      throw _mapDioException(error, operation: 'stage core release');
    }
  }

  Future<HelperStopResponse> stop(String sessionId) async {
    _validateSessionId(sessionId);
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/stop',
        data: {'sessionId': sessionId},
        options: _options(ResponseType.json, receiveTimeout: stopTimeout),
      );
      return _parseStopResponse(response, sessionId);
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      final response = error.response;
      if (response?.statusCode == HttpStatus.conflict) {
        final data = _mapFrom(response?.data);
        final reason = data?['reason'];
        if (reason is String) {
          throw HelperException(
            code: reason,
            message: 'Helper refused to stop the requested Core session',
            details: data,
          );
        }
      }
      throw _mapDioException(error, operation: 'stop');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Unable to stop Core through Helper',
        details: error.toString(),
      );
    }
  }

  /// Reads the built-in Zapret2/Flowseal strategy catalog from the Helper.
  Future<List<HelperZapretStrategy>> zapretStrategies() async {
    try {
      final response = await _dio.get<Object?>(
        '$baseUrl/zapret/strategies',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 3)),
      );
      final value = response.data;
      if (value is! List || value.isEmpty) {
        throw HelperException(
          code: 'invalidResponse',
          message: 'Helper вернул пустой или некорректный список стратегий Zapret',
          details: value,
        );
      }
      try {
        final strategies = value
            .map(HelperZapretStrategy.fromJson)
            .toList(growable: false);
        final ids = strategies.map((item) => item.id).toSet();
        if (ids.length != strategies.length) {
          throw const FormatException('Duplicate Zapret strategy IDs');
        }
        return strategies;
      } on FormatException catch (error) {
        throw HelperException(
          code: 'invalidResponse',
          message: 'Helper вернул некорректный каталог стратегий Zapret',
          details: error.message,
        );
      }
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'strategies');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Не удалось получить каталог стратегий Zapret через Helper',
        details: error.toString(),
      );
    }
  }

  /// Lists the editable, allow-listed Zapret text files.
  Future<List<HelperZapretListInfo>> zapretLists() async {
    try {
      final response = await _dio.get<Object?>(
        '$baseUrl/zapret/lists',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 4)),
      );
      final value = response.data;
      if (value is! List) {
        throw HelperException(code: 'invalidResponse', message: 'Helper вернул некорректный список файлов Zapret', details: value);
      }
      try {
        return value.map(HelperZapretListInfo.fromJson).toList(growable: false);
      } on FormatException catch (error) {
        throw HelperException(
          code: 'invalidResponse',
          message: 'Helper вернул некорректные данные списка файлов Zapret',
          details: error.message,
        );
      }
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'lists');
    } catch (error) {
      throw HelperException(code: 'transportError', message: 'Не удалось получить списки Zapret', details: error.toString());
    }
  }

  Future<HelperZapretListContent> readZapretList(String filename) async {
    try {
      final response = await _dio.get<Object?>(
        '$baseUrl/zapret/lists/${Uri.encodeComponent(filename)}',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 4)),
      );
      final data = _responseMap(response, operation: 'Zapret list');
      final returnedName = data['filename'];
      final content = data['content'];
      if (returnedName != filename || content is! String) {
        throw HelperException(code: 'invalidResponse', message: 'Helper вернул некорректное содержимое списка Zapret', details: data);
      }
      return HelperZapretListContent(filename: filename, content: content);
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'read list');
    } catch (error) {
      throw HelperException(code: 'transportError', message: 'Не удалось прочитать список Zapret', details: error.toString());
    }
  }

  Future<HelperZapretListInfo> restoreZapretList(String filename) async {
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/zapret/lists/${Uri.encodeComponent(filename)}/restore',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 8)),
      );
      final data = _responseMap(response, operation: 'Restore Zapret list');
      try {
        return HelperZapretListInfo.fromJson(data);
      } on FormatException catch (error) {
        throw HelperException(
          code: 'invalidResponse',
          message: 'Helper вернул некорректные данные восстановления списка Zapret',
          details: error.message,
        );
      }
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'restore list');
    } catch (error) {
      throw HelperException(code: 'transportError', message: 'Не удалось восстановить список Zapret', details: error.toString());
    }
  }

  Future<HelperZapretListInfo> writeZapretList(String filename, String content) async {
    try {
      final response = await _dio.put<Object?>(
        '$baseUrl/zapret/lists/${Uri.encodeComponent(filename)}',
        data: {'content': content},
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 8)),
      );
      final data = _responseMap(response, operation: 'Save Zapret list');
      try {
        return HelperZapretListInfo.fromJson(data);
      } on FormatException catch (error) {
        throw HelperException(
          code: 'invalidResponse',
          message: 'Helper вернул некорректные данные сохранения списка Zapret',
          details: error.message,
        );
      }
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'save list');
    } catch (error) {
      throw HelperException(code: 'transportError', message: 'Не удалось сохранить список Zapret', details: error.toString());
    }
  }

  /// Lists the user-defined .bat profiles. An empty list is a valid answer
  /// (the feature ships with no profiles), unlike the builtin catalog.
  Future<List<HelperZapretCustomProfile>> zapretCustomProfiles() async {
    try {
      final response = await _dio.get<Object?>(
        '$baseUrl/zapret/custom',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 3)),
      );
      final value = response.data;
      if (value is! List) {
        throw HelperException(code: 'invalidResponse', message: 'Helper вернул некорректный список своих профилей Zapret', details: value);
      }
      try {
        return value.map(HelperZapretCustomProfile.fromJson).toList(growable: false);
      } on FormatException catch (error) {
        throw HelperException(
          code: 'invalidResponse',
          message: 'Helper вернул некорректные данные своих профилей Zapret',
          details: error.message,
        );
      }
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'custom profiles');
    } catch (error) {
      throw HelperException(code: 'transportError', message: 'Не удалось получить свои профили Zapret', details: error.toString());
    }
  }

  Future<HelperZapretCustomProfileContent> readZapretCustomProfile(String id) async {
    try {
      final response = await _dio.get<Object?>(
        '$baseUrl/zapret/custom/${Uri.encodeComponent(id)}',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 4)),
      );
      final data = _responseMap(response, operation: 'Custom Zapret profile');
      try {
        return HelperZapretCustomProfileContent.fromJson(data);
      } on FormatException catch (error) {
        throw HelperException(
          code: 'invalidResponse',
          message: 'Helper вернул некорректное содержимое своего профиля Zapret',
          details: error.message,
        );
      }
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'read custom profile');
    } catch (error) {
      throw HelperException(code: 'transportError', message: 'Не удалось прочитать свой профиль Zapret', details: error.toString());
    }
  }

  /// Creates or updates a profile. An empty `id` creates; the Helper derives
  /// the id, the file name and the engine server-side.
  Future<HelperZapretCustomProfile> saveZapretCustomProfile({
    String id = '',
    required String name,
    String description = '',
    required String bat,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/zapret/custom',
        data: {'id': id, 'name': name, 'description': description, 'bat': bat},
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 8)),
      );
      final data = _responseMap(response, operation: 'Save custom Zapret profile');
      try {
        return HelperZapretCustomProfile.fromJson(data);
      } on FormatException catch (error) {
        throw HelperException(
          code: 'invalidResponse',
          message: 'Helper вернул некорректные данные сохранения своего профиля Zapret',
          details: error.message,
        );
      }
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'save custom profile');
    } catch (error) {
      throw HelperException(code: 'transportError', message: 'Не удалось сохранить свой профиль Zapret', details: error.toString());
    }
  }

  Future<void> deleteZapretCustomProfile(String id) async {
    try {
      await _dio.delete<Object?>(
        '$baseUrl/zapret/custom/${Uri.encodeComponent(id)}',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 4)),
      );
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'delete custom profile');
    } catch (error) {
      throw HelperException(code: 'transportError', message: 'Не удалось удалить свой профиль Zapret', details: error.toString());
    }
  }

  Future<Map<String, Object?>> processStats() async {
    final response = await _dio.get<Object?>(
      '$baseUrl/process-stats',
      options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 2)),
    );
    return _responseMap(response, operation: 'Process statistics');
  }

  Future<List<HelperZapretLog>> zapretLogs() async {
    final response = await _dio.get<Object?>(
      '$baseUrl/zapret/logs',
      options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 3)),
    );
    final data = response.data;
    if (data is! List) throw const FormatException('Invalid Zapret log list');
    return data.map(HelperZapretLog.fromJson).toList(growable: false);
  }

  Future<String> zapretLogArchive() async {
    final response = await _dio.get<Object?>(
      '$baseUrl/zapret/logs/archive',
      options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 15)),
    );
    final data = response.data;
    if (data is! Map || data['content'] is! String) {
      throw const FormatException('Invalid persistent journal');
    }
    return data['content'] as String;
  }

  Future<void> clearZapretLogs() async {
    await _dio.delete<Object?>(
      '$baseUrl/zapret/logs',
      options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 3)),
    );
  }

  /// Drop the persistent journal the journal tabs read. The Helper owns the
  /// directory, so nothing here names a path.
  ///
  /// Returns `false` when this Helper simply has no journal to drop: a
  /// non-service host answers `unsupportedPlatform` and an unreadable service
  /// directory answers `journalUnavailable`. Both are expected outcomes the
  /// caller reports, not transport failures, so they are not thrown.
  Future<bool> clearZapretArchive() async {
    try {
      await _dio.delete<Object?>(
        '$baseUrl/zapret/logs/archive',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 15)),
      );
      return true;
    } on DioException catch (error) {
      final failure = _mapDioException(error, operation: 'clear journal');
      if (failure.code == 'unsupportedPlatform' || failure.code == 'journalUnavailable') {
        return false;
      }
      throw failure;
    }
  }

  /// Reads the Helper-owned Zapret process, regardless of which engine the
  /// selected profile uses. The Helper keeps it in a kill-on-close Job Object.
  Future<HelperZapretStatus> zapretStatus() async {
    try {
      final response = await _dio.get<Object?>(
        '$baseUrl/zapret',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 3)),
      );
      return _parseZapretResponse(response, operation: 'Zapret status');
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'status');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Не удалось получить состояние Zapret через Helper',
        details: error.toString(),
      );
    }
  }

  /// Runs the Helper's one-click network doctor: conflict scan, orphaned
  /// engine cleanup, WinDivert driver diagnose/repair, DNS and ARP cache
  /// purge, TCP timestamps and outbound connectivity. The repair steps are
  /// skipped for the driver while the engine runs, so the call is safe
  /// against a live bypass.
  Future<HelperZapretDoctorReport> zapretDoctor() async {
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/zapret/doctor',
        options: _options(
          ResponseType.json,
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      if (response.statusCode != HttpStatus.ok) {
        throw const HelperException(
          code: 'invalidResponse',
          message: 'Helper did not return a doctor report',
        );
      }
      return HelperZapretDoctorReport.fromJson(response.data);
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'doctor');
    }
  }

  // Shared across HelperClient instances within this desktop process.
  static int _zapretCommand = 0;

  Map<String, String> _zapretHeaders() => {
    'x-zapret-owner-pid': pid.toString(),
    'x-zapret-command': (++_zapretCommand).toString(),
  };

  Future<void> setZapretWatchdog(bool enabled) async {
    try {
      final response = await _dio.put<Object?>('$baseUrl/zapret/watchdog',
        data: {'enabled': enabled}, options: _options(ResponseType.json,
          receiveTimeout: const Duration(seconds: 5)).copyWith(headers: _zapretHeaders()));
      // The Helper endpoint returns the exact acknowledged boolean.
      if (response.statusCode != HttpStatus.ok ||
          response.data is! bool || response.data != enabled) {
        throw const HelperException(code: 'invalidResponse',
          message: 'Helper did not confirm the requested Zapret watchdog state');
      }
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: 'watchdog');
    }
  }

  Future<HelperZapretStatus> startZapret({required String strategyId, required String mode, bool debug = false, bool quicToTcp = false, bool autoHostlist = false, bool? watchdog, Map<String, List<String>>? infrastructure, String? reason}) =>
      _zapretAction('start', operation: 'start', strategyId: strategyId, mode: mode, debug: debug, quicToTcp: quicToTcp, autoHostlist: autoHostlist, watchdog: watchdog, infrastructure: infrastructure, reason: reason);

  Future<HelperZapretStatus> stopZapret() =>
      _zapretAction('stop', operation: 'stop');

  Future<HelperZapretStatus> restartZapret({required String strategyId, required String mode, bool debug = false, bool quicToTcp = false, bool autoHostlist = false, bool? watchdog, Map<String, List<String>>? infrastructure, String? reason}) =>
      _zapretAction('restart', operation: 'restart', strategyId: strategyId, mode: mode, debug: debug, quicToTcp: quicToTcp, autoHostlist: autoHostlist, watchdog: watchdog, infrastructure: infrastructure, reason: reason);

  Future<HelperZapretStatus> _zapretAction(
    String route, {
    required String operation,
    String? strategyId,
    String? mode,
    bool debug = false,
    bool quicToTcp = false,
    bool autoHostlist = false,
    bool? watchdog,
    Map<String, List<String>>? infrastructure,
    String? reason,
  }) async {
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/zapret/$route',
        data: strategyId == null
            ? null
            : {'strategyId': strategyId, 'mode': mode ?? 'fullBypass', if (debug) 'debug': true, if (quicToTcp) 'quicToTcp': true, if (autoHostlist) 'autoHostlist': true, 'watchdog': ?watchdog, 'infrastructure': ?infrastructure, 'reason': ?reason},
        options: _options(
          ResponseType.json,
          receiveTimeout: operation == 'stop'
              ? stopTimeout
              : const Duration(seconds: 20),
        ).copyWith(headers: _zapretHeaders()),
      );
      return _parseZapretResponse(response, operation: 'Zapret $operation');
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapZapretDioException(error, operation: operation);
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Не удалось выполнить операцию Zapret через Helper',
        details: error.toString(),
      );
    }
  }

  HelperZapretStatus _parseZapretResponse(
    Response<Object?> response, {
    required String operation,
  }) {
    final data = _responseMap(response, operation: operation);
    final running = data['running'];
    final pid = data['pid'];
    final uptime = data['uptimeMs'] ?? 0;
    final cleaned = data['cleanedProcesses'] ?? 0;
    final strategyId = data['strategyId'];
    final engine = data['engine'];
    final mode = data['mode'];
    final filters = data['winDivertFilters'] ?? const [];
    final lists = data['processingLists'] ?? const [];
    if (running is! bool ||
        (pid != null && (pid is! int || pid <= 0)) ||
        uptime is! int || uptime < 0 ||
        cleaned is! int ||
        cleaned < 0 ||
        (strategyId != null && (strategyId is! String || strategyId.isEmpty)) ||
        (engine != null && engine != 'winws' && engine != 'winws2') ||
        (mode != null &&
            mode != 'strictSplit' &&
            mode != 'fullBypass' &&
            mode != 'game') ||
        filters is! List || filters.any((item) => item is! String) ||
        lists is! List || lists.any((item) => item is! String) ||
        (running && (pid == null || strategyId == null || engine == null)) ||
        (!running && (pid != null || strategyId != null || engine != null))) {
      throw HelperException(
        code: 'invalidResponse',
        message: 'Helper вернул некорректное состояние Zapret',
        details: data,
      );
    }
    return HelperZapretStatus(
      running: running,
      uptimeMs: uptime,
      pid: pid as int?,
      strategyId: strategyId as String?,
      engine: engine as String?,
      mode: mode as String?,
      winDivertFilters: filters.cast<String>().toList(growable: false),
      processingLists: lists.cast<String>().toList(growable: false),
      cleanedProcesses: cleaned,
    );
  }

  /// The Helper's boot autostart state: the stored mode, whether the small
  /// per-session export is stored, and whether the service holds a boot Core.
  Future<HelperBootState> bootState() async {
    try {
      final response = await _dio.get<Object?>(
        '$baseUrl/boot/state',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 3)),
      );
      return _parseBootState(response, operation: 'boot state');
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapBootDioException(error, operation: 'state');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Не удалось получить состояние автозапуска VPN через Helper',
        details: error.toString(),
      );
    }
  }

  /// Stores the boot autostart mode. The service acts on it at its own start:
  /// only [BootVpnMode.boot] raises a Core before any login.
  Future<HelperBootState> setBootMode(BootVpnMode mode) async {
    try {
      final response = await _dio.put<Object?>(
        '$baseUrl/boot/mode',
        data: {'mode': mode.name},
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 3)),
      );
      return _parseBootState(response, operation: 'boot mode');
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapBootDioException(error, operation: 'mode');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Не удалось сохранить режим автозапуска VPN через Helper',
        details: error.toString(),
      );
    }
  }

  /// Stores the small per-session values the boot Core is replayed with. The
  /// configuration itself is not sent: the service reads the merged
  /// `config.yaml` the app's Core already wrote, so this stays small and the
  /// boot Core always gets the exact configuration of the last apply.
  Future<HelperBootState> exportBootConfig({
    required int version,
    required String homeDir,
    required Map<String, String> selectedMap,
    required String testUrl,
    required bool skipCertVerify,
  }) async {
    try {
      final response = await _dio.put<Object?>(
        '$baseUrl/boot/export',
        data: {
          'version': version,
          'homeDir': homeDir,
          'selectedMap': selectedMap,
          'testUrl': testUrl,
          'skipCertVerify': skipCertVerify,
        },
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 8)),
      );
      return _parseBootState(response, operation: 'boot export');
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapBootDioException(error, operation: 'export');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Не удалось сохранить конфигурацию для автозапуска VPN через Helper',
        details: error.toString(),
      );
    }
  }

  /// Stops the boot Core so the GUI can start its own. Returns whether one was
  /// running; releasing nothing is a success, not an error.
  Future<bool> releaseBootCore() async {
    try {
      final response = await _dio.post<Object?>(
        '$baseUrl/boot/release/core',
        options: _options(ResponseType.json, receiveTimeout: const Duration(seconds: 12)),
      );
      if (response.statusCode != HttpStatus.ok) {
        throw const HelperException(
          code: 'invalidResponse',
          message: 'Helper не подтвердил освобождение boot-ядра',
        );
      }
      final data = _mapFrom(response.data);
      final released = data?['released'];
      if (released is! bool) {
        throw HelperException(
          code: 'invalidResponse',
          message: 'Helper вернул некорректный ответ освобождения boot-ядра',
          details: response.data,
        );
      }
      return released;
    } on HelperException {
      rethrow;
    } on DioException catch (error) {
      throw _mapBootDioException(error, operation: 'release');
    } catch (error) {
      throw HelperException(
        code: 'transportError',
        message: 'Не удалось освободить boot-ядро через Helper',
        details: error.toString(),
      );
    }
  }

  HelperBootState _parseBootState(
    Response<Object?> response, {
    required String operation,
  }) {
    final data = _responseMap(response, operation: operation);
    try {
      return HelperBootState.fromJson(data);
    } on FormatException catch (error) {
      throw HelperException(
        code: 'invalidResponse',
        message: 'Helper вернул некорректное состояние автозапуска VPN',
        details: error.message,
      );
    }
  }

  // A Helper older than the boot protocol has no /boot routes at all; the
  // 404 then means "update the service", not "something is broken".
  HelperException _mapBootDioException(
    DioException error, {
    required String operation,
  }) {
    if (error.response?.statusCode == HttpStatus.notFound) {
      return const HelperException(
        code: 'bootUnsupported',
        message:
            'Служба Helper не поддерживает автозапуск VPN. '
            'Перезапусти или обнови FlClashZ, чтобы обновить службу.',
      );
    }
    return _mapDioException(error, operation: 'boot $operation');
  }

  HelperException _mapZapretDioException(
    DioException error, {
    required String operation,
  }) {
    if (error.response?.statusCode == HttpStatus.notFound) {
      return const HelperException(
        code: 'zapretUnsupported',
        message: 'Служба Helper не поддерживает Zapret2. Перезапусти или обнови FlClashZ, чтобы обновить службу.',
      );
    }
    return _mapDioException(error, operation: 'Zapret $operation');
  }

  HelperStopResponse _parseStopResponse(
    Response<Object?> response,
    String sessionId,
  ) {
    final data = _responseMap(response, operation: 'stop');
    final returnedSession = data['sessionId'];
    final stopped = data['stopped'];
    final reason = data['reason'];
    if (returnedSession != sessionId ||
        stopped is! bool ||
        (stopped && reason != null) ||
        (!stopped && reason != 'notRunning')) {
      throw const HelperException(
        code: 'invalidResponse',
        message: 'Helper returned an invalid stop response',
      );
    }
    return HelperStopResponse(stopped: stopped);
  }

  Map<String, Object?> _responseMap(
    Response<Object?> response, {
    required String operation,
  }) {
    if (response.statusCode != HttpStatus.ok) {
      throw HelperException(
        code: 'unexpectedStatus',
        message: 'Helper $operation returned HTTP ${response.statusCode}',
        details: response.data,
      );
    }
    final data = _mapFrom(response.data);
    if (data == null) {
      throw HelperException(
        code: 'invalidResponse',
        message: 'Helper returned an invalid $operation response',
        details: response.data,
      );
    }
    return data;
  }

  HelperException _mapDioException(
    DioException error, {
    required String operation,
  }) {
    final data = _mapFrom(error.response?.data);
    final code = data?['code'];
    final message = data?['message'];
    if (code is String && message is String) {
      return HelperException(
        code: code,
        message: message,
        details: data?['details'],
      );
    }
    return HelperException(
      code: 'transportError',
      message: 'Helper $operation request failed',
      details: error.toString(),
    );
  }

  Map<String, Object?>? _mapFrom(Object? data) {
    if (data is String) {
      try {
        data = jsonDecode(data);
      } on FormatException {
        return null;
      }
    }
    if (data is! Map) {
      return null;
    }
    return Map<String, Object?>.from(data);
  }

  void _validateSessionId(String sessionId) {
    if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(sessionId)) {
      throw const HelperException(
        code: 'invalidSessionId',
        message: 'Core session ID must be 128-bit lowercase hexadecimal',
      );
    }
  }

  Options _options(
    ResponseType responseType, {
    bool acceptAnyStatus = false,
    Duration receiveTimeout = const Duration(seconds: 2),
  }) {
    return Options(
      responseType: responseType,
      connectTimeout: const Duration(milliseconds: 300),
      sendTimeout: receiveTimeout,
      receiveTimeout: receiveTimeout,
      // The service is strictly local; a redirect is not a Helper reply.
      followRedirects: false,
      // The Helper reports readiness via non-2xx (400, 409, ...), so only
      // transport errors should surface as DioExceptions.
      validateStatus: acceptAnyStatus ? (_) => true : null,
    );
  }
}

final class HelperLauncher implements CoreProcessLauncher {
  final HelperClient client;
  final ProcessLivenessProbe livenessProbe;

  const HelperLauncher(this.client, {this.livenessProbe = isProcessAlive});

  @override
  Future<CoreProcessLease> start({
    required String sessionId,
    required String address,
  }) async {
    try {
      final response = await client.start(
        address: address,
        sessionId: sessionId,
      );
      return HelperCoreLease(
        sessionId: response.sessionId,
        pid: response.pid,
        client: client,
        livenessProbe: livenessProbe,
      );
    } catch (error, stackTrace) {
      try {
        await client.stop(sessionId);
      } catch (releaseError) {
        commonPrint.log(
          'Failed to release Helper session $sessionId after a start failure: '
          '${compactError(releaseError)}',
          logLevel: LogLevel.warning,
        );
      }
      Error.throwWithStackTrace(error, stackTrace);
    }
  }
}

// The Helper reports these codes before it spawns a Core, and /start releases
// the previously managed Core first, so no Helper-managed Core is left behind
// and a direct launch is safe to retry.
const _preSpawnHelperErrors = {'coreVerificationFailed', 'processLaunchFailed'};

final class FallbackCoreLauncher implements CoreProcessLauncher {
  final CoreProcessLauncher primary;
  final CoreProcessLauncher fallback;

  const FallbackCoreLauncher({required this.primary, required this.fallback});

  @override
  Future<CoreProcessLease> start({
    required String sessionId,
    required String address,
  }) async {
    try {
      return await primary.start(sessionId: sessionId, address: address);
    } on HelperException catch (error) {
      if (!_preSpawnHelperErrors.contains(error.code)) rethrow;
      commonPrint.log(
        'Helper could not start the Core ($error); '
        'falling back to direct Core',
        logLevel: LogLevel.warning,
      );
      return fallback.start(sessionId: sessionId, address: address);
    }
  }
}

typedef HelperReadinessProbe = Future<HelperReadiness> Function();

final class HelperLauncherResolver implements DesktopCoreLauncherResolver {
  final bool hasHelper;
  final CoreProcessLauncher directLauncher;
  final CoreProcessLauncher helperLauncher;
  final HelperReadinessProbe helperReady;
  final bool requireHelper;

  const HelperLauncherResolver({
    required this.hasHelper,
    required this.directLauncher,
    required this.helperLauncher,
    required this.helperReady,
    this.requireHelper = false,
  });

  @override
  Future<CoreProcessLauncher> resolve() async {
    if (!hasHelper) {
      if (requireHelper) {
        throw const HelperException(
          code: 'helperUnavailable',
          message: 'Windows Helper is required',
        );
      }
      return directLauncher;
    }
    final readiness = await helperReady();
    if (requireHelper) {
      if (readiness != HelperReadiness.ready) {
        throw HelperException(
          code: 'helperUnavailable',
          message: 'Windows Helper verification failed: ${readiness.name}',
        );
      }
      // Do not bypass Helper if it fails to spawn the Core.
      return helperLauncher;
    }
    if (readiness == HelperReadiness.ready) {
      return FallbackCoreLauncher(
        primary: helperLauncher,
        fallback: directLauncher,
      );
    }
    return directLauncher;
  }
}

const _unreachableHelperCodes = {'transportError', 'helperUnavailable'};

final class HelperCoreLease implements CoreProcessLease {
  @override
  final String sessionId;

  @override
  final int pid;

  final HelperClient _client;
  final ProcessLivenessProbe _livenessProbe;
  Future<CoreProcessStopResult>? _stopOperation;

  HelperCoreLease({
    required this.sessionId,
    required this.pid,
    required HelperClient client,
    ProcessLivenessProbe livenessProbe = isProcessAlive,
  }) : _client = client,
       _livenessProbe = livenessProbe;

  @override
  CoreProcessOwner get owner => CoreProcessOwner.helper;

  @override
  String? get crashHeadline => null;

  @override
  Future<CoreProcessStopResult> stop(Duration timeout) {
    final stopOperation = _stopOperation;
    if (stopOperation != null) {
      return stopOperation;
    }
    final nextOperation = _stop().onError((
      Object error,
      StackTrace stackTrace,
    ) {
      _stopOperation = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
    _stopOperation = nextOperation;
    return nextOperation;
  }

  // A dead Helper takes its Core with it; the OS is then the only witness.
  Future<CoreProcessStopResult> _stop() async {
    final HelperStopResponse response;
    try {
      response = await _client.stop(sessionId);
    } on HelperException catch (error) {
      if (!_unreachableHelperCodes.contains(error.code) ||
          await _livenessProbe(pid)) {
        rethrow;
      }
      commonPrint.log(
        'Helper is unreachable and Core $pid has already exited; '
        'session $sessionId is released',
        logLevel: LogLevel.warning,
      );
      return const CoreProcessStopResult(stopped: false, exitConfirmed: true);
    }
    return CoreProcessStopResult(
      stopped: response.stopped,
      exitConfirmed: true,
    );
  }
}

final helperClient = HelperClient(
  selectedRelease: Platform.isWindows && !safeModeBuild
      ? coreReleaseSelection.selectedForLaunch : null,
  rejectCommittedRelease: Platform.isWindows && !safeModeBuild
      ? coreReleaseSelection.rejectCommitted : null,
);
