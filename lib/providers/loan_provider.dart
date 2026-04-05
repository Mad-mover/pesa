import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/loan.dart';

class LoanProvider extends ChangeNotifier {
  static const _boxName = 'loans';
  late Box<Loan> _box;

  List<Loan> get all => _box.values.toList()
    ..sort((a, b) => b.startDate.compareTo(a.startDate));

  List<Loan> get active => all.where((l) => !l.isSettled).toList();
  List<Loan> get settled => all.where((l) => l.isSettled).toList();
  List<Loan> get overdue => active.where((l) => l.isOverdue).toList();

  double get totalOwed => active
      .where((l) => l.type == LoanType.taken)
      .fold(0.0, (s, l) => s + l.balance);

  double get totalLentOut => active
      .where((l) => l.type == LoanType.given)
      .fold(0.0, (s, l) => s + l.balance);

  void init() {
    _box = Hive.box<Loan>(_boxName);
    if (_box.isEmpty) _addSampleData();
    notifyListeners();
  }

  void _addSampleData() {
    const uuid = Uuid();
    final now = DateTime.now();
    final samples = [
      Loan(
        id: uuid.v4(),
        personName: 'David Omondi',
        principal: 10000,
        amountPaid: 4000,
        type: LoanType.given,
        startDate: DateTime(now.year, now.month - 1, 15),
        dueDate: DateTime(now.year, now.month + 1, 15),
        notes: 'For school fees',
        phoneNumber: '0712345678',
      ),
      Loan(
        id: uuid.v4(),
        personName: 'Equity Bank',
        principal: 50000,
        amountPaid: 12500,
        type: LoanType.taken,
        startDate: DateTime(now.year, now.month - 2, 1),
        dueDate: DateTime(now.year, now.month + 4, 1),
        notes: 'Business loan',
      ),
    ];
    for (final l in samples) {
      _box.add(l);
    }
    notifyListeners();
  }

  Future<void> addLoan(Loan loan) async {
    await _box.add(loan);
    notifyListeners();
  }

  Future<void> recordPayment(Loan loan, double amount) async {
    loan.amountPaid = (loan.amountPaid + amount).clamp(0, loan.principal);
    if (loan.amountPaid >= loan.principal) loan.isSettled = true;
    await loan.save();
    notifyListeners();
  }

  Future<void> settleLoan(Loan loan) async {
    loan.isSettled = true;
    loan.amountPaid = loan.principal;
    await loan.save();
    notifyListeners();
  }

  Future<void> deleteLoan(Loan loan) async {
    await loan.delete();
    notifyListeners();
  }
}
