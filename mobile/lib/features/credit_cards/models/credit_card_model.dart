import 'package:flutter/material.dart';

class CreditCardColorOption {
  final String key;
  final String label;
  final Color color;

  const CreditCardColorOption({
    required this.key,
    required this.label,
    required this.color,
  });
}

class CreditCardColors {
  static const List<CreditCardColorOption> options = [
    CreditCardColorOption(
      key: 'forest',
      label: 'Deep Forest',
      color: Color(0xFF173D30),
    ),
    CreditCardColorOption(
      key: 'emerald',
      label: 'Forest Green',
      color: Color(0xFF245B45),
    ),
    CreditCardColorOption(
      key: 'slate',
      label: 'Pine Slate',
      color: Color(0xFF2E4239),
    ),
    CreditCardColorOption(
      key: 'gold',
      label: 'Bronze Gold',
      color: Color(0xFF7B6030),
    ),
    CreditCardColorOption(
      key: 'charcoal',
      label: 'Charcoal',
      color: Color(0xFF232926),
    ),
  ];

  static Color resolve(String? key) {
    if (key == null || key.isEmpty) return options.first.color;
    return options
        .firstWhere(
          (c) => c.key == key,
          orElse: () => options.first,
        )
        .color;
  }
}

class CreditCardCategories {
  static const List<String> purchaseCategories = [
    'Shopping',
    'Food & Dining',
    'Travel',
    'Bills & Utilities',
    'Entertainment',
    'Fuel',
    'Health',
    'Other',
  ];
}

enum CreditCardTxType {
  purchase('purchase', 'Purchase'),
  payment('payment', 'Bill Payment'),
  refund('refund', 'Refund');

  final String dbValue;
  final String label;
  const CreditCardTxType(this.dbValue, this.label);

  static CreditCardTxType fromDb(String? value) {
    switch (value) {
      case 'payment':
        return CreditCardTxType.payment;
      case 'refund':
        return CreditCardTxType.refund;
      default:
        return CreditCardTxType.purchase;
    }
  }
}

class CreditCardModel {
  final int? id;
  final String cardName;
  final String bankName;
  final double creditLimit;
  final int billingDay;
  final int dueDay;
  final String color;
  final DateTime createdAt;
  final DateTime updatedAt;
  final double outstandingBalance;

  const CreditCardModel({
    this.id,
    required this.cardName,
    required this.bankName,
    required this.creditLimit,
    required this.billingDay,
    required this.dueDay,
    this.color = 'forest',
    required this.createdAt,
    required this.updatedAt,
    this.outstandingBalance = 0.0,
  });

  double get availableCredit => creditLimit - outstandingBalance;

  double get utilizationPercent =>
      creditLimit > 0 ? (outstandingBalance / creditLimit * 100.0) : 0.0;

  double get clampedProgress =>
      creditLimit > 0 ? (outstandingBalance / creditLimit).clamp(0.0, 1.0) : 0.0;

  CreditCardModel copyWith({
    int? id,
    String? cardName,
    String? bankName,
    double? creditLimit,
    int? billingDay,
    int? dueDay,
    String? color,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? outstandingBalance,
  }) {
    return CreditCardModel(
      id: id ?? this.id,
      cardName: cardName ?? this.cardName,
      bankName: bankName ?? this.bankName,
      creditLimit: creditLimit ?? this.creditLimit,
      billingDay: billingDay ?? this.billingDay,
      dueDay: dueDay ?? this.dueDay,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      outstandingBalance: outstandingBalance ?? this.outstandingBalance,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'card_name': cardName,
      'bank_name': bankName,
      'credit_limit': creditLimit,
      'billing_day': billingDay,
      'due_day': dueDay,
      'color': color,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory CreditCardModel.fromMap(
    Map<String, dynamic> map, {
    double outstandingBalance = 0.0,
  }) {
    return CreditCardModel(
      id: map['id'] is int ? map['id'] as int : int.tryParse('${map['id']}'),
      cardName: map['card_name']?.toString() ?? '',
      bankName: map['bank_name']?.toString() ?? '',
      creditLimit: double.tryParse('${map['credit_limit']}') ?? 0.0,
      billingDay: int.tryParse('${map['billing_day']}') ?? 1,
      dueDay: int.tryParse('${map['due_day']}') ?? 15,
      color: map['color']?.toString() ?? 'forest',
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at']?.toString() ?? '') ??
          DateTime.now(),
      outstandingBalance: outstandingBalance,
    );
  }
}

class CreditCardTransactionModel {
  final int? id;
  final int cardId;
  final CreditCardTxType type;
  final String title;
  final double amount;
  final String category;
  final DateTime transactionDate;
  final String notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CreditCardTransactionModel({
    this.id,
    required this.cardId,
    required this.type,
    required this.title,
    required this.amount,
    required this.category,
    required this.transactionDate,
    this.notes = '',
    required this.createdAt,
    required this.updatedAt,
  });

  CreditCardTransactionModel copyWith({
    int? id,
    int? cardId,
    CreditCardTxType? type,
    String? title,
    double? amount,
    String? category,
    DateTime? transactionDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CreditCardTransactionModel(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      type: type ?? this.type,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      transactionDate: transactionDate ?? this.transactionDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'card_id': cardId,
      'type': type.dbValue,
      'title': title,
      'amount': amount,
      'category': category,
      'transaction_date': transactionDate.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory CreditCardTransactionModel.fromMap(Map<String, dynamic> map) {
    return CreditCardTransactionModel(
      id: map['id'] is int ? map['id'] as int : int.tryParse('${map['id']}'),
      cardId: map['card_id'] is int
          ? map['card_id'] as int
          : int.tryParse('${map['card_id']}') ?? 0,
      type: CreditCardTxType.fromDb(map['type']?.toString()),
      title: map['title']?.toString() ?? '',
      amount: double.tryParse('${map['amount']}') ?? 0.0,
      category: map['category']?.toString() ?? 'Other',
      transactionDate:
          DateTime.tryParse(map['transaction_date']?.toString() ?? '') ??
              DateTime.now(),
      notes: map['notes']?.toString() ?? '',
      createdAt: DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updated_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class CreditCardDashboardSummary {
  final double totalLimit;
  final double totalSpent;
  final double availableLimit;
  final double utilizationPercent;
  final List<CreditCardModel> cards;
  final List<CreditCardTransactionModel> recentTransactions;

  const CreditCardDashboardSummary({
    required this.totalLimit,
    required this.totalSpent,
    required this.availableLimit,
    required this.utilizationPercent,
    required this.cards,
    required this.recentTransactions,
  });
}
