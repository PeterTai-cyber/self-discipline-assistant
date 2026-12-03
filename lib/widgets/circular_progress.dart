import 'package:flutter/material.dart';
import 'dart:math' as math;

class CircularProgress extends StatefulWidget {
  final double percentage;
  final double size;
  final double strokeWidth;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const CircularProgress({
    Key? key,
    required this.percentage,
    this.size = 180,
    this.strokeWidth = 10,
    this.backgroundColor,
    this.foregroundColor,
  }) : super(key: key);

  @override
  State<CircularProgress> createState() => _CircularProgressState();
}

class _CircularProgressState extends State<CircularProgress>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  late Animation<double> _textAnimation;
  
  bool get _isFull => widget.percentage >= 100.0;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: widget.percentage / 100,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _textAnimation = Tween<double>(
      begin: 0.0,
      end: widget.percentage,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    if (widget.percentage > 0) {
      _animationController.forward();
    } else {
      _animationController.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(CircularProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    final newPct = widget.percentage.clamp(0.0, 100.0);
    if (oldWidget.percentage == newPct) return;

    final double currentArc = _animation.value;
    final double currentText = _textAnimation.value;

    _animation = Tween<double>(
      begin: currentArc,
      end: newPct / 100.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _textAnimation = Tween<double>(
      begin: currentText,
      end: newPct,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController
      ..stop()
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // 背景圓
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _CirclePainter(
                  percentage: 1.0,
                  backgroundColor: widget.backgroundColor ?? Colors.grey[200]!,
                  foregroundColor: widget.backgroundColor ?? Colors.grey[200]!,
                  strokeWidth: widget.strokeWidth,
                ),
              ),

              // 主進度圓
              CustomPaint(
                size: Size(widget.size, widget.size),
                painter: _CirclePainter(
                  percentage: _animation.value,
                  backgroundColor: Colors.transparent,
                  foregroundColor: _isFull
                      ? Colors.green.shade600
                      : (widget.foregroundColor ?? const Color(0xFF424242)),
                  strokeWidth: widget.strokeWidth,
                ),
              ),

              // 中央文字
              AnimatedBuilder(
                animation: _textAnimation,
                builder: (context, child) {
                  final t = _animationController.value;
                  final bounce = t < 0.8 ? 1.0 + (0.1 * math.sin(t * math.pi * 3)) : 1.0;
                  return Transform.scale(
                    scale: bounce,
                    child: Text(
                      '${_textAnimation.value.toInt()}%',
                      style: TextStyle(
                        fontSize: widget.size * 0.15,
                        fontWeight: FontWeight.w600,
                        color: _isFull ? Colors.green.shade700 : const Color(0xFF424242),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  final double percentage;
  final Color backgroundColor;
  final Color foregroundColor;
  final double strokeWidth;

  _CirclePainter({
    required this.percentage,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, bgPaint);

    final fgPaint = Paint()
      ..color = foregroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * percentage,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
} 