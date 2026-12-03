import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'custom_date_picker.dart';
import 'tappable_button.dart';

class EditTaskModal extends StatefulWidget {
  final bool isOpen;
  final String? initName;
  final String? initCategory;
  final String? initIcon;
  final List<String>? initWeekDays;
  final String? initStartDate;
  final VoidCallback? onClose;
  final void Function(String name, String category, String icon, List<String> weekDays, String startDate)? onEditTask;
  
  const EditTaskModal({
    Key? key, 
    this.isOpen = false, 
    this.initName, 
    this.initCategory, 
    this.initIcon, 
    this.initWeekDays, 
    this.initStartDate, 
    this.onClose, 
    this.onEditTask
  }) : super(key: key);

  @override
  State<EditTaskModal> createState() => _EditTaskModalState();
}

class _EditTaskModalState extends State<EditTaskModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late String category;
  late String icon;
  late List<String> weekDays;
  late String startDate;
  
  final List<Map<String, dynamic>> categories = [
    {'value': '工作', 'label': '工作', 'color': Colors.yellow[700], 'icon': LucideIcons.briefcase},
    {'value': '學習', 'label': '學習', 'color': Colors.purple, 'icon': LucideIcons.bookOpen},
    {'value': '健康', 'label': '健康', 'color': Colors.blue, 'icon': LucideIcons.heart},
    {'value': '生活', 'label': '生活', 'color': Colors.green, 'icon': LucideIcons.home},
    {'value': '其他', 'label': '其他', 'color': Colors.grey, 'icon': LucideIcons.moreHorizontal},
  ];
  
  final allWeekDays = [
    '一', '二', '三', '四', '五', '六', '日'
  ];



  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initName ?? '');
    category = widget.initCategory ?? '工作';
    icon = widget.initIcon ?? 'briefcase';
    // 轉換週日格式：從"星期一"轉為"一"
    List<String> convertedWeekDays = [];
    if (widget.initWeekDays != null) {
      for (String day in widget.initWeekDays!) {
        if (day.startsWith('星期')) {
          convertedWeekDays.add(day.substring(2)); // 移除"星期"前綴
        } else {
          convertedWeekDays.add(day);
        }
      }
    }
    weekDays = convertedWeekDays;
    // 確保 startDate 有有效值，避免空字串導致 DateTime.parse 錯誤
    startDate = (widget.initStartDate != null && widget.initStartDate!.isNotEmpty) 
        ? widget.initStartDate! 
        : DateTime.now().toIso8601String().split('T')[0];
  }

  @override
  void didUpdateWidget(EditTaskModal oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 當widget更新時，重新設置controller的值
    if (widget.initName != oldWidget.initName) {
      _nameController.text = widget.initName ?? '';
    }
    if (widget.initCategory != oldWidget.initCategory) {
      category = widget.initCategory ?? '工作';
    }
    if (widget.initIcon != oldWidget.initIcon) {
      icon = widget.initIcon ?? 'briefcase';
    }
    if (widget.initStartDate != oldWidget.initStartDate) {
      startDate = (widget.initStartDate != null && widget.initStartDate!.isNotEmpty) 
          ? widget.initStartDate! 
          : DateTime.now().toIso8601String().split('T')[0];
    }
    if (widget.initWeekDays != oldWidget.initWeekDays) {
      List<String> convertedWeekDays = [];
      if (widget.initWeekDays != null) {
        for (String day in widget.initWeekDays!) {
          if (day.startsWith('星期')) {
            convertedWeekDays.add(day.substring(2));
          } else {
            convertedWeekDays.add(day);
          }
        }
      }
      weekDays = convertedWeekDays;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isOpen) return const SizedBox.shrink();
    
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
                          '編輯任務',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: widget.onClose,
                        icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // 任務名稱
                  TextFormField(
                    controller: _nameController,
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
                    onChanged: (value) => setState(() {}),
                    validator: (value) => value == null || value.isEmpty ? '請輸入任務名稱' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  // 分類選擇
                  DropdownButtonFormField<String>(
                    value: categories.any((c) => c['value'] == category) ? category : null,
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
                    items: categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat['value']!,
                        child: Row(
                          children: [
                            Icon(
                              cat['icon'],
                              size: 20,
                              color: cat['color'],
                            ),
                            const SizedBox(width: 12),
                            Text(cat['label']!),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        category = value!;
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
                  
                  // 開始日期選擇
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: true,
                        builder: (BuildContext context) {
                          return Dialog(
                            backgroundColor: Colors.transparent,
                            child: CustomDatePicker(
                              initialDate: DateTime.parse(startDate),
                              firstDate: DateTime(2024, 1, 1),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                              onDateSelected: (date) {
                                setState(() {
                                  startDate = date.toIso8601String().split('T')[0];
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
                                  startDate,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // 執行日期選擇
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '執行日期',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                      // 每日按鈕
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            if (weekDays.length == allWeekDays.length) {
                              weekDays.clear();
                            } else {
                              weekDays.clear();
                              weekDays.addAll(allWeekDays);
                            }
                          });
                        },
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
                    children: allWeekDays.map((weekday) {
                      final isSelected = weekDays.contains(weekday);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              weekDays.remove(weekday);
                            } else {
                              weekDays.add(weekday);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.grey[300] : Colors.white,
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
                  const SizedBox(height: 32),
                  
                  // 按鈕
                  Row(
                    children: [
                      Expanded(
                        child: TappableButton(
                          onTap: widget.onClose,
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
                          onTap: () {
                            if (_formKey.currentState!.validate() && weekDays.isNotEmpty) {
                              // 轉換週日格式：從"一"轉為"星期一"
                              List<String> convertedWeekDays = weekDays.map((day) => '星期$day').toList();
                              widget.onEditTask?.call(_nameController.text, category, icon, convertedWeekDays, startDate);
                              widget.onClose?.call();
                            }
                          },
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
                              '保存修改',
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