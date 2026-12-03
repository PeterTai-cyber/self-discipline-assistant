import 'package:flutter/material.dart';

class TappableButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? pressedColor;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;

  const TappableButton({
    Key? key,
    required this.child,
    this.onTap,
    this.backgroundColor,
    this.pressedColor,
    this.padding,
    this.borderRadius,
  }) : super(key: key);

  @override
  State<TappableButton> createState() => _TappableButtonState();
}

class _TappableButtonState extends State<TappableButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _isPressed = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
        });
        widget.onTap?.call();
      },
      onTapCancel: () {
        setState(() {
          _isPressed = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: _isPressed 
              ? (widget.pressedColor ?? Colors.grey[300])
              : (widget.backgroundColor ?? Colors.transparent),
          borderRadius: widget.borderRadius,
        ),
        child: widget.child,
      ),
    );
  }
} 