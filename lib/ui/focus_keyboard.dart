part of 'focus.dart';

/// A text field the remote focuses opens the keyboard only on select.
class _RemoteKeyboard extends StatefulWidget {
  const _RemoteKeyboard({required this.child});

  final Widget child;

  @override
  State<_RemoteKeyboard> createState() => _RemoteKeyboardState();
}

class _RemoteKeyboardState extends State<_RemoteKeyboard> {
  FocusNode? _outgoing;
  bool _usingRemote = false;
  bool _openedKeyboard = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_handleFocusChange);
    _watchOutgoing(FocusManager.instance.primaryFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_handleFocusChange);
    _watchOutgoing(null);
    super.dispose();
  }

  void _handleFocusChange() {
    final focus = FocusManager.instance.primaryFocus;
    _watchOutgoing(focus);
    if (_editableOf(focus) == null) {
      _openedKeyboard = false;
    }
  }

  void _watchOutgoing(FocusNode? node) {
    _outgoing?.removeListener(_holdKeyboard);
    _outgoing = node?..addListener(_holdKeyboard);
  }

  // The node losing primary focus hears of it before the field gaining it, whose
  // own listener opens the keyboard on its token or on an invalid selection.
  void _holdKeyboard() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus == _outgoing || !_usingRemote || _keyboardShown) {
      return;
    }
    final editable = _editableOf(focus);
    if (focus == null || editable == null) {
      return;
    }
    focus.consumeKeyboardToken();
    final controller = editable.widget.controller;
    if (!controller.selection.isValid) {
      controller.selection = TextSelection.collapsed(
        offset: controller.text.length,
      );
    }
  }

  bool get _keyboardShown =>
      _openedKeyboard || (View.maybeOf(context)?.viewInsets.bottom ?? 0) > 0;

  static EditableTextState? _editableOf(FocusNode? focus) {
    final editable = focus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (editable == null ||
        editable.widget.focusNode != focus ||
        editable.widget.readOnly) {
      return null;
    }
    return editable;
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    _usingRemote = true;
    // The keyboard takes the remote's keys while it is up, so one reaching the
    // app means BACK has closed it.
    _openedKeyboard = false;
    if (!remoteSelectKeys.contains(event.logicalKey) || _keyboardShown) {
      return KeyEventResult.ignored;
    }
    final editable = _editableOf(FocusManager.instance.primaryFocus);
    if (editable == null) {
      return KeyEventResult.ignored;
    }
    editable.requestKeyboard();
    _openedKeyboard = true;
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _usingRemote = false,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: _handleKeyEvent,
        child: widget.child,
      ),
    );
  }
}
