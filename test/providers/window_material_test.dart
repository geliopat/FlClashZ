import 'package:fl_clash/providers/window_material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window/window.dart';

void main() {
  testWidgets('window material recovery waits for focus and coalesces events', (
    tester,
  ) async {
    var refreshes = 0;
    final recovery = WindowMaterialRecovery(() => refreshes++);
    addTearDown(recovery.dispose);

    recovery.onWindowEvent(WindowEvent.backdropChanged);
    recovery.onWindowEvent(WindowEvent.show);
    recovery.onWindowEvent(WindowEvent.focus);
    await tester.pump(const Duration(milliseconds: 149));
    expect(refreshes, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(refreshes, 1);

    recovery.onWindowEvent(WindowEvent.restore);
    recovery.onWindowEvent(WindowEvent.hide);
    recovery.onWindowEvent(WindowEvent.backdropChanged);
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 1);
    recovery.onWindowEvent(WindowEvent.show);
    recovery.onWindowEvent(WindowEvent.focus);
    await tester.pump(const Duration(milliseconds: 150));
    expect(refreshes, 2);

    recovery.onWindowEvent(WindowEvent.minimize);
    recovery.onWindowEvent(WindowEvent.backdropChanged);
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 2);
    recovery.onWindowEvent(WindowEvent.restore);
    await tester.pump(const Duration(milliseconds: 150));
    expect(refreshes, 2);
    recovery.onWindowEvent(WindowEvent.focus);
    await tester.pump(const Duration(milliseconds: 150));
    expect(refreshes, 3);

    recovery.onWindowEvent(WindowEvent.minimize);
    recovery.onWindowEvent(WindowEvent.maximize);
    recovery.onWindowEvent(WindowEvent.maximize);
    await tester.pump(const Duration(milliseconds: 150));
    expect(refreshes, 3);
    recovery.onWindowEvent(WindowEvent.focus);
    await tester.pump(const Duration(milliseconds: 150));
    expect(refreshes, 4);

    // A game or another foreground app can take activation while backdrop
    // notifications are arriving. Cover both notification orders.
    recovery.onWindowEvent(WindowEvent.backdropChanged);
    recovery.onWindowEvent(WindowEvent.blur);
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 4);
    recovery.onWindowEvent(WindowEvent.backdropChanged);
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 4);
    recovery.onWindowEvent(WindowEvent.restore);
    recovery.onWindowEvent(WindowEvent.show);
    await tester.pump(const Duration(milliseconds: 150));
    expect(refreshes, 4);
    recovery.onWindowEvent(WindowEvent.focus);
    await tester.pump(const Duration(milliseconds: 150));
    expect(refreshes, 5);

    recovery.onWindowEvent(WindowEvent.backdropChanged);
    recovery.dispose();
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 5);
  });

  test('retries transient native material failures while the window is active', () async {
    var attempts = 0;
    final waits = <Duration>[];

    await applyWindowEffectWithRetry(
      apply: () async {
        attempts++;
        if (attempts < 3) throw StateError('DWM is not ready yet');
      },
      canRetry: () => true,
      wait: (duration) async => waits.add(duration),
    );

    expect(attempts, 3);
    expect(waits, [
      const Duration(milliseconds: 200),
      const Duration(milliseconds: 500),
    ]);
  });

  test('does not retry a failed native material after the window becomes inactive', () async {
    var attempts = 0;

    await expectLater(
      applyWindowEffectWithRetry(
        apply: () async {
          attempts++;
          throw StateError('window lost focus');
        },
        canRetry: () => false,
        wait: (_) async {},
      ),
      throwsA(isA<StateError>()),
    );

    expect(attempts, 1);
  });

  test('Windows exposes exactly opaque, Mica, Mica Alt and Acrylic', () {
    expect(windowMaterials, [
      WindowEffect.none,
      WindowEffect.mica,
      WindowEffect.micaAlt,
      WindowEffect.acrylic,
    ]);
    for (final effect in windowMaterials) {
      expect(parseWindowMaterial(effect.name), effect);
    }
    expect(parseWindowMaterial(null), WindowEffect.none);
    expect(parseWindowMaterial('micaAlt'), WindowEffect.micaAlt);
    expect(parseWindowMaterial('blur'), WindowEffect.none);
  });
}
