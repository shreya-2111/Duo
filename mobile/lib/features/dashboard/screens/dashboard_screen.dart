import 'package:flutter/material.dart';
import '../../../core/models/budget_model.dart';
import '../../../core/models/expense_model.dart';
import '../../../core/models/task_model.dart';
import '../../../core/network/dashboard_service.dart';
import '../../../core/network/task_service.dart';
import '../../../core/storage/auth_storage.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../budgets/screens/budget_screen.dart';
import '../../expenses/screens/add_expense_screen.dart';
import '../../insights/screens/insights_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../tasks/screens/add_task_screen.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/monthly_budget_card.dart';
import '../widgets/overview_stat_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/recent_transactions_section.dart';
import '../widgets/today_tasks_section.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? onNavigateTab;
  const DashboardScreen({super.key, this.onNavigateTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  String? _errorMessage;
  DashboardData? _apiDashboard;
  Map<String, dynamic>? _localUser;

  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();

    _loadUser();
    _loadRealData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final u = await AuthStorage.getUserData();
    if (mounted) {
      setState(() => _localUser = u);
    }
  }

  Future<void> _loadRealData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await DashboardService.getDashboardData();
      if (mounted) {
        setState(() {
          _apiDashboard = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load dashboard data. Pull to refresh.';
        });
      }
    }
  }

  Future<void> _toggleTaskStatus(TaskModel task) async {
    final res = await TaskService.toggleTask(task.id);
    if (res.success && mounted) {
      _loadRealData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawName = _apiDashboard?.user?['name']?.toString() ??
        _localUser?['name']?.toString() ??
        'User';
    final firstName =
        rawName.trim().isNotEmpty ? rawName.trim().split(' ').first : 'User';

    final BudgetModel budget = _apiDashboard?.budget ?? BudgetModel.empty();
    final List<ExpenseModel> recentExpenses = _apiDashboard?.recentExpenses ?? [];
    final List<TaskModel> todayTasks = _apiDashboard?.todayTasks ?? [];
    final List<CategoryAnalytics> analytics =
        _apiDashboard?.spendingAnalytics ?? [];
    final int completedCount = _apiDashboard?.completedCount ?? 0;
    final int pendingCount = _apiDashboard?.pendingCount ?? 0;
    final int unreadNotifications = _apiDashboard?.unreadNotifications ?? 0;

    final p = context.duoColors;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadRealData,
          color: DuoColors.primary,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // A. Personalized Fintech Header
                  DashboardHeader(
                    firstName: firstName,
                    unreadNotifications: unreadNotifications,
                    onNotificationTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BudgetScreen()),
                      ).then((_) => _loadRealData());
                    },
                    onProfileTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProfileScreen(
                            onBack: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ).then((_) => _loadRealData());
                    },
                  ),
                  const SizedBox(height: 20),

                  if (_isLoading && _apiDashboard == null)
                    const LinearProgressIndicator(minHeight: 2),

                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: DuoColors.expenseRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: DuoColors.expenseRed.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            color: p.expense,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: DuoTypography.secondaryLabel.copyWith(
                                color: p.expense,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // B. Monthly Budget Hero Card
                  MonthlyBudgetCard(
                    budget: budget,
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const BudgetScreen()),
                      );
                      _loadRealData();
                    },
                  ),
                  const SizedBox(height: 20),

                  // C. Quick Action Cards
                  Row(
                    children: [
                      Expanded(
                        child: QuickActionCard(
                          title: 'Add Expense',
                          subtitle: 'Track spending',
                          icon: Icons.receipt_long_rounded,
                          onTap: () async {
                            final added = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddExpenseScreen(),
                              ),
                            );
                            if (added == true) _loadRealData();
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: QuickActionCard(
                          title: 'Add Task',
                          subtitle: 'Stay organized',
                          icon: Icons.checklist_rounded,
                          onTap: () async {
                            final added = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddTaskScreen(),
                              ),
                            );
                            if (added == true) _loadRealData();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // D. Overview Statistics (2x2 Grid)
                  Text(
                    'Monthly Overview',
                    style: DuoTypography.sectionTitle.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OverviewStatCard(
                          label: 'Total Expenses',
                          value: DuoFormatters.formatCurrency(budget.totalSpent),
                          icon: Icons.arrow_upward_rounded,
                          accentColor: DuoColors.expenseRed,
                          onTap: () => widget.onNavigateTab?.call(1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OverviewStatCard(
                          label: 'Remaining Budget',
                          value: DuoFormatters.formatCurrency(budget.remaining),
                          icon: Icons.account_balance_wallet_outlined,
                          accentColor: DuoColors.incomeGreen,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const BudgetScreen(),
                              ),
                            );
                            _loadRealData();
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OverviewStatCard(
                          label: 'Pending Tasks',
                          value: pendingCount.toString(),
                          icon: Icons.pending_actions_rounded,
                          accentColor: DuoColors.gold,
                          onTap: () => widget.onNavigateTab?.call(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OverviewStatCard(
                          label: 'Completed Tasks',
                          value: completedCount.toString(),
                          icon: Icons.task_alt_rounded,
                          accentColor: DuoColors.incomeGreen,
                          onTap: () => widget.onNavigateTab?.call(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // E. Today's Tasks Section
                  TodayTasksSection(
                    tasks: todayTasks,
                    onToggleTask: _toggleTaskStatus,
                    onTapTask: (task) async {
                      final updated = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddTaskScreen(taskToEdit: task),
                        ),
                      );
                      if (updated == true) _loadRealData();
                    },
                    onViewAll: () => widget.onNavigateTab?.call(2),
                  ),
                  const SizedBox(height: 24),

                  // F. Recent Transactions Section
                  RecentTransactionsSection(
                    transactions: recentExpenses,
                    onTapTransaction: (exp) async {
                      final updated = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddExpenseScreen(expenseToEdit: exp),
                        ),
                      );
                      if (updated == true) _loadRealData();
                    },
                    onViewAll: () => widget.onNavigateTab?.call(1),
                  ),

                  // G. Spending Breakdown (when data exists)
                  if (analytics.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Spending Breakdown',
                          style: DuoTypography.sectionTitle.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const InsightsScreen(),
                              ),
                            );
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Insights',
                            style: DuoTypography.button.copyWith(
                              fontFamily: DuoTypography.displayFont,
                              fontSize: 13,
                              color: DuoColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.divider),
                        boxShadow: p.subtleShadow,
                      ),
                      child: Column(
                        children: analytics.take(4).map((item) {
                          final color =
                              DuoFormatters.colorForCategory(item.category);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          DuoFormatters.iconForCategory(
                                            item.category,
                                          ),
                                          size: 16,
                                          color: color,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          item.category,
                                          style: DuoTypography.bodyMedium
                                              .copyWith(
                                            fontFamily:
                                                DuoTypography.displayFont,
                                            color: p.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${DuoFormatters.formatCurrency(item.total)} (${item.percentage.toStringAsFixed(0)}%)',
                                      style: DuoTypography.financialListAmount
                                          .copyWith(
                                        fontFamily: DuoTypography.displayFont,
                                        fontSize: 13.5,
                                        color: p.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value:
                                        (item.percentage / 100).clamp(0.0, 1.0),
                                    minHeight: 6,
                                    backgroundColor: p.secondarySurface,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(color),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
