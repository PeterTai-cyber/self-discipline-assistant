import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class TaskIcon extends StatelessWidget {
  final String iconName;
  final double size;
  final String category;
  const TaskIcon({Key? key, required this.iconName, this.size = 24, required this.category}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final iconData = _iconMap[iconName] ?? LucideIcons.checkCircle;
    final bgColor = _categoryColor(category).withOpacity(0.15);
    final iconColor = _categoryColor(category);
    return Container(
      width: size + 12,
      height: size + 12,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Icon(iconData, size: size, color: iconColor),
      ),
    );
  }
}

Color _categoryColor(String category) {
  switch (category) {
    case '工作': return Colors.yellow[700]!;
    case '學習': return Colors.purple;
    case '健康': return Colors.blue;
    case '生活': return Colors.green;
    case '閱讀': return Colors.purple;
    case '運動': return Colors.green;
    default: return Colors.grey;
  }
}

const Map<String, IconData> _iconMap = {
  'book': LucideIcons.bookOpen,
  'briefcase': LucideIcons.briefcase,
  'heart': LucideIcons.heart,
  'home': LucideIcons.home,
  'target': LucideIcons.target,
  'dumbbell': LucideIcons.dumbbell,
  'droplets': LucideIcons.droplets,
  'brain': LucideIcons.brain,
  'music': LucideIcons.music,
  'palette': LucideIcons.palette,
  'monitor': LucideIcons.monitor,
  'apple': LucideIcons.apple,
  'coffee': LucideIcons.coffee,
  'moon': LucideIcons.moon,
  'sun': LucideIcons.sun,
  'zap': LucideIcons.zap,
  'plus': LucideIcons.plus,
  'task': LucideIcons.checkCircle,
}; 