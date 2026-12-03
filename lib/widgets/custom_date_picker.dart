import 'package:flutter/material.dart';

class CustomDatePicker extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final Function(DateTime) onDateSelected;

  const CustomDatePicker({
    Key? key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.onDateSelected,
  }) : super(key: key);

  @override
  State<CustomDatePicker> createState() => _CustomDatePickerState();
}

class _CustomDatePickerState extends State<CustomDatePicker> {
  late DateTime currentMonth;
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    currentMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
    selectedDate = widget.initialDate;
  }

  List<String> get weekdays => ['日', '一', '二', '三', '四', '五', '六'];

  void _previousMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      currentMonth = DateTime(currentMonth.year, currentMonth.month + 1);
    });
  }

  void _previousYear() {
    setState(() {
      currentMonth = DateTime(currentMonth.year - 1, currentMonth.month);
    });
  }

  void _nextYear() {
    setState(() {
      currentMonth = DateTime(currentMonth.year + 1, currentMonth.month);
    });
  }

  void _selectDate(DateTime date) {
    setState(() {
      selectedDate = date;
    });
    widget.onDateSelected(date);
  }

  List<Widget> _buildDays() {
    final firstDayOfMonth = DateTime(currentMonth.year, currentMonth.month, 1);
    final lastDayOfMonth = DateTime(currentMonth.year, currentMonth.month + 1, 0);
    final daysInMonth = lastDayOfMonth.day;
    
    // 計算第一天是星期幾 (0=星期日, 1=星期一...)
    final firstWeekday = firstDayOfMonth.weekday % 7;
    
    List<Widget> days = [];
    
    // 添加空白天數
    for (int i = 0; i < firstWeekday; i++) {
      days.add(Container());
    }
    
    // 添加實際天數
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(currentMonth.year, currentMonth.month, day);
      final isSelected = selectedDate != null && 
          selectedDate!.year == date.year && 
          selectedDate!.month == date.month && 
          selectedDate!.day == date.day;
      final isToday = DateTime.now().year == date.year && 
          DateTime.now().month == date.month && 
          DateTime.now().day == date.day;
      
      days.add(
        GestureDetector(
          onTap: () => _selectDate(date),
          child: Container(
            height: 32,
            decoration: BoxDecoration(
              color: isSelected 
                  ? Color(0xFF4A90E2) 
                  : isToday 
                      ? Color(0xFFE8F5E8)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Center(
              child: Text(
                '$day',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: isSelected ? Colors.white : Colors.black87,
                ),
              ),
            ),
          ),
        ),
      );
    }
    
    return days;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320, // 增加寬度
      height: 380, // 固定高度
      decoration: BoxDecoration(
        color: Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 月份導航
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => _previousYear(),
                  child: Icon(Icons.keyboard_double_arrow_left, color: Colors.black54, size: 20),
                ),
                GestureDetector(
                  onTap: () => _previousMonth(),
                  child: Icon(Icons.chevron_left, color: Colors.black54),
                ),
                Text(
                  '${currentMonth.year}年 ${currentMonth.month}月',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.black87,
                  ),
                ),
                GestureDetector(
                  onTap: () => _nextMonth(),
                  child: Icon(Icons.chevron_right, color: Colors.black54),
                ),
                GestureDetector(
                  onTap: () => _nextYear(),
                  child: Icon(Icons.keyboard_double_arrow_right, color: Colors.black54, size: 20),
                ),
              ],
            ),
          ),
          
          // 星期標題
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: weekdays.map((weekday) => Expanded(
                child: Container(
                  height: 32,
                  child: Center(
                    child: Text(
                      weekday,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF757575),
                      ),
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),
          
          // 分割線
          Container(
            height: 1,
            margin: EdgeInsets.symmetric(horizontal: 16),
            color: Color(0xFFE0E0E0),
          ),
          
          // 日期網格
          Expanded(
            child: Container(
              padding: EdgeInsets.all(16),
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                children: _buildDays(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}