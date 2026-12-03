import 'package:flutter/material.dart';

class TypingAnimation extends StatefulWidget {
  final String text;
  final TextStyle? textStyle;
  final Duration duration;
  final VoidCallback? onComplete;

  const TypingAnimation({
    Key? key,
    required this.text,
    this.textStyle,
    this.duration = const Duration(milliseconds: 50),
    this.onComplete,
  }) : super(key: key);

  @override
  State<TypingAnimation> createState() => _TypingAnimationState();
}

class _TypingAnimationState extends State<TypingAnimation>
    with TickerProviderStateMixin {
  late AnimationController _cursorController;
  String _displayText = '';
  bool _showCursor = true;
  bool _typingComplete = false;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();

    // 游標閃爍動畫控制器
    _cursorController = AnimationController(
      duration: const Duration(milliseconds: 530),
      vsync: this,
    );

    // 開始打字動畫
    _startTyping();
  }

  void _startTyping() {
    if (_currentIndex < widget.text.length) {
      setState(() {
        _displayText = widget.text.substring(0, _currentIndex + 1);
        _currentIndex++;
      });
      
      Future.delayed(widget.duration, () {
        if (mounted) {
          _startTyping();
        }
      });
    } else {
      // 打字完成，開始游標閃爍
      setState(() {
        _typingComplete = true;
      });
      _cursorController.repeat(reverse: true);
      widget.onComplete?.call();
    }
  }

  @override
  void dispose() {
    _cursorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _cursorController,
      builder: (context, child) {
        return RichText(
          text: TextSpan(
            style: widget.textStyle ?? const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w400),
            children: [
              TextSpan(text: _displayText), // 顯示當前打字進度
              if (_typingComplete && _showCursor)
                TextSpan(
                  text: '__', // 打字完成後顯示底線
                  style: TextStyle(
                    color: (widget.textStyle?.color ?? Colors.black87).withOpacity(_cursorController.value),
                    fontWeight: FontWeight.w300,
                    letterSpacing: -1.0, // 讓底線更緊密
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}