import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/desktop/helper_client.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;

  setUpAll(() async {
    root = Directory.systemTemp.createTempSync('system_test');
    await useAppPaths(root);
  });

  tearDownAll(() async {
    await appFileLogger.flush();
    // The shared system temp dir is not exclusively ours; another suite running
    // alongside this one can take the tree out from under the teardown.
    if (root.existsSync()) {
      root.deleteSync(recursive: true);
    }
  });

  test('openDirectory opens the path in explorer', () async {
    final calls = <(String, List<String>)>[];
    system.runProcess = (executable, arguments) async {
      calls.add((executable, arguments));
      return ProcessResult(0, 0, '', '');
    };
    try {
      await system.openDirectory(r'C:\Users\a\Downloads');
      expect(calls, hasLength(1));
      expect(calls.single.$1, 'explorer');
      expect(calls.single.$2, [r'C:\Users\a\Downloads']);
    } finally {
      system.runProcess = Process.run;
    }
  });

  group('Windows installArguments', () {
    test('names this process as the account the Helper serves', () {
      expect(Windows.installArguments(4242), 'install --owner-pid 4242');
    });

    test('recognizes a Helper that is starting or running in SCM', () {
      expect(
        Windows.helperServiceMayBeStarting(
          'SERVICE_NAME: FlClashZHelperService\n        STATE              : 2  START_PENDING',
        ),
        isTrue,
      );
      expect(
        Windows.helperServiceMayBeStarting(
          'SERVICE_NAME: FlClashZHelperService\n        STATE              : 4  RUNNING',
        ),
        isTrue,
      );
      expect(
        Windows.helperServiceMayBeStarting(
          'SERVICE_NAME: FlClashZHelperService\n        STATE              : 1  STOPPED',
        ),
        isFalse,
      );
      expect(Windows.helperServiceMayBeStarting(''), isFalse);
    });

    test(
      'waits for an existing Helper to publish its endpoint before reinstalling',
      () async {
        final replies = <HelperReadiness>[
          HelperReadiness.notReady,
          HelperReadiness.ready,
        ];
        var installCalls = 0;
        final result = await registerHelperService(
          () async {
            installCalls++;
            return true;
          },
          readinessCheck: (_, _) async => replies.removeAt(0),
          isExistingServiceActive: () async => true,
        );

        expect(result, AuthorizeCode.success);
        expect(installCalls, 0);
        expect(replies, isEmpty);
      },
    );

    test(
      'installs immediately when no existing Helper service is active',
      () async {
        final replies = <HelperReadiness>[
          HelperReadiness.notReady,
          HelperReadiness.ready,
        ];
        var installCalls = 0;
        final result = await registerHelperService(
          () async {
            installCalls++;
            return true;
          },
          readinessCheck: (_, _) async => replies.removeAt(0),
          isExistingServiceActive: () async => false,
        );

        expect(result, AuthorizeCode.success);
        expect(installCalls, 1);
        expect(replies, isEmpty);
      },
    );
  });
}
