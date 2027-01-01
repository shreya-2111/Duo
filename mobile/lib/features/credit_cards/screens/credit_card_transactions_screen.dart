import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../models/credit_card_model.dart';
import '../services/credit_card_database_service.dart';
import 'add_credit_card_transaction_screen.dart';

class CreditCardTransactionsScreen extends StatefulWidget {
  final int? initialCardId;

  const CreditCardTransactionsScreen({super.key, this.initialCardId});

  @override
  State<CreditCardTransactionsScreen> createState() =>
      _CreditCardTransactionsScreenState();
}

class _CreditCardTransactionsScreenState
    extends State<CreditCardTransactionsScreen> {
  List<CreditCardModel> _cards = [];
  List<CreditCardTransactionModel> _transactions = [];
  bool _loading = true;
  bool _changed = false;

  int? _selectedCardId;
  CreditCardTxType? _selectedType;
  String _selectedCategory = 'All';
  DateTimeRange? _dateRange;

  @override
  void initState() {
    super.initState();
    _selectedCardId = widget.initialCardId;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final cards = await CreditCardDatabaseService.getCardsWithBalances();
    final txs = await CreditCardDatabaseService.getTransactions(
      cardId: _selectedCardId,
      type: _selectedType,
      category: _selectedCategory,
      startDate: _dateRange?.start,
      endDate: _dateRange?.end,
    );
    if (mounted) {
      setState(() {
        _cards = cards;
        _transactions = txs;
        _loading = false;
      });
    }
  }

  String _cardNameFor(int cardId) {
    for (final c in _cards) {
      if (c.id == cardId) return c.cardName;
    }
    return 'Credit Card';
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDateRange: _dateRange,
    );
    if (picked != null && mounted) {
      setState(() => _dateRange = picked);
      _load();
    }
  }

  Future<void> _deleteTx(CreditCardTransactionModel tx) async {
    final p = context.duoColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Transaction?'),
        content: Text(
          'Delete "${tx.title}" (${DuoFormatters.formatCurrency(tx.amount)})? Card balance will be updated automatically.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.expense,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && tx.id != null) {
      await CreditCardDatabaseService.deleteTransaction(tx.id!);
      _changed = true;
      await _load();
    }
  }

  void _showDetails(CreditCardTransactionModel tx) {
    final p = context.duoColors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.elevatedSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tx.title,
                style: DuoTypography.sectionTitle.copyWith(
                  color: p.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${tx.type.label} • ${_cardNameFor(tx.cardId)}',
                style: DuoTypography.secondaryLabel.copyWith(
                  color: p.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                DuoFormatters.formatCurrency(tx.amount),
                style: DuoTypography.financialDisplay.copyWith(
                  color: tx.type == CreditCardTxType.purchase
                      ? p.expense
                      : p.income,
                  fontSize: 28,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Category: ${tx.category}',
                style: DuoTypography.body.copyWith(color: p.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                'Date: ${DateFormat('d MMM yyyy').format(tx.transactionDate)}',
                style: DuoTypography.body.copyWith(color: p.textPrimary),
              ),
              if (tx.notes.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Notes: ${tx.notes}',
                  style: DuoTypography.body.copyWith(color: p.textSecondary),
                ),
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _deleteTx(tx);
                      },
                      icon: Icon(Icons.delete_outline, color: p.expense),
                      label: Text('Delete', style: TextStyle(color: p.expense)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: p.primary,
                        foregroundColor:
                            p.isDark ? p.background : Colors.white,
                      ),
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        final updated = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddCreditCardTransactionScreen(
                              cards: _cards,
                              txToEdit: tx,
                            ),
                          ),
                        );
                        if (updated == true) {
                          _changed = true;
                          _load();
                        }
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
    final categories = [
      'All',
      'Bill Payment',
      ...CreditCardCategories.purchaseCategories,
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(
          backgroundColor: p.background,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
            onPressed: () => Navigator.of(context).pop(_changed),
          ),
          title: Text(
            'Card Transactions',
            style: DuoTypography.sectionTitle.copyWith(
              fontFamily: DuoTypography.displayFont,
              color: p.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(
                Icons.date_range_rounded,
                color: _dateRange != null ? p.primary : p.textPrimary,
              ),
              tooltip: 'Filter by Date',
              onPressed: _pickDateRange,
            ),
            if (_dateRange != null ||
                _selectedCardId != null ||
                _selectedCategory != 'All' ||
                _selectedType != null)
              IconButton(
                icon: Icon(Icons.clear_all_rounded, color: p.textSecondary),
                tooltip: 'Clear Filters',
                onPressed: () {
                  setState(() {
                    _selectedCardId = null;
                    _selectedType = null;
                    _selectedCategory = 'All';
                    _dateRange = null;
                  });
                  _load();
                },
              ),
          ],
        ),
        body: Column(
          children: [
            // Type filter tabs
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _TypeChip(
                    label: 'All',
                    selected: _selectedType == null,
                    onTap: () {
                      setState(() => _selectedType = null);
                      _load();
                    },
                  ),
                  _TypeChip(
                    label: 'Purchases',
                    selected: _selectedType == CreditCardTxType.purchase,
                    onTap: () {
                      setState(
                          () => _selectedType = CreditCardTxType.purchase);
                      _load();
                    },
                  ),
                  _TypeChip(
                    label: 'Payments',
                    selected: _selectedType == CreditCardTxType.payment,
                    onTap: () {
                      setState(
                          () => _selectedType = CreditCardTxType.payment);
                      _load();
                    },
                  ),
                  _TypeChip(
                    label: 'Refunds',
                    selected: _selectedType == CreditCardTxType.refund,
                    onTap: () {
                      setState(() => _selectedType = CreditCardTxType.refund);
                      _load();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Category + Card filter row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      key: ValueKey('card_dd_${_cards.length}_$_selectedCardId'),
                      initialValue:
                          _cards.any((c) => c.id == _selectedCardId)
                              ? _selectedCardId
                              : null,
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: [
                        const DropdownMenuItem<int?>(
                          value: null,
                          child: Text('All Cards'),
                        ),
                        ..._cards.map((c) => DropdownMenuItem<int?>(
                              value: c.id,
                              child: Text(c.cardName),
                            )),
                      ],
                      onChanged: (v) {
                        setState(() => _selectedCardId = v);
                        _load();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: categories.contains(_selectedCategory)
                          ? _selectedCategory
                          : 'All',
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      ),
                      items: categories
                          .map((cat) => DropdownMenuItem(
                                value: cat,
                                child: Text(cat),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _selectedCategory = v);
                          _load();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: _loading
                  ? Center(child: CircularProgressIndicator(color: p.primary))
                  : _transactions.isEmpty
                      ? Center(
                          child: Text(
                            'No credit card transactions found.',
                            style: DuoTypography.body
                                .copyWith(color: p.textSecondary),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(20),
                          itemCount: _transactions.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final tx = _transactions[idx];
                            final isPurchase =
                                tx.type == CreditCardTxType.purchase;
                            return Material(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                onTap: () => _showDetails(tx),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: p.divider),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: isPurchase
                                              ? p.expense.withValues(alpha: 0.12)
                                              : p.income.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          isPurchase
                                              ? Icons.shopping_bag_outlined
                                              : (tx.type ==
                                                      CreditCardTxType.payment
                                                  ? Icons.payments_outlined
                                                  : Icons.replay_rounded),
                                          color: isPurchase
                                              ? p.expense
                                              : p.income,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              tx.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: DuoTypography.bodyMedium
                                                  .copyWith(
                                                color: p.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${_cardNameFor(tx.cardId)} • ${tx.category} • ${DateFormat('d MMM').format(tx.transactionDate)}',
                                              style: DuoTypography
                                                  .secondaryLabel
                                                  .copyWith(
                                                color: p.textSecondary,
                                                fontSize: 11.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '${isPurchase ? '-' : '+'}${DuoFormatters.formatCurrency(tx.amount)}',
                                        style: DuoTypography.bodyMedium
                                            .copyWith(
                                          fontFamily: DuoTypography.displayFont,
                                          color: isPurchase
                                              ? p.expense
                                              : p.income,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        selected: selected,
        showCheckmark: false,
        label: Text(label),
        labelStyle: DuoTypography.secondaryLabelMedium.copyWith(
          color: selected
              ? (p.isDark ? p.background : Colors.white)
              : p.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: p.surface,
        selectedColor: p.primary,
        side: BorderSide(color: selected ? p.primary : p.divider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
