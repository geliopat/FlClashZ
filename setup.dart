import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

const _distDir = 'dist';

const _allTargets = <String, String>{
  'windows': 'exe,zip',
};

Future<void> main(List<String> args) async {
  final parser = createSetupArgParser();

  if (args.contains('--help') || args.contains('-h')) {
    _showHelp(parser);
    exit(0);
  }

  final results = parser.parse(args);
  final rest = results.rest;

  if (!Platform.isWindows) {
    stderr.writeln(
      'FlClashZ packages for Windows only; this host is '
      '${Platform.operatingSystem}.',
    );
    exit(1);
  }

  final platform = rest.isNotEmpty ? rest.first : 'windows';
  if (platform != 'windows') {
    stderr.writeln(
      'Cannot build "$platform": the app packages for Windows only.',
    );
    _showHelp(parser);
    exit(1);
  }

  final env = defaultPackageEnvironment(
    explicit: results.wasParsed('env') ? results['env'] as String : null,
  );
  final rootDir = Directory.current.path;
  final skipped = packagesNotBuildingAssets(
    File(p.join(rootDir, 'pubspec.yaml')).readAsStringSync(),
  );
  if (skipped.isNotEmpty) {
    stderr.writeln(
      'pubspec.yaml sets hooks.user_defines.<package>.build_assets: false '
      'for ${skipped.join(', ')}; a package built this way would ship '
      'whatever is left in libclash/ and no Rust library. '
      'Restore "build_assets: true".',
    );
    exit(1);
  }
  final arch = results['arch'] as String? ?? _detectArch();
  final targets = createPackageTargets(platform, results['targets']);
  final verbose = results['verbose'] as bool;

  final exitCode = await _package(
    platform,
    env,
    targets,
    rootDir,
    arch,
    verbose: verbose,
  );
  exit(exitCode);
}

String defaultPackageEnvironment({String? explicit}) => explicit ?? 'stable';

ArgParser createSetupArgParser() {
  return ArgParser()
    ..addOption(
      'env',
      defaultsTo: 'pre',
      allowed: ['dev', 'pre', 'stable'],
      help: 'Application environment (default: stable)',
    )
    ..addOption(
      'targets',
      valueHelp: 'exe,zip',
      help: 'Package targets (default: exe,zip)',
    )
    ..addOption(
      'arch',
      valueHelp: 'amd64,arm64',
      allowed: ['amd64', 'arm64'],
      help: 'Target architecture (default: the host)',
    )
    ..addFlag(
      'verbose',
      abbr: 'v',
      negatable: false,
      help: 'Enable verbose Flutter build output',
    );
}

/// The flutter_distributor-style build arguments, without their dashes.
List<String> createFlutterBuildArgs({required bool verbose}) {
  return [
    if (verbose) 'verbose',
    'dart-define-from-file=env.json',
  ];
}

Map<String, String> createBuildEnvironment(String env) {
  return {'APP_ENV': env};
}

/// The versions a build carries into the app: the release tag it was made
/// from, with its `-pre.N`, and the mihomo release its core was linked with.
List<String> createBuildDefines({
  required String appVersion,
  required String coreVersion,
  String updatePublicKey = '',
  String coreUpdatePublicKey = '',
}) => [
  '--dart-define=APP_VERSION=$appVersion',
  if (coreVersion.isNotEmpty) '--dart-define=CORE_VERSION=$coreVersion',
  if (updatePublicKey.isNotEmpty)
    '--dart-define=FLCLASHZ_UPDATE_PUBLIC_KEY=$updatePublicKey',
  if (coreUpdatePublicKey.isNotEmpty)
    '--dart-define=FLCLASHZ_CORE_UPDATE_PUBLIC_KEY=$coreUpdatePublicKey',
];

/// The tag CI builds from when it is a release tag, else the pubspec version.
String appVersionOf({
  required String pubspecVersion,
  Map<String, String> environment = const {},
}) {
  final ref = environment['GITHUB_REF_NAME'] ?? '';
  if (RegExp(r'^v\d').hasMatch(ref)) {
    return ref.substring(1);
  }
  return pubspecVersion;
}

/// Packages whose build hook `pubspec.yaml` turns into a no-op.
List<String> packagesNotBuildingAssets(String pubspec) {
  final document = loadYaml(pubspec);
  if (document is! Map) return const [];
  final defines = (document['hooks'] as Map?)?['user_defines'];
  if (defines is! Map) return const [];
  return [
    for (final MapEntry(:key, :value) in defines.entries)
      if (value is Map && value['build_assets'] == false) key.toString(),
  ]..sort();
}

String createPackageTargets(String platform, String? customTargets) {
  return customTargets ?? _allTargets[platform]!;
}

/// What the Windows build carries into its executable, installer and data
/// folder: the stable and pre channels keep their own names and data.
class DesktopIdentity {
  const DesktopIdentity({
    required this.pre,
    required this.executable,
    required this.windowsDataDir,
  });

  final bool pre;
  final String executable;
  final String windowsDataDir;
}

const stableDesktop = DesktopIdentity(
  pre: false,
  executable: 'FlClashZ',
  windowsDataDir: r'sweetyyoba.com\clashz',
);

const preDesktop = DesktopIdentity(
  pre: true,
  executable: 'FlClashZPre',
  windowsDataDir: r'sweetyyoba.com\clashz.pre',
);

const windowsHelperName = 'FlClashZHelperService';

const _preWindowsAppId = '87F299A5-9634-45C1-915B-24E3A90B56A2';

DesktopIdentity desktopIdentityOf(String env) =>
    env == 'pre' ? preDesktop : stableDesktop;

Map<String, String> desktopBuildEnvironment(String env) => {
  'FLCLASHX_CHANNEL': env,
};

/// Without the channel reaching CMake a pre-release would share stable data.
void requireChannelMarker(String binary, List<int> marker) {
  final bytes = File(binary).readAsBytesSync();
  for (var i = 0; i + marker.length <= bytes.length; i++) {
    var found = true;
    for (var j = 0; j < marker.length; j++) {
      if (bytes[i + j] != marker[j]) {
        found = false;
        break;
      }
    }
    if (found) return;
  }
  throw ProcessException(binary, const [], 'built without its channel', 1);
}

List<int> utf16le(String value) => [
  for (final unit in value.codeUnits) ...[unit & 0xff, unit >> 8],
];

/// `FlClashZ-windows-<arch>` plus the format's extension; the release
/// templates and the package feeds link these names.
String artifactName(String platform, String arch, String extension) =>
    'FlClashZ-$platform-$arch$extension';

void _showHelp(ArgParser parser) {
  stderr.writeln('Usage: dart setup.dart [windows] [options]');
  stderr.writeln();
  stderr.writeln('Default package targets:');
  _allTargets.forEach((p, t) => stderr.writeln('  $p: $t'));
  stderr.writeln();
  stderr.writeln(parser.usage);
}

class _Build {
  _Build({
    required this.rootDir,
    required this.platform,
    required this.arch,
    required this.verbose,
  });

  final String rootDir;
  final String platform;
  final String arch;
  final bool verbose;

  late final String version = _readPubspecVersion();
  late final String appVersion = appVersionOf(
    pubspecVersion: version,
    environment: Platform.environment,
  );
  late final String coreVersion = _readCoreVersion();
  late final String distPath = p.join(rootDir, _distDir);

  String _readPubspecVersion() {
    final pubspec = loadYaml(
      File(p.join(rootDir, 'pubspec.yaml')).readAsStringSync(),
    );
    final version = (pubspec as Map)['version'] as String;
    return version.split('+').first;
  }

  String _readCoreVersion() {
    final config = loadYaml(
      File(p.join(rootDir, 'build_config.yaml')).readAsStringSync(),
    );
    return ((config as Map?)?['core_version'] as String?) ?? '';
  }

  Map<dynamic, dynamic> packagingConfig(String format) {
    final file = File(
      p.join(rootDir, platform, 'packaging', format, 'make_config.yaml'),
    );
    return (loadYaml(file.readAsStringSync()) as Map?) ?? {};
  }

  List<String> flutterBuildArgs() => [
    for (final arg in createFlutterBuildArgs(verbose: verbose)) '--$arg',
    ...createBuildDefines(
      appVersion: appVersion,
      coreVersion: coreVersion,
      updatePublicKey: Platform.environment['FLCLASHZ_UPDATE_PUBLIC_KEY'] ?? '',
      coreUpdatePublicKey: Platform.environment['FLCLASHZ_UPDATE_PUBLIC_KEY'] ?? '',
    ),
  ];

  Future<int> run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
  }) async {
    stdout.writeln('exec: $executable ${arguments.join(' ')}');
    final process = await Process.start(
      executable,
      arguments,
      workingDirectory: workingDirectory ?? rootDir,
      environment: environment,
      includeParentEnvironment: true,
      runInShell: true,
    );
    process.stdout.listen((data) {
      stdout.write(utf8.decode(data, allowMalformed: true));
    });
    process.stderr.listen((data) {
      stderr.write(utf8.decode(data, allowMalformed: true));
    });
    return process.exitCode;
  }

  Future<void> mustRun(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
  }) async {
    final code = await run(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
    );
    if (code != 0) {
      throw ProcessException(executable, arguments, 'exit code $code', code);
    }
  }

  String dist(String name) {
    Directory(distPath).createSync(recursive: true);
    return p.join(distPath, name);
  }

  void copy(String from, String to) {
    File(to).parent.createSync(recursive: true);
    File(from).copySync(to);
    stdout.writeln('created: $to');
  }

  Future<void> copyTree(String from, String to) async {
    Directory(to).createSync(recursive: true);
    await mustRun('xcopy', [from, to, '/E', '/I', '/Y', '/Q']);
  }
}

Future<int> _package(
  String platform,
  String env,
  String targets,
  String rootDir,
  String arch, {
  required bool verbose,
}) async {
  final file = File(p.join(rootDir, 'env.json'));
  await file.writeAsString(jsonEncode(createBuildEnvironment(env)));

  final build = _Build(
    rootDir: rootDir,
    platform: platform,
    arch: arch,
    verbose: verbose,
  );
  final wanted = targets.split(',').map((t) => t.trim()).toSet();
  try {
    await _packageWindows(build, wanted, env: env);
  } on ProcessException catch (error) {
    stderr.writeln('${error.executable} failed: ${error.message}');
    return error.errorCode == 0 ? 1 : error.errorCode;
  }
  return 0;
}

Future<void> _packageWindows(
  _Build build,
  Set<String> targets, {
  required String env,
}) async {
  final legacy = desktopIdentityOf(env);
  final identity = DesktopIdentity(
    pre: legacy.pre,
    executable: legacy.pre ? 'FlClashZPre' : 'FlClashZ',
    windowsDataDir: legacy.windowsDataDir,
  );
  await build.mustRun('flutter', [
    'build',
    'windows',
    '--release',
    ...build.flutterBuildArgs(),
  ], environment: desktopBuildEnvironment(env));
  final winArch = build.arch == 'arm64' ? 'arm64' : 'x64';
  final built = p.join(
    build.rootDir,
    'build',
    'windows',
    winArch,
    'runner',
    'Release',
  );
  var bundle = built;
  if (identity.pre) {
    requireChannelMarker(p.join(built, 'FlClashZ.exe'), utf16le('clashz.pre'));
    bundle = p.join(build.rootDir, 'build', 'windows', winArch, 'pre_bundle');
    if (Directory(bundle).existsSync()) {
      Directory(bundle).deleteSync(recursive: true);
    }
    await build.copyTree(built, bundle);
    File(p.join(bundle, 'FlClashZ.exe')).renameSync(p.join(bundle, '${identity.executable}.exe'));
  }
  // An incremental Windows build may still contain the old Helper binary.
  // Do not ship two versions in ZIP or EXE packages.
  for (final name in [
    'FlClashXHelperService.exe',
    'FlClashXPreHelperService.exe',
    'FlClashHelperService.exe',
    'FlClashPreHelperService.exe',
    'FlClashZPreHelperService.exe',
  ]) {
    final stale = File(p.join(bundle, name));
    if (stale.existsSync()) stale.deleteSync();
  }
  if (!File(p.join(bundle, '$windowsHelperName.exe')).existsSync()) {
    throw StateError('Missing Windows Helper in the package: $windowsHelperName.exe');
  }
  if (targets.contains('zip')) {
    final zip = build.dist(artifactName('windows', build.arch, '.zip'));
    if (File(zip).existsSync()) File(zip).deleteSync();
    await build.mustRun('powershell', [
      '-NoProfile',
      '-Command',
      'Compress-Archive -Path "$bundle\\*" -DestinationPath "$zip" -Force',
    ]);
    stdout.writeln('created: $zip');
  }
  if (targets.contains('exe')) {
    final config = build.packagingConfig('exe');
    final script = renderInnoSetup(
      File(
        p.join(build.rootDir, 'windows', 'packaging', 'exe', 'inno_setup.iss'),
      ).readAsStringSync(),
      config: config,
      version: build.version,
      arch: build.arch,
      sourceDir: bundle,
      outputDir: build.distPath,
      outputBaseName: artifactName('windows', build.arch, '-setup'),
      rootDir: build.rootDir,
      identity: identity,
    );
    final scriptFile = File(p.join(build.rootDir, 'build', 'setup.iss'));
    scriptFile.parent.createSync(recursive: true);
    scriptFile.writeAsStringSync(script);
    await build.mustRun(_innoSetupCompiler(), [scriptFile.path]);
    stdout.writeln(
      'created: ${build.dist(artifactName('windows', build.arch, '-setup.exe'))}',
    );
  }
}

String _innoSetupCompiler() {
  const installed = r'C:\Program Files (x86)\Inno Setup 6\ISCC.exe';
  return File(installed).existsSync() ? installed : 'ISCC';
}

const _innoLanguages = {
  'en': 'Name: "english"; MessagesFile: "compiler:Default.isl"',
  'ru': 'Name: "russian"; MessagesFile: "compiler:Languages\\Russian.isl"',
  // Inno Setup 6 does not ship ChineseSimplified.isl, so the translation is
  // kept next to the template and referenced by its absolute path.
  'zh': 'Name: "chineseSimplified"; MessagesFile: "{{CHINESE_ISL}}"',
  'ja': 'Name: "japanese"; MessagesFile: "compiler:Languages\\Japanese.isl"',
  'ko': 'Name: "korean"; MessagesFile: "compiler:Languages\\Korean.isl"',
  'fr': 'Name: "french"; MessagesFile: "compiler:Languages\\French.isl"',
  'es': 'Name: "spanish"; MessagesFile: "compiler:Languages\\Spanish.isl"',
};

/// Fills the Inno Setup script from `windows/packaging/exe/make_config.yaml`.
String renderInnoSetup(
  String template, {
  required Map<dynamic, dynamic> config,
  required String version,
  required String arch,
  required String sourceDir,
  required String outputDir,
  required String outputBaseName,
  required String rootDir,
  DesktopIdentity identity = stableDesktop,
}) {
  final displayName = identity.pre
      ? 'FlClashZ Pre'
      : (config['display_name'] ?? 'FlClashZ') as String;
  final privileges = (config['privileges_required'] ?? 'admin') as String;
  final locales = (config['locales'] as List?) ?? const [];
  final chineseIsl = p.join(
    rootDir,
    'windows',
    'packaging',
    'exe',
    'ChineseSimplified.isl',
  );
  final languages = [
    for (final locale in locales)
      if (locale is Map && _innoLanguages[locale['lang']] != null)
        _innoLanguages[locale['lang']]!.replaceAll(
          '{{CHINESE_ISL}}',
          chineseIsl,
        ),
  ];
  if (languages.isEmpty) languages.add(_innoLanguages['en']!);
  final iconFile = (config['setup_icon_file'] as String?) ?? '';
  final values = {
    'APP_ID': identity.pre ? _preWindowsAppId : config['app_id'] as String,
    'APP_VERSION': version,
    'DISPLAY_NAME': displayName,
    'PUBLISHER_NAME': (config['publisher'] ?? '') as String,
    'PUBLISHER_URL': (config['publisher_url'] ?? '') as String,
    'INSTALL_DIR_NAME': '{autopf}\\$displayName',
    'OUTPUT_DIR': outputDir,
    'OUTPUT_BASE_FILENAME': outputBaseName,
    'SETUP_ICON_FILE': p.isAbsolute(iconFile)
        ? iconFile
        : p.join(rootDir, iconFile),
    'PRIVILEGES_REQUIRED': privileges,
    'ARCH': arch == 'arm64' ? 'arm64' : 'x64compatible',
    'SOURCE_DIR': sourceDir,
    'UPDATE_SCRIPT': p.join(rootDir, 'windows', 'packaging', 'exe', 'prepare_update.ps1'),
    'EXECUTABLE_NAME': identity.pre
        ? 'FlClashZPre.exe'
        : (config['executable_name'] ?? 'FlClashZ.exe') as String,
    'HELPER_SERVICE': windowsHelperName,
    'USER_DATA_DIR': identity.windowsDataDir,
    'LANGUAGES': languages.join('\n'),
    'RUN_FLAGS': privileges == 'admin' ? 'runascurrentuser' : '',
  };
  var rendered = template;
  values.forEach((key, value) {
    rendered = rendered.replaceAll('{{$key}}', value);
  });
  return rendered;
}

String _detectArch() {
  final pa = Platform.environment['PROCESSOR_ARCHITECTURE'] ?? 'AMD64';
  return pa.toUpperCase() == 'ARM64' ? 'arm64' : 'amd64';
}