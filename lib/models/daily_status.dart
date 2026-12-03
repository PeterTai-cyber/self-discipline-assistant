class DailyStatus {
  final String date;
  final int completedTasks;
  final int totalTasks;
  final String status; // 'completed' | 'partial' | 'none'

  DailyStatus({
    required this.date,
    required this.completedTasks,
    required this.totalTasks,
    required this.status,
  });

  factory DailyStatus.fromJson(Map<String, dynamic> json) => DailyStatus(
    date: json['date'],
    completedTasks: json['completedTasks'],
    totalTasks: json['totalTasks'],
    status: json['status'],
  );

  Map<String, dynamic> toJson() => {
    'date': date,
    'completedTasks': completedTasks,
    'totalTasks': totalTasks,
    'status': status,
  };
} 