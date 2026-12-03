import 'package:flutter/material.dart';
import '../models/daily_status.dart';

class MonthlyCalendar extends StatelessWidget {
  final List<DailyStatus> dailyStatuses;
  final String selectedDate;
  final DateTime currentMonth; // 新增：當前顯示的月份
  final ValueChanged<String> onDateSelect;
  const MonthlyCalendar({Key? key, required this.dailyStatuses, required this.selectedDate, required this.currentMonth, required this.onDateSelect}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    // 使用 currentMonth 來決定顯示哪個月份，而不是 selectedDate
    final year = currentMonth.year;
    final month = currentMonth.month;
    final firstDay = DateTime(year, month, 1);
    final lastDay = DateTime(year, month + 1, 0);
    // 計算每月第一天是星期幾
    // DateTime.weekday: 1=Monday, 7=Sunday
    // 我們的日曆: 0=Monday, 6=Sunday
    // 需要正確計算偏移量
    final firstWeekday = firstDay.weekday - 1;
    final daysInMonth = lastDay.day;
    final calendarDays = <Map<String, dynamic>>[];
    
    // 前面補上個月的日期
    final prevMonth = DateTime(year, month - 1, 0);
    final prevMonthDays = prevMonth.day;
    for (int i = firstWeekday - 1; i >= 0; i--) {
      calendarDays.add({
        'day': prevMonthDays - i,
        'isCurrentMonth': false,
        'month': month - 1 <= 0 ? 12 : month - 1,
        'year': month - 1 <= 0 ? year - 1 : year,
      });
    }
    
    // 當月天數
    for (int day = 1; day <= daysInMonth; day++) {
      calendarDays.add({
        'day': day,
        'isCurrentMonth': true,
        'month': month,
        'year': year,
      });
    }
    
    // 後面補下個月的日期到 42 天 (6週)
    int nextMonthDay = 1;
    while (calendarDays.length < 42) {
      calendarDays.add({
        'day': nextMonthDay,
        'isCurrentMonth': false,
        'month': month + 1 > 12 ? 1 : month + 1,
        'year': month + 1 > 12 ? year + 1 : year,
      });
      nextMonthDay++;
    }

    Widget _buildDayCell(int index) {
      if (index >= calendarDays.length) return const SizedBox(width: 32, height: 32);
      
      final dayData = calendarDays[index];
      final dayNumber = dayData['day'];
      final isCurrentMonth = dayData['isCurrentMonth'];
      final dayMonth = dayData['month'];
      final dayYear = dayData['year'];
      
      final dateString = '${dayYear.toString().padLeft(4, '0')}-${dayMonth.toString().padLeft(2, '0')}-${dayNumber.toString().padLeft(2, '0')}';
      final dayStatus = dailyStatuses.firstWhere(
        (s) => s.date == dateString,
        orElse: () => DailyStatus(date: dateString, completedTasks: 0, totalTasks: 0, status: 'none'),
      );
      final isSelected = dateString == selectedDate;
      final isToday = dateString == '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      
      return GestureDetector(
        onTap: () => onDateSelect(dateString),
        child: Container(
          height: 32,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                gradient: _getDayGradient(dayStatus.status, isToday, isCurrentMonth),
                shape: BoxShape.rectangle, // 統一使用正方形
                borderRadius: BorderRadius.circular(isToday ? 6 : 13), // 今日方形，其他圓形
                border: Border.all(
                  color: isSelected ? Colors.black : Colors.transparent,
                  width: isSelected ? 2 : 0,
                ),
                boxShadow: _getDayShadow(dayStatus.status, isToday, isCurrentMonth),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 日期文字
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: _getTextColor(dayStatus.status, isToday, isCurrentMonth),
                      fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.w500,
                      fontSize: isToday ? 11 : 10,
                    ),
                    child: Text('$dayNumber'),
                  ),
                  // 任務狀態指示器
                  if (dayStatus.totalTasks > 0)
                    _buildTaskIndicator(dayStatus, isToday, isCurrentMonth),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 星期標題
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: const [
              '一', '二', '三', '四', '五', '六', '日'
            ].map((d) => Expanded(
              child: Center(
                child: Text(
                  d,
                  style: TextStyle(color: Colors.black38, fontSize: 12),
                ),
              ),
            )).toList(),
          ),
        ),
        const SizedBox(height: 4),
        // 日曆格子
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              for (int week = 0; week < 6; week++)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (int day = 0; day < 7; day++)
                      Expanded(
                        child: _buildDayCell(week * 7 + day),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  // 取得日期漸變背景
  LinearGradient _getDayGradient(String status, bool isToday, bool isCurrentMonth) {
    if (!isCurrentMonth) {
      // 非當月日期 - 統一淺色
      return LinearGradient(
        colors: [Colors.grey[100]!, Colors.grey[50]!],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    
    if (isToday) {
      switch (status) {
        case 'completed':
          // 今日全完成 - 金色到綠色漸變
          return LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFF32CD32)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
        case 'partial':
          // 今日部分完成 - 橙色到黃色漸變
          return LinearGradient(
            colors: [Color(0xFFFF8C00), Color(0xFFFFD700)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
        default:
          // 今日無任務 - 淺藍漸變
          return LinearGradient(
            colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
      }
    } else {
      switch (status) {
        case 'completed':
          // 非今日全完成 - 柔和綠色漸變
          return LinearGradient(
            colors: [Color(0xFF81C784), Color(0xFF4CAF50)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
        case 'partial':
          // 非今日部分完成 - 淺綠到白色漸變
          return LinearGradient(
            colors: [Color(0xFFC8E6C9), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
        default:
          // 非今日無任務 - 純白
          return LinearGradient(
            colors: [Colors.white, Colors.grey[50]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
      }
    }
  }

  // 取得日期陰影效果
  List<BoxShadow> _getDayShadow(String status, bool isToday, bool isCurrentMonth) {
    if (!isCurrentMonth) {
      return []; // 非當月無陰影
    }
    
    if (isToday) {
      return [
        BoxShadow(
          color: Colors.black.withOpacity(0.2),
          blurRadius: 4,
          offset: Offset(0, 2),
        ),
        BoxShadow(
          color: status == 'completed' 
              ? Colors.green.withOpacity(0.3)
              : status == 'partial'
                  ? Colors.orange.withOpacity(0.3)
                  : Colors.blue.withOpacity(0.2),
          blurRadius: 8,
          offset: Offset(0, 0),
        ),
      ];
    } else if (status != 'none') {
      return [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 2,
          offset: Offset(0, 1),
        ),
      ];
    }
    
    return [];
  }

  // 取得文字顏色
  Color _getTextColor(String status, bool isToday, bool isCurrentMonth) {
    if (!isCurrentMonth) {
      return Colors.grey[400]!;
    }
    
    if (isToday) {
      return status == 'completed' ? Colors.white : Colors.black87;
    } else {
      return status == 'completed' ? Colors.white : Colors.black87;
    }
  }

  // 建立任務狀態指示器
  Widget _buildTaskIndicator(dynamic dayStatus, bool isToday, bool isCurrentMonth) {
    if (!isCurrentMonth) return SizedBox.shrink();
    
    if (dayStatus.status == 'partial') {
      // 部分完成 - 底部進度條
      final progress = dayStatus.completedTasks.toDouble() / dayStatus.totalTasks.toDouble();
      return Positioned(
        bottom: 3,
        child: Container(
          width: 20,
          height: 2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1),
            color: Colors.black.withOpacity(0.2),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: (20 * progress).toDouble(),
              height: 2,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1),
                color: isToday ? Colors.white : Colors.orange[600],
              ),
            ),
          ),
        ),
      );
    } else if (dayStatus.status == 'completed') {
      // 全完成 - 右上角勾號
      return Positioned(
        top: 2,
        right: 2,
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isToday ? Colors.white.withOpacity(0.9) : Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check,
            size: 6,
            color: isToday ? Colors.green[600] : Colors.green[600],
          ),
        ),
      );
    }
    
    return SizedBox.shrink();
  }
} 