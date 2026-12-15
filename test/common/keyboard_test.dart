import 'package:fl_clash/common/keyboard.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _labels = ShortcutLabels();

const _everyModifier = {
  KeyboardModifier.meta,
  KeyboardModifier.shift,
  KeyboardModifier.alt,
  KeyboardModifier.control,
};

void main() {
  group('ShortcutLabels', () {
    final keyS = PhysicalKeyboardKey.keyS.usbHidUsage;

    test('modifiers are spelled out and joined with +', () {
      expect(_labels.text(_everyModifier, keyS), 'Ctrl+Alt+Shift+Win+S');
      expect(_labels.parts(_everyModifier, keyS), [
        'Ctrl',
        'Alt',
        'Shift',
        'Win',
        'S',
      ]);
    });

    test('names keys by their position rather than their debug name', () {
      final cases = {
        PhysicalKeyboardKey.keyA: 'A',
        PhysicalKeyboardKey.keyZ: 'Z',
        PhysicalKeyboardKey.digit1: '1',
        PhysicalKeyboardKey.digit9: '9',
        PhysicalKeyboardKey.digit0: '0',
        PhysicalKeyboardKey.f1: 'F1',
        PhysicalKeyboardKey.f12: 'F12',
        PhysicalKeyboardKey.f13: 'F13',
        PhysicalKeyboardKey.f24: 'F24',
        PhysicalKeyboardKey.numpad1: 'Num 1',
        PhysicalKeyboardKey.numpad0: 'Num 0',
        PhysicalKeyboardKey.arrowUp: '↑',
        PhysicalKeyboardKey.quote: "'",
        PhysicalKeyboardKey.space: 'Space',
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        expect(_labels.key(key.usbHidUsage), value, reason: key.debugName);
      }
    });

    test('editing keys use their Windows names', () {
      expect(_labels.key(PhysicalKeyboardKey.enter.usbHidUsage), 'Enter');
      expect(_labels.key(PhysicalKeyboardKey.escape.usbHidUsage), 'Esc');
    });
  });

  group('isValidHotKey', () {
    final keyS = PhysicalKeyboardKey.keyS.usbHidUsage;

    test('needs a key and at least one primary modifier', () {
      expect(isValidHotKey({KeyboardModifier.control}, keyS), isTrue);
      expect(isValidHotKey({KeyboardModifier.meta}, keyS), isTrue);
      expect(isValidHotKey({KeyboardModifier.control}, null), isFalse);
      expect(isValidHotKey(const {}, keyS), isFalse);
    });

    test('lock-style modifiers alone are not enough', () {
      expect(isValidHotKey({KeyboardModifier.capsLock}, keyS), isFalse);
      expect(isValidHotKey({KeyboardModifier.fn}, keyS), isFalse);
    });
  });

  test('isModifierKey recognizes both sides of every modifier', () {
    expect(isModifierKey(PhysicalKeyboardKey.controlRight), isTrue);
    expect(isModifierKey(PhysicalKeyboardKey.metaLeft), isTrue);
    expect(isModifierKey(PhysicalKeyboardKey.keyA), isFalse);
  });
}
