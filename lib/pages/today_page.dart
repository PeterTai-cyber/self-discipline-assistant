import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'dart:math';
import '../providers/task_provider.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/circular_progress.dart';
import '../widgets/monthly_calendar.dart';
import '../widgets/add_task_modal.dart';
import '../widgets/delete_confirm_modal.dart';
import '../widgets/edit_task_modal.dart';
import '../widgets/task_icon.dart';
import '../utils/quotes.dart';

class TodayPage extends StatefulWidget {
  const TodayPage({Key? key}) : super(key: key);

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  String selectedDate = DateTime.now().toIso8601String().split('T')[0];
  DateTime currentMonth = DateTime.now();
  bool showAddModal = false;
  bool showDeleteModal = false;
  bool showEditModal = false;
  String? taskToDelete;
  String? taskToEdit;
  String currentQuote = '';
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    // 初始化時更新當前月份的日曆數據
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      taskProvider.updateDailyStatusesForMonth(currentMonth.year, currentMonth.month);
    });
  }



  void _showAddTaskModal(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AddTaskModal(
        onAddTask: (task) async {
          final taskProvider = Provider.of<TaskProvider>(context, listen: false);
          await taskProvider.addTask(task.name, task.category, task.icon, task.weekDays, startDate: task.startDate);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildMainContent(),
        // 彈窗層
        DeleteConfirmModal(
          isOpen: showDeleteModal,
          taskName: taskToDelete != null ? 
            Provider.of<TaskProvider>(context, listen: false).getTaskById(taskToDelete!)?.name ?? '' : '',
          onConfirm: () async {
            if (taskToDelete != null) {
              final taskProvider = Provider.of<TaskProvider>(context, listen: false);
              await taskProvider.deleteTask(taskToDelete!);
            }
            setState(() {
              showDeleteModal = false;
              taskToDelete = null;
            });
          },
          onCancel: () => setState(() {
            showDeleteModal = false;
            taskToDelete = null;
          }),
        ),
        EditTaskModal(
          isOpen: showEditModal,
          initName: taskToEdit != null ? 
            Provider.of<TaskProvider>(context, listen: false).getTaskById(taskToEdit!)?.name : '',
          initCategory: taskToEdit != null ? 
            Provider.of<TaskProvider>(context, listen: false).getTaskById(taskToEdit!)?.category : '',
          initIcon: taskToEdit != null ? 
            Provider.of<TaskProvider>(context, listen: false).getTaskById(taskToEdit!)?.icon : '',
          initWeekDays: taskToEdit != null ? 
            Provider.of<TaskProvider>(context, listen: false).getTaskById(taskToEdit!)?.weekDays : [],
          initStartDate: taskToEdit != null ? 
            Provider.of<TaskProvider>(context, listen: false).getTaskById(taskToEdit!)?.startDate : null,
          onClose: () => setState(() {
            showEditModal = false;
            taskToEdit = null;
          }),
          onEditTask: (name, category, icon, weekDays, startDate) async {
            if (taskToEdit != null) {
              final taskProvider = Provider.of<TaskProvider>(context, listen: false);
              await taskProvider.updateTask(taskToEdit!, name, category, icon, weekDays, startDate);
            }
          },
        ),
      ],
    );
  }

  Widget _buildMainContent() {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final todayTasks = taskProvider.getTasksForDate(selectedDate);
        final completedTasks = todayTasks.where((task) => task.completed).length;
        final totalTasks = todayTasks.length;
        final progress = totalTasks > 0 ? ((completedTasks / totalTasks) * 100).clamp(0.0, 100.0) : 0.0;
        print('📊 Progress計算: 完成=$completedTasks, 總數=$totalTasks, 進度=${progress.toStringAsFixed(1)}%');
        final isToday = selectedDate == DateTime.now().toIso8601String().split('T')[0];
        final dateLabel = isToday ? 'Today' : selectedDate.replaceAll('-', '/');

        // 在Consumer內部計算當前語錄，確保UI會更新
        // 只有兩種情況：全部完成 vs 其他所有情況
        String displayQuote;
        if (totalTasks > 0 && completedTasks == totalTasks) {
          // 全部任務完成時顯示讚美語錄
          displayQuote = praiseQuotes[_random.nextInt(praiseQuotes.length)];
        } else {
          // 其他所有情況（沒任務、部分完成、未完成）顯示一般語錄
          displayQuote = dailyQuotes[_random.nextInt(dailyQuotes.length)];
        }

        return Scaffold(
          backgroundColor: Colors.grey[100],
          body: SafeArea(
            child: Column(
              children: [
                // 日期顯示欄
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        dateLabel,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black, letterSpacing: 0.5),
                      ),
                      IconButton(
                        onPressed: () => _showAddTaskModal(context),
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.black),
                          ),
                          child: const Icon(LucideIcons.plus, size: 20, color: Colors.white),
                        ),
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
                        // 圓環進度 - 卡片設計
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Column(
                              children: [
                                CircularProgress(
                                  percentage: progress,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '已完成 $completedTasks/$totalTasks 項任務',
                                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // 對話框 - 使用統一的ChatBubble組件
                        ChatBubble(
                          key: ValueKey(displayQuote), // 確保語錄變化時重新建構
                          text: displayQuote,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // 任務清單 - 完全仿造圖片設計
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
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
                              // 標題
                              const Padding(
                                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                                child: Text('今日任務', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                              ),
                              // 任務列表
                              if (todayTasks.isNotEmpty) ...[
                                ...todayTasks.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final task = entry.value;
                                  return Column(
                                    children: [
                                      InkWell(
                                        onTap: () async {
                                          await taskProvider.toggleTaskCompletion(task.id, selectedDate);
                                          // TaskProvider會自動觸發Consumer重建，語錄會自動更新
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                          child: Row(
                                            children: [
                                              // Checkbox
                                              Container(
                                                padding: const EdgeInsets.all(8),
                                                child: Container(
                                                  width: 20,
                                                  height: 20,
                                                  decoration: BoxDecoration(
                                                    color: task.completed ? Colors.black : Colors.white,
                                                    border: Border.all(
                                                      color: task.completed ? Colors.black : Colors.grey[400]!,
                                                      width: 1.5,
                                                    ),
                                                    borderRadius: BorderRadius.circular(4),
                                                  ),
                                                  child: task.completed
                                                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                                                      : null,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              // 任務圖標
                                              Opacity(
                                                opacity: task.completed ? 0.5 : 1.0,
                                                child: TaskIcon(iconName: task.icon, size: 16, category: task.category),
                                              ),
                                              const SizedBox(width: 8),
                                              // 任務名稱
                                              Expanded(
                                                child: Text(
                                                  task.name,
                                                  style: TextStyle(
                                                    fontSize: 17,
                                                    decoration: task.completed ? TextDecoration.lineThrough : null,
                                                    color: task.completed ? Colors.grey[500] : Colors.black87,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              // 分類標籤
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: _getCategoryColor(task.category).withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  task.category,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: _getCategoryColor(task.category),
                                                    fontWeight: FontWeight.w500,
                                                    letterSpacing: 0.3,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (index < todayTasks.length)
                                        Divider(height: 1, color: Colors.grey[200], indent: 16, endIndent: 16),
                                    ],
                                  );
                                }),
                              ] else ...[
                                const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('今天沒有任務', style: TextStyle(fontSize: 14, color: Colors.grey)),
                                ),
                              ],
                              // 新增任務
                              InkWell(
                                onTap: () => _showAddTaskModal(context),
                                child: Column(
                                  children: [
                                    if (todayTasks.isNotEmpty)
                                      Divider(height: 1, color: Colors.grey[200], indent: 16, endIndent: 16),
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          Icon(Icons.add, color: Colors.grey[400], size: 20),
                                          const SizedBox(width: 12),
                                          Text('新增任務...', style: TextStyle(color: Colors.grey[400], fontSize: 15)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // 月曆 - 調整大小
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        currentMonth = DateTime(currentMonth.year, currentMonth.month - 1);
                                        // 更新日曆數據為新的月份
                                        taskProvider.updateDailyStatusesForMonth(currentMonth.year, currentMonth.month);
                                      });
                                    },
                                    icon: const Icon(Icons.chevron_left),
                                  ),
                                  Text(
                                    '${currentMonth.year}年${currentMonth.month}月',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        currentMonth = DateTime(currentMonth.year, currentMonth.month + 1);
                                        // 更新日曆數據為新的月份
                                        taskProvider.updateDailyStatusesForMonth(currentMonth.year, currentMonth.month);
                                      });
                                    },
                                    icon: const Icon(Icons.chevron_right),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // 使用 Consumer 確保日曆數據變化時正確更新 UI
                              Consumer<TaskProvider>(
                                builder: (context, provider, child) {
                                  final dailyStatuses = provider.getAllDailyStatuses();
                                  return MonthlyCalendar(
                                    dailyStatuses: dailyStatuses,
                                    selectedDate: selectedDate,
                                    currentMonth: currentMonth, // 傳入當前月份
                                    onDateSelect: (date) {
                                      setState(() {
                                        selectedDate = date;
                                      });
                                    },
                                  );
                                },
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

  Widget _buildTaskItem(task, TaskProvider taskProvider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ListTile(
        leading: Checkbox(
          value: task.completed,
          onChanged: (value) async {
            await taskProvider.toggleTaskCompletion(task.id, selectedDate);
          },
          activeColor: Colors.green[300], // 更柔和的綠色
          checkColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        title: Text(
          task.name,
          style: TextStyle(
            fontSize: 16,
            decoration: task.completed ? TextDecoration.lineThrough : null,
            color: task.completed ? Colors.grey : Colors.black,
          ),
        ),
        subtitle: Container(
          margin: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              TaskIcon(iconName: task.icon, size: 16, category: task.category),
              const SizedBox(width: 4),
              Text(
                task.category,
                style: TextStyle(fontSize: 12, color: _getCategoryColor(task.category)),
              ),
            ],
          ),
        ),
        trailing: PopupMenuButton<String>(
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('編輯')),
            const PopupMenuItem(value: 'delete', child: Text('刪除')),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              setState(() {
                taskToEdit = task.id;
                showEditModal = true;
              });
            } else if (value == 'delete') {
              setState(() {
                taskToDelete = task.id;
                showDeleteModal = true;
              });
            }
          },
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case '工作': return Colors.yellow[700]!;
      case '學習': return Colors.purple;
      case '健康': return Colors.blue;
      case '生活': return Colors.green;
      case '閱讀': return Colors.purple;
      case '運動': return Colors.green;
      default: return Colors.grey;
    }
  }

  Widget _buildSimpleTaskCard(task, TaskProvider taskProvider) {
    return InkWell(
      onTap: () {
        taskProvider.toggleTaskCompletion(task.id, selectedDate);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: task.completed ? Colors.grey[50] : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: task.completed ? Colors.grey[200]! : Colors.grey[300]!,
            width: task.completed ? 1 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 1,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            // 完成狀態指示器
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: task.completed ? Colors.green[400] : Colors.grey[400],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            // 任務圖標
            TaskIcon(iconName: task.icon, size: 16, category: task.category),
            const SizedBox(width: 8),
            // 任務名稱
            Expanded(
              child: Text(
                task.name,
                style: TextStyle(
                  fontSize: 14,
                  decoration: task.completed ? TextDecoration.lineThrough : null,
                  color: task.completed ? Colors.grey[600] : Colors.black87,
                ),
              ),
            ),
            // 分類標籤
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _getCategoryColor(task.category).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  task.category,
                  style: TextStyle(
                    fontSize: 11,
                    color: _getCategoryColor(task.category),
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 4), // 減少間距
            // 選單按鈕
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, size: 16, color: Colors.grey[600]),
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('編輯')),
                const PopupMenuItem(value: 'delete', child: Text('刪除')),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  setState(() {
                    taskToEdit = task.id;
                    showEditModal = true;
                  });
                } else if (value == 'delete') {
                  setState(() {
                    taskToDelete = task.id;
                    showDeleteModal = true;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }
} 