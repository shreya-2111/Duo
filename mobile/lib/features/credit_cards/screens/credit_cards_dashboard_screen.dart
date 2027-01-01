import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../models/credit_card_model.dart';
import '../services/credit_card_database_service.dart';
import '../widgets/credit_card_item.dart';
import '../widgets/credit_card_overview_hero.dart';
import 'add_credit_card_transaction_screen.dart';
import 'add_edit_credit_card_screen.dart';
import 'credit_card_transactions_screen.dart';

class CreditCardsDashboardScreen extends StatefulWidget {
  const CreditCardsDashboardScreen({super.key});

  @override
  State<CreditCardsDashboardScreen> createState() =>
      _CreditCardsDashboardScreenState();
}

class _CreditCardsDashboardScreenState
    extends State<CreditCardsDashboardScreen> {
  CreditCardDashboardSummary? _summary;
  bool _loading = true;
  bool _cardsExpanded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final summary = await CreditCardDatabaseService.getDashboardSummary();
    if (mounted) {
      setState(() {
        _summary = summary;
        _loading = false;
      });
    }
  }

  Future<void> _openAddOrEditCard([CreditCardModel? card]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditCreditCardScreen(cardToEdit: card),
      ),
    );
    if (changed == true) _load();
  }

  Future<void> _openAddTransaction(CreditCardTxType type, [int? cardId]) async {
    final cards = _summary?.cards ?? [];
    if (cards.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a credit card first.')),
      );
      return;
    }
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddCreditCardTransactionScreen(
          cards: cards,
          initialType: type,
          initialCardId: cardId,
        ),
      ),
    );
    if (changed == true) _load();
  }

  Future<void> _confirmDeleteCard(CreditCardModel card) async {
    final p = context.duoColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Credit Card?'),
        content: Text(
          'Delete "${card.cardName}" and all its credit card transactions?',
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
    if (confirmed == true && card.id != null) {
      await CreditCardDatabaseService.deleteCard(card.id!);
      _load();
    }
  }

  String _cardName(int cardId) {
    for (final c in _summary?.cards ?? []) {
      if (c.id == cardId) return c.cardName;
    }
    return 'Card';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    final summary = _summary;

    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: p.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Credit Cards',
          style: DuoTypography.sectionTitle.copyWith(
            fontFamily: DuoTypography.displayFont,
            color: p.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () => _openAddOrEditCard(),
              style: TextButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: p.isDark ? p.background : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text(
                'Add Card',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: p.primary))
          : RefreshIndicator(
              color: p.primary,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  CreditCardOverviewHero(
                    totalLimit: summary?.totalLimit ?? 0,
                    totalSpent: summary?.totalSpent ?? 0,
                    availableLimit: summary?.availableLimit ?? 0,
                    utilizationPercent: summary?.utilizationPercent ?? 0,
                  ),
                  const SizedBox(height: 16),

                  // Quick Action: Add Card Expense only
                  _QuickCardAction(
                    icon: Icons.shopping_bag_outlined,
                    label: 'Add Card Expense',
                    subtitle: 'Deducts from available credit limit',
                    onTap: () =>
                        _openAddTransaction(CreditCardTxType.purchase),
                  ),
                  const SizedBox(height: 24),

                  // Your Cards (Dropdown: collapsed shows heading only, expanded shows all cards)
                  Material(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () =>
                          setState(() => _cardsExpanded = !_cardsExpanded),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.divider),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Your Cards',
                                style: DuoTypography.sectionTitle.copyWith(
                                  fontFamily: DuoTypography.displayFont,
                                  color: p.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            if (summary != null && summary.cards.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: p.secondarySurface,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${summary.cards.length}',
                                  style:
                                      DuoTypography.secondaryLabelMedium.copyWith(
                                    color: p.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 6),
                            AnimatedRotation(
                              turns: _cardsExpanded ? 0.5 : 0.0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: p.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (summary == null || summary.cards.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.divider),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.credit_card_outlined,
                              size: 40, color: p.primary),
                          const SizedBox(height: 12),
                          Text(
                            'No credit cards added yet',
                            style: DuoTypography.cardHeading.copyWith(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Track your credit limit and card purchases separately from your salary.',
                            textAlign: TextAlign.center,
                            style: DuoTypography.secondaryLabel.copyWith(
                              color: p.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: () => _openAddOrEditCard(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: p.primary,
                              foregroundColor:
                                  p.isDark ? p.background : Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Add Credit Card'),
                          ),
                        ],
                      ),
                    )
                  else if (_cardsExpanded)
                    ...summary.cards.map((card) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CreditCardItem(
                            card: card,
                            onTap: () async {
                              final changed = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CreditCardTransactionsScreen(
                                    initialCardId: card.id,
                                  ),
                                ),
                              );
                              if (changed == true) _load();
                            },
                            onEdit: () => _openAddOrEditCard(card),
                            onDelete: () => _confirmDeleteCard(card),
                          ),
                        )),

                  const SizedBox(height: 16),

                  // Recent Credit Card Transactions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Card Activity',
                        style: DuoTypography.sectionTitle.copyWith(
                          fontFamily: DuoTypography.displayFont,
                          color: p.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final changed = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const CreditCardTransactionsScreen(),
                            ),
                          );
                          if (changed == true) _load();
                        },
                        child: Text(
                          'View All',
                          style: TextStyle(
                            color: p.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (summary == null || summary.recentTransactions.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: p.divider),
                      ),
                      child: Text(
                        'No credit card transactions yet.',
                        textAlign: TextAlign.center,
                        style: DuoTypography.secondaryLabel.copyWith(
                          color: p.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...summary.recentTransactions.take(5).map((tx) {
                      final isPurchase = tx.type == CreditCardTxType.purchase;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: p.divider),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: isPurchase
                                    ? p.expense.withValues(alpha: 0.12)
                                    : p.income.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isPurchase
                                    ? Icons.shopping_bag_outlined
                                    : (tx.type == CreditCardTxType.payment
                                        ? Icons.payments_outlined
                                        : Icons.replay_rounded),
                                color: isPurchase ? p.expense : p.income,
                                size: 19,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: DuoTypography.bodyMedium.copyWith(
                                      color: p.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${_cardName(tx.cardId)} • ${DateFormat('d MMM').format(tx.transactionDate)}',
                                    style:
                                        DuoTypography.secondaryLabel.copyWith(
                                      color: p.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${isPurchase ? '-' : '+'}${DuoFormatters.formatCurrency(tx.amount)}',
                              style: DuoTypography.bodyMedium.copyWith(
                                fontFamily: DuoTypography.displayFont,
                                color: isPurchase ? p.expense : p.income,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
    );
  }
}

class _QuickCardAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickCardAction({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.duoColors;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.divider),
            boxShadow: p.subtleShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: p.secondarySurface,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: p.primary, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DuoTypography.bodyMedium.copyWith(
                        fontFamily: DuoTypography.displayFont,
                        color: p.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: DuoTypography.secondaryLabel.copyWith(
                        color: p.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
