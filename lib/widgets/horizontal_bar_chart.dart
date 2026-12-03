import 'package:flutter/material.dart';

class HorizontalBarChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final double height;
  final Color barColor;
  final Color backgroundColor;

  const HorizontalBarChart({
    Key? key,
    required this.data,
    this.height = 200,
    this.barColor = Colors.grey,
    this.backgroundColor = Colors.grey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text('暫無數據', style: TextStyle(color: Colors.grey)),
        ),
      );
    }

    final maxValue = data.map((d) => d['total'] as int).reduce((a, b) => a > b ? a : b);

    return SizedBox(
      height: height,
      child: ListView.builder(
        itemCount: data.length,
        itemBuilder: (context, index) {
          final item = data[index];
          final completed = item['completed'] as int;
          final total = item['total'] as int;
          final label = item['label'] as String;
          
          final percentage = total > 0 ? completed / total : 0.0;
          
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      '$completed/$total',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[200], // 淺灰色作為0%背景
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: percentage,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[600], // 深灰色作為進度條
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
} 