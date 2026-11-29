import 'package:fl_clash/providers/mihomo_watchdog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('recovery waits for a persisted disabled watchdog on first access', () async {
    SharedPreferences.setMockInitialValues({'mihomo.watchdog': false});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final watchdog = container.read(mihomoWatchdogProvider.notifier);
    expect(await watchdog.enabledForRecovery(), isFalse);
    expect(container.read(mihomoWatchdogProvider), isFalse);
  });

  test('new user intent wins over initial watchdog preference read', () async {
    SharedPreferences.setMockInitialValues({'mihomo.watchdog': true});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final watchdog = container.read(mihomoWatchdogProvider.notifier);
    final write = watchdog.setEnabled(false);
    expect(await watchdog.enabledForRecovery(), isFalse);
    await write;
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('mihomo.watchdog'), isFalse);
  });

  test('watchdog recovery remains enabled by default', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final watchdog = container.read(mihomoWatchdogProvider.notifier);
    expect(await watchdog.enabledForRecovery(), isTrue);
  });
}
