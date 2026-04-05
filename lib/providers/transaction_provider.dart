import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';

class TransactionProvider extends ChangeNotifier {
  static const _boxName = 'transactions';
  late Box<Transaction> _box;
  bool _isLoaded = false;

  List<Transaction> get all => _box.values.toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  List<Transaction> get recent => all.take(10).toList();

  bool get isLoaded => _isLoaded;

  double get totalBalance {
    double income = all
        .where((t) => t.type == TransactionType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
    double expense = all
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);
    return income - expense;
  }

  double get monthlyIncome {
    final now = DateTime.now();
    return all
        .where((t) =>
            t.type == TransactionType.income &&
            t.date.month == now.month &&
            t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get monthlyExpenses {
    final now = DateTime.now();
    return all
        .where((t) =>
            t.type == TransactionType.expense &&
            t.date.month == now.month &&
            t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Map<TransactionCategory, double> get categoryBreakdown {
    final map = <TransactionCategory, double>{};
    for (final t in all.where((t) => t.type == TransactionType.expense)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  List<double> get last6MonthsExpenses {
    final result = <double>[];
    final now = DateTime.now();
    for (int i = 5; i >= 0; i--) {
      final target = DateTime(now.year, now.month - i, 1);
      final total = all
          .where((t) =>
              t.type == TransactionType.expense &&
              t.date.month == target.month &&
              t.date.year == target.year)
          .fold(0.0, (sum, t) => sum + t.amount);
      result.add(total);
    }
    return result;
  }

  void init() {
    _box = Hive.box<Transaction>(_boxName);
    _isLoaded = true;
    // Add sample data on first run
    if (_box.isEmpty) {
      _addSampleData();
    }
    notifyListeners();
  }

  void _addSampleData() {
    const uuid = Uuid();
    final now = DateTime.now();
    final samples = [
      Transaction(
        id: uuid.v4(),
        amount: 45000,
        description: 'Monthly Salary',
        type: TransactionType.income,
        category: TransactionCategory.salary,
        date: DateTime(now.year, now.month, 1),
        balanceAfter: 45000,
      ),
      Transaction(
        id: uuid.v4(),
        amount: 1200,
        description: 'Sent to Mary Wanjiku',
        type: TransactionType.expense,
        category: TransactionCategory.mpesa,
        date: DateTime(now.year, now.month, now.day - 1),
        mpesaRef: 'QAX7B2K001',
        recipient: 'Mary Wanjiku',
        balanceAfter: 43800,
      ),
      Transaction(
        id: uuid.v4(),
        amount: 3500,
        description: 'Naivas Supermarket',
        type: TransactionType.expense,
        category: TransactionCategory.food,
        date: DateTime(now.year, now.month, now.day - 2),
        balanceAfter: 40300,
      ),
      Transaction(
        id: uuid.v4(),
        amount: 500,
        description: 'Matatu - CBD to Westlands',
        type: TransactionType.expense,
        category: TransactionCategory.transport,
        date: DateTime(now.year, now.month, now.day - 2),
      ),
      Transaction(
        id: uuid.v4(),
        amount: 2500,
        description: 'Electricity Bill - KPLC',
        type: TransactionType.expense,
        category: TransactionCategory.bills,
        date: DateTime(now.year, now.month, now.day - 3),
      ),
      Transaction(
        id: uuid.v4(),
        amount: 5000,
        description: 'Received from James Kamau',
        type: TransactionType.income,
        category: TransactionCategory.mpesa,
        date: DateTime(now.year, now.month, now.day - 3),
        mpesaRef: 'QAX7B2K002',
        recipient: 'James Kamau',
      ),
    ];

    for (final t in samples) {
      _box.add(t);
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    await _box.add(transaction);
    notifyListeners();
  }

  Future<void> deleteTransaction(Transaction transaction) async {
    await transaction.delete();
    notifyListeners();
  }

  Future<void> toggleFavorite(Transaction transaction) async {
    transaction.isFavorite = !transaction.isFavorite;
    await transaction.save();
    notifyListeners();
  }

  List<Transaction> filter({
    TransactionType? type,
    TransactionCategory? category,
    String? query,
    DateTime? from,
    DateTime? to,
  }) {
    return all.where((t) {
      if (type != null && t.type != type) return false;
      if (category != null && t.category != category) return false;
      if (query != null && query.isNotEmpty) {
        final q = query.toLowerCase();
        if (!t.description.toLowerCase().contains(q) &&
            !(t.recipient?.toLowerCase().contains(q) ?? false)) {
          return false;
        }
      }
      if (from != null && t.date.isBefore(from)) return false;
      if (to != null && t.date.isAfter(to)) return false;
      return true;
    }).toList();
  }
}
