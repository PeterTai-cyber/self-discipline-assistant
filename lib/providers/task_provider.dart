import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/task.dart';
import '../models/daily_status.dart';

class TaskProvider extends ChangeNotifier {
  // 任務列表 - 儲存所有用戶創建的任務
  final List<Task> _tasks = [];
  
  // 每日狀態列表 - 儲存365天的每日任務完成狀態
  // 每個 DailyStatus 包含：
  // - date: 日期字符串 (例如：'2025-01-15')
  // - completedTasks: 該日完成的任務數量
  // - totalTasks: 該日總任務數量
  // - status: 完成狀態 ('completed', 'partial', 'none')
  // 用途：為日曆區提供每個日期的視覺狀態顯示
  final List<DailyStatus> _dailyStatuses = [];
  
  static const String _installTimeKey = 'app_install_time';
  static const String _tasksKey = 'user_tasks';

  // 取得任務列表的副本（避免外部直接修改）
  List<Task> get tasks => List.from(_tasks);
  
  // 取得每日狀態列表的副本（供日曆區顯示使用）
  List<DailyStatus> get dailyStatuses => List.from(_dailyStatuses);

  TaskProvider() {
    _initializeInstallTime();
    _loadTasks();
  }

  // 初始化安裝時間
  Future<void> _initializeInstallTime() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_installTimeKey)) {
      // 如果沒有安裝時間記錄，設置為當前時間
      final installTime = DateTime.now().toIso8601String().split('T')[0];
      await prefs.setString(_installTimeKey, installTime);
    }
  }

  // 獲取安裝時間
  Future<String> _getInstallTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_installTimeKey) ?? DateTime.now().toIso8601String().split('T')[0];
  }

  // 載入儲存的任務
  Future<void> _loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getString(_tasksKey);
      
      if (tasksJson != null) {
        final List<dynamic> tasksList = json.decode(tasksJson);
        _tasks.clear();
        _tasks.addAll(tasksList.map((taskJson) => Task.fromJson(taskJson)).toList());
        print('載入了 ${_tasks.length} 個任務'); // 調試信息
      } else {
        print('沒有找到儲存的任務，使用空列表'); // 調試信息
      }
      
      _updateDailyStatuses();
    } catch (e) {
      print('載入任務時發生錯誤: $e'); // 錯誤處理
      _tasks.clear();
      _updateDailyStatuses();
    }
  }

  // 保存任務到本地儲存
  Future<void> _saveTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = json.encode(_tasks.map((task) => task.toJson()).toList());
      await prefs.setString(_tasksKey, tasksJson);
      print('已保存 ${_tasks.length} 個任務'); // 調試信息
    } catch (e) {
      print('保存任務時發生錯誤: $e'); // 錯誤處理
    }
  }



  // 獲取所有任務
  List<Task> getAllTasks() {
    return List.from(_tasks);
  }

  // 根據 ID 獲取任務
  Task? getTaskById(String id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  // 獲取指定日期的任務
  List<Task> getTasksForDate(String dateString) {
    final date = DateTime.parse(dateString);
    final weekday = _getWeekdayName(date.weekday);
    
    return _tasks.where((task) {
      // 檢查任務是否在指定日期有效（考慮開始日期）
      final taskStartDate = DateTime.parse(task.startDate);
      final isAfterStartDate = date.isAfter(taskStartDate.subtract(const Duration(days: 1)));
      
      return task.weekDays.contains(weekday) && isAfterStartDate;
    }).map((task) {
      // 創建任務副本並設置當前日期的完成狀態
      return Task(
        id: task.id,
        name: task.name,
        category: task.category,
        icon: task.icon,
        color: task.color,
        weekDays: task.weekDays,
        startDate: task.startDate,
        completed: task.completedDates.contains(dateString),
        completedDates: task.completedDates,
      );
    }).toList();
  }

  // 獲取所有每日狀態
  List<DailyStatus> getAllDailyStatuses() {
    return List.from(_dailyStatuses);
  }

  // 新增任務
  Future<void> addTask(String name, String category, String icon, List<String> weekDays, {String? startDate}) async {
    final taskStartDate = startDate ?? await _getInstallTime();
    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      category: category,
      icon: icon,
      color: 'blue',
      weekDays: weekDays,
      startDate: taskStartDate,
    );
    
    _tasks.add(newTask);
    _updateDailyStatuses();
    await _saveTasks(); // 保存到本地儲存
    notifyListeners();
  }

  // 更新任務
  Future<void> updateTask(String id, String name, String category, String icon, List<String> weekDays, String startDate) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == id);
    if (taskIndex != -1) {
      _tasks[taskIndex] = Task(
        id: id,
        name: name,
        category: category,
        icon: icon,
        color: _tasks[taskIndex].color,
        weekDays: weekDays,
        startDate: startDate,
        completed: _tasks[taskIndex].completed,
        completedDates: _tasks[taskIndex].completedDates,
      );
      _updateDailyStatuses();
      await _saveTasks(); // 保存到本地儲存
      notifyListeners();
    }
  }

  // 刪除任務
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((task) => task.id == id);
    _updateDailyStatuses();
    await _saveTasks(); // 保存到本地儲存
    notifyListeners();
  }

  // 切換任務完成狀態
  Future<void> toggleTaskCompletion(String taskId, String dateString) async {
    final task = getTaskById(taskId);
    if (task != null) {
      if (task.completedDates.contains(dateString)) {
        task.completedDates.remove(dateString);
      } else {
        task.completedDates.add(dateString);
      }
      task.completed = task.completedDates.contains(dateString);
      _updateDailyStatuses();
      await _saveTasks(); // 保存到本地儲存
      notifyListeners();
    }
  }

  // 更新每日狀態 - 重新計算整年的每日任務完成狀態
  // 當任務被新增、刪除、或完成狀態改變時調用
  // 會重新生成完整的2025年數據庫，確保日曆區顯示正確
  void _updateDailyStatuses() {
    _generateFullYearDatabase(2025);
  }

  // 生成完整的年度數據庫 - 核心方法
  // 功能：為整年365天的每一天計算任務完成狀態
  // 過程：
  // 1. 清空現有的 _dailyStatuses
  // 2. 遍歷整年的每一天
  // 3. 為每一天計算該日期的任務完成情況
  // 4. 生成 DailyStatus 對象存入 _dailyStatuses
  // 用途：提供給日曆區顯示每日的完成狀態（綠/黃/灰色圓點）
  void _generateFullYearDatabase(int year) {
    _dailyStatuses.clear();
    
    // 遍歷整年12個月
    for (int month = 1; month <= 12; month++) {
      final lastDay = DateTime(year, month + 1, 0);
      final daysInMonth = lastDay.day;
      
      // 遍歷該月的每一天
      for (int day = 1; day <= daysInMonth; day++) {
        final date = DateTime(year, month, day);
        final dateString = '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        
        // 獲取該日期應該執行的所有任務
        // 這些任務來自用戶創建的任務，根據開始日期和執行星期過濾
        final tasksForDate = getTasksForDate(dateString);
        int completedTasks = 0;
        
        // 計算該日期已完成的任務數量
        for (final task in tasksForDate) {
          if (task.completedDates.contains(dateString)) {
            completedTasks++;
          }
        }
        
        final totalTasks = tasksForDate.length;
        
        // 根據完成情況決定狀態
        // - 'completed': 全部完成（綠色）
        // - 'partial': 部分完成（黃色）  
        // - 'none': 無任務或全未完成（灰色）
        String status = 'none';
        if (totalTasks > 0) {
          if (completedTasks == totalTasks) {
            status = 'completed';
          } else if (completedTasks > 0) {
            status = 'partial';
          }
        }
        
        // 創建該日期的狀態對象並加入列表
        _dailyStatuses.add(DailyStatus(
          date: dateString,
          completedTasks: completedTasks,
          totalTasks: totalTasks,
          status: status,
        ));
      }
    }
  }

  // 公開方法：更新特定月份的數據
  void updateDailyStatusesForMonth(int year, int month) {
    // 重新生成完整數據庫
    _generateFullYearDatabase(2025);
    notifyListeners();
  }

  // 獲取星期名稱
  String _getWeekdayName(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return '星期一';
      case DateTime.tuesday:
        return '星期二';
      case DateTime.wednesday:
        return '星期三';
      case DateTime.thursday:
        return '星期四';
      case DateTime.friday:
        return '星期五';
      case DateTime.saturday:
        return '星期六';
      case DateTime.sunday:
        return '星期日';
      default:
        return '星期一';
    }
  }
} 