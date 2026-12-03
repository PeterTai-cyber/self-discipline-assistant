import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../providers/task_provider.dart';
import '../widgets/add_task_modal.dart';
import '../widgets/delete_confirm_modal.dart';
import '../widgets/edit_task_modal.dart';
import '../widgets/task_icon.dart';
import '../widgets/chat_bubble.dart';
import '../utils/quotes.dart';
import 'dart:math';

class DisciplinePage extends StatefulWidget {
  const DisciplinePage({Key? key}) : super(key: key);

  @override
  State<DisciplinePage> createState() => _DisciplinePageState();
}

class _DisciplinePageState extends State<DisciplinePage> {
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
    _updateQuote();
  }

  void _updateQuote() {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    final allTasks = taskProvider.getAllTasks();
    
    if (allTasks.isEmpty) {
      currentQuote = '還沒有任何任務，讓我們開始制定第一個目標吧！';
    } else {
      // 从专门的自律语录中随机选择
      currentQuote = disciplineQuotes[_random.nextInt(disciplineQuotes.length)];
    }
  }

  void _showAddTaskModal(BuildContext context) {
    showDialog(
      context: context,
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
        final allTasks = taskProvider.getAllTasks();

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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '任務管理',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black, letterSpacing: 0.5),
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
                        // 對話框 - 使用統一的ChatBubble組件
                        ChatBubble(
                          text: currentQuote,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // 任務列表卡片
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
                                padding: EdgeInsets.all(16),
                                child: Text('所有任務', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black)),
                              ),
                              // 任務列表
                              if (allTasks.isNotEmpty) ...[
                                ...allTasks.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final task = entry.value;
                                  return Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                        child: Row(
                                          children: [
                                            TaskIcon(iconName: task.icon, size: 20, category: task.category),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(task.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87)),
                                                  const SizedBox(height: 4),
                                                  Text('開始時間: ${task.startDate}', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            IconButton(
                                              onPressed: () {
                                                setState(() {
                                                  taskToEdit = task.id;
                                                  showEditModal = true;
                                                });
                                              },
                                              icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.black87),
                                              padding: const EdgeInsets.all(8),
                                              constraints: const BoxConstraints(),
                                            ),
                                            IconButton(
                                              onPressed: () {
                                                setState(() {
                                                  taskToDelete = task.id;
                                                  showDeleteModal = true;
                                                });
                                              },
                                              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.black87),
                                              padding: const EdgeInsets.all(8),
                                              constraints: const BoxConstraints(),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (index < allTasks.length - 1)
                                        Divider(height: 1, color: Colors.grey[200], indent: 16, endIndent: 16),
                                    ],
                                  );
                                }),
                              ] else ...[
                                // 🔧 空狀態：給一個最小高度，和有任務時的卡片視覺一致
                                ConstrainedBox(
                                  constraints: const BoxConstraints(minHeight: 200), // 想更高可改 220~240
                                  child: Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.inbox_outlined, size: 28, color: Colors.grey[500]),
                                          const SizedBox(height: 8),
                                          Text(
                                            '你還沒有任何任務',
                                            style: TextStyle(fontSize: 15, color: Colors.grey[600], fontWeight: FontWeight.w500),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 10),
                                          // （可選）加一個快速建立按鈕
                                          TextButton.icon(
                                            onPressed: () => _showAddTaskModal(context),
                                            icon: const Icon(Icons.add, size: 16),
                                            label: const Text('新增任務'),
                                            style: TextButton.styleFrom(foregroundColor: Colors.black87),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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
} 