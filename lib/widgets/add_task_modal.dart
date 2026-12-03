import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/task.dart';
import 'tappable_button.dart';
import 'custom_date_picker.dart';

class AddTaskModal extends StatefulWidget {
  final Function(Task) onAddTask;

  const AddTaskModal({Key? key, required this.onAddTask}) : super(key: key);

  @override
  State<AddTaskModal> createState() => _AddTaskModalState();
}

class _AddTaskModalState extends State<AddTaskModal> {
  final _formKey = GlobalKey<FormState>();
  final _taskNameController = TextEditingController();
  String _selectedCategory = '';
  DateTime _selectedDate = DateTime.now();
  final Set<String> _selectedWeekdays = {};

  final List<Map<String, dynamic>> categories = [
    {'value': '工作', 'label': '工作', 'color': Colors.yellow[700], 'icon': LucideIcons.briefcase},
    {'value': '學習', 'label': '學習', 'color': Colors.purple, 'icon': LucideIcons.bookOpen},
    {'value': '健康', 'label': '健康', 'color': Colors.blue, 'icon': LucideIcons.heart},
    {'value': '生活', 'label': '生活', 'color': Colors.green, 'icon': LucideIcons.home},
    {'value': '其他', 'label': '其他', 'color': Colors.grey, 'icon': LucideIcons.moreHorizontal},
  ];

  final List<Map<String, String>> templates = [
    {'name': '閱讀30分鐘', 'category': '學習', 'icon': 'book'},
    {'name': '健身運動', 'category': '健康', 'icon': 'dumbbell'},
    {'name': '早睡早起', 'category': '健康', 'icon': 'moon'},
    {'name': '喝水8杯', 'category': '健康', 'icon': 'droplets'},
    {'name': '學習新技能', 'category': '學習', 'icon': 'brain'},
    {'name': '整理房間', 'category': '生活', 'icon': 'home'},
    {'name': '冥想10分鐘', 'category': '健康', 'icon': 'heart'},
    {'name': '寫日記', 'category': '生活', 'icon': 'book'},
    {'name': '運動30分鐘', 'category': '健康', 'icon': 'target'},
    {'name': '看電影', 'category': '生活', 'icon': 'monitor'},
    {'name': '料理烹飪', 'category': '生活', 'icon': 'apple'},
    {'name': '學英文', 'category': '學習', 'icon': 'book'},
  ];

  final List<String> weekdays = ['一', '二', '三', '四', '五', '六', '日'];

  @override
  void initState() {
    super.initState();
    _selectedCategory = categories.first['value']!;
  }

  @override
  void dispose() {
    _taskNameController.dispose();
    super.dispose();
  }

  void _selectTemplate(Map<String, String> template) {
    setState(() {
      _taskNameController.text = template['name']!;
      _selectedCategory = template['category']!;
    });
  }

  void _toggleDaily() {
    setState(() {
      // 如果所有星期都被選中，則取消所有選擇
      if (_selectedWeekdays.length == weekdays.length) {
        _selectedWeekdays.clear();
      } else {
        // 否則選擇所有星期
        _selectedWeekdays.clear();
        _selectedWeekdays.addAll(weekdays);
      }
    });
  }

  void _toggleWeekday(String weekday) {
    setState(() {
      if (_selectedWeekdays.contains(weekday)) {
        _selectedWeekdays.remove(weekday);
      } else {
        _selectedWeekdays.add(weekday);
      }
    });
  }

  String _getCategoryIcon(String category) {
    switch (category) {
      case '工作': return 'briefcase';
      case '學習': return 'book';
      case '健康': return 'heart';
      case '生活': return 'home';
      default: return 'target';
    }
  }

  void _addTask() {
    if (_formKey.currentState!.validate() && _selectedWeekdays.isNotEmpty) {
      final task = Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _taskNameController.text,
        category: _selectedCategory,
        icon: _getCategoryIcon(_selectedCategory),
        color: 'blue',
        weekDays: _selectedWeekdays.map((day) => '星期$day').toList(),
        startDate: _selectedDate.toIso8601String().split('T')[0],
        completedDates: [],
      );
      widget.onAddTask(task);
      Navigator.of(context).pop();
    }
  }

  Color _getCategoryColor(String category) {
    final categoryData = categories.firstWhere(
      (c) => c['value'] == category,
      orElse: () => categories.last,
    );
    return categoryData['color'];
  }

  IconData _getTemplateIcon(String category) {
    // 根據範本的分類返回對應的分類圖標
    switch (category) {
      case '工作':
        return LucideIcons.briefcase;
      case '學習':
        return LucideIcons.bookOpen;
      case '健康':
        return LucideIcons.heart;
      case '生活':
        return LucideIcons.home;
      case '其他':
        return LucideIcons.moreHorizontal;
      default:
        return LucideIcons.checkCircle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxHeight: 600, maxWidth: 400),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          '新增任務',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 範本選擇按鈕
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[300]!),
                            ),
                            child: PopupMenuButton<String>(
                              onSelected: (value) {
                                final template = templates.firstWhere((t) => t['name'] == value);
                                _selectTemplate(template);
                              },
                              color: Colors.white,
                              surfaceTintColor: Colors.white,
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              itemBuilder: (context) => templates.map((template) {
                                return PopupMenuItem<String>(
                                  value: template['name']!,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _getTemplateIcon(template['category']!),
                                          size: 16,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            template['name']!,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[800],
                                              fontWeight: FontWeight.w400,
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                                                             child: Container(
                                 padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                 child: Row(
                                   mainAxisSize: MainAxisSize.min,
                                   children: [
                                     Icon(Icons.list_alt, size: 14, color: Colors.grey[600]),
                                     const SizedBox(width: 4),
                                     Text(
                                       '範本',
                                       style: TextStyle(
                                         fontSize: 12,
                                         color: Colors.grey[600],
                                         fontWeight: FontWeight.w400,
                                         letterSpacing: 0.2,
                                       ),
                                     ),
                                     Icon(Icons.arrow_drop_down, size: 14, color: Colors.grey[600]),
                                   ],
                                 ),
                               ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 任務名稱
                  TextFormField(
                    controller: _taskNameController,
                    decoration: InputDecoration(
                      labelText: '任務名稱',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey[500]!),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      labelStyle: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.2,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.3,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '請輸入任務名稱';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // 分類選擇
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: InputDecoration(
                      labelText: '分類',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey[500]!),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      labelStyle: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.2,
                      ),
                    ),
                    dropdownColor: Colors.white,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.3,
                      color: Colors.black,
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category['value']!,
                        child: Row(
                          children: [
                            Icon(
                              category['icon'],
                              size: 20,
                              color: category['color'],
                            ),
                            const SizedBox(width: 12),
                            Text(category['label']!),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value!;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '請選擇分類';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // 自定義日期選擇器
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: true,
                        builder: (BuildContext context) {
                          return Dialog(
                            backgroundColor: Colors.transparent,
                            child: CustomDatePicker(
                              initialDate: _selectedDate,
                              firstDate: DateTime(2024, 1, 1),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                              onDateSelected: (date) {
                                setState(() {
                                  _selectedDate = date;
                                });
                                Navigator.of(context).pop();
                              },
                            ),
                          );
                        },
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey[50],
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            color: Colors.grey[600],
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '開始日期',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  '${_selectedDate.year}年${_selectedDate.month}月${_selectedDate.day}日',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.grey[500],
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 執行日期
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '執行日期',
                        style: TextStyle(
                          fontSize: 16, 
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2,
                        ),
                      ),
                                                                    // 每日快速選擇 - 移到右側
                       TappableButton(
                         onTap: _toggleDaily,
                         backgroundColor: Colors.grey[100],
                         pressedColor: Colors.grey[600],
                         borderRadius: BorderRadius.circular(8),
                         child: Container(
                           padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                           decoration: BoxDecoration(
                             borderRadius: BorderRadius.circular(8),
                             border: Border.all(
                               color: Colors.grey[300]!,
                             ),
                           ),
                           child: Text(
                             '每日',
                             style: TextStyle(
                               color: Colors.black,
                               fontWeight: FontWeight.w400,
                               fontSize: 12,
                               letterSpacing: 0.2,
                             ),
                             textAlign: TextAlign.center,
                           ),
                         ),
                       ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 個別星期選擇
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: weekdays.map((weekday) {
                      final isSelected = _selectedWeekdays.contains(weekday);
                      return TappableButton(
                        onTap: () => _toggleWeekday(weekday),
                        backgroundColor: isSelected ? Colors.grey[300] : Colors.white,
                        pressedColor: Colors.grey[600],
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? Colors.grey[400]! : Colors.grey[300]!,
                            ),
                          ),
                          child: Text(
                            weekday,
                                                         style: TextStyle(
                               color: Colors.black,
                               fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                               fontSize: 14,
                               letterSpacing: 0.2,
                             ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // 按鈕
                  Row(
                    children: [
                      Expanded(
                        child: TappableButton(
                          onTap: () => Navigator.of(context).pop(),
                          backgroundColor: Colors.white,
                          pressedColor: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[400]!),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '取消',
                              style: TextStyle(color: Colors.grey[600]),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TappableButton(
                          onTap: _addTask,
                          backgroundColor: Colors.grey[800],
                          pressedColor: Colors.grey[900],
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              '新增',
                              style: TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
} 