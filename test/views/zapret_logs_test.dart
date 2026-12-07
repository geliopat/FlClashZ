import 'package:fl_clash/views/zapret_logs.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('journal level tabs', () {
    test('the dead debug tab and the always-empty stderr tab are gone', () {
      // The engine's stdout is never piped, so a debug tab could never show
      // anything; the engine's stderr stays silent in normal operation, so a
      // dedicated stderr tab was always empty. Neither is offered now.
      expect(journalLevelFilters, ['all', 'info', 'error']);
      expect(journalLevelFilters, isNot(contains('debug')));
      expect(journalLevelFilters, isNot(contains('stderr')));
    });

    test('all carries every level, including historical debug records', () {
      for (final level in ['info', 'error', 'stderr', 'debug']) {
        expect(journalEntryMatchesLevel(level, 'all'), isTrue,
            reason: 'level $level must show under all');
      }
    });

    test('the error tab carries the stderr records with it', () {
      // stderr is merged into error rather than dropped: the engine stderr is
      // the crash/diagnostic channel, so it rides under the error tab.
      expect(journalEntryMatchesLevel('error', 'error'), isTrue);
      expect(journalEntryMatchesLevel('stderr', 'error'), isTrue);
    });

    test('a level tab shows only its own level', () {
      expect(journalEntryMatchesLevel('info', 'info'), isTrue);
      expect(journalEntryMatchesLevel('error', 'info'), isFalse);
      expect(journalEntryMatchesLevel('stderr', 'info'), isFalse);
      expect(journalEntryMatchesLevel('debug', 'info'), isFalse);
    });

    test('error does not swallow info or debug', () {
      expect(journalEntryMatchesLevel('info', 'error'), isFalse);
      expect(journalEntryMatchesLevel('debug', 'error'), isFalse);
    });
  });
}
