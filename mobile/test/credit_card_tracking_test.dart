import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:duo/core/storage/local_db.dart';
import 'package:duo/core/theme/app_theme.dart';
import 'package:duo/features/credit_cards/models/credit_card_model.dart';
import 'package:duo/features/credit_cards/screens/credit_cards_dashboard_screen.dart';
import 'package:duo/features/credit_cards/services/credit_card_database_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    CreditCardDatabaseService.clearInMemoryForTest();
  });

  group('CreditCardDatabaseService balance & separation tests', () {
    test('calculates limit, spent, available credit, and utilization accurately',
        () async {
      final now = DateTime.now();
      final card = await CreditCardDatabaseService.createCard(
        CreditCardModel(
          cardName: 'Millennia',
          bankName: 'HDFC Bank',
          creditLimit: 50000,
          billingDay: 5,
          dueDay: 25,
          createdAt: now,
          updatedAt: now,
        ),
      );
      expect(card.id, isNotNull);

      // Record ₹20,000 purchase
      final purchase = await CreditCardDatabaseService.createTransaction(
        CreditCardTransactionModel(
          cardId: card.id!,
          type: CreditCardTxType.purchase,
          title: 'Electronics',
          amount: 20000,
          category: 'Shopping',
          transactionDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      var summary = await CreditCardDatabaseService.getDashboardSummary();
      expect(summary.totalLimit, 50000);
      expect(summary.totalSpent, 20000);
      expect(summary.availableLimit, 30000);
      expect(summary.utilizationPercent, 40.0);

      // Verify salary expenses remain completely separate (untouched)
      final salaryExpenses = await DuoLocalDb.getExpenses();
      expect(salaryExpenses, isEmpty);

      // Record ₹5,000 bill payment
      await CreditCardDatabaseService.createTransaction(
        CreditCardTransactionModel(
          cardId: card.id!,
          type: CreditCardTxType.payment,
          title: 'Credit Card Bill Payment',
          amount: 5000,
          category: 'Bill Payment',
          transactionDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      summary = await CreditCardDatabaseService.getDashboardSummary();
      expect(summary.totalSpent, 15000);
      expect(summary.availableLimit, 35000);
      expect(summary.utilizationPercent, 30.0);

      // Edit purchase from 20,000 to 10,000 -> outstanding becomes 5,000
      await CreditCardDatabaseService.updateTransaction(
        purchase.copyWith(amount: 10000),
      );
      summary = await CreditCardDatabaseService.getDashboardSummary();
      expect(summary.totalSpent, 5000);
      expect(summary.availableLimit, 45000);

      // Delete purchase -> outstanding clamps to 0
      await CreditCardDatabaseService.deleteTransaction(purchase.id!);
      summary = await CreditCardDatabaseService.getDashboardSummary();
      expect(summary.totalSpent, 0);
      expect(summary.availableLimit, 50000);
    });

    test('supports multiple credit cards with independent balances', () async {
      final now = DateTime.now();
      final card1 = await CreditCardDatabaseService.createCard(
        CreditCardModel(
          cardName: 'Card A',
          bankName: 'HDFC',
          creditLimit: 50000,
          billingDay: 1,
          dueDay: 20,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final card2 = await CreditCardDatabaseService.createCard(
        CreditCardModel(
          cardName: 'Card B',
          bankName: 'ICICI',
          creditLimit: 30000,
          billingDay: 10,
          dueDay: 28,
          createdAt: now,
          updatedAt: now,
        ),
      );

      await CreditCardDatabaseService.createTransaction(
        CreditCardTransactionModel(
          cardId: card1.id!,
          type: CreditCardTxType.purchase,
          title: 'Flight',
          amount: 12000,
          category: 'Travel',
          transactionDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      final cards = await CreditCardDatabaseService.getCardsWithBalances();
      expect(cards.length, 2);
      expect(cards[0].availableCredit, 38000);
      expect(cards[1].availableCredit, 30000);

      // Filter transactions by card
      final card2Txs =
          await CreditCardDatabaseService.getTransactions(cardId: card2.id);
      expect(card2Txs, isEmpty);
    });
  });

  group('CreditCardsDashboardScreen widget test', () {
    testWidgets('renders empty state and adds a new credit card',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const CreditCardsDashboardScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Credit Cards'), findsOneWidget);
      expect(find.text('No credit cards added yet'), findsOneWidget);

      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Credit Card'));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byType(TextFormField).at(0), 'Amazon Pay');
      await tester.enterText(
          find.byType(TextFormField).at(1), 'ICICI Bank');
      await tester.enterText(find.byType(TextFormField).at(2), '40000');

      await tester.ensureVisible(find.text('Save Credit Card'));
      await tester.tap(find.text('Save Credit Card'));
      await tester.pumpAndSettle();

      // Expand Your Cards dropdown
      await tester.ensureVisible(find.text('Your Cards'));
      await tester.tap(find.text('Your Cards'));
      await tester.pumpAndSettle();

      expect(find.text('Amazon Pay'), findsOneWidget);
      expect(find.text('ICICI Bank'), findsOneWidget);
    });
  });
}
