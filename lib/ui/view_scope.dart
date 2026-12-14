import 'package:flutter/widgets.dart';

enum ViewScopeAspect { isMobile, fullWindow, windowControls }

class ViewScope extends InheritedModel<ViewScopeAspect> {
  const ViewScope({
    super.key,
    required this.isMobile,
    required this.fullWindow,
    this.windowControls = Size.zero,
    required super.child,
  });

  final bool isMobile;

  /// The full desktop window — the only mode where title tabs paint as a
  /// strip. Narrower modes collapse them into their menu button, so the
  /// tabs can never be squeezed into collisions the narrow title slot
  /// produces.
  final bool fullWindow;

  /// Caption controls the window draws over a page's top trailing corner.
  final Size windowControls;

  static ViewScope _of(BuildContext context, ViewScopeAspect aspect) {
    final scope = InheritedModel.inheritFrom<ViewScope>(
      context,
      aspect: aspect,
    );
    assert(scope != null, 'No ViewScope found above $context.');
    return scope!;
  }

  static bool isMobileOf(BuildContext context, {bool listen = true}) {
    if (listen) {
      return _of(context, ViewScopeAspect.isMobile).isMobile;
    }
    final scope = context.getInheritedWidgetOfExactType<ViewScope>();
    assert(scope != null, 'No ViewScope found above $context.');
    return scope!.isMobile;
  }

  /// The full-window flag, or the legacy tab strip when no scope sits above:
  /// widgets mounted without one — standalone tests, embedded previews —
  /// keep the shape they had before the flag existed.
  static bool fullWindowOf(BuildContext context) {
    final scope = InheritedModel.inheritFrom<ViewScope>(
      context,
      aspect: ViewScopeAspect.fullWindow,
    );
    return scope?.fullWindow ?? true;
  }

  static Size windowControlsOf(BuildContext context) =>
      _of(context, ViewScopeAspect.windowControls).windowControls;

  @override
  bool updateShouldNotify(ViewScope oldWidget) =>
      isMobile != oldWidget.isMobile ||
      fullWindow != oldWidget.fullWindow ||
      windowControls != oldWidget.windowControls;

  @override
  bool updateShouldNotifyDependent(
    ViewScope oldWidget,
    Set<ViewScopeAspect> dependencies,
  ) => dependencies.any(
    (aspect) => switch (aspect) {
      ViewScopeAspect.isMobile => isMobile != oldWidget.isMobile,
      ViewScopeAspect.fullWindow => fullWindow != oldWidget.fullWindow,
      ViewScopeAspect.windowControls =>
        windowControls != oldWidget.windowControls,
    },
  );
}

 
/// The window owns its caption buttons; a full page reserves their slot and
/// supplies a safe drag region inside its own toolbar.
class IntegratedWindowHeaderScope extends InheritedWidget {
  const IntegratedWindowHeaderScope({
    super.key,
    required this.clearance,
    this.hasStatusActions = false,
    this.onDragStart,
    this.onDoubleTap,
    required super.child,
  });

  final double clearance;
  final bool hasStatusActions;
  final VoidCallback? onDragStart;
  final VoidCallback? onDoubleTap;

  static IntegratedWindowHeaderScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<IntegratedWindowHeaderScope>();

  @override
  bool updateShouldNotify(IntegratedWindowHeaderScope oldWidget) =>
      clearance != oldWidget.clearance ||
      hasStatusActions != oldWidget.hasStatusActions ||
      onDragStart != oldWidget.onDragStart ||
      onDoubleTap != oldWidget.onDoubleTap;
}

/// The window owns the drag areas, including those covered by a popup's
/// dismiss layer. Registration is scoped to the actual underlying route.
class WindowDragRegions extends StatefulWidget {
  const WindowDragRegions({super.key, required this.child});

  final Widget child;

  static bool startAt(BuildContext context, Offset point, Route<dynamic>? route) {
    if (route == null) return false;
    final state = context.findAncestorStateOfType<_WindowDragRegionsState>();
    if (state == null) return false;
    for (final area in state.areas.toList()) {
      if (area.startAt(point, route)) return true;
    }
    return false;
  }

  @override
  State<WindowDragRegions> createState() => _WindowDragRegionsState();
}

class _WindowDragRegionsState extends State<WindowDragRegions> {
  final areas = <_WindowDragAreaState>{};

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Only previously draggable toolbar regions are exposed to popup drags.
/// Menu entries, buttons and unrelated page content remain excluded.
class WindowDragArea extends StatefulWidget {
  const WindowDragArea({
    super.key,
    required this.child,
    this.onDragStart,
    this.onDoubleTap,
  });

  final Widget child;
  final VoidCallback? onDragStart;
  final VoidCallback? onDoubleTap;

  @override
  State<WindowDragArea> createState() => _WindowDragAreaState();
}

class _WindowDragAreaState extends State<WindowDragArea> {
  _WindowDragRegionsState? _owner;
  Route<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final owner = context.findAncestorStateOfType<_WindowDragRegionsState>();
    if (!identical(owner, _owner)) {
      _owner?.areas.remove(this);
      _owner = owner;
      _owner?.areas.add(this);
    }
    _route = ModalRoute.of(context);
  }

  bool startAt(Offset point, Route<dynamic> route) {
    if (!mounted || !identical(route, _route) || widget.onDragStart == null) {
      return false;
    }
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize ||
        !(Offset.zero & box.size).contains(box.globalToLocal(point))) {
      return false;
    }
    widget.onDragStart!();
    return true;
  }

  @override
  void dispose() {
    _owner?.areas.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onPanStart: (_) => widget.onDragStart?.call(),
    onDoubleTap: widget.onDoubleTap,
    child: widget.child,
  );
}
