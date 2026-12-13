import 'dart:async';
import 'dart:math' as math;

import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/ui/navigator.dart';
import 'package:fl_clash/ui/scaffold.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/hand_over.dart';
import '../helpers/test_app.dart';

// The host label in pure red, so "ink showing through" has a signature the
// transition's grey surface fills cannot fake: captured frames are
// premultiplied over the transparent window, and redness (r - max(g, b))
// stays 0 for grey fills and equals the ink's alpha for the label alone.
const _ink = Color(0xffff0000);

double _redness(Color c) {
  final v = c.r - math.max(c.g, c.b);
  return v <= 0.0 ? 0.0 : (v >= 1.0 ? 1.0 : v);
}

// Regression test for the settings-menu overlap: pushing or popping a page
// without a backdrop must not composite the page below through it. Walks
// both directions at a mobile and a desktop width, on the transparent
// Windows surface the bug showed on.
//
// Ink points are captured while each page is the only one onstage, because
// the route below leaves the onstage set during the transition and its text
// is no longer findable with the default skipOffstage. The host label is
// pure red so "ink showing through" has a signature the transition's grey
// surface fills cannot fake: captured frames are premultiplied over the
// transparent window, and redness (r - max(g, b)) stays 0 for grey fills
// and equals the ink's alpha for the label alone.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  for (final width in [400.0, 1400.0]) {
    testWidgets(
      'push and pop of a transparent page at width $width hide the page below',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        container.read(viewSizeProvider.notifier).value = Size(width, 900);

        late BuildContext host;
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TestApp(
              includeNavigatorKey: false,
              wrapInProviderScope: false,
              child: Builder(
                builder: (context) {
                  host = context;
                  return const CommonScaffold(
                    title: 'HostPage',
                    body: Align(
                      alignment: Alignment(0, 0.5),
                      child: Text('host body', style: TextStyle(color: _ink)),
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // The red ink's own redness, as a full-coverage reference.
        final hostInk = inkPointOf(tester, 'host body');
        final inkRef = await pixelAt(tester, hostInk);
        final full = _redness(inkRef);
        debugPrint('ink=$inkRef full=$full');
        expect(full, greaterThan(0.8), reason: 'the red label must render');
        double shown(Color pixel) => _redness(pixel) / full;

        unawaited(
          BaseNavigator.push(
            host,
            const CommonScaffold(
              title: 'ThemePage',
              body: Center(child: Text('theme body')),
            ),
          ),
        );

        // The deferred push builds the page a frame later; pump until it exists.
        for (
          var i = 0;
          i < 5 && find.text('theme body').evaluate().isEmpty;
          i++
        ) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        final themeInk = inkPointOf(tester, 'theme body');

        // Walk the push transition frame by frame: the host must stay covered.
        for (var frame = 0; frame < 34; frame++) {
          final hostPixel = await pixelAt(tester, hostInk);
          final themePixel = await pixelAt(tester, themeInk);
          debugPrint(
            'push frame $frame: host=$hostPixel shown=${shown(hostPixel)} '
            'theme=$themePixel',
          );
          expect(
            shown(hostPixel),
            lessThan(0.15),
            reason: 'push frame $frame composites the host through',
          );
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pumpAndSettle();
        expect(find.text('theme body'), findsOneWidget);
        expect(find.text('host body'), findsNothing);

        // Now the way back: pop and walk the reverse transition.
        Navigator.of(host).pop();
        var frame = 0;
        while (find.text('theme body').evaluate().isNotEmpty && frame < 34) {
          final hostPixel = await pixelAt(tester, hostInk);
          final themePixel = await pixelAt(tester, themeInk);
          debugPrint(
            'pop frame $frame: host=$hostPixel shown=${shown(hostPixel)} '
            'theme=$themePixel',
          );
          expect(
            shown(hostPixel),
            lessThan(0.15),
            reason: 'pop frame $frame composites the host through',
          );
          await tester.pump(const Duration(milliseconds: 16));
          frame += 1;
        }
        await tester.pumpAndSettle();
        expect(find.text('host body'), findsOneWidget);
        expect(find.text('theme body'), findsNothing);
        final settled = await pixelAt(tester, hostInk);
        debugPrint('settled after pop: host=$settled shown=${shown(settled)}');
        expect(shown(settled), greaterThan(0.8), reason: 'host must be back');
      },
    );
  }
}
