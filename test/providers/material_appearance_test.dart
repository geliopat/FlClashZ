import 'package:fl_clash/providers/material_appearance.dart';
import 'package:fl_clash/ui/material_appearance.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('separate appearance preferences survive queued writes and reload', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(materialAppearanceProvider.notifier);
    final value = decodeMaterialAppearance({
      'windowTint': .5,
      'card': {'opacity': .65},
      'button': {'opacity': .4, 'tint': .2},
      // Keys the retired material model stored are ignored on read.
      'windowOpacity': 0,
      'menu': {'effect': 'mica', 'opacity': .35, 'tint': .6},
    });
    controller.preview(value);
    expect(container.read(materialAppearanceProvider), value);
    final first = controller.save(defaultMaterialAppearance);
    final last = controller.save(value);
    await Future.wait([first, last]);
    final restored = ProviderContainer();
    addTearDown(restored.dispose);
    restored.read(materialAppearanceProvider);
    await Future<void>.delayed(Duration.zero);
    expect(restored.read(materialAppearanceProvider), value);
  });
}
