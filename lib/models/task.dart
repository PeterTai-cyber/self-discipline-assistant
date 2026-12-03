class Task {
  final String id;
  final String name;
  final String category;
  final String icon;
  final String color;
  final List<String> weekDays;
  bool completed;
  List<String> completedDates;
  final String startDate;
  final bool isPlaceholder;

  Task({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
    required this.weekDays,
    this.completed = false,
    List<String>? completedDates,
    required this.startDate,
    this.isPlaceholder = false,
  }) : completedDates = completedDates ?? [];

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    name: json['name'],
    category: json['category'],
    icon: json['icon'],
    color: json['color'],
    weekDays: List<String>.from(json['weekDays'] ?? []),
    completed: json['completed'] ?? false,
    completedDates: List<String>.from(json['completedDates'] ?? []),
    startDate: json['startDate'],
    isPlaceholder: json['isPlaceholder'] ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'icon': icon,
    'color': color,
    'weekDays': weekDays,
    'completed': completed,
    'completedDates': completedDates,
    'startDate': startDate,
    'isPlaceholder': isPlaceholder,
  };
} 