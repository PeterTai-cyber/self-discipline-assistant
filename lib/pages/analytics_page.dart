import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui' show FontFeature; // for tabular figures (等寬數字)

import '../providers/task_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/tappable_button.dart';
import '../widgets/monthly_bullet_grid.dart';
import '../widgets/weekly_animated_bar_list.dart';
import '../utils/quotes.dart';
import 'dart:math';
import '../main.dart'; // 引入 routeObserver

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({Key? key}) : super(key: key);

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> with RouteAware {
  String currentQuote = '';
  String selectedPeriod = '週';
  String selectedSubPeriod = '';
  int currentWeekIndex = 0;
  int currentMonthIndex = DateTime.now().month - 1; // 0..11
  final List<String> periods = ['週', '月'];
  final Random _random = Random();
  
  bool _entrance = true;     // 進場動畫旗標
  int  _epoch = 0;           // 每次進場遞增，迫使子元件重啟動畫

  DateTime _anchor = DateTime.now();      // 當前檢視的「基準日期」
  List<Map<String, DateTime>> _weeksOfMonth = []; // 本月週清單(週一~週日)

  // 日期工具（週一開頭）
  DateTime _asDate(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _inRange(DateTime d, DateTime start, DateTime end) =>
      !d.isBefore(start) && !d.isAfter(end);

  Map<String, DateTime> _weekRangeMonStart(DateTime any) {
    final d = _asDate(any);
    final start = d.subtract(Duration(days: d.weekday - DateTime.monday)); // 週一
    final end = start.add(const Duration(days: 6)); // 週日
    return {'start': start, 'end': end};
  }

  void _refreshWeekHeader() {
    final r = _weekRangeMonStart(_anchor); // 用你的 _anchor 當前錨點
    selectedSubPeriod =
        '${r['start']!.month}/${r['start']!.day}–${r['end']!.month}/${r['end']!.day}';
  }

  // 小工具：格式化 M/D + 月切四段
  String _md(DateTime d) => '${d.month}/${d.day}';



  List<Map<String, DateTime>> _monthFourBuckets(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0);
    DateTime b1s = start,               b1e = DateTime(year, month, 7);
    DateTime b2s = DateTime(year, month, 8),  b2e = DateTime(year, month, 14);
    DateTime b3s = DateTime(year, month, 15), b3e = DateTime(year, month, 21);
    DateTime b4s = DateTime(year, month, 22), b4e = end;
    return [
      {'start': b1s, 'end': b1e},
      {'start': b2s, 'end': b2e},
      {'start': b3s, 'end': b3e},
      {'start': b4s, 'end': b4e},
    ];
  }

  @override
  void initState() {
    super.initState();
    _updateQuote();
    _updateSubPeriods();
    _refreshWeekHeader();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 訂閱目前這個 route
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  // 第一次 push 到這頁
  @override
  void didPush() {
    _triggerEntranceAnim();
  }

  // 從別頁 pop 回來（例如詳情頁返回）
  @override
  void didPopNext() {
    _triggerEntranceAnim();
  }

  void _triggerEntranceAnim() {
    setState(() {
      _entrance = true; // 本次進場要跑 0→目標
      _epoch++;         // 換一個 epoch，讓子元件重啟動畫
    });
    // 下一幀把 _entrance 關掉，避免之後的更新又從 0 起跑
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _entrance = false);
    });
  }

  void _updateSubPeriods() {
    if (selectedPeriod == '月') {
      final year = _anchor.year;
      final month = currentMonthIndex + 1;
              selectedSubPeriod = '$month月';
      _weeksOfMonth = _monthFourBuckets(year, month);
      if (currentWeekIndex >= _weeksOfMonth.length) {
        currentWeekIndex = _weeksOfMonth.length - 1;
      }
    } else {
      final year = _anchor.year;
      final month = _anchor.month;
      _weeksOfMonth = _monthFourBuckets(year, month);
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
        if (currentMonthIndex > 0) {
          currentMonthIndex--;
        } else {
          currentMonthIndex = 11;
          _anchor = DateTime(_anchor.year - 1, _anchor.month, _anchor.day);
        }
        _anchor = DateTime(_anchor.year, currentMonthIndex + 1, 1);
        _updateSubPeriods();
      } else {
        _anchor = _anchor.subtract(const Duration(days: 7)); // 往前一週
        _refreshWeekHeader();
      }
      _updateQuote();
    });
  }

  void _nextPeriod() {
    setState(() {
      if (selectedPeriod == '月') {
        if (currentMonthIndex < 11) {
          currentMonthIndex++;
        } else {
          currentMonthIndex = 0;
          _anchor = DateTime(_anchor.year + 1, _anchor.month, _anchor.day);
        }
        _anchor = DateTime(_anchor.year, currentMonthIndex + 1, 1);
        _updateSubPeriods();
      } else {
        _anchor = _anchor.add(const Duration(days: 7)); // 往後一週
        _refreshWeekHeader();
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
      // 以 _anchor 所在週的 週一~週日 為準
      final r = _weekRangeMonStart(_anchor);
      final weekStart = r['start']!;

      const wk = ['一','二','三','四','五','六','日']; // 週一開頭
      for (int i = 0; i < 7; i++) {
        final day = weekStart.add(Duration(days: i));

        int dayCompleted = 0;
        int dayTotal = 0;

        for (final ds in dailyStatuses) {
          final d = DateTime.parse(ds.date);
          if (_asDate(d) == _asDate(day)) {
            dayCompleted += ds.completedTasks;
            dayTotal += ds.totalTasks;
          }
        }

        // 標籤只顯示週幾，更簡潔
        chartData.add({
          'label': '週${wk[i]}', // 只顯示 週一、週二…週日
          'completed': dayCompleted,
          'total': dayTotal,
        });

        totalCompleted += dayCompleted;
        totalTasks += dayTotal;
      }
    } else {
      // 當月四段：1–7、8–14、15–21、22–月底
      final now = DateTime.now();
      final monthStr = selectedSubPeriod.replaceAll('月', '');
      final month = monthStr.isNotEmpty ? int.parse(monthStr) : now.month;
      final year = now.year;

      final buckets = _monthFourBuckets(year, month);

      for (int i = 0; i < buckets.length; i++) {
        final bs = buckets[i]['start']!;
        final be = buckets[i]['end']!;

        int bucketCompleted = 0;
        int bucketTotal = 0;

        for (final ds in dailyStatuses) {
          final d = DateTime.parse(ds.date);
          if (_inRange(d, bs, be)) {
            bucketCompleted += ds.completedTasks;
            bucketTotal += ds.totalTasks;
          }
        }

        chartData.add({
          'label': 'Week${i + 1}',              // 主標
          'sublabel': '${_md(bs)}~${_md(be)}',  // 次標：日期範圍
          'completed': bucketCompleted,
          'total': bucketTotal,
        });

        totalCompleted += bucketCompleted;
        totalTasks += bucketTotal;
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
                                      if (selectedPeriod == '週') {
                                        _refreshWeekHeader();
                                      }
                                      _updateSubPeriods(); // 如果你還有用到，可保留；週不一定要用它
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
                               selectedPeriod == '月' 
                                 ? MonthlyBulletGrid(
                                     data: chartData,
                                     entrance: _entrance, // 進場時從 0→目標
                                     epoch: _epoch,       // 每次回到頁面就 +1
                                   )
                                 : WeeklyAnimatedBarList(
                                     data: chartData,
                                     entrance: _entrance, // 進場時從 0→目標
                                     epoch: _epoch,       // 每次回到頁面就 +1
                                   ),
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

  Widget _buildBarChart(List<Map<String, dynamic>> data, {bool isMonthly = false}) {
    final double barHeight   = isMonthly ? 12 : 8;     // 月的柱更厚
    final double rowSpacing  = isMonthly ? 14 : 8;     // 月的行距更大
    final double labelWidth  = isMonthly ? 120 : 60;   // 月的標籤需要更寬（容納 10/10）
    final Color  barColor    = isMonthly ? Colors.black87 : Colors.grey[600]!; // 視覺區隔
    final TextStyle subLabelStyle = TextStyle(
      fontSize: 10,
      color: Colors.grey[600],
      fontFeatures: const [FontFeature.tabularFigures()], // 等寬數字，畫面不跳
    );

    return Column(
      children: data.map((item) {
        final label = item['label'] as String;
        final sublabel = item['sublabel'] as String?; // 只有月視圖會有
        final completed = item['completed'] as int;
        final total = item['total'] as int;
        final percentage = total > 0 ? (completed / total) * 100 : 0.0;

        return Container(
          margin: EdgeInsets.only(bottom: rowSpacing),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 左側標籤：週→單行、月→雙行 (WeekX + 日期範圍)
              SizedBox(
                width: labelWidth,
                child: isMonthly
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (sublabel != null)
                            Text(sublabel, style: subLabelStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      )
                    : Text(
                        label, // 例如：週一、週二……
                        style: const TextStyle(fontSize: 12, color: Colors.black87),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
              const SizedBox(width: 8),
              // 中間柱
              Expanded(
                child: Container(
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: (percentage.clamp(0, 100)) / 100,
                    child: Container(
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // 右側百分比
              SizedBox(
                width: 42, // 固定寬，避免 % 寬度變動
                child: Text(
                  '${percentage.toStringAsFixed(0)}%',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontSize: 11, color: Colors.grey[700], fontFeatures: const [FontFeature.tabularFigures()]),
                  maxLines: 1,
                  overflow: TextOverflow.clip,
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