import 'package:flutter/material.dart';
import '../../../core/models/task_model.dart';
import '../../../core/network/task_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../widgets/productivity_overview_card.dart';
import '../widgets/task_calendar.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filter_bottom_sheet.dart';
import '../widgets/task_search_bar.dart';
import '../widgets/task_statistics_card.dart';
import '../widgets/tasks_header.dart';
import 'add_task_screen.dart';

class MyTasksScreen extends StatefulWidget {
  final VoidCallback? onBack;
  const MyTasksScreen({super.key, this.onBack});

  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen>
    with SingleTickerProviderStateMixin {
  bool _isCalendarView = false;
  String _selectedTab = 'All'; // All, Today, Upcoming, Completed
  TaskFilterState _filters = const TaskFilterState();
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  DateTime _selectedCalendarDate = DateTime.now();
  DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);

  bool _isLoading = true;
  String? _errorMessage;
  List<TaskModel> _allTasks = [];

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  static const List<String> _tabs = ['All', 'Today', 'Upcoming', 'Completed'];

  static const List<String> _categories = [
    'All',
    'General',
    'Work',
    'Home',
    'Health',
    'Finance',
    'Errands',
    'Personal',
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
    _loadTasks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final tasks = await TaskService.getTasks();
      if (mounted) {
        setState(() {
          _allTasks = tasks;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load tasks. Please check your connection.';
        });
      }
    }
  }

  Future<void> _toggleTaskStatus(TaskModel task) async {
    final nextStatus = task.isDone ? 'PENDING' : 'COMPLETED';
    final res = await TaskService.toggleTask(task.id, status: nextStatus);
    if (res.success && mounted) {
      _loadTasks();
    }
  }

  Future<void> _deleteTask(TaskModel task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: DuoColors.expenseRed,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final res = await TaskService.deleteTask(task.id);
      if (res.success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted successfully.')),
        );
        _loadTasks();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.errorMessage ?? 'Could not delete task.'),
            backgroundColor: DuoColors.expenseRed,
          ),
        );
      }
    }
  }

  Future<void> _openAddOrEditTask([TaskModel? task]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(
          taskToEdit: task,
          initialDueDate:
              task == null && _isCalendarView ? _selectedCalendarDate : null,
        ),
      ),
    );
    if (changed == true) _loadTasks();
  }

  Future<void> _openFilterSheet() async {
    final result = await showModalBottomSheet<TaskFilterState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: DuoColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TaskFilterBottomSheet(
        initial: _filters,
        categories: _categories,
      ),
    );

    if (result != null && mounted) {
      setState(() => _filters = result);
    }
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _filters = const TaskFilterState();
      _selectedTab = 'All';
    });
  }

  DateTime? _parseLocalDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  List<TaskModel> get _visibleTasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _allTasks.where((task) {
      final due = _parseLocalDate(task.dueDate);

      if (_isCalendarView) {
        final target = DateTime(
          _selectedCalendarDate.year,
          _selectedCalendarDate.month,
          _selectedCalendarDate.day,
        );
        if (due != target) return false;
      } else {
        if (_selectedTab == 'Today') {
          if (due != today) return false;
        } else if (_selectedTab == 'Upcoming') {
          if (task.isDone || due == null || !due.isAfter(today)) return false;
        } else if (_selectedTab == 'Completed') {
          if (!task.isDone) return false;
        }
      }

      if (_filters.priority != 'All' &&
          task.priority.toUpperCase() != _filters.priority) {
        return false;
      }
      if (_filters.category != 'All' &&
          task.category.toLowerCase() != _filters.category.toLowerCase()) {
        return false;
      }
      if (_filters.status != 'All') {
        if (_filters.status == 'Pending' && task.status != 'PENDING') {
          return false;
        }
        if (_filters.status == 'In Progress' && task.status != 'IN_PROGRESS') {
          return false;
        }
        if (_filters.status == 'Completed' && !task.isDone) {
          return false;
        }
      }
      if (_filters.dueDate != null) {
        final target = DateTime(
          _filters.dueDate!.year,
          _filters.dueDate!.month,
          _filters.dueDate!.day,
        );
        if (due != target) return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matches = task.title.toLowerCase().contains(q) ||
            task.description.toLowerCase().contains(q) ||
            task.category.toLowerCase().contains(q);
        if (!matches) return false;
      }

      return true;
    }).toList();
  }

  Set<String> get _taskDateKeys {
    final keys = <String>{};
    for (final t in _allTasks) {
      final d = _parseLocalDate(t.dueDate);
      if (d != null) {
        keys.add(DuoFormatters.apiDate(d));
      }
    }
    return keys;
  }

  @override
  Widget build(BuildContext context) {
    final totalTasks = _allTasks.length;
    final completedTasks = _allTasks.where((t) => t.isDone).length;
    final pendingTasks = totalTasks - completedTasks;
    final visible = _visibleTasks;
    final hasSearchOrAdvFilter =
        _filters.activeCount > 0 || _searchQuery.trim().isNotEmpty;

    return PopScope(
      canPop: !_isCalendarView,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_isCalendarView) {
          setState(() => _isCalendarView = false);
        }
      },
      child: Scaffold(
        backgroundColor: context.duoColors.background,
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: _loadTasks,
            color: DuoColors.primary,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A. Header (Single Add Task button + Calendar shortcut)
                    TasksHeader(
                      isCalendarView: _isCalendarView,
                      onToggleCalendar: () {
                        setState(() => _isCalendarView = !_isCalendarView);
                      },
                      onAddTask: () => _openAddOrEditTask(),
                    ),
                    const SizedBox(height: 18),

                    if (_isCalendarView) ...[
                      // Calendar View
                      TaskCalendar(
                        calendarMonth: _calendarMonth,
                        selectedDate: _selectedCalendarDate,
                        taskDateKeys: _taskDateKeys,
                        onPreviousMonth: () {
                          setState(() {
                            _calendarMonth = DateTime(
                              _calendarMonth.year,
                              _calendarMonth.month - 1,
                              1,
                            );
                          });
                        },
                        onNextMonth: () {
                          setState(() {
                            _calendarMonth = DateTime(
                              _calendarMonth.year,
                              _calendarMonth.month + 1,
                              1,
                            );
                          });
                        },
                        onSelectDate: (date) {
                          setState(() => _selectedCalendarDate = date);
                        },
                      ),
                      const SizedBox(height: 20),
                    ] else ...[
                      // B. Productivity Overview Card
                      ProductivityOverviewCard(
                        totalTasks: totalTasks,
                        completedTasks: completedTasks,
                        pendingTasks: pendingTasks,
                      ),
                      const SizedBox(height: 14),

                      // C. Three Compact Task Statistics
                      Row(
                        children: [
                          Expanded(
                            child: TaskStatisticsCard(
                              label: 'Total Tasks',
                              count: totalTasks,
                              icon: Icons.layers_outlined,
                              accentColor: DuoColors.primary,
                              onTap: () => setState(() => _selectedTab = 'All'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TaskStatisticsCard(
                              label: 'Pending',
                              count: pendingTasks,
                              icon: Icons.pending_actions_rounded,
                              accentColor: DuoColors.gold,
                              onTap: () =>
                                  setState(() => _selectedTab = 'Today'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TaskStatisticsCard(
                              label: 'Completed',
                              count: completedTasks,
                              icon: Icons.task_alt_rounded,
                              accentColor: DuoColors.incomeGreen,
                              onTap: () =>
                                  setState(() => _selectedTab = 'Completed'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // D. Search & Filter
                      TaskSearchBar(
                        controller: _searchController,
                        searchQuery: _searchQuery,
                        activeFilterCount: _filters.activeCount,
                        onChanged: (val) => setState(() => _searchQuery = val),
                        onClear: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        onFilterTap: _openFilterSheet,
                      ),
                      const SizedBox(height: 12),

                      TaskFilterTabs(
                        tabs: _tabs,
                        selectedTab: _selectedTab,
                        onSelectTab: (tab) => setState(() => _selectedTab = tab),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Section Heading
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isCalendarView
                              ? 'Tasks on ${DuoFormatters.formatDate(_selectedCalendarDate)}'
                              : '$_selectedTab Tasks',
                          style: DuoTypography.sectionTitle.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (hasSearchOrAdvFilter)
                          TextButton(
                            onPressed: _clearAllFilters,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Clear All'),
                          )
                        else
                          Text(
                            '${visible.length} items',
                            style: DuoTypography.secondaryLabel.copyWith(
                              fontFamily: DuoTypography.displayFont,
                              color: DuoColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Task List / States
                    if (_isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: DuoColors.primary,
                          ),
                        ),
                      )
                    else if (_errorMessage != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: DuoColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: DuoColors.border),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              size: 42,
                              color: DuoColors.textSecondary,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: DuoTypography.body.copyWith(
                                color: DuoColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton.icon(
                              onPressed: _loadTasks,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Try Again'),
                            ),
                          ],
                        ),
                      )
                    else if (visible.isEmpty)
                      _buildContextualEmptyState(hasSearchOrAdvFilter)
                    else
                      Column(
                        children: visible.map((task) {
                          return TaskCard(
                            task: task,
                            onToggle: () => _toggleTaskStatus(task),
                            onTap: () => _openAddOrEditTask(task),
                            onEdit: () => _openAddOrEditTask(task),
                            onDelete: () => _deleteTask(task),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContextualEmptyState(bool hasSearchOrAdvFilter) {
    if (_isCalendarView) {
      return TaskEmptyState(
        icon: Icons.event_available_rounded,
        heading: 'No tasks on this date',
        description:
            'Nothing scheduled for ${DuoFormatters.formatDate(_selectedCalendarDate)}.',
        actionLabel: 'Add Task',
        onAction: () => _openAddOrEditTask(),
      );
    }

    if (hasSearchOrAdvFilter) {
      return TaskEmptyState(
        icon: Icons.search_off_rounded,
        heading: 'No matching tasks',
        description: 'Try adjusting your search query or active filters.',
        actionLabel: 'Clear Filters',
        onAction: _clearAllFilters,
      );
    }

    switch (_selectedTab) {
      case 'Today':
        return TaskEmptyState(
          icon: Icons.wb_sunny_outlined,
          heading: 'No tasks due today',
          description: 'You have a clear schedule for today.',
          actionLabel: 'Add Task',
          onAction: () => _openAddOrEditTask(),
        );
      case 'Upcoming':
        return TaskEmptyState(
          icon: Icons.upcoming_outlined,
          heading: 'No upcoming tasks',
          description: 'Future scheduled tasks will appear here.',
          actionLabel: 'Add Task',
          onAction: () => _openAddOrEditTask(),
        );
      case 'Completed':
        return const TaskEmptyState(
          icon: Icons.check_circle_outline_rounded,
          heading: 'No completed tasks yet',
          description: 'Check off a task to track your progress here.',
        );
      default:
        return TaskEmptyState(
          icon: Icons.checklist_rounded,
          heading: 'No tasks yet',
          description: 'Create your first personal task to stay organized.',
          actionLabel: 'Add Task',
          onAction: () => _openAddOrEditTask(),
        );
    }
  }
}
