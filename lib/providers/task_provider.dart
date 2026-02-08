import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/database_service.dart';
import '../services/preferences_service.dart';

enum TaskSortBy {
  createdAt,
  dueDate,
  priority,
  alphabetical,
}

class TaskProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final PreferencesService _prefs = PreferencesService();

  List<Task> _tasks = [];
  bool _isLoading = false;

  TaskCategory? _filterCategory;
  bool _showCompleted = true;
  TaskSortBy _sortBy = TaskSortBy.createdAt;
  String _searchQuery = '';

  List<Task> get tasks => _getFilteredAndSortedTasks();
  List<Task> get allTasks => _tasks;
  bool get isLoading => _isLoading;

  TaskCategory? get filterCategory => _filterCategory;
  bool get showCompleted => _showCompleted;
  TaskSortBy get sortBy => _sortBy;
  String get searchQuery => _searchQuery;

  int get todayTasksCount {
    final today = DateTime.now();
    return _tasks
        .where(
          (task) =>
              task.createdAt.year == today.year &&
              task.createdAt.month == today.month &&
              task.createdAt.day == today.day,
        )
        .length;
  }

  int get completedTasksCount => _tasks.where((t) => t.isFinished).length;
  
  int get pendingTasksCount => _tasks.where((t) => !t.isFinished).length;
  
  int get overdueTasksCount {
    final now = DateTime.now();
    return _tasks.where((t) => 
      !t.isFinished && 
      t.dueAt != null && 
      t.dueAt!.isBefore(now)
    ).length;
  }
  
  int get highPriorityCount =>
      _tasks.where((t) => !t.isFinished && t.priority == TaskPriority.high).length;

  Map<TaskCategory, int> get tasksByCategory {
    final map = <TaskCategory, int>{};
    for (final category in TaskCategory.values) {
      map[category] = _tasks.where((t) => t.category == category && !t.isFinished).length;
    }
    return map;
  }

  List<Task> _getFilteredAndSortedTasks() {
    var filtered = _tasks.toList();

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((t) =>
        t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        t.description.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    if (_filterCategory != null) {
      filtered = filtered.where((t) => t.category == _filterCategory).toList();
    }

    if (!_showCompleted) {
      filtered = filtered.where((t) => !t.isFinished).toList();
    }

    switch (_sortBy) {
      case TaskSortBy.createdAt:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case TaskSortBy.dueDate:
        filtered.sort((a, b) {
          if (a.dueAt == null && b.dueAt == null) return 0;
          if (a.dueAt == null) return 1;
          if (b.dueAt == null) return -1;
          return a.dueAt!.compareTo(b.dueAt!);
        });
        break;
      case TaskSortBy.priority:
        filtered.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
      case TaskSortBy.alphabetical:
        filtered.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
    }

    filtered.sort((a, b) {
      if (a.isFinished && !b.isFinished) return 1;
      if (!a.isFinished && b.isFinished) return -1;
      return 0;
    });

    return filtered;
  }

  void setFilterCategory(TaskCategory? category) {
    _filterCategory = category;
    notifyListeners();
  }
  
  void setShowCompleted(bool show) {
    _showCompleted = show;
    notifyListeners();
  }
  
  void setSortBy(TaskSortBy sort) {
    _sortBy = sort;
    notifyListeners();
  }
  
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }
  
  void clearFilters() {
    _filterCategory = null;
    _showCompleted = true;
    _sortBy = TaskSortBy.createdAt;
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    _tasks = await _db.getTasks();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    final id = await _db.insertTask(task);
    _tasks.add(task.copyWith(id: id));
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _db.updateTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;

      if (task.isFinished) {
        await _prefs.incrementTasksCompleted();
        await _prefs.updateStreak(true);
      }

      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    await _db.deleteTask(id);
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  Future<void> toggleTaskFinished(int id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _tasks[index];
      final updatedTask = task.copyWith(isFinished: !task.isFinished);
      await updateTask(updatedTask);
    }
  }

  Future<void> toggleTaskImportant(int id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final task = _tasks[index];
      final updatedTask = task.copyWith(isImportant: !task.isImportant);
      await updateTask(updatedTask);
    }
  }
}
