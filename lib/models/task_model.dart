enum TaskCategory {
  work,
  personal,
  study,
  health,
  other,
}

enum TaskPriority {
  low,
  medium,
  high,
}

class Task {
  final int? id;
  final String title;
  final String description;
  bool isImportant;
  bool isFinished;
  final DateTime createdAt;
  final DateTime? dueAt;
  final TaskCategory category;
  final TaskPriority priority;

  Task({
    this.id,
    required this.title,
    required this.description,
    this.isImportant = false,
    this.isFinished = false,
    required this.createdAt,
    this.dueAt,
    this.category = TaskCategory.other,
    this.priority = TaskPriority.medium,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isImportant': isImportant ? 1 : 0,
      'isFinished': isFinished ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'dueAt': dueAt?.toIso8601String(),
      'category': category.index,
      'priority': priority.index,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      isImportant: map['isImportant'] == 1,
      isFinished: map['isFinished'] == 1,
      createdAt: DateTime.parse(map['createdAt']),
      dueAt: map['dueAt'] != null ? DateTime.parse(map['dueAt']) : null,
      category: TaskCategory.values[map['category'] ?? 4],
      priority: TaskPriority.values[map['priority'] ?? 1],
    );
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    bool? isImportant,
    bool? isFinished,
    DateTime? createdAt,
    DateTime? dueAt,
    TaskCategory? category,
    TaskPriority? priority,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isImportant: isImportant ?? this.isImportant,
      isFinished: isFinished ?? this.isFinished,
      createdAt: createdAt ?? this.createdAt,
      dueAt: dueAt ?? this.dueAt,
      category: category ?? this.category,
      priority: priority ?? this.priority,
    );
  }
}
