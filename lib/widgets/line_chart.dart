import 'package:flutter/material.dart';
import 'dart:math' as math;

class LineChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final double height;
  final Color lineColor;
  final Color fillColor;

  const LineChart({
    Key? key,
    required this.data,
    this.height = 200,
    this.lineColor = Colors.blue,
    this.fillColor = Colors.blue,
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

    return SizedBox(
      height: height,
      child: CustomPaint(
        painter: LineChartPainter(
          data: data,
          lineColor: lineColor,
          fillColor: fillColor,
        ),
      ),
    );
  }
}

class LineChartPainter extends CustomPainter {
  final List<Map<String, dynamic>> data;
  final Color lineColor;
  final Color fillColor;

  LineChartPainter({
    required this.data,
    required this.lineColor,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = fillColor.withOpacity(0.2)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();

    final width = size.width;
    final height = size.height;
    final padding = 60.0;
    final chartWidth = width - 2 * padding;
    final chartHeight = height - 2 * padding;

    // 計算數據範圍 - 固定為0-100%
    double maxValue = 100.0; // 固定最大值為100%
    double minValue = 0.0;   // 固定最小值為0%

    // 繪製Y軸標籤（完成率）
    final yLabels = ['100%', '75%', '50%', '25%', '0%'];
    final yPaint = Paint()
      ..color = Colors.grey[600]!
      ..strokeWidth = 1;

    for (int i = 0; i < yLabels.length; i++) {
      final y = padding + (i * chartHeight / (yLabels.length - 1));
      canvas.drawLine(
        Offset(padding - 5, y),
        Offset(padding, y),
        yPaint,
      );
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: yLabels[i],
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 10,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(padding - textPainter.width - 8, y - textPainter.height / 2),
      );
    }

    // 繪製X軸標籤（月份）
    final xLabels = data.map((d) => d['label'] as String).toList();
    final xPaint = Paint()
      ..color = Colors.grey[600]!
      ..strokeWidth = 1;

    // 確保X軸標籤有足夠的空間分佈
    for (int i = 0; i < xLabels.length; i++) {
      final x = padding + (i * chartWidth / math.max(1, xLabels.length - 1));
      canvas.drawLine(
        Offset(x, height - padding),
        Offset(x, height - padding + 5),
        xPaint,
      );
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: xLabels[i],
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 10,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, height - padding + 8),
      );
    }

    // 繪製數據點和線條
    final points = <Offset>[];
    
    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final completed = item['completed'] as int;
      final total = item['total'] as int;
      
      // 計算完成率百分比
      final percentage = total > 0 ? (completed / total) * 100 : 0.0;
      
      // 正規化到圖表高度 (0-100% 對應到 chartHeight-0)
      final normalizedY = 1.0 - (percentage / maxValue);
      final x = padding + (i * chartWidth / math.max(1, data.length - 1));
      final y = padding + (normalizedY * chartHeight);
      
      points.add(Offset(x, y));
    }

    // 繪製網格線（先繪製在數據線之下）
    final gridPaint = Paint()
      ..color = Colors.grey[300]!
      ..strokeWidth = 0.5;

    // 水平網格線
    for (int i = 1; i < yLabels.length - 1; i++) {
      final y = padding + (i * chartHeight / (yLabels.length - 1));
      canvas.drawLine(
        Offset(padding, y),
        Offset(width - padding, y),
        gridPaint,
      );
    }

    // 垂直網格線
    for (int i = 1; i < xLabels.length - 1; i++) {
      final x = padding + (i * chartWidth / math.max(1, xLabels.length - 1));
      canvas.drawLine(
        Offset(x, padding),
        Offset(x, height - padding),
        gridPaint,
      );
    }

    // 繪製填充區域
    if (points.isNotEmpty) {
      fillPath.moveTo(points.first.dx, height - padding);
      for (final point in points) {
        fillPath.lineTo(point.dx, point.dy);
      }
      fillPath.lineTo(points.last.dx, height - padding);
      fillPath.close();
      canvas.drawPath(fillPath, fillPaint);
    }

    // 繪製線條
    if (points.length > 1) {
      path.moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    // 繪製數據點
    final pointPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(point, 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
} 