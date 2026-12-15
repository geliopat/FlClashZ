import 'dart:io';

import 'package:fl_clash/common/desktop_channel.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../setup.dart' as setup;

void main() {
  group('setup.dart', () {
    test('Windows Helper build, runtime and installer names agree', () {
      const name = 'FlClashZHelperService';
      expect(setup.windowsHelperName, name);
      expect(File('build_config.yaml').readAsStringSync(),
          contains('windows_helper_name: $name'));
      expect(File('windows/CMakeLists.txt').readAsStringSync(),
          contains('$name.exe'));
      expect(File('windows/CMakeLists.txt').readAsStringSync(),
          isNot(contains('FlClashXHelperService.exe')));
      final rust = File('services/helper/src/service/identity.rs').readAsStringSync();
      expect(rust, contains('const WINDOWS_HELPER: &str = "$name";'));
    });

    test('the Windows app always names the one Helper service', () {
      expect(appHelperServiceName, 'FlClashZHelperService');
    });

    test('parses -v as verbose mode', () {
      final results = setup.createSetupArgParser().parse(['windows', '-v']);

      expect(results['verbose'], isTrue);
      expect(results.rest, ['windows']);
    });

    test('Windows packaging defaults to the stable release', () {
      expect(setup.defaultPackageEnvironment(), 'stable');
      expect(setup.defaultPackageEnvironment(explicit: 'pre'), 'pre');
      final state = File('lib/state.dart').readAsStringSync();
      expect(state, contains('defaultTargetPlatform == TargetPlatform.windows'));
      final manager = File('lib/manager/app_manager.dart').readAsStringSync();
      expect(manager, contains('system.isWindows || !globalState.isPre'));
      expect(manager, contains("return 'SAFE MODE';"));
    });

    test('accepts dev application environment', () {
      final results = setup.createSetupArgParser().parse([
        'windows',
        '--env',
        'dev',
      ]);

      expect(results['env'], 'dev');
    });

    test('Flutter build environment does not depend on Core SHA256', () {
      expect(setup.createBuildEnvironment('dev'), {'APP_ENV': 'dev'});
    });

    test('omits verbose from flutter build args by default', () {
      final args = setup.createFlutterBuildArgs(verbose: false);

      expect(args, ['dart-define-from-file=env.json']);
    });

    test('adds verbose to flutter build args with -v', () {
      final args = setup.createFlutterBuildArgs(verbose: true);

      expect(args, ['verbose', 'dart-define-from-file=env.json']);
    });

    test('refuses to package while a native build hook is skipped', () {
      const pubspec = '''
hooks:
  user_defines:
    setup:
      build_assets: false
    rust_api:
      build_assets: true
''';

      expect(setup.packagesNotBuildingAssets(pubspec), ['setup']);
      expect(setup.packagesNotBuildingAssets('name: x\n'), isEmpty);
    });

    test('packages the Windows formats by default', () {
      expect(setup.createPackageTargets('windows', null), 'exe,zip');
      expect(setup.createPackageTargets('windows', 'zip'), 'zip');
    });

    test('names artifacts by platform and architecture', () {
      expect(
        setup.artifactName('windows', 'amd64', '-setup.exe'),
        'FlClashZ-windows-amd64-setup.exe',
      );
      expect(
        setup.artifactName('windows', 'arm64', '.zip'),
        'FlClashZ-windows-arm64.zip',
      );
    });

    test('a release tag is the app version, else the pubspec one', () {
      expect(
        setup.appVersionOf(
          pubspecVersion: '0.9.1',
          environment: {'GITHUB_REF_NAME': 'v0.9.2-pre.3'},
        ),
        '0.9.2-pre.3',
      );
      expect(
        setup.appVersionOf(
          pubspecVersion: '0.9.1',
          environment: {'GITHUB_REF_NAME': 'dev'},
        ),
        '0.9.1',
      );
      expect(setup.appVersionOf(pubspecVersion: '0.9.1'), '0.9.1');
    });

    test('the build carries both versions as defines', () {
      expect(
        setup.createBuildDefines(appVersion: '0.9.1', coreVersion: 'v1.19.32'),
        [
          '--dart-define=APP_VERSION=0.9.1',
          '--dart-define=CORE_VERSION=v1.19.32',
        ],
      );
      expect(setup.createBuildDefines(appVersion: '0.9.1', coreVersion: ''), [
        '--dart-define=APP_VERSION=0.9.1',
      ]);
    });

    test('release public key is passed into the compiled app', () {
      expect(setup.createBuildDefines(appVersion: '1.0.1', coreVersion: '', updatePublicKey: 'public-key'), contains('--dart-define=FLCLASHZ_UPDATE_PUBLIC_KEY=public-key'));
    });

    test('renders the Inno Setup script from the packaging config', () {
      const template =
          'AppId={{APP_ID}}\nAppVersion={{APP_VERSION}}\n{{LANGUAGES}}\n'
          'Arch={{ARCH}}\nFlags: {{RUN_FLAGS}} nowait';
      final script = setup.renderInnoSetup(
        template,
        config: {
          'app_id': 'ABC',
          'display_name': 'FlClashX',
          'publisher': 'pluralplay',
          'locales': [
            {'lang': 'ru'},
            {'lang': 'en'},
            {'lang': 'zh'},
          ],
          'privileges_required': 'admin',
          'setup_icon_file': r'windows\runner\resources\app_icon.ico',
        },
        version: '0.9.1',
        arch: 'amd64',
        sourceDir: r'C:\build',
        outputDir: r'C:\dist',
        outputBaseName: 'FlClashX-windows-amd64-setup',
        rootDir: r'C:\repo',
      );
      expect(script, contains('AppId=ABC'));
      expect(script, contains('AppVersion=0.9.1'));
      expect(script, contains('Name: "russian"'));
      expect(script, contains('Name: "english"'));
      expect(script, contains('Name: "chineseSimplified"'));
      expect(
        script,
        contains(
          p.join(
            r'C:\repo',
            'windows',
            'packaging',
            'exe',
            'ChineseSimplified.isl',
          ),
        ),
      );
      expect(script, contains('Arch=x64compatible'));
      expect(script, contains('Flags: runascurrentuser nowait'));
      expect(script, isNot(contains('{{')));
    });

    test('the Windows installer offers Chinese after Russian', () {
      final langs = RegExp(r'- lang: (\w+)')
          .allMatches(
            File('windows/packaging/exe/make_config.yaml').readAsStringSync(),
          )
          .map((match) => match[1])
          .toList();

      expect(langs.first, 'ru');
      expect(langs, contains('zh'));
      expect(
        File(
          'windows/packaging/exe/ChineseSimplified.isl',
        ).readAsBytesSync().take(3),
        [0xEF, 0xBB, 0xBF],
      );
    });

    test('every installer language has every custom message', () {
      final script = File(
        'windows/packaging/exe/inno_setup.iss',
      ).readAsStringSync();
      Set<String> namesOf(String language) => RegExp(
        '^$language\\.(\\w+)=',
        multiLine: true,
      ).allMatches(script).map((match) => match[1]!).toSet();

      final english = namesOf('english');
      expect(english, isNotEmpty);
      expect(namesOf('russian'), english);
      expect(namesOf('chineseSimplified'), english);
    });

    test('installer never adopts or retires an upstream client', () {
      final script = File('windows/packaging/exe/inno_setup.iss').readAsStringSync();
      expect(script, isNot(contains('RetireLegacyInstall')));
      expect(script, isNot(contains('RetireLegacyHelpers')));
      expect(script, isNot(contains('LegacyUninstallKey')));
      // `[InstallDelete]` earns its place here only to retire the engine
      // images a pre-Flowseal-2 install left behind (`059d747f`,
      // "feat(zapret): package Flowseal 2 as the only DPI engine", 2026-12-02,
      // an ancestor of the `8533e34d` baseline). The guarantee this test owes
      // is that no upstream client, its service or anything outside the zapret
      // folder is deleted on install, so the section is read and every path it
      // names has to sit under `{app}\zapret\`.
      final installDelete = script.indexOf('[InstallDelete]');
      final section = installDelete == -1
          ? ''
          : script
                .substring(installDelete + '[InstallDelete]'.length)
                .split(RegExp(r'^\[', multiLine: true))
                .first;
      final deleted = RegExp(
        r'^Type:\s*files;\s*Name:\s*"([^"]+)"',
        multiLine: true,
      ).allMatches(section).map((match) => match.group(1)!).toList();
      expect(deleted, contains(r'{app}\zapret\winws.exe'));
      expect(deleted, contains(r'{app}\zapret\winws2-split.exe'));
      expect(deleted, everyElement(startsWith(r'{app}\zapret\')));
      expect(script, isNot(contains('uninsneveruninstall')));
      expect(script, isNot(contains('ClearStaleProxy')));
      expect(script, contains("FileExists(ExpandConstant('{app}\\FlClashX.exe'))"));
      expect(script, contains('RemoveOwnedAutostart'));
      expect(script, contains("RemoveOwnedProtocol(HKEY_CURRENT_USER, 'flclashz')"));
      expect(script, contains("RemoveOwnedProtocol(HKEY_LOCAL_MACHINE, 'clashz')"));
      expect(script, contains('Software\\Classes\\flclashz'));
      expect(script, isNot(contains('Software\\Classes\\flclashx')));
      final dart = File('lib/common/system.dart').readAsStringSync();
      expect(dart, contains("retiredHelperServices = ['FlClashZPreHelperService']"));
      final rust = File('services/helper/src/service/identity.rs').readAsStringSync();
      expect(rust, contains('&["FlClashZPreHelperService"]'));
    });

    test('Windows installer has its own stable and pre GUIDs', () {
      final config = File('windows/packaging/exe/make_config.yaml').readAsStringSync();
      expect(config, contains('app_id: A1E719DB-1597-4C0E-AC89-05BBED14D43D'));
      final setupSource = File('setup.dart').readAsStringSync();
      expect(setupSource, contains("_preWindowsAppId = '87F299A5-9634-45C1-915B-24E3A90B56A2'"));
    });

    group('a Windows pre-release', () {
      final template = File(
        'windows/packaging/exe/inno_setup.iss',
      ).readAsStringSync();
      final config = {
        'app_id': 'A1E719DB-1597-4C0E-AC89-05BBED14D43D',
        'display_name': 'FlClashZ',
        'executable_name': 'FlClashZ.exe',
      };

      String render(setup.DesktopIdentity identity) => setup.renderInnoSetup(
        template,
        config: config,
        version: '0.5.1',
        arch: 'amd64',
        sourceDir: r'C:\build',
        outputDir: r'C:\dist',
        outputBaseName: 'FlClashX-windows-amd64-setup',
        rootDir: r'C:\repo',
        identity: identity,
      );

      test('installs under its own id, name, Helper and data', () {
        final pre = render(setup.preDesktop);
        expect(pre, contains('AppId=87F299A5-9634-45C1-915B-24E3A90B56A2'));
        expect(pre, contains(r'DefaultDirName={autopf}\FlClashZ Pre'));
        expect(pre, contains("HelperService = 'FlClashZHelperService';"));
        expect(pre, isNot(contains("HelperService = 'FlClashXPreHelperService';")));
        expect(pre, isNot(contains('AdoptLegacy')));
        expect(pre, contains("KillProcess('FlClashZPre.exe');"));
        expect(pre, contains(r'{userappdata}\sweetyyoba.com\clashz.pre'));
        expect(
          RegExp(r'\{\{([A-Z_]+)\}\}').allMatches(pre).map((m) => m[1]),
          everyElement('NAME'),
        );
      });

      test('uses the fork data path in the stable installer', () {
        final stable = render(setup.stableDesktop);
        expect(stable, contains('AppId=A1E719DB-1597-4C0E-AC89-05BBED14D43D'));
        expect(stable, contains(r'DefaultDirName={autopf}\FlClashZ'));
        expect(stable, contains("HelperService = 'FlClashZHelperService';"));
        expect(stable, isNot(contains('AdoptLegacy')));
        expect(stable, contains("KillProcess('FlClashZ.exe');"));
        expect(stable, contains(r"{userappdata}\sweetyyoba.com\clashz')"));
      });

      test('stops only the Core started from its own install', () {
        expect(template, isNot(contains("KillProcess('FlClashCore.exe')")));
        expect(template, matches(RegExp(r'KillCore;\s+Sleep\(1000\);')));
        expect(template, contains(r'$_.Path.StartsWith('));
      });

      test('refuses a pre build the channel never reached', () {
        final dir = Directory.systemTemp.createTempSync('channel_marker');
        addTearDown(() => dir.deleteSync(recursive: true));
        final binary = File('${dir.path}/FlClashZ.exe')
          ..writeAsBytesSync([0, ...setup.utf16le('clashz.pre'), 0]);
        setup.requireChannelMarker(binary.path, setup.utf16le('clashz.pre'));
        binary.writeAsBytesSync(setup.utf16le('clashz'));
        expect(
          () => setup.requireChannelMarker(
            binary.path,
            setup.utf16le('clashz.pre'),
          ),
          throwsA(isA<ProcessException>()),
        );
        expect(setup.desktopBuildEnvironment('pre'), {
          'FLCLASHX_CHANNEL': 'pre',
        });
        expect(setup.desktopIdentityOf('stable'), same(setup.stableDesktop));
        expect(setup.desktopIdentityOf('dev'), same(setup.stableDesktop));
      });
    });
  });
}