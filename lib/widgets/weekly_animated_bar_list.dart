import 'package:flutter/material.dart';

class WeeklyAnimatedBarList extends StatefulWidget {
  final List<Map<String, dynamic>> data;
  final bool entrance; // 進場動畫時，從 0 開始
  final int epoch;     // 每次換 epoch 會重啟動畫
  const WeeklyAnimatedBarList({super.key, required this.data, this.entrance = false, this.epoch = 0});
  @override
  State<WeeklyAnimatedBarList> createState() => _WeeklyAnimatedBarListState();
}

class _WeeklyAnimatedBarListState extends State<WeeklyAnimatedBarList> {
  final Map<String, double> _lastPctByLabel = {};
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.data.map((item) {
        final label = item['label'] as String;
        final completed = (item['completed'] ?? 0) as int;
        final total = (item['total'] ?? 0) as int;
        final target = total == 0 ? 0.0 : completed / total;
        final begin  = widget.entrance ? 0.0 : (_lastPctByLabel[label] ?? target);
        
        void _remember() => _lastPctByLabel[label] = target;

        return Container(
          key: ValueKey('${widget.epoch}-$label'), // epoch 改變就重跑動畫
          margin: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(
                width: 60, 
                child: Text(
                  label, 
                  style: const TextStyle(fontSize: 12, color: Colors.black87)
                )
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[200], 
                    borderRadius: BorderRadius.circular(4)
                  ),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: begin, end: target),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    onEnd: _remember,
                    builder: (context, t, _) => Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: t.clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.grey[600], 
                            borderRadius: BorderRadius.circular(4)
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 42, 
                child: Text(
                  '${(target * 100).toStringAsFixed(0)}%', 
                  textAlign: TextAlign.right, 
                  style: TextStyle(fontSize: 11, color: Colors.grey[700])
                )
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
} 