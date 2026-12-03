import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/tappable_button.dart';
import '../utils/quotes.dart';
import 'dart:math';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({Key? key}) : super(key: key);

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String currentQuote = '';
  String selectedPeriod = '週';
  String selectedSubPeriod = '';
  int currentWeekIndex = 0;
  int currentMonthIndex = DateTime.now().month - 1; // 0..11
  final List<String> periods = ['週', '月'];
  final Random _random = Random();

  DateTime _anchor = DateTime.now();      // 當前檢視的「基準日期」
  List<Map<String, DateTime>> _weeksOfMonth = []; // 本月週清單(週一~週日)

  // 日期工具（週一開頭）
  DateTime _asDate(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _inRange(DateTime d, DateTime start, DateTime end) =>
      !d.isBefore(start) && !d.isAfter(end);

  Map<String, DateTime> _weekRangeMonStart(DateTime any) {
    final d = _asDate(any);
    final start = d.subtract(Duration(days: d.weekday - DateTime.monday));
    final end = start.add(const Duration(days: 6));
    return {'start': start, 'end': end};
  }

  List<Map<String, DateTime>> _monthWeekRangesMonStart(int year, int month) {
    final monthStart = DateTime(year, month, 1);
    final monthEnd = DateTime(year, month + 1, 0);
    final firstWeek = _weekRangeMonStart(monthStart);
    DateTime cursor = firstWeek['start']!;
    final ranges = <Map<String, DateTime>>[];
    while (!cursor.isAfter(monthEnd)) {
      final start = cursor;
      final end = start.add(const Duration(days: 6));
      ranges.add({'start': start, 'end': end});
      cursor = cursor.add(const Duration(days: 7));
    }
    return ranges;
  }

  @override
  void initState() {
    super.initState();
    _updateQuote();
    _updateSubPeriods();
  }

  void _updateSubPeriods() {
    if (selectedPeriod == '月') {
      final year = _anchor.year;
      final month = currentMonthIndex + 1;
      selectedSubPeriod = '${month}月';
      _weeksOfMonth = _monthWeekRangesMonStart(year, month);
      if (currentWeekIndex >= _weeksOfMonth.length) {
        currentWeekIndex = _weeksOfMonth.length - 1;
      }
    } else {
      final year = _anchor.year;
      final month = _anchor.month;
      _weeksOfMonth = _monthWeekRangesMonStart(year, month);
      final today = _asDate(_anchor);
      int idx = 0;
      for (int i = 0; i < _weeksOfMonth.length; i++) {
        final r = _weeksOfMonth[i];
        if (_inRange(today, r['start']!, r['end']!)) { idx = i; break; }
      }
      currentWeekIndex = idx;
      final r = _weeksOfMonth[currentWeekIndex];
      selectedSubPeriod = '${r['start']!.month}/${r['start']!.day}–${r['end']!.month}/${r['end']!.day}';
    }
  }

  List<String> getSubPeriods() {
    if (selectedPeriod == '月') {
      return List.generate(12, (i) => '${i + 1}月');
    } else {
      return List.generate(_weeksOfMonth.length, (i) {
        final r = _weeksOfMonth[i];
        return '${r['start']!.month}/${r['start']!.day}–${r['end']!.month}/${r['end']!.day}';
      });
    }
  }

  void _previousPeriod() {
    setState(() {
      if (selectedPeriod == '月') {
        if (currentMonthIndex > 0) currentMonthIndex--; else {
          currentMonthIndex = 11;
          _anchor = DateTime(_anchor.year - 1, _anchor.month, _anchor.day);
        }
        _anchor = DateTime(_anchor.year, currentMonthIndex + 1, 1);
        _updateSubPeriods();
      } else {
        if (currentWeekIndex > 0) {
          currentWeekIndex--;
        } else {
          final prevMonth = DateTime(_anchor.year, _anchor.month - 1, 1);
          _anchor = prevMonth;
          _weeksOfMonth = _monthWeekRangesMonStart(_anchor.year, _anchor.month);
          currentWeekIndex = _weeksOfMonth.length - 1;
        }
        final r = _weeksOfMonth[currentWeekIndex];
        selectedSubPeriod = '${r['start']!.month}/${r['start']!.day}–${r['end']!.month}/${r['end']!.day}';
      }
      _updateQuote();
    });
  }

  void _nextPeriod() {
    setState(() {
      if (selectedPeriod == '月') {
        if (currentMonthIndex < 11) currentMonthIndex++; else {
          currentMonthIndex = 0;
          _anchor = DateTime(_anchor.year + 1, _anchor.month, _anchor.day);
        }
        _anchor = DateTime(_anchor.year, currentMonthIndex + 1, 1);
        _updateSubPeriods();
      } else {
        if (currentWeekIndex < _weeksOfMonth.length - 1) {
          currentWeekIndex++;
        } else {
          final nextMonth = DateTime(_anchor.year, _anchor.month + 1, 1);
          _anchor = nextMonth;
          _weeksOfMonth = _monthWeekRangesMonStart(_anchor.year, _anchor.month);
          currentWeekIndex = 0;
        }
        final r = _weeksOfMonth[currentWeekIndex];
        selectedSubPeriod = '${r['start']!.month}/${r['start']!.day}–${r['end']!.month}/${r['end']!.day}';
      }
      _updateQuote();
    });
  }

  void _updateQuote() {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final allTasks = taskProvider.getAllTasks();
    
    if (allTasks.isEmpty) {
      currentQuote = '還沒有任何任務數據，讓我們開始制定目標來收集數據吧！';
      return;
    }

    // 从专门的数据分析语录中随机选择
    currentQuote = analyticsQuotes[_random.nextInt(analyticsQuotes.length)];
  }

  Map<String, dynamic> _calculateStats(TaskProvider taskProvider) {
    final dailyStatuses = taskProvider.getAllDailyStatuses();

    int totalCompleted = 0;
    int totalTasks = 0;
    final List<Map<String, dynamic>> chartData = [];

    if (selectedPeriod == '週') {
      if (_weeksOfMonth.isEmpty) _updateSubPeriods();
      final r = _weeksOfMonth[currentWeekIndex];
      final start = r['start']!;
      final end = r['end']!;

      const labels = ['星期一','星期二','星期三','星期四','星期五','星期六','星期日'];
      for (int i = 0; i < 7; i++) {
        final day = start.add(Duration(days: i));
        int dayCompleted = 0, dayTotal = 0;

        for (final ds in dailyStatuses) {
          final d = DateTime.parse(ds.date);
          if (_asDate(d) == _asDate(day)) {
            dayCompleted += ds.completedTasks;
            dayTotal += ds.totalTasks;
          }
        }

        chartData.add({
          'label': labels[i],
          'completed': dayCompleted,
          'total': dayTotal,
        });

        totalCompleted += dayCompleted;
        totalTasks += dayTotal;
      }
    } else {
      final year = _anchor.year;
      final month = currentMonthIndex + 1;
      final monthStart = DateTime(year, month, 1);
      final monthEnd = DateTime(year, month + 1, 0);

      _weeksOfMonth = _monthWeekRangesMonStart(year, month);

      for (int i = 0; i < _weeksOfMonth.length; i++) {
        final wr = _weeksOfMonth[i];
        final start = wr['start']!.isBefore(monthStart) ? monthStart : wr['start']!;
        final end = wr['end']!.isAfter(monthEnd) ? monthEnd : wr['end']!;

        int weekCompleted = 0, weekTotal = 0;
        for (final ds in dailyStatuses) {
          final d = DateTime.parse(ds.date);
          if (_inRange(d, start, end)) {
            weekCompleted += ds.completedTasks;
            weekTotal += ds.totalTasks;
          }
        }

        chartData.add({
          'label': '第${i + 1}週',
          'completed': weekCompleted,
          'total': weekTotal,
        });

        totalCompleted += weekCompleted;
        totalTasks += weekTotal;
      }
    }

    return {
      'completionRate': totalTasks > 0 ? (totalCompleted / totalTasks) * 100 : 0.0,
      'totalCompleted': totalCompleted,
      'totalTasks': totalTasks,
      'chartData': chartData,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final stats = _calculateStats(taskProvider);
        final chartData = stats['chartData'] as List<Map<String, dynamic>>;

        return Scaffold(
          backgroundColor: Colors.grey[100],
          body: SafeArea(
            child: Column(
              children: [
                // 頂部工具列
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '數據分析',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 週期選擇器
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: periods.map((period) {
                              final isSelected = period == selectedPeriod;
                              return Expanded(
                                child: TappableButton(
                                  onTap: () {
                                    setState(() {
                                      selectedPeriod = period;
                                      _updateSubPeriods();
                                      _updateQuote();
                                    });
                                  },
                                  backgroundColor: isSelected ? Colors.grey[600] : Colors.grey[100],
                                  pressedColor: Colors.grey[400],
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 4),
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.grey[600] : Colors.grey[100],
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      period,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.black87,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // 圖表分析卡片
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // 子週期選擇器
                                  Row(
                                    children: [
                                                                             TappableButton(
                                         onTap: _previousPeriod,
                                         backgroundColor: Colors.transparent,
                                         pressedColor: Colors.grey[300],
                                         child: Container(
                                           padding: const EdgeInsets.all(8),
                                           child: const Icon(
                                             Icons.chevron_left,
                                             size: 24,
                                             color: Colors.grey,
                                           ),
                                         ),
                                       ),
                                      const SizedBox(width: 8),
                                                                             Container(
                                         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                         decoration: BoxDecoration(
                                           color: Colors.grey[100],
                                           borderRadius: BorderRadius.circular(12),
                                           border: Border.all(color: Colors.grey[300]!),
                                         ),
                                         child: Text(
                                           selectedSubPeriod,
                                           style: const TextStyle(
                                             fontSize: 16,
                                             fontWeight: FontWeight.bold,
                                             color: Colors.black,
                                           ),
                                         ),
                                       ),
                                      const SizedBox(width: 8),
                                                                             TappableButton(
                                         onTap: _nextPeriod,
                                         backgroundColor: Colors.transparent,
                                         pressedColor: Colors.grey[300],
                                         child: Container(
                                           padding: const EdgeInsets.all(8),
                                           child: const Icon(
                                             Icons.chevron_right,
                                             size: 24,
                                             color: Colors.grey,
                                           ),
                                         ),
                                       ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              // 圖表內容
                              _buildBarChart(chartData),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // 對話框 - 使用統一的ChatBubble組件
                        ChatBubble(
                          text: _generateChartAnalysis(stats, chartData),
                        ),
                        
                        const SizedBox(height: 12),
                        
                        // 統計卡片
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  '完成率',
                                  '${stats['completionRate'].toStringAsFixed(1)}%',
                                  Icons.check_circle,
                                  Colors.green[100]!,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildStatCard(
                                  '完成次數',
                                  '${stats['totalCompleted']}',
                                  Icons.star,
                                  Colors.blue[100]!,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildStatCard(
                                  '總任務數',
                                  '${stats['totalTasks']}',
                                  Icons.task_alt,
                                  Colors.orange[100]!,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBarChart(List<Map<String, dynamic>> data) {
    return Column(
      children: data.map((item) {
        final label = item['label'] as String;
        final completed = item['completed'] as int;
        final total = item['total'] as int;
        final percentage = total > 0 ? (completed / total) * 100 : 0.0;
        
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ),
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: percentage / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[600],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 35,
                child: Text(
                  '${percentage.toStringAsFixed(0)}%',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color backgroundColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 16, color: Colors.grey[700]),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  String _generateChartAnalysis(Map<String, dynamic> stats, List<Map<String, dynamic>> chartData) {
    final completionRate = stats['completionRate'] as double;
    
    if (chartData.isEmpty) {
      return '目前還沒有足夠的數據來分析趨勢。';
    }
    
    if (completionRate >= 80) {
      return '完成率很高！從圖表可以看出您的表現非常優秀，繼續保持！';
    } else if (completionRate >= 60) {
      return '完成率不錯，從圖表可以看出還有提升空間。建議設定更具體的目標。';
    } else if (completionRate >= 40) {
      return '完成率偏低，從圖表可以看出需要更多努力。建議重新評估任務難度。';
    } else {
      return '完成率很低，從圖表可以看出需要大幅改進。建議重新設計任務計劃。';
    }
  }
} 