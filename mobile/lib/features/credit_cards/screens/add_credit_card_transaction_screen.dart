import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../models/credit_card_model.dart';
import '../services/credit_card_database_service.dart';

class AddCreditCardTransactionScreen extends StatefulWidget {
  final List<CreditCardModel> cards;
  final CreditCardTxType initialType;
  final int? initialCardId;
  final CreditCardTransactionModel? txToEdit;

  const AddCreditCardTransactionScreen({
    super.key,
    required this.cards,
    this.initialType = CreditCardTxType.purchase,
    this.initialCardId,
    this.txToEdit,
  });

  @override
  State<AddCreditCardTransactionScreen> createState() =>
      _AddCreditCardTransactionScreenState();
}

class _AddCreditCardTransactionScreenState
    extends State<AddCreditCardTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late CreditCardTxType _type;
  late int _selectedCardId;
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _notesController;
  late String _category;
  late DateTime _txDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final tx = widget.txToEdit;
    _type = tx?.type ?? widget.initialType;
    _selectedCardId = tx?.cardId ??
        widget.initialCardId ??
        (widget.cards.isNotEmpty ? widget.cards.first.id ?? 0 : 0);

    _titleController = TextEditingController(
      text: tx?.title ??
          (_type == CreditCardTxType.payment ? 'Credit Card Bill Payment' : ''),
    );
    _amountController = TextEditingController(
      text: tx != null ? tx.amount.toStringAsFixed(0) : '',
    );
    _notesController = TextEditingController(text: tx?.notes ?? '');
    _category = tx?.category ??
        (_type == CreditCardTxType.payment
            ? 'Bill Payment'
            : CreditCardCategories.purchaseCategories.first);
    _txDate = tx?.transactionDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  CreditCardModel? get _selectedCard {
    for (final c in widget.cards) {
      if (c.id == _selectedCardId) return c;
    }
    return widget.cards.isNotEmpty ? widget.cards.first : null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _txDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && mounted) {
      setState(() => _txDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final amt = double.parse(_amountController.text.trim());
      final now = DateTime.now();
      final cat = _type == CreditCardTxType.payment
          ? 'Bill Payment'
          : _category;

      if (widget.txToEdit == null) {
        await CreditCardDatabaseService.createTransaction(
          CreditCardTransactionModel(
            cardId: _selectedCardId,
            type: _type,
            title: _titleController.text.trim(),
            amount: amt,
            category: cat,
            transactionDate: _txDate,
            notes: _notesController.text.trim(),
            createdAt: now,
            updatedAt: now,
          ),
        );
      } else {
        await CreditCardDatabaseService.updateTransaction(
          widget.txToEdit!.copyWith(
            cardId: _selectedCardId,
            type: _type,
            title: _titleController.text.trim(),
            amount: amt,
            category: cat,
            transactionDate: _txDate,
            notes: _notesController.text.trim(),
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save transaction: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final card = _selectedCard;
    final isEdit = widget.txToEdit != null;

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
          onPressed: () => Navigator.of(context).pop(false),
        ),
        title: Text(
          isEdit ? 'Edit Card Expense' : 'Add Card Expense',
          style: DuoTypography.sectionTitle.copyWith(
            fontFamily: DuoTypography.displayFont,
            color: p.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Card Selector
              Text(
                'Credit Card',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  color: p.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: widget.cards.any((c) => c.id == _selectedCardId)
                    ? _selectedCardId
                    : (widget.cards.isNotEmpty ? widget.cards.first.id : null),
                items: widget.cards.map((c) {
                  return DropdownMenuItem<int>(
                    value: c.id ?? 0,
                    child: Text(
                      '${c.cardName} (${DuoFormatters.formatCurrency(c.availableCredit)} avail.)',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCardId = v);
                },
              ),
              if (card != null && _type == CreditCardTxType.payment) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Outstanding: ${DuoFormatters.formatCurrency(card.outstandingBalance)}',
                      style: DuoTypography.secondaryLabel.copyWith(
                        color: p.textSecondary,
                      ),
                    ),
                    if (card.outstandingBalance > 0)
                      TextButton(
                        onPressed: () {
                          _amountController.text =
                              card.outstandingBalance.toStringAsFixed(0);
                        },
                        child: Text(
                          'Pay Full Balance',
                          style: TextStyle(
                            color: p.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),

              Text(
                'Transaction Title',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  color: p.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'e.g. Amazon Order, Flight Ticket',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a transaction title'
                    : null,
              ),
              const SizedBox(height: 16),

              Text(
                'Amount (₹)',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  color: p.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: const InputDecoration(
                  hintText: '0',
                  prefixText: '₹ ',
                ),
                validator: (v) {
                  final val = double.tryParse(v?.trim() ?? '');
                  if (val == null || val <= 0) {
                    return 'Enter an amount greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              if (_type != CreditCardTxType.payment) ...[
                Text(
                  'Category',
                  style: DuoTypography.secondaryLabelMedium.copyWith(
                    color: p.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: CreditCardCategories.purchaseCategories
                          .contains(_category)
                      ? _category
                      : CreditCardCategories.purchaseCategories.first,
                  items: CreditCardCategories.purchaseCategories
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(cat),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: 16),
              ],

              Text(
                'Transaction Date',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  color: p.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.divider),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          size: 18, color: p.primary),
                      const SizedBox(width: 10),
                      Text(
                        DateFormat('d MMM yyyy').format(_txDate),
                        style: DuoTypography.body.copyWith(color: p.textPrimary),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                'Notes (Optional)',
                style: DuoTypography.secondaryLabelMedium.copyWith(
                  color: p.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add optional details...',
                ),
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.primary,
                    foregroundColor: p.isDark ? p.background : Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _isSaving
                        ? 'Saving...'
                        : (_type == CreditCardTxType.payment
                            ? 'Record Bill Payment'
                            : 'Save Transaction'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
