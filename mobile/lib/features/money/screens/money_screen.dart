import 'package:flutter/material.dart';
import '../../../core/models/budget_model.dart';
import '../../../core/models/expense_model.dart';
import '../../../core/network/budget_service.dart';
import '../../../core/network/expense_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../budgets/screens/budget_screen.dart';
import '../../credit_cards/models/credit_card_model.dart';
import '../../credit_cards/screens/credit_cards_dashboard_screen.dart';
import '../../credit_cards/services/credit_card_database_service.dart';
import '../../expenses/screens/add_expense_screen.dart';
import '../../insights/screens/insights_screen.dart';
import '../widgets/financial_summary_card.dart';
import '../widgets/money_header.dart';
import '../widgets/month_selector.dart';
import '../widgets/monthly_spending_card.dart';
import '../widgets/transaction_filter_sheet.dart';
import '../widgets/transaction_list.dart';
import '../widgets/transaction_search_bar.dart';

class MoneyScreen extends StatefulWidget {
  final VoidCallback? onBack;
  const MoneyScreen({super.key, this.onBack});

  @override
  State<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends State<MoneyScreen> {
  DateTime _selectedMonth = DateTime.now();
  MoneyFilterState _filters = const MoneyFilterState();
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;

  List<ExpenseModel> _expenses = [];
  BudgetModel? _budget;
  MonthlySummaryModel? _monthlySummary;
  CreditCardDashboardSummary? _creditSummary;

  static const List<String> _categories = [
    'All',
    'Food',
    'Bills',
    'Shopping',
    'Travel',
    'Health',
    'Entertainment',
    'Other',
  ];

  static const List<String> _paymentMethods = [
    'All',
    'UPI',
    'Card',
    'Cash',
    'NetBanking',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _canGoNextMonth {
    final now = DateTime.now();
    return _selectedMonth.year < now.year ||
        (_selectedMonth.year == now.year && _selectedMonth.month < now.month);
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      String? startDate;
      String? endDate;
      if (_filters.dateRange != null) {
        startDate = DuoFormatters.apiDate(_filters.dateRange!.start);
        endDate = DuoFormatters.apiDate(_filters.dateRange!.end);
      }

      final currentM = _selectedMonth;
      final results = await Future.wait([
        ExpenseService.getExpenses(
          month: _filters.dateRange == null ? currentM.month : null,
          year: _filters.dateRange == null ? currentM.year : null,
          category: _filters.category,
          search: _searchQuery,
          startDate: startDate,
          endDate: endDate,
        ),
        BudgetService.getCurrentBudget(
          month: currentM.month,
          year: currentM.year,
        ),
        ExpenseService.getMonthlySummary(
          month: currentM.month,
          year: currentM.year,
        ),
        CreditCardDatabaseService.getDashboardSummary(),
      ]);

      if (mounted) {
        setState(() {
          _expenses = results[0] as List<ExpenseModel>;
          _budget = results[1] as BudgetModel;
          _monthlySummary = results[2] as MonthlySummaryModel?;
          _creditSummary = results[3] as CreditCardDashboardSummary?;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load finances. Please check your network.';
        });
      }
    }
  }

  List<ExpenseModel> get _filteredExpenses {
    return _expenses.where((e) {
      if (_filters.paymentMethod != 'All' &&
          e.paymentMethod.toLowerCase() != _filters.paymentMethod.toLowerCase()) {
        return false;
      }
      if (_filters.amountRange == 'Under ₹500' && e.amount >= 500) {
        return false;
      }
      if (_filters.amountRange == '₹500 – ₹2,000' &&
          (e.amount < 500 || e.amount > 2000)) {
        return false;
      }
      if (_filters.amountRange == 'Above ₹2,000' && e.amount <= 2000) {
        return false;
      }
      if (_searchQuery.trim().isNotEmpty) {
        final q = _searchQuery.trim().toLowerCase();
        final matches = e.title.toLowerCase().contains(q) ||
            e.category.toLowerCase().contains(q) ||
            e.location.toLowerCase().contains(q) ||
            e.paymentMethod.toLowerCase().contains(q);
        if (!matches) return false;
      }
      return true;
    }).toList();
  }

  void _previousMonth() {
    setState(() {
      _filters = _filters.copyWith(clearDateRange: true);
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
    _loadData();
  }

  void _nextMonth() {
    if (!_canGoNextMonth) return;
    setState(() {
      _filters = _filters.copyWith(clearDateRange: true);
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
    _loadData();
  }

  Future<DateTimeRange?> _pickDateRange([DateTimeRange? current]) async {
    final cur = _selectedMonth;
    return showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: current ??
          DateTimeRange(
            start: DateTime(cur.year, cur.month, 1),
            end: DateTime(cur.year, cur.month + 1, 0),
          ),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: DuoColors.primary,
              onPrimary: Colors.white,
              onSurface: DuoColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
  }

  Future<void> _openFilterSheet() async {
    final p = context.duoColors;
    final result = await showModalBottomSheet<MoneyFilterState>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.elevatedSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => TransactionFilterSheet(
        initial: _filters,
        categories: _categories,
        paymentMethods: _paymentMethods,
        onPickDateRange: (cur) => _pickDateRange(cur),
      ),
    );

    if (result != null && mounted) {
      setState(() => _filters = result);
      _loadData();
    }
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _filters = const MoneyFilterState();
    });
    _loadData();
  }

  Future<void> _openAddExpense([ExpenseModel? toEdit]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(expenseToEdit: toEdit),
      ),
    );
    if (changed == true) _loadData();
  }

  Future<void> _openBudgetScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BudgetScreen()),
    );
    _loadData();
  }

  Future<void> _deleteExpense(ExpenseModel expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: Text(
          'Are you sure you want to delete "${expense.title}" (${DuoFormatters.formatCurrency(expense.amount)})?',
        ),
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
      final res = await ExpenseService.deleteExpense(expense.id);
      if (res.success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction deleted successfully.')),
        );
        _loadData();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.errorMessage ?? 'Could not delete transaction.'),
            backgroundColor: DuoColors.expenseRed,
          ),
        );
      }
    }
  }

  void _showTransactionDetails(ExpenseModel expense) {
    final catColor = DuoFormatters.colorForCategory(expense.category);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: DuoColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      DuoFormatters.iconForCategory(expense.category),
                      color: catColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          expense.title,
                          style: DuoTypography.sectionTitle.copyWith(
                            fontFamily: DuoTypography.displayFont,
                          ),
                        ),
                        Text(
                          '${expense.category} • ${DuoFormatters.formatDate(expense.expenseDate)}',
                          style: DuoTypography.secondaryLabel.copyWith(
                            fontFamily: DuoTypography.displayFont,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '-${DuoFormatters.formatCurrency(expense.amount)}',
                    style: DuoTypography.financialMedium.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      color: DuoColors.expenseRed,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(height: 1),
              const SizedBox(height: 14),
              _DetailRow(label: 'Payment Method', value: expense.paymentMethod),
              if (expense.location.isNotEmpty)
                _DetailRow(label: 'Merchant / Location', value: expense.location),
              if (expense.description.isNotEmpty)
                _DetailRow(label: 'Notes', value: expense.description),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _deleteExpense(expense);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: DuoColors.expenseRed,
                        side: const BorderSide(color: DuoColors.expenseRed),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Delete'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openAddExpense(expense);
                      },
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final visibleExpenses = _filteredExpenses;
    final double totalSpent =
        visibleExpenses.fold<double>(0.0, (sum, e) => sum + e.amount);
    final double limit = _budget?.amountLimit ?? 0.0;
    final double remaining = limit > 0 ? (limit - totalSpent) : 0.0;
    final bool hasActiveFilters =
        _filters.activeCount > 0 || _searchQuery.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: DuoColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A. Premium Header
                MoneyHeader(
                  onBack: widget.onBack,
                  onInsightsTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const InsightsScreen()),
                    );
                  },
                  onAddTransactionTap: () => _openAddExpense(),
                ),
                const SizedBox(height: 18),

                // B. Month Selector
                MonthSelector(
                  selectedMonth: _selectedMonth,
                  selectedDateRange: _filters.dateRange,
                  canGoNext: _canGoNextMonth,
                  onPreviousMonth: _previousMonth,
                  onNextMonth: _nextMonth,
                  onPickDateRange: () async {
                    final picked = await _pickDateRange(_filters.dateRange);
                    if (picked != null && mounted) {
                      setState(() {
                        _filters = _filters.copyWith(dateRange: picked);
                      });
                      _loadData();
                    }
                  },
                  onResetRange: () {
                    setState(() {
                      _filters = _filters.copyWith(clearDateRange: true);
                    });
                    _loadData();
                  },
                ),
                const SizedBox(height: 18),

                // C. Monthly Spending Hero Card
                MonthlySpendingCard(
                  totalSpent: totalSpent,
                  budgetLimit: limit,
                  isFilteredRange: _filters.dateRange != null,
                  onBudgetTap: _openBudgetScreen,
                ),
                const SizedBox(height: 14),

                // D. Financial Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: FinancialSummaryCard(
                        label: 'Total Expenses',
                        value: DuoFormatters.formatCurrency(totalSpent),
                        icon: Icons.arrow_upward_rounded,
                        accentColor: DuoColors.expenseRed,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FinancialSummaryCard(
                        label: limit > 0 ? 'Remaining Budget' : 'Monthly Limit',
                        value: limit > 0
                            ? DuoFormatters.formatCurrency(
                                remaining < 0 ? 0 : remaining,
                              )
                            : 'Not Set',
                        icon: Icons.account_balance_wallet_outlined,
                        accentColor: DuoColors.incomeGreen,
                        onTap: _openBudgetScreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Credit Card Tracking Entry Card (slightly highlighted)
                Material(
                  color: context.duoColors.secondarySurface,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CreditCardsDashboardScreen(),
                        ),
                      );
                      _loadData();
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: context.duoColors.primary
                              .withValues(alpha: 0.28),
                          width: 1.2,
                        ),
                        boxShadow: context.duoColors.subtleShadow,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: context.duoColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.credit_card_rounded,
                              color: context.duoColors.isDark
                                  ? context.duoColors.background
                                  : Colors.white,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Credit Cards',
                                  style: DuoTypography.cardHeading.copyWith(
                                    fontFamily: DuoTypography.displayFont,
                                    color: context.duoColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  (_creditSummary?.cards.isNotEmpty ?? false)
                                      ? '${DuoFormatters.formatCurrency(_creditSummary!.availableLimit)} avail. • ${DuoFormatters.formatCurrency(_creditSummary!.totalSpent)} spent'
                                      : 'Track credit limits & card spending',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: DuoTypography.secondaryLabel.copyWith(
                                    color: context.duoColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: context.duoColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // E. Search & Filter
                TransactionSearchBar(
                  controller: _searchController,
                  searchQuery: _searchQuery,
                  activeFilterCount: _filters.activeCount,
                  onChanged: (val) {
                    setState(() => _searchQuery = val);
                    _loadData();
                  },
                  onClear: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                    _loadData();
                  },
                  onFilterTap: _openFilterSheet,
                ),

                if (hasActiveFilters) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Showing ${visibleExpenses.length} filtered transaction${visibleExpenses.length == 1 ? '' : 's'}',
                          style: DuoTypography.secondaryLabel.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            color: DuoColors.textSecondary,
                          ),
                        ),
                      ),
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
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),

                // F. Transaction History
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Transaction History',
                      style: DuoTypography.sectionTitle.copyWith(
                        fontFamily: DuoTypography.displayFont,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${visibleExpenses.length} items',
                      style: DuoTypography.secondaryLabel.copyWith(
                        fontFamily: DuoTypography.displayFont,
                        color: DuoColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(color: DuoColors.primary),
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
                          onPressed: _loadData,
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Try Again'),
                        ),
                      ],
                    ),
                  )
                else if (visibleExpenses.isEmpty)
                  TransactionEmptyState(
                    hasActiveFilters: hasActiveFilters,
                    onAddTransaction: () => _openAddExpense(),
                    onClearFilters: hasActiveFilters ? _clearAllFilters : null,
                  )
                else
                  TransactionList(
                    transactions: visibleExpenses,
                    onTapTransaction: _showTransactionDetails,
                    onEditTransaction: (item) => _openAddExpense(item),
                    onDeleteTransaction: _deleteExpense,
                  ),

                // G. Compact Spending Insights Section
                if (!_isLoading &&
                    _monthlySummary != null &&
                    _monthlySummary!.categories.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _buildCompactInsightsCard(_monthlySummary!),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactInsightsCard(MonthlySummaryModel summary) {
    final p = context.duoColors;
    final top = summary.categories.first;
    final prev = summary.comparison;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Spending Insights',
              style: DuoTypography.sectionTitle.copyWith(
                fontFamily: DuoTypography.displayFont,
                fontWeight: FontWeight.w600,
                color: p.textPrimary,
              ),
            ),
            if (prev != null && prev.changePercentage != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: prev.trend == 'UP'
                      ? p.expense.withValues(alpha: 0.14)
                      : p.secondarySurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  prev.trend == 'UP'
                      ? '+${prev.changePercentage!.toStringAsFixed(0)}% vs last mo'
                      : '${prev.changePercentage!.toStringAsFixed(0)}% vs last mo',
                  style: DuoTypography.secondaryLabelMedium.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    fontSize: 11,
                    color: prev.trend == 'UP'
                        ? p.expense
                        : p.income,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Highest Category: ${top.category}',
                    style: DuoTypography.bodyMedium.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      fontWeight: FontWeight.w600,
                      color: p.textPrimary,
                    ),
                  ),
                  Text(
                    DuoFormatters.formatCurrency(top.total),
                    style: DuoTypography.financialListAmount.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      color: p.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...summary.categories.take(4).map((cat) {
                final color = DuoFormatters.colorForCategory(cat.category);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            cat.category,
                            style: DuoTypography.secondaryLabelMedium.copyWith(
                              fontFamily: DuoTypography.displayFont,
                              color: p.textPrimary,
                            ),
                          ),
                          Text(
                            '${DuoFormatters.formatCurrency(cat.total)} (${cat.percentage.toStringAsFixed(0)}%)',
                            style: DuoTypography.secondaryLabelMedium.copyWith(
                              fontFamily: DuoTypography.displayFont,
                              color: p.textSecondary,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (cat.percentage / 100).clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: p.secondarySurface,
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: DuoTypography.secondaryLabel.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: DuoColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: DuoTypography.bodyMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
