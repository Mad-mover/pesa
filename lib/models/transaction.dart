import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

part 'transaction.g.dart';

@HiveType(typeId: 0)
enum TransactionType {
  @HiveField(0)
  income,
  @HiveField(1)
  expense,
  @HiveField(2)
  transfer,
}

@HiveType(typeId: 1)
enum TransactionCategory {
  @HiveField(0)
  food,
  @HiveField(1)
  transport,
  @HiveField(2)
  shopping,
  @HiveField(3)
  bills,
  @HiveField(4)
  mpesa,
  @HiveField(5)
  salary,
  @HiveField(6)
  savings,
  @HiveField(7)
  loans,
  @HiveField(8)
  other,
}

extension TransactionCategoryExtension on TransactionCategory {
  String get label {
    switch (this) {
      case TransactionCategory.food: return 'Food & Dining';
      case TransactionCategory.transport: return 'Transport';
      case TransactionCategory.shopping: return 'Shopping';
      case TransactionCategory.bills: return 'Bills & Utilities';
      case TransactionCategory.mpesa: return 'M-Pesa';
      case TransactionCategory.salary: return 'Salary';
      case TransactionCategory.savings: return 'Savings';
      case TransactionCategory.loans: return 'Loans';
      case TransactionCategory.other: return 'Other';
    }
  }

  String get emoji {
    switch (this) {
      case TransactionCategory.food: return '🍽️';
      case TransactionCategory.transport: return '🚌';
      case TransactionCategory.shopping: return '🛍️';
      case TransactionCategory.bills: return '⚡';
      case TransactionCategory.mpesa: return '📱';
      case TransactionCategory.salary: return '💼';
      case TransactionCategory.savings: return '🏦';
      case TransactionCategory.loans: return '💸';
      case TransactionCategory.other: return '📦';
    }
  }

  Color get color {
    switch (this) {
      case TransactionCategory.food: return AppColors.catFood;
      case TransactionCategory.transport: return AppColors.catTransport;
      case TransactionCategory.shopping: return AppColors.catShopping;
      case TransactionCategory.bills: return AppColors.catBills;
      case TransactionCategory.mpesa: return AppColors.catMpesa;
      case TransactionCategory.salary: return AppColors.catSalary;
      case TransactionCategory.savings: return AppColors.catSavings;
      case TransactionCategory.loans: return AppColors.catLoans;
      case TransactionCategory.other: return AppColors.catOther;
    }
  }
}

@HiveType(typeId: 2)
class Transaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final TransactionType type;

  @HiveField(4)
  final TransactionCategory category;

  @HiveField(5)
  final DateTime date;

  @HiveField(6)
  final String? mpesaRef;

  @HiveField(7)
  final String? recipient;

  @HiveField(8)
  final double? balanceAfter;

  @HiveField(9)
  bool isFavorite;

  @HiveField(10)
  final String? notes;

  Transaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.type,
    required this.category,
    required this.date,
    this.mpesaRef,
    this.recipient,
    this.balanceAfter,
    this.isFavorite = false,
    this.notes,
  });

  bool get isIncome => type == TransactionType.income;
  bool get isExpense => type == TransactionType.expense;
}
