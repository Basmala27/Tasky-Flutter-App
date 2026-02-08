import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/task_card.dart';
import '../widgets/empty_state.dart';

class TasksScreen extends StatefulWidget {
  final bool openAdd;
  const TasksScreen({super.key, this.openAdd = false});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime? _selectedDue;
  bool _isImportant = false;
  TaskCategory _selectedCategory = TaskCategory.other;
  TaskPriority _selectedPriority = TaskPriority.medium;
  final NotificationService _notifications = NotificationService();
  
  bool _showSearch = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.openAdd) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showAddModal(context),
      );
    }
  }

  void _showAddModal(BuildContext ctx, {Task? editTask}) {
    // Reset or set state when opening modal
    setState(() {
      if (editTask != null) {
        _titleController.text = editTask.title;
        _descController.text = editTask.description;
        _selectedDue = editTask.dueAt;
        _isImportant = editTask.isImportant;
        _selectedCategory = editTask.category;
        _selectedPriority = editTask.priority;
      } else {
        _titleController.clear();
        _descController.clear();
        _selectedDue = null;
        _isImportant = false;
        _selectedCategory = TaskCategory.other;
        _selectedPriority = TaskPriority.medium;
      }
    });

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (c) => StatefulBuilder(
        builder: (context, setModalState) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          
          return Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppTheme.radiusXLarge),
              ),
            ),
            padding: EdgeInsets.only(
              left: AppTheme.spacingM,
              right: AppTheme.spacingM,
              top: AppTheme.spacingM,
              bottom: MediaQuery.of(c).viewInsets.bottom + AppTheme.spacingM,
            ),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark 
                              ? AppColors.textSecondaryDark 
                              : AppColors.textSecondaryLight,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Title
                    Text(
                      editTask != null ? "Edit Task" : "Add New Task",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Task Title Field
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: "Task Title",
                        hintText: "What do you need to do?",
                        prefixIcon: const Icon(Icons.edit_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        if (value.trim().length < 3) {
                          return 'Title must be at least 3 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    
                    // Description Field
                    TextFormField(
                      controller: _descController,
                      decoration: InputDecoration(
                        labelText: "Description (optional)",
                        hintText: "Add some details...",
                        prefixIcon: const Icon(Icons.description_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                        ),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    
                    // Category Selection
                    Text(
                      'Category',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: TaskCategory.values.map((category) {
                          final isSelected = _selectedCategory == category;
                          final color = _getCategoryColor(category);
                          return Padding(
                            padding: const EdgeInsets.only(right: AppTheme.spacingS),
                            child: ChoiceChip(
                              label: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getCategoryIcon(category),
                                    size: 16,
                                    color: isSelected ? Colors.white : color,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    category.name[0].toUpperCase() + category.name.substring(1),
                                  ),
                                ],
                              ),
                              selected: isSelected,
                              selectedColor: color,
                              onSelected: (selected) {
                                setModalState(() {
                                  _selectedCategory = category;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    
                    // Priority Selection
                    Text(
                      'Priority',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    Row(
                      children: TaskPriority.values.map((priority) {
                        final isSelected = _selectedPriority == priority;
                        final color = _getPriorityColor(priority);
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              label: Text(
                                priority.name[0].toUpperCase() + priority.name.substring(1),
                              ),
                              selected: isSelected,
                              selectedColor: color,
                              onSelected: (selected) {
                                setModalState(() {
                                  _selectedPriority = priority;
                                });
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    
                    // Important & Due Date Row
                    Row(
                      children: [
                        Expanded(
                          child: CheckboxListTile(
                            value: _isImportant,
                            onChanged: (v) {
                              setModalState(() {
                                _isImportant = v ?? false;
                              });
                            },
                            title: const Text('Mark as important'),
                            controlAffinity: ListTileControlAffinity.leading,
                            contentPadding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                    
                    // Due Date
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spacingM),
                      decoration: BoxDecoration(
                        color: isDark 
                            ? AppColors.cardDark 
                            : AppColors.backgroundLight,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            color: _selectedDue != null 
                                ? AppColors.primary 
                                : (isDark 
                                    ? AppColors.textSecondaryDark 
                                    : AppColors.textSecondaryLight),
                            size: 20,
                          ),
                          const SizedBox(width: AppTheme.spacingM),
                          Expanded(
                            child: Text(
                              _selectedDue == null
                                  ? 'No due date set'
                                  : 'Due: ${_formatDateTime(_selectedDue!)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: _selectedDue != null 
                                    ? null 
                                    : (isDark 
                                        ? AppColors.textSecondaryDark 
                                        : AppColors.textSecondaryLight),
                              ),
                            ),
                          ),
                          if (_selectedDue != null)
                            IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                setModalState(() {
                                  _selectedDue = null;
                                });
                              },
                              visualDensity: VisualDensity.compact,
                            ),
                          TextButton(
                            onPressed: () => _pickDueDate(c, setModalState),
                            child: Text(_selectedDue == null ? 'Set' : 'Change'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingL),
                    
                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(c);
                            },
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingM),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () => _saveTask(c, editTask),
                            child: Text(editTask != null ? 'Save Changes' : 'Add Task'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveTask(BuildContext ctx, Task? editTask) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    
    if (editTask != null) {
      final updatedTask = editTask.copyWith(
        title: title,
        description: _descController.text.trim(),
        isImportant: _isImportant,
        dueAt: _selectedDue,
        category: _selectedCategory,
        priority: _selectedPriority,
      );
      await taskProvider.updateTask(updatedTask);
    } else {
      final newTask = Task(
        title: title,
        description: _descController.text.trim(),
        isImportant: _isImportant,
        createdAt: DateTime.now(),
        dueAt: _selectedDue,
        category: _selectedCategory,
        priority: _selectedPriority,
      );
      await taskProvider.addTask(newTask);
    }

    // Send notification if due date is set
    if (_selectedDue != null && editTask == null) {
      await _notifications.showTaskReminder(title);
    }

    if (!mounted) return;

    // Show snackbar feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(editTask != null ? 'Task updated!' : 'Task added successfully!'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        ),
      ),
    );

    Navigator.pop(context);
  }

  Future<void> _pickDueDate(BuildContext ctx, StateSetter setModalState) async {
    final date = await showDatePicker(
      context: ctx,
      initialDate: _selectedDue ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDue ?? DateTime.now()),
    );

    setModalState(() {
      _selectedDue = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? 12,
        time?.minute ?? 0,
      );
    });
    setState(() {});
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final taskDate = DateTime(dt.year, dt.month, dt.day);

    String dateStr;
    if (taskDate == today) {
      dateStr = 'Today';
    } else if (taskDate == tomorrow) {
      dateStr = 'Tomorrow';
    } else {
      dateStr = '${dt.day}/${dt.month}/${dt.year}';
    }

    return '$dateStr at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Color _getCategoryColor(TaskCategory category) {
    switch (category) {
      case TaskCategory.work:
        return AppColors.categoryWork;
      case TaskCategory.personal:
        return AppColors.categoryPersonal;
      case TaskCategory.study:
        return AppColors.categoryStudy;
      case TaskCategory.health:
        return AppColors.categoryHealth;
      case TaskCategory.other:
        return AppColors.categoryOther;
    }
  }

  IconData _getCategoryIcon(TaskCategory category) {
    switch (category) {
      case TaskCategory.work:
        return Icons.work_outline;
      case TaskCategory.personal:
        return Icons.person_outline;
      case TaskCategory.study:
        return Icons.school_outlined;
      case TaskCategory.health:
        return Icons.favorite_outline;
      case TaskCategory.other:
        return Icons.more_horiz;
    }
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  void _showFilterBottomSheet(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context, listen: false);
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;
            
            return Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppTheme.radiusXLarge),
                ),
              ),
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark 
                            ? AppColors.textSecondaryDark 
                            : AppColors.textSecondaryLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingL),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter & Sort',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          taskProvider.clearFilters();
                          Navigator.pop(ctx);
                        },
                        child: const Text('Clear All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  
                  // Category Filter
                  Text(
                    'Category',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('All'),
                          selected: taskProvider.filterCategory == null,
                          onSelected: (_) {
                            taskProvider.setFilterCategory(null);
                            setModalState(() {});
                          },
                        ),
                        const SizedBox(width: AppTheme.spacingS),
                        ...TaskCategory.values.map((category) {
                          return Padding(
                            padding: const EdgeInsets.only(right: AppTheme.spacingS),
                            child: FilterChip(
                              label: Text(
                                category.name[0].toUpperCase() + category.name.substring(1),
                              ),
                              selected: taskProvider.filterCategory == category,
                              selectedColor: _getCategoryColor(category).withAlpha(77),
                              onSelected: (_) {
                                taskProvider.setFilterCategory(
                                  taskProvider.filterCategory == category ? null : category,
                                );
                                setModalState(() {});
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  
                  // Sort Options
                  Text(
                    'Sort By',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                  Wrap(
                    spacing: AppTheme.spacingS,
                    children: TaskSortBy.values.map((sort) {
                      return ChoiceChip(
                        label: Text(_getSortLabel(sort)),
                        selected: taskProvider.sortBy == sort,
                        onSelected: (_) {
                          taskProvider.setSortBy(sort);
                          setModalState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  
                  // Show completed toggle
                  SwitchListTile(
                    title: const Text('Show completed tasks'),
                    value: taskProvider.showCompleted,
                    onChanged: (value) {
                      taskProvider.setShowCompleted(value);
                      setModalState(() {});
                    },
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  
                  // Apply button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Apply Filters'),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _getSortLabel(TaskSortBy sort) {
    switch (sort) {
      case TaskSortBy.createdAt:
        return 'Date Created';
      case TaskSortBy.dueDate:
        return 'Due Date';
      case TaskSortBy.priority:
        return 'Priority';
      case TaskSortBy.alphabetical:
        return 'Alphabetical';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final taskProvider = context.watch<TaskProvider>();
    final tasks = taskProvider.tasks;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Tasks',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: AppTheme.spacingXS),
                            Text(
                              '${taskProvider.pendingTasksCount} pending, ${taskProvider.completedTasksCount} completed',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark 
                                    ? AppColors.textSecondaryDark 
                                    : AppColors.textSecondaryLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() => _showSearch = !_showSearch);
                          if (!_showSearch) {
                            _searchController.clear();
                            taskProvider.setSearchQuery('');
                          }
                        },
                        icon: Icon(
                          _showSearch ? Icons.close : Icons.search,
                          color: AppColors.primary,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showFilterBottomSheet(context),
                        icon: Badge(
                          isLabelVisible: taskProvider.filterCategory != null || 
                                          !taskProvider.showCompleted,
                          child: const Icon(
                            Icons.filter_list,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  // Search bar
                  if (_showSearch) ...[
                    const SizedBox(height: AppTheme.spacingM),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Search tasks...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  taskProvider.setSearchQuery('');
                                },
                              )
                            : null,
                      ),
                      onChanged: (value) {
                        taskProvider.setSearchQuery(value);
                      },
                    ).animate().fadeIn(duration: 200.ms).slideY(begin: -0.2, end: 0),
                  ],
                ],
              ),
            ).animate().fadeIn(duration: 300.ms),
            
            // Task List
            Expanded(
              child: taskProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : tasks.isEmpty
                      ? EmptyState(
                          icon: Icons.task_alt,
                          title: taskProvider.searchQuery.isNotEmpty
                              ? 'No tasks found'
                              : 'No tasks yet!',
                          subtitle: taskProvider.searchQuery.isNotEmpty
                              ? 'Try a different search term'
                              : 'Tap the + button to add your first task',
                          actionLabel: taskProvider.searchQuery.isEmpty 
                              ? 'Add Task' 
                              : null,
                          onAction: taskProvider.searchQuery.isEmpty
                              ? () => _showAddModal(context)
                              : null,
                        )
                      : RefreshIndicator(
                          onRefresh: () => taskProvider.loadTasks(),
                          color: AppColors.primary,
                          child: ListView.builder(
                            padding: const EdgeInsets.only(
                              bottom: 100, // Space for FAB
                            ),
                            itemCount: tasks.length,
                            itemBuilder: (context, index) {
                              final task = tasks[index];
                              return TaskCard(
                                task: task,
                                index: index,
                                onTap: () => _showAddModal(context, editTask: task),
                                onToggleComplete: () {
                                  taskProvider.toggleTaskFinished(task.id!);
                                },
                                onToggleImportant: () {
                                  taskProvider.toggleTaskImportant(task.id!);
                                },
                                onDelete: () {
                                  taskProvider.deleteTask(task.id!);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text('Task deleted'),
                                      backgroundColor: AppColors.error,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppTheme.radiusMedium,
                                        ),
                                      ),
                                      action: SnackBarAction(
                                        label: 'Undo',
                                        textColor: Colors.white,
                                        onPressed: () {
                                          // Re-add task (simplified - in production you'd store the task before deleting)
                                          taskProvider.addTask(task);
                                        },
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
          boxShadow: AppColors.elevatedShadow,
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddModal(context),
          backgroundColor: Colors.transparent,
          elevation: 0,
          icon: const Icon(Icons.add, color: Colors.white),
          label: const Text(
            'Add Task',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
      ).animate().scale(delay: 300.ms, duration: 300.ms),
    );
  }
}
