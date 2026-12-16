// lib/widgets/tactile_button.dart
import 'package:flutter/material.dart';

/// ElevatedButton dengan efek animasi membal (scale-down) saat ditekan
class TactileElevatedButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final ButtonStyle? style;
  final Widget child;
  final double pressedScale;

  const TactileElevatedButton({
    super.key,
    required this.onPressed,
    this.style,
    required this.child,
    this.pressedScale = 0.96,
  });

  @override
  State<TactileElevatedButton> createState() => _TactileElevatedButtonState();
}

class _TactileElevatedButtonState extends State<TactileElevatedButton> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (widget.onPressed == null) return;
    if (_isPressed != value) {
      setState(() => _isPressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeInOut,
        child: ElevatedButton(
          onPressed: widget.onPressed,
          style: widget.style,
          child: widget.child,
        ),
      ),
    );
  }
}