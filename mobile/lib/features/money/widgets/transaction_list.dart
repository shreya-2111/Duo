import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/expense_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';

class TransactionList extends StatelessWidget {
  final List<ExpenseModel> transactions;
  final ValueChanged<ExpenseModel> onTapTransaction;
  final ValueChanged<ExpenseModel> onEditTransaction;
  final ValueChanged<ExpenseModel> onDeleteTransaction;

  const TransactionList({
    super.key,
    required this.transactions,
    required this.onTapTransaction,
    required this.onEditTransaction,
    required this.onDeleteTransaction,
  });

  String _dateHeaderLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final d = DateTime(date.year, date.month, date.day);

    if (d == today) return 'Today';
    if (d == yesterday) return 'Yesterday';
    return DateFormat('EEE, dd MMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    // Group transactions by date (preserving list order)
    final Map<String, List<ExpenseModel>> grouped = {};
    for (final tx in transactions) {
      final key = _dateHeaderLabel(tx.expenseDate);
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    final entries = grouped.entries.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: entries.map((group) {
        final groupTotal = group.value.fold<double>(0.0, (s, e) => s + e.amount);
        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Group Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      group.key,
                      style: DuoTypography.secondaryLabelMedium.copyWith(
                        fontFamily: DuoTypography.displayFont,
                        color: p.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '-${DuoFormatters.formatCurrency(groupTotal)}',
                      style: DuoTypography.secondaryLabelMedium.copyWith(
                        fontFamily: DuoTypography.displayFont,
                        color: p.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              // Grouped Card Surface
              Container(
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.divider),
                  boxShadow: p.subtleShadow,
                ),
                child: Column(
                  children: List.generate(group.value.length, (i) {
                    final item = group.value[i];
                    final isLast = i == group.value.length - 1;
                    return Column(
                      children: [
                        TransactionItem(
                          expense: item,
                          onTap: () => onTapTransaction(item),
                          onEdit: () => onEditTransaction(item),
                          onDelete: () => onDeleteTransaction(item),
                        ),
                        if (!isLast)
                          const Divider(height: 1, indent: 68, endIndent: 16),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class TransactionItem extends StatelessWidget {
  final ExpenseModel expense;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TransactionItem({
    super.key,
    required this.expense,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final catColor = DuoFormatters.colorForCategory(expense.category);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                DuoFormatters.iconForCategory(expense.category),
                color: catColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          expense.title,
                          style: DuoTypography.bodyMedium.copyWith(
                            fontFamily: DuoTypography.displayFont,
                            fontWeight: FontWeight.w600,
                            color: p.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (expense.receipt != null && expense.receipt!.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: p.secondarySurface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(
                            Icons.attachment_rounded,
                            size: 12,
                            color: p.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    expense.location.isNotEmpty
                        ? '${expense.category} • ${expense.paymentMethod} • ${expense.location}'
                        : '${expense.category} • ${expense.paymentMethod} • ${DuoFormatters.formatShortDate(expense.expenseDate)}',
                    style: DuoTypography.secondaryLabel.copyWith(
                      fontFamily: DuoTypography.displayFont,
                      color: p.textSecondary,
                      fontSize: 11.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '-${DuoFormatters.formatCurrency(expense.amount)}',
                  style: DuoTypography.financialListAmount.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: p.expense,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  expense.paymentMethod,
                  style: DuoTypography.secondaryLabel.copyWith(
                    fontFamily: DuoTypography.displayFont,
                    color: p.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                size: 18,
                color: p.textMuted,
              ),
              padding: EdgeInsets.zero,
              color: p.elevatedSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else if (value == 'delete') {
                  onDelete();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18, color: p.primary),
                      const SizedBox(width: 10),
                      const Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, size: 18, color: p.expense),
                      const SizedBox(width: 10),
                      Text('Delete', style: TextStyle(color: p.expense)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class TransactionEmptyState extends StatelessWidget {
  final bool hasActiveFilters;
  final VoidCallback onAddTransaction;
  final VoidCallback? onClearFilters;

  const TransactionEmptyState({
    super.key,
    required this.hasActiveFilters,
    required this.onAddTransaction,
    this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.divider),
        boxShadow: p.subtleShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: p.secondarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              hasActiveFilters
                  ? Icons.filter_alt_off_rounded
                  : Icons.receipt_long_rounded,
              color: p.primary,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            hasActiveFilters ? 'No matching transactions' : 'No transactions yet',
            style: DuoTypography.cardHeading.copyWith(
              fontFamily: DuoTypography.displayFont,
              fontSize: 16,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasActiveFilters
                ? 'Try adjusting your search or active filters.'
                : 'Your financial activity will appear here.',
            textAlign: TextAlign.center,
            style: DuoTypography.secondaryLabel.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          if (hasActiveFilters && onClearFilters != null)
            OutlinedButton.icon(
              onPressed: onClearFilters,
              icon: const Icon(Icons.clear_all_rounded, size: 18),
              label: const Text('Clear Filters'),
            )
          else
            ElevatedButton.icon(
              onPressed: onAddTransaction,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Transaction'),
            ),
        ],
      ),
    );
  }
}
