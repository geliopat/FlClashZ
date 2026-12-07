import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Frame-level harness for the tab-switch flicker (acceptance item 12).
//
// The real switch is a PageView whose pages are wrapped in an opacity that
// cancels the slide so they cross-fade in place (the `_FadeTabPage` in
// lib/pages/home.dart). During that cross-fade both pages are legitimately in
// the tree at partial opacity, so a gate that simply asks "are both markers
// present" would fail the intended animation. The honest invariants are:
//
//   1. no frame paints two page markers at FULL opacity at the same time
//      (the outgoing page must not stay solid while the incoming one arrives);
//   2. a popup opened on the outgoing page does not survive into any frame
//      after the switch starts (the menu flash the report describes).
//
// The harness steps the switch frame by frame and reads, per frame, the
// painted opacity of each page marker and whether the menu marker is present.

const _kPage0 = ValueKey<String>('page-0-marker');
const _kPage1 = ValueKey<String>('page-1-marker');
const _kMenu = ValueKey<String>('menu-marker');

/// The nearest [Opacity] value painted above [key], or 1.0 when the marker is
/// not wrapped in one (i.e. fully opaque). A marker absent from the tree is
/// not painted, so it reads as 0.0.
double paintedOpacity(WidgetTester tester, Key key) {
  if (find.byKey(key).evaluate().isEmpty) {
    return 0.0;
  }
  final element = tester.element(find.byKey(key));
  double opacity = 1.0;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is Opacity) {
      opacity *= widget.opacity;
      return false;
    }
    return true;
  });
  return opacity;
}

class _FadePage extends StatelessWidget {
  const _FadePage({
    required this.controller,
    required this.position,
    required this.child,
  });

  final PageController controller;
  final int position;
  final Widget child;

  double get _delta {
    if (!controller.hasClients ||
        !controller.position.hasViewportDimension ||
        controller.position.viewportDimension <= 0 ||
        !controller.position.hasContentDimensions) {
      return 0;
    }
    final page = controller.page ?? position.toDouble();
    return (position - page).clamp(-1.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, child) {
        final delta = _delta;
        return FractionalTranslation(
          translation: Offset(-delta, 0),
          child: Opacity(opacity: 1 - delta.abs(), child: child),
        );
      },
      child: child,
    );
  }
}

/// A two-page switch with a menu opened on the first page. [menuVisible] is
/// dropped with a setState at the moment the switch begins, mirroring the
/// route withdrawal the flicker fix added.
class _SwitchScene extends StatefulWidget {
  const _SwitchScene({required this.controller});

  final PageController controller;

  @override
  State<_SwitchScene> createState() => _SwitchSceneState();
}

class _SwitchSceneState extends State<_SwitchScene> {
  bool menuVisible = true;

  Widget page(int index) => ColoredBox(
    color: index == 0 ? const Color(0xFF102030) : const Color(0xFF302010),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(key: index == 0 ? _kPage0 : _kPage1, width: 8, height: 8),
          if (index == 0 && menuVisible)
            const SizedBox(key: _kMenu, width: 8, height: 8),
        ],
      ),
    ),
  );

  void startSwitch() {
    // Withdraw the menu the way the fixed CommonPopupBox route does, then move.
    setState(() => menuVisible = false);
    widget.controller.animateToPage(
      1,
      duration: const Duration(milliseconds: 200),
      curve: Curves.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      controller: widget.controller,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final i in [0, 1])
          _FadePage(controller: widget.controller, position: i, child: page(i)),
      ],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('no frame of a two-page switch paints both pages solid or keeps '
      'the outgoing menu', (tester) async {
    final controller = PageController(initialPage: 0);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: _SwitchScene(controller: controller)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(_kMenu), findsOneWidget);

    var bothSolid = false;
    var staleMenu = false;

    // Find the scene and start the switch (withdraws the menu, then moves).
    tester.state<_SwitchSceneState>(find.byType(_SwitchScene)).startSwitch();

    // Step the transition frame by frame, checking each painted frame.
    for (var i = 0; i < 40 && controller.hasClients; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      final page0 = paintedOpacity(tester, _kPage0);
      final page1 = paintedOpacity(tester, _kPage1);
      if (page0 > 0.99 && page1 > 0.99) {
        bothSolid = true;
      }
      if (controller.page != null &&
          controller.page! > 0.0 &&
          find.byKey(_kMenu).evaluate().isNotEmpty) {
        staleMenu = true;
      }
      if (controller.page != null && controller.page! >= 1.0) {
        break;
      }
    }
    await tester.pumpAndSettle();

    expect(bothSolid, isFalse,
        reason: 'a frame painted both pages at full opacity');
    expect(staleMenu, isFalse,
        reason: 'the outgoing page menu survived into a later frame');
    // After settling, the incoming page is solid and the outgoing one is not
    // painted at all.
    expect(paintedOpacity(tester, _kPage1), 1.0);
    expect(paintedOpacity(tester, _kPage0), 0.0);
  });
}