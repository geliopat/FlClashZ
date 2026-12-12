import 'package:fl_clash/common/input_limits.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TextInputLimits.limitExisting', () {
    test('no limit keeps the caller formatters untouched', () {
      final formatters = <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly,
      ];
      expect(TextInputLimits.limitExisting(formatters, null), same(formatters));
    });

    test(
      'a limit without caller formatters yields only the length limiter',
      () {
        final result = TextInputLimits.limitExisting(null, 5);
        expect(result, hasLength(1));
        final limiter = result!.single;
        expect(limiter, isA<LengthLimitingTextInputFormatter>());
        expect((limiter as LengthLimitingTextInputFormatter).maxLength, 5);
      },
    );

    test('the caller formatters keep their order under the length limiter', () {
      final deny = FilteringTextInputFormatter.deny(',');
      final result = TextInputLimits.limitExisting([deny], 32);
      expect(result, hasLength(2));
      expect(result![0], same(deny));
      final limiter = result[1];
      expect(limiter, isA<LengthLimitingTextInputFormatter>());
      expect((limiter as LengthLimitingTextInputFormatter).maxLength, 32);
    });

    test('no formatters and no limit stay absent', () {
      expect(TextInputLimits.limitExisting(null, null), isNull);
    });
  });
}
