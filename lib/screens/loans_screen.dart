import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../models/loan.dart';
import '../providers/loan_provider.dart';
import '../utils/formatters.dart';
import '../widgets/pesa_button.dart';

class LoansScreen extends StatefulWidget {
  const LoansScreen({super.key});

  @override
  State<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends State<LoansScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            Consumer<LoanProvider>(
              builder: (ctx, provider, _) => _buildSummaryRow(provider),
            ),
            _buildTabs(),
            Expanded(
              child: Consumer<LoanProvider>(
                builder: (ctx, provider, _) => TabBarView(
                  controller: _tabCtrl,
                  children: [
                    _LoanList(
                        loans: provider.active
                            .where((l) => l.type == LoanType.taken)
                            .toList()),
                    _LoanList(
                        loans: provider.active
                            .where((l) => l.type == LoanType.given)
                            .toList()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddLoanSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: Text('Add Loan',
            style: AppTypography.labelLg
                .copyWith(color: AppColors.onPrimary)),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ).animate(delay: 500.ms).scale(
            begin: const Offset(0, 0),
            end: const Offset(1, 1),
            curve: Curves.elasticOut,
          ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.go('/home'),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back_rounded,
                  color: AppColors.onSurface, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Text('Loans & Debts', style: AppTypography.headlineSm),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildSummaryRow(LoanProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: _SummaryChip(
              label: 'I Owe',
              amount: provider.totalOwed,
              color: AppColors.catLoans,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryChip(
              label: 'Owed to Me',
              amount: provider.totalLentOut,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    ).animate(delay: 100.ms).fadeIn(duration: 400.ms);
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: TabBar(
        controller: _tabCtrl,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.onSurfaceVariant,
        labelStyle: AppTypography.titleSm.copyWith(fontWeight: FontWeight.w600),
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: AppColors.outlineVariant,
        tabs: const [
          Tab(text: 'Borrowed'),
          Tab(text: 'Lent Out'),
        ],
      ),
    );
  }

  void _showAddLoanSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddLoanSheet(),
    );
  }
}

class _LoanList extends StatelessWidget {
  final List<Loan> loans;

  const _LoanList({required this.loans});

  @override
  Widget build(BuildContext context) {
    if (loans.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🤝', style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No loans here',
                style: AppTypography.headlineSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                )),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
      itemCount: loans.length,
      itemBuilder: (ctx, i) => _LoanCard(loan: loans[i], index: i),
    );
  }
}

class _LoanCard extends StatelessWidget {
  final Loan loan;
  final int index;

  const _LoanCard({required this.loan, required this.index});

  @override
  Widget build(BuildContext context) {
    final isTaken = loan.type == LoanType.taken;
    final color = isTaken ? AppColors.catLoans : AppColors.primary;
    final progress = loan.progressPercent.clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: loan.isOverdue
              ? AppColors.error.withValues(alpha: 0.4)
              : color.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loan.personName, style: AppTypography.titleMd),
                    if (loan.notes != null)
                      Text(loan.notes!,
                          style: AppTypography.labelMd,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (loan.isOverdue)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('OVERDUE',
                      style: AppTypography.labelSm
                          .copyWith(color: AppColors.error, fontSize: 9)),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Progress
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Paid: ${Formatters.currency(loan.amountPaid)}',
                style: AppTypography.labelMd.copyWith(color: color),
              ),
              Text(
                'of ${Formatters.currency(loan.principal)}',
                style: AppTypography.labelMd,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (loan.dueDate != null)
                Text(
                  'Due: ${Formatters.date(loan.dueDate!)}',
                  style: AppTypography.labelSm.copyWith(
                    color: loan.isOverdue
                        ? AppColors.error
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              GestureDetector(
                onTap: () => _recordPayment(context, loan),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Record Payment',
                    style: AppTypography.labelMd.copyWith(color: color),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    )
        .animate(delay: Duration(milliseconds: index * 80))
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.05, end: 0);
  }

  Future<void> _recordPayment(BuildContext context, Loan loan) async {
    final ctrl = TextEditingController();
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainer,
        title: Text('Record Payment', style: AppTypography.titleMd),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          style: AppTypography.bodyLg,
          decoration: const InputDecoration(prefixText: 'KSh '),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel',
                style: AppTypography.labelLg
                    .copyWith(color: AppColors.onSurfaceVariant)),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(ctx, double.tryParse(ctrl.text)),
            child: Text('Save',
                style: AppTypography.labelLg
                    .copyWith(color: AppColors.primary)),
          ),
        ],
      ),
    );

    if (result != null && result > 0 && context.mounted) {
      await context.read<LoanProvider>().recordPayment(loan, result);
    }
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _SummaryChip(
      {required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelMd),
          const SizedBox(height: 4),
          Text(
            Formatters.currency(amount),
            style: AppTypography.titleMd.copyWith(color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AddLoanSheet extends StatefulWidget {
  @override
  State<_AddLoanSheet> createState() => _AddLoanSheetState();
}

class _AddLoanSheetState extends State<_AddLoanSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  LoanType _type = LoanType.taken;
  DateTime? _dueDate;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('New Loan / Debt', style: AppTypography.headlineSm),
            const SizedBox(height: 20),

            // Type
            Row(
              children: [
                _typeOption('I Borrowed', LoanType.taken),
                const SizedBox(width: 12),
                _typeOption('I Lent', LoanType.given),
              ],
            ),
            const SizedBox(height: 16),

            // Fields
            TextFormField(
              controller: _nameCtrl,
              style: AppTypography.bodyLg,
              decoration: const InputDecoration(labelText: 'Person / Organization'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              style: AppTypography.bodyLg,
              decoration: const InputDecoration(
                  labelText: 'Amount', prefixText: 'KSh '),
              validator: (v) =>
                  (double.tryParse(v ?? '') == null) ? 'Invalid amount' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              style: AppTypography.bodyLg,
              decoration: const InputDecoration(labelText: 'Notes (optional)'),
            ),
            const SizedBox(height: 24),
            PesaButton(
              label: 'Add Loan',
              onPressed: _save,
              isLoading: _saving,
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeOption(String label, LoanType type) {
    final selected = _type == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _type = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryContainer
                : AppColors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: selected ? AppColors.onPrimary : AppColors.onSurface,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final loan = Loan(
      id: const Uuid().v4(),
      personName: _nameCtrl.text.trim(),
      principal: double.parse(_amountCtrl.text),
      type: _type,
      startDate: DateTime.now(),
      dueDate: _dueDate,
      notes:
          _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    await context.read<LoanProvider>().addLoan(loan);
    if (mounted) Navigator.pop(context);
  }
}
