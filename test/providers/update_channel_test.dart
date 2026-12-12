import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/update_channel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The controller's one non-trivial behaviour is the revision guard: a slow
// preference read that lands after a fresh pick must not overwrite the pick.
// The write queue is serialized the same way the appearance provider's is,
// but set() returns void, so every assertion below drains the queue with
// pumpEventQueue() rather than awaiting a returned future.
//
// Known gap, recorded honestly: the setString -> false branch that raises
// StateError cannot be reproduced through SharedPreferences.setMockInitialValues,
// so it stays uncovered until the preference layer becomes injectable.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'defaults to followBuild while the stored choice has not loaded',
    () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      // build() returns synchronously; the preference read is still in flight.
      expect(container.read(updateChannelProvider), UpdateChannel.followBuild);
      await pumpEventQueue();
      expect(container.read(updateChannelProvider), UpdateChannel.followBuild);
    },
  );

  test('a stored dev channel is restored on the next start', () async {
    SharedPreferences.setMockInitialValues({updateChannelKey: 'dev'});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(updateChannelProvider);
    await pumpEventQueue();
    expect(container.read(updateChannelProvider), UpdateChannel.dev);
  });

  test('a stored stable channel is restored the same way', () async {
    SharedPreferences.setMockInitialValues({updateChannelKey: 'stable'});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(updateChannelProvider);
    await pumpEventQueue();
    expect(container.read(updateChannelProvider), UpdateChannel.stable);
  });

  test('an unknown stored value falls back to followBuild', () async {
    SharedPreferences.setMockInitialValues({updateChannelKey: 'beta'});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(updateChannelProvider);
    await pumpEventQueue();
    expect(container.read(updateChannelProvider), UpdateChannel.followBuild);
  });

  test('a corrupt preference keeps followBuild without crashing', () async {
    // getString over a non-string value either yields null or throws into the
    // controller's catch; either way this build's own series stays.
    SharedPreferences.setMockInitialValues({updateChannelKey: 42});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(updateChannelProvider);
    await pumpEventQueue();
    expect(container.read(updateChannelProvider), UpdateChannel.followBuild);
  });

  test('set applies immediately and persists the channel name', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(updateChannelProvider);
    container.read(updateChannelProvider.notifier).set(UpdateChannel.dev);
    expect(container.read(updateChannelProvider), UpdateChannel.dev);
    await pumpEventQueue();
    final store = await SharedPreferences.getInstance();
    expect(store.getString(updateChannelKey), 'dev');
  });

  test('a pick made during load wins over the slow stored value', () async {
    SharedPreferences.setMockInitialValues({updateChannelKey: 'stable'});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    // Reading starts the slow preference read; the pick lands synchronously
    // before that read can resume, so the revision guard must drop it.
    container.read(updateChannelProvider);
    container.read(updateChannelProvider.notifier).set(UpdateChannel.dev);
    await pumpEventQueue();
    expect(container.read(updateChannelProvider), UpdateChannel.dev);
    final store = await SharedPreferences.getInstance();
    expect(store.getString(updateChannelKey), 'dev');
  });

  test('consecutive picks are queued and the last one wins', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(updateChannelProvider);
    final notifier = container.read(updateChannelProvider.notifier);
    notifier.set(UpdateChannel.stable);
    notifier.set(UpdateChannel.dev);
    await pumpEventQueue();
    expect(container.read(updateChannelProvider), UpdateChannel.dev);
    final store = await SharedPreferences.getInstance();
    expect(store.getString(updateChannelKey), 'dev');
  });

  test('the choice survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final first = ProviderContainer();
    addTearDown(first.dispose);
    first.read(updateChannelProvider);
    first.read(updateChannelProvider.notifier).set(UpdateChannel.stable);
    await pumpEventQueue();
    final restored = ProviderContainer();
    addTearDown(restored.dispose);
    restored.read(updateChannelProvider);
    await pumpEventQueue();
    expect(restored.read(updateChannelProvider), UpdateChannel.stable);
  });
}
