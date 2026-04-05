import 'package:hive/hive.dart';

part 'loan.g.dart';

@HiveType(typeId: 3)
enum LoanType {
  @HiveField(0)
  given,   // Money I lent to someone
  @HiveField(1)
  taken,   // Money I borrowed
}

@HiveType(typeId: 4)
class Loan extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String personName;

  @HiveField(2)
  final double principal;

  @HiveField(3)
  double amountPaid;

  @HiveField(4)
  final LoanType type;

  @HiveField(5)
  final DateTime startDate;

  @HiveField(6)
  final DateTime? dueDate;

  @HiveField(7)
  final String? notes;

  @HiveField(8)
  bool isSettled;

  @HiveField(9)
  final String? phoneNumber;

  Loan({
    required this.id,
    required this.personName,
    required this.principal,
    this.amountPaid = 0.0,
    required this.type,
    required this.startDate,
    this.dueDate,
    this.notes,
    this.isSettled = false,
    this.phoneNumber,
  });

  double get balance => principal - amountPaid;
  double get progressPercent => amountPaid / principal;
  bool get isOverdue =>
      dueDate != null && DateTime.now().isAfter(dueDate!) && !isSettled;
}
