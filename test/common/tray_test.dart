import 'package:fl_clash/common/tray.dart';
import 'package:test/test.dart';

void main() {
  group('AppTray.getTrayIcon', () {
    final tray = AppTray();

    test('the tray loads ico files from the windows directory', () {
      expect(
        tray.getTrayIcon(isStart: false, tunEnable: false, safeMode: false),
        'assets/images/tray/windows/status_1.ico',
      );
      expect(
        tray.getTrayIcon(isStart: true, tunEnable: false, safeMode: false),
        'assets/images/tray/windows/status_2.ico',
      );
      expect(
        tray.getTrayIcon(isStart: true, tunEnable: true, safeMode: false),
        'assets/images/tray/windows/status_3.ico',
      );
    });

    test('safe mode shows its own icon whatever the core is doing', () {
      for (final (isStart, tunEnable) in [
        (false, false),
        (true, false),
        (true, true),
      ]) {
        expect(
          tray.getTrayIcon(
            isStart: isStart,
            tunEnable: tunEnable,
            safeMode: true,
          ),
          'assets/images/tray/windows/status_4.ico',
        );
      }
    });
  });
}
