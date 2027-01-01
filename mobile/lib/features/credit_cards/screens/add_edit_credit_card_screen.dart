import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_theme.dart';
import '../models/credit_card_model.dart';
import '../services/credit_card_database_service.dart';

class AddEditCreditCardScreen extends StatefulWidget {
  final CreditCardModel? cardToEdit;

  const AddEditCreditCardScreen({super.key, this.cardToEdit});

  @override
  State<AddEditCreditCardScreen> createState() =>
      _AddEditCreditCardScreenState();
}

class _AddEditCreditCardScreenState extends State<AddEditCreditCardScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _bankController;
  late TextEditingController _limitController;
  late int _billingDay;
  late int _dueDay;
  late String _selectedColor;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final c = widget.cardToEdit;
    _nameController = TextEditingController(text: c?.cardName ?? '');
    _bankController = TextEditingController(text: c?.bankName ?? '');
    _limitController = TextEditingController(
      text: c != null ? c.creditLimit.toStringAsFixed(0) : '',
    );
    _billingDay = c?.billingDay ?? 1;
    _dueDay = c?.dueDay ?? 20;
    _selectedColor = c?.color ?? 'forest';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bankController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final limit = double.parse(_limitController.text.trim());
      final now = DateTime.now();
      if (widget.cardToEdit == null) {
        await CreditCardDatabaseService.createCard(
          CreditCardModel(
            cardName: _nameController.text.trim(),
            bankName: _bankController.text.trim(),
            creditLimit: limit,
            billingDay: _billingDay,
            dueDay: _dueDay,
            color: _selectedColor,
            createdAt: now,
            updatedAt: now,
          ),
        );
      } else {
        await CreditCardDatabaseService.updateCard(
          widget.cardToEdit!.copyWith(
            cardName: _nameController.text.trim(),
            bankName: _bankController.text.trim(),
            creditLimit: limit,
            billingDay: _billingDay,
            dueDay: _dueDay,
            color: _selectedColor,
          ),
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save card: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final isEdit = widget.cardToEdit != null;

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
          isEdit ? 'Edit Credit Card' : 'Add Credit Card',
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
              _FieldLabel('Card Name'),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'e.g. Millennia, Amazon Pay ICICI',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a card name'
                    : null,
              ),
              const SizedBox(height: 16),

              _FieldLabel('Bank Name'),
              TextFormField(
                controller: _bankController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  hintText: 'e.g. HDFC Bank, ICICI Bank, SBI',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter a bank name'
                    : null,
              ),
              const SizedBox(height: 16),

              _FieldLabel('Total Credit Limit (₹)'),
              TextFormField(
                controller: _limitController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                ],
                decoration: const InputDecoration(
                  hintText: 'e.g. 50000',
                  prefixText: '₹ ',
                ),
                validator: (v) {
                  final val = double.tryParse(v?.trim() ?? '');
                  if (val == null || val <= 0) {
                    return 'Enter a valid credit limit greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              _FieldLabel('Card Color (Optional)'),
              Row(
                children: CreditCardColors.options.map((opt) {
                  final selected = opt.key == _selectedColor;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: InkWell(
                      onTap: () => setState(() => _selectedColor = opt.key),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: opt.color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? p.accent : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: selected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 18,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),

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
                        : (isEdit ? 'Update Credit Card' : 'Save Credit Card'),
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

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: DuoTypography.secondaryLabelMedium.copyWith(
          fontFamily: DuoTypography.displayFont,
          color: p.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
