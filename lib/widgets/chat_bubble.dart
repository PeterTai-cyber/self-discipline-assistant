import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'typing_animation.dart';

class ChatBubble extends StatelessWidget {
  final String text;
  final TextStyle? textStyle;

  const ChatBubble({
    Key? key,
    required this.text,
    this.textStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity, // 占滿父容器寬度
      constraints: const BoxConstraints(
        maxWidth: 400, // 限制最大寬度
        minHeight: 80, // 設定最小高度
      ),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center, // 改為居中對齊
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(LucideIcons.user, size: 16, color: Colors.grey), // 使用人物圖標
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(minHeight: 56), // 增加最小高度
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[100], // 稍微加深背景
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!, width: 1), // 淡灰色邊框
              ),
              child: Center( // 讓文字垂直居中
                child: TypingAnimation(
                  text: text,
                  textStyle: textStyle ?? const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w400),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}