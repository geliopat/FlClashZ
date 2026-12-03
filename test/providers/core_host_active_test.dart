import 'dart:async';
import 'dart:io';

import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/app_paths.dart';
import '../helpers/test_profiles.dart';

class _MockCore extends Mock implements CoreHandlerInterface {}

// Native identity verification is covered separately. Keep this regression
// focused on the client startup sequence and its lifecycle outcomes.
class _StartupCoreAction extends CoreAction {
  @override
  Future<void> verifyRunningCore() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  late _MockCore core;
  late ProviderContainer container;

  setUpAll(() async {
    tempDir = Directory.systemTemp.createTempSync('core_host_active');
    await useAppPaths(tempDir);
    registerFallbackValue(const InitParams(homeDir: '', version: 0));
  });

  tearDownAll(() {
    try {
      tempDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  setUp(() {
    core = _MockCore();
    when(() => core.isInit).thenAnswer((_) async => false);
    when(() => core.init(any())).thenAnswer((_) async => true);
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(() => TestProfiles([])),
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        coreActionProvider.overrideWith(_StartupCoreAction.new),
        safeModeProvider.overrideWithValue(false),
      ],
    );
    globalState.container = container;
    addTearDown(container.dispose);
    container.listen(appVisibleProvider, (_, _) {});
  });

  test('cold Windows startup retries a late IPC connection only once', () async {
    var attempts = 0;
    when(() => core.start()).thenAnswer((_) async {
      expect(container.read(coreStatusProvider), CoreStatus.connecting);
      if (++attempts == 1) {
        throw DesktopCoreFailure(
          code: 'start_failed',
          phase: DesktopCorePhase.starting,
          revision: 1,
          cause: TimeoutException('Core transport connection timed out'),
        );
      }
      return const CoreLifecycleResult(
        revision: 2,
        outcome: CoreLifecycleOutcome.applied,
      );
    });
    await container.read(coreActionProvider.notifier).startCore();
    expect(attempts, 2);
    expect(container.read(coreStatusProvider), CoreStatus.connected);
    verify(() => core.init(any())).called(1);
  }, skip: !Platform.isWindows);

  test('superseded startup without a session clears the connecting status', () async {
    when(() => core.start()).thenAnswer((_) async {
      expect(container.read(coreStatusProvider), CoreStatus.connecting);
      return const CoreLifecycleResult(
        revision: 1,
        outcome: CoreLifecycleOutcome.superseded,
      );
    });
    await container.read(coreActionProvider.notifier).startCore();
    expect(container.read(coreStatusProvider), CoreStatus.disconnected);
    verifyNever(() => core.init(any()));
  });

  test('a core that starts behind a hidden app is told so', () async {
    container.read(appVisibleProvider.notifier).value = false;

    await container.read(coreActionProvider.notifier).initCore();

    verify(() => core.setHostActive(false)).called(1);
  });

  test('a core that starts in front is active', () async {
    await container.read(coreActionProvider.notifier).initCore();

    verify(() => core.setHostActive(true)).called(1);
  });
}
