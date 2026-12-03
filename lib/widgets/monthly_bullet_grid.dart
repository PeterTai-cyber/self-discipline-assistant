import 'package:flutter/material.dart';
import 'dart:ui' show FontFeature;

class MonthlyBulletGrid extends StatefulWidget {
  /// 期待的資料格式（你現在 chartData 就是這樣）：
  /// [{'label':'Week1','sublabel':'8/1~8/7','completed':12,'total':16}, ...]
  final List<Map<String, dynamic>> data;
  final bool entrance; // ← 進到這個頁面時，是否要 0→目標 跑一次
  final int epoch;     // ← 每次進場遞增，強制重啟動畫
  const MonthlyBulletGrid({
    super.key,
    required this.data,
    this.entrance = false,
    this.epoch = 0,
  });

  @override
  State<MonthlyBulletGrid> createState() => _MonthlyBulletGridState();
}

class _MonthlyBulletGridState extends State<MonthlyBulletGrid> {
  // 記住 Week1~Week4 上一次的百分比
  final Map<String, double> _lastPctByLabel = {};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      itemCount: widget.data.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, 
        crossAxisSpacing: 12, 
        mainAxisSpacing: 12, 
        childAspectRatio: 1.25,
      ),
      itemBuilder: (context, i) {
        final item = widget.data[i];
        final label = (item['label'] ?? '') as String;         // Week1..4
        final sublabel = (item['sublabel'] ?? '') as String;   // 8/1~8/7
        final completed = (item['completed'] ?? 0) as int;
        final total = (item['total'] ?? 0) as int;
        final end = total == 0 ? 0.0 : completed / total;
        final begin = widget.entrance ? 0.0 : (_lastPctByLabel[label] ?? end);

        void _remember() => _lastPctByLabel[label] = end;

        return _BulletTile(
          key: ValueKey('${widget.epoch}-$label'), // epoch 改變就重跑
          title: label,
          subtitle: sublabel,
          begin: begin,
          end: end,
          completed: completed,
          total: total,
          barColor: theme.colorScheme.primary,
          trackColor: theme.colorScheme.surfaceVariant,
          onAnimEnd: _remember,
        );
      },
    );
  }
}

class _BulletTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final double begin;   // 動畫開始值 0.0~1.0
  final double end;     // 動畫結束值 0.0~1.0
  final int completed;
  final int total;
  final Color barColor;
  final Color trackColor;
  final VoidCallback? onAnimEnd;

  const _BulletTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.begin,
    required this.end,
    required this.completed,
    required this.total,
    required this.barColor,
    required this.trackColor,
    this.onAnimEnd,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (end * 100).clamp(0, 100);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.black.withOpacity(0.06)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 標題區：WeekX + 日期範圍（等寬數字，避免 10/10 讓排版跳）
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
              letterSpacing: .2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle, // e.g. 8/1~8/7
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[700],
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          const Spacer(),

          // 進度條（Bullet）：背景軌道 + 前景粗條（比週視圖更厚、更有存在感）
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 14, // 月視圖：更厚
                  decoration: BoxDecoration(
                    color: trackColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: begin, end: end),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        onEnd: onAnimEnd,
                        builder: (context, value, _) {
                          return Stack(
                            children: [
                              // 前景條
                              Align(
                                alignment: Alignment.centerLeft,
                                child: FractionallySizedBox(
                                  widthFactor: value.clamp(0.0, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: barColor,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // 百分比（固定寬度 + 等寬數字，畫面穩定）
              SizedBox(
                width: 48,
                child: Text(
                  '${pct.toStringAsFixed(0)}%',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[800],
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          // 次指標：X/Y（固定位置、等寬數字）
          Text(
            '$completed/$total',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[700],
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
} 