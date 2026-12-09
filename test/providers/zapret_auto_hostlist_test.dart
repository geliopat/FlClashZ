import 'package:fl_clash/providers/zapret.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Minimal controller for lifecycle tests: skips the real build (which
/// reads profile/app settings) and the linked mihomo helpers, so the
/// auto-hostlist preference flow can run without Helper IPC.
class _LifecycleZapret extends ZapretController {
  @override
  ZapretState build() => const ZapretState();

  @override
  Future<void> startAlongsideMihomo({bool force = false}) async {}

  @override
  Future<bool> stopAlongsideMihomo() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('auto-hostlist ships enabled and survives copyWith untouched', () {
    expect(const ZapretState().autoHostlist, isTrue);
    expect(const ZapretState().copyWith().autoHostlist, isTrue);
    expect(
      const ZapretState().copyWith(autoHostlist: false).autoHostlist,
      isFalse,
    );
  });

  test('setAutoHostlist persists the choice and stays quiet while stopped',
      () async {
    final container = ProviderContainer(
      overrides: [zapretControllerProvider.overrideWith(() => _LifecycleZapret())],
    );
    addTearDown(container.dispose);
    final notifier = container.read(zapretControllerProvider.notifier);

    await notifier.setAutoHostlist(false);
    expect(container.read(zapretControllerProvider).autoHostlist, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('zapret.autoHostlist'), isFalse);

    await notifier.setAutoHostlist(true);
    expect(container.read(zapretControllerProvider).autoHostlist, isTrue);
    expect(prefs.getBool('zapret.autoHostlist'), isTrue);
  });
}
