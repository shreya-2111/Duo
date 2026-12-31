import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';

class MoneyFilterState {
  final String category;
  final String paymentMethod;
  final String amountRange;
  final DateTimeRange? dateRange;

  const MoneyFilterState({
    this.category = 'All',
    this.paymentMethod = 'All',
    this.amountRange = 'All',
    this.dateRange,
  });

  int get activeCount {
    int count = 0;
    if (category != 'All') count++;
    if (paymentMethod != 'All') count++;
    if (amountRange != 'All') count++;
    if (dateRange != null) count++;
    return count;
  }

  MoneyFilterState copyWith({
    String? category,
    String? paymentMethod,
    String? amountRange,
    DateTimeRange? dateRange,
    bool clearDateRange = false,
  }) {
    return MoneyFilterState(
      category: category ?? this.category,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      amountRange: amountRange ?? this.amountRange,
      dateRange: clearDateRange ? null : (dateRange ?? this.dateRange),
    );
  }
}

class TransactionFilterSheet extends StatefulWidget {
  final MoneyFilterState initial;
  final List<String> categories;
  final List<String> paymentMethods;
  final Future<DateTimeRange?> Function(DateTimeRange? current) onPickDateRange;

  const TransactionFilterSheet({
    super.key,
    required this.initial,
    required this.categories,
    required this.paymentMethods,
    required this.onPickDateRange,
  });

  @override
  State<TransactionFilterSheet> createState() => _TransactionFilterSheetState();
}

class _TransactionFilterSheetState extends State<TransactionFilterSheet> {
  late String _category;
  late String _paymentMethod;
  late String _amountRange;
  DateTimeRange? _dateRange;

  static const List<String> _amountRanges = [
    'All',
    'Under ₹500',
    '₹500 – ₹2,000',
    'Above ₹2,000',
  ];

  @override
  void initState() {
    super.initState();
    _category = widget.initial.category;
    _paymentMethod = widget.initial.paymentMethod;
    _amountRange = widget.initial.amountRange;
    _dateRange = widget.initial.dateRange;
  }

  @override
  Widget build(BuildContext context) {
    final hasAny = _category != 'All' ||
        _paymentMethod != 'All' ||
        _amountRange != 'All' ||
        _dateRange != null;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Transactions',
                  style: DuoTypography.sectionTitle.copyWith(
                    fontFamily: DuoTypography.displayFont,
                  ),
                ),
                if (hasAny)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _category = 'All';
                        _paymentMethod = 'All';
                        _amountRange = 'All';
                        _dateRange = null;
                      });
                    },
                    child: const Text('Clear All'),
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Category
            Text(
              'Category',
              style: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: DuoColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.categories.map((cat) {
                final selected = _category == cat;
                return _FilterPill(
                  label: cat,
                  selected: selected,
                  onTap: () => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Payment Method
            Text(
              'Payment Method',
              style: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: DuoColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.paymentMethods.map((pm) {
                final selected = _paymentMethod == pm;
                return _FilterPill(
                  label: pm,
                  selected: selected,
                  onTap: () => setState(() => _paymentMethod = pm),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Amount Range
            Text(
              'Amount Range',
              style: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: DuoColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _amountRanges.map((range) {
                final selected = _amountRange == range;
                return _FilterPill(
                  label: range,
                  selected: selected,
                  onTap: () => setState(() => _amountRange = range),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),

            // Date Range
            Text(
              'Date Range',
              style: DuoTypography.secondaryLabelMedium.copyWith(
                fontFamily: DuoTypography.displayFont,
                color: DuoColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await widget.onPickDateRange(_dateRange);
                      if (picked != null && mounted) {
                        setState(() => _dateRange = picked);
                      }
                    },
                    icon: const Icon(Icons.date_range_rounded, size: 18),
                    label: Text(
                      _dateRange == null
                          ? 'Select Custom Date Range'
                          : '${DateFormat('dd MMM').format(_dateRange!.start)} – ${DateFormat('dd MMM yyyy').format(_dateRange!.end)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (_dateRange != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => setState(() => _dateRange = null),
                    icon: const Icon(Icons.clear_rounded, color: DuoColors.expenseRed),
                    tooltip: 'Clear Date Range',
                  ),
                ],
              ],
            ),
            const SizedBox(height: 22),

            // Apply CTA
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    MoneyFilterState(
                      category: _category,
                      paymentMethod: _paymentMethod,
                      amountRange: _amountRange,
                      dateRange: _dateRange,
                    ),
                  );
                },
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return FilterChip(
      selected: selected,
      label: Text(label),
      labelStyle: DuoTypography.secondaryLabelMedium.copyWith(
        fontFamily: DuoTypography.displayFont,
        color: selected
            ? (p.isDark ? p.background : Colors.white)
            : p.textPrimary,
      ),
      backgroundColor: p.background,
      selectedColor: p.primary,
      checkmarkColor: p.isDark ? p.background : Colors.white,
      side: BorderSide(
        color: selected ? p.primary : p.divider,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (_) => onTap(),
    );
  }
}
