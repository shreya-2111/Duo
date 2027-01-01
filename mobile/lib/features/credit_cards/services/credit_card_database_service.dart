import 'package:flutter/foundation.dart';
import '../../../core/storage/local_db.dart';
import '../models/credit_card_model.dart';

class CreditCardDatabaseService {
  static final List<CreditCardModel> _inMemoryCards = [];
  static final List<CreditCardTransactionModel> _inMemoryTx = [];
  static int _nextCardId = 1;
  static int _nextTxId = 1;

  @visibleForTesting
  static void clearInMemoryForTest() {
    _inMemoryCards.clear();
    _inMemoryTx.clear();
    _nextCardId = 1;
    _nextTxId = 1;
  }

  static double _computeOutstanding(
    int cardId,
    List<CreditCardTransactionModel> txs,
  ) {
    double balance = 0.0;
    for (final tx in txs) {
      if (tx.cardId != cardId) continue;
      switch (tx.type) {
        case CreditCardTxType.purchase:
          balance += tx.amount;
          break;
        case CreditCardTxType.payment:
        case CreditCardTxType.refund:
          balance -= tx.amount;
          break;
      }
    }
    return balance < 0 ? 0.0 : balance;
  }

  static Future<List<CreditCardModel>> getCardsWithBalances() async {
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        return _inMemoryCards
            .map((c) => c.copyWith(
                  outstandingBalance:
                      _computeOutstanding(c.id ?? -1, _inMemoryTx),
                ))
            .toList();
      }
      final cardRows = await db.query(
        'credit_cards',
        orderBy: 'created_at ASC',
      );
      final txRows = await db.query('credit_card_transactions');
      final txs = txRows.map(CreditCardTransactionModel.fromMap).toList();

      return cardRows.map((row) {
        final card = CreditCardModel.fromMap(row);
        final outstanding = _computeOutstanding(card.id ?? -1, txs);
        return card.copyWith(outstandingBalance: outstanding);
      }).toList();
    } catch (e) {
      debugPrint('getCardsWithBalances error: $e');
      return [];
    }
  }

  static Future<CreditCardDashboardSummary> getDashboardSummary() async {
    final cards = await getCardsWithBalances();
    final txs = await getTransactions();

    double totalLimit = 0.0;
    double totalSpent = 0.0;
    for (final c in cards) {
      totalLimit += c.creditLimit;
      totalSpent += c.outstandingBalance;
    }
    final available = totalLimit - totalSpent;
    final utilization =
        totalLimit > 0 ? (totalSpent / totalLimit * 100.0) : 0.0;

    return CreditCardDashboardSummary(
      totalLimit: totalLimit,
      totalSpent: totalSpent,
      availableLimit: available,
      utilizationPercent: utilization,
      cards: cards,
      recentTransactions: txs.take(10).toList(),
    );
  }

  static Future<CreditCardModel> createCard(CreditCardModel card) async {
    final now = DateTime.now();
    final toInsert = card.copyWith(createdAt: now, updatedAt: now);
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        final created = toInsert.copyWith(id: _nextCardId++);
        _inMemoryCards.add(created);
        return created;
      }
      final map = toInsert.toMap()..remove('id');
      final insertedId = await db.insert('credit_cards', map);
      return toInsert.copyWith(id: insertedId);
    } catch (e) {
      debugPrint('createCard error: $e');
      rethrow;
    }
  }

  static Future<CreditCardModel> updateCard(CreditCardModel card) async {
    if (card.id == null) return createCard(card);
    final updated = card.copyWith(updatedAt: DateTime.now());
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        final idx = _inMemoryCards.indexWhere((c) => c.id == updated.id);
        if (idx != -1) _inMemoryCards[idx] = updated;
        return updated;
      }
      await db.update(
        'credit_cards',
        updated.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
      return updated;
    } catch (e) {
      debugPrint('updateCard error: $e');
      rethrow;
    }
  }

  static Future<void> deleteCard(int cardId) async {
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        _inMemoryCards.removeWhere((c) => c.id == cardId);
        _inMemoryTx.removeWhere((t) => t.cardId == cardId);
        return;
      }
      await db.delete(
        'credit_card_transactions',
        where: 'card_id = ?',
        whereArgs: [cardId],
      );
      await db.delete(
        'credit_cards',
        where: 'id = ?',
        whereArgs: [cardId],
      );
    } catch (e) {
      debugPrint('deleteCard error: $e');
      rethrow;
    }
  }

  static Future<List<CreditCardTransactionModel>> getTransactions({
    int? cardId,
    CreditCardTxType? type,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final db = await DuoLocalDb.database;
      List<CreditCardTransactionModel> list;
      if (db == null) {
        list = List.from(_inMemoryTx);
      } else {
        final rows = await db.query(
          'credit_card_transactions',
          orderBy: 'transaction_date DESC, id DESC',
        );
        list = rows.map(CreditCardTransactionModel.fromMap).toList();
      }

      if (cardId != null) {
        list = list.where((t) => t.cardId == cardId).toList();
      }
      if (type != null) {
        list = list.where((t) => t.type == type).toList();
      }
      if (category != null && category.isNotEmpty && category != 'All') {
        list = list.where((t) => t.category == category).toList();
      }
      if (startDate != null) {
        final s = DateTime(startDate.year, startDate.month, startDate.day);
        list = list.where((t) => !t.transactionDate.isBefore(s)).toList();
      }
      if (endDate != null) {
        final e =
            DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59);
        list = list.where((t) => !t.transactionDate.isAfter(e)).toList();
      }

      list.sort((a, b) {
        final cmp = b.transactionDate.compareTo(a.transactionDate);
        if (cmp != 0) return cmp;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
      return list;
    } catch (e) {
      debugPrint('getTransactions error: $e');
      return [];
    }
  }

  static Future<CreditCardTransactionModel> createTransaction(
    CreditCardTransactionModel tx,
  ) async {
    final now = DateTime.now();
    final toInsert = tx.copyWith(createdAt: now, updatedAt: now);
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        final created = toInsert.copyWith(id: _nextTxId++);
        _inMemoryTx.insert(0, created);
        return created;
      }
      final map = toInsert.toMap()..remove('id');
      final insertedId = await db.insert('credit_card_transactions', map);
      return toInsert.copyWith(id: insertedId);
    } catch (e) {
      debugPrint('createTransaction error: $e');
      rethrow;
    }
  }

  static Future<CreditCardTransactionModel> updateTransaction(
    CreditCardTransactionModel tx,
  ) async {
    if (tx.id == null) return createTransaction(tx);
    final updated = tx.copyWith(updatedAt: DateTime.now());
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        final idx = _inMemoryTx.indexWhere((t) => t.id == updated.id);
        if (idx != -1) _inMemoryTx[idx] = updated;
        return updated;
      }
      await db.update(
        'credit_card_transactions',
        updated.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [updated.id],
      );
      return updated;
    } catch (e) {
      debugPrint('updateTransaction error: $e');
      rethrow;
    }
  }

  static Future<void> deleteTransaction(int id) async {
    try {
      final db = await DuoLocalDb.database;
      if (db == null) {
        _inMemoryTx.removeWhere((t) => t.id == id);
        return;
      }
      await db.delete(
        'credit_card_transactions',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      debugPrint('deleteTransaction error: $e');
      rethrow;
    }
  }
}
