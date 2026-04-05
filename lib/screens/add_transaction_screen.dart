import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../widgets/pesa_button.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  TransactionType _type = TransactionType.expense;
  TransactionCategory _category = TransactionCategory.other;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _descCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 500));

    final tx = Transaction(
      id: const Uuid().v4(),
      amount: double.parse(_amountCtrl.text.replaceAll(',', '')),
      description: _descCtrl.text.trim(),
      type: _type,
      category: _category,
      date: _date,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    if (mounted) {
      await context.read<TransactionProvider>().addTransaction(tx);
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transaction saved ✓', style: AppTypography.bodyMd),
          backgroundColor: AppColors.primaryContainer,
        ),
      );
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context)),
              SliverToBoxAdapter(child: _buildTypeSelector()),
              SliverToBoxAdapter(child: _buildAmountField()),
              SliverToBoxAdapter(child: _buildCategoryGrid()),
              SliverToBoxAdapter(child: _buildDescriptionField()),
              SliverToBoxAdapter(child: _buildDatePicker()),
              SliverToBoxAdapter(child: _buildNotesField()),
              SliverToBoxAdapter(child: _buildSaveButton()),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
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
          Text('Add Transaction', style: AppTypography.headlineSm),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildTypeSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: TransactionType.values.map((type) {
            final isSelected = _type == type;
            final label = type == TransactionType.income
                ? '↓ Income'
                : type == TransactionType.expense
                    ? '↑ Expense'
                    : '⇄ Transfer';
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _type = type),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryContainer : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      label,
                      style: AppTypography.labelMd.copyWith(
                        color: isSelected
                            ? AppColors.onPrimary
                            : AppColors.onSurface,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ).animate(delay: 100.ms).fadeIn();
  }

  Widget _buildAmountField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Amount', style: AppTypography.labelLg),
          const SizedBox(height: 8),
          TextFormField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppTypography.displaySm.copyWith(
              color: AppColors.primary,
              fontFeatures: [const FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              prefixText: 'KSh  ',
              prefixStyle: AppTypography.headlineSm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              hintText: '0.00',
              hintStyle: AppTypography.displaySm.copyWith(
                color: AppColors.outlineVariant,
              ),
            ),
            validator: (v) {
              if (v == null || v.isEmpty) return 'Enter an amount';
              final val = double.tryParse(v.replaceAll(',', ''));
              if (val == null || val <= 0) return 'Enter a valid amount';
              return null;
            },
          ),
        ],
      ),
    ).animate(delay: 150.ms).fadeIn();
  }

  Widget _buildCategoryGrid() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Category', style: AppTypography.labelLg),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.9,
            children: TransactionCategory.values.map((cat) {
              final isSelected = _category == cat;
              return GestureDetector(
                onTap: () => setState(() => _category = cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? cat.color.withValues(alpha: 0.2)
                        : AppColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? cat.color : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(cat.emoji,
                          style: const TextStyle(fontSize: 22)),
                      const SizedBox(height: 4),
                      Text(
                        cat.label.split(' ').first,
                        style: AppTypography.labelSm.copyWith(
                          color: isSelected ? cat.color : AppColors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    ).animate(delay: 200.ms).fadeIn();
  }

  Widget _buildDescriptionField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Description', style: AppTypography.labelLg),
          const SizedBox(height: 8),
          TextFormField(
            controller: _descCtrl,
            style: AppTypography.bodyLg,
            decoration: const InputDecoration(hintText: 'What was this for?'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter a description' : null,
          ),
        ],
      ),
    ).animate(delay: 250.ms).fadeIn();
  }

  Widget _buildDatePicker() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: GestureDetector(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _date,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
            builder: (ctx, child) => Theme(
              data: ThemeData.dark().copyWith(
                colorScheme: const ColorScheme.dark(primary: AppColors.primary),
              ),
              child: child!,
            ),
          );
          if (picked != null) setState(() => _date = picked);
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_rounded,
                  color: AppColors.primary, size: 20),
              const SizedBox(width: 12),
              Text(
                '${_date.day}/${_date.month}/${_date.year}',
                style: AppTypography.bodyLg,
              ),
              const Spacer(),
              const Icon(Icons.chevron_right_rounded,
                  color: AppColors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    ).animate(delay: 300.ms).fadeIn();
  }

  Widget _buildNotesField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Notes (optional)', style: AppTypography.labelLg),
          const SizedBox(height: 8),
          TextFormField(
            controller: _notesCtrl,
            style: AppTypography.bodyMd,
            maxLines: 2,
            decoration: const InputDecoration(hintText: 'Any additional notes...'),
          ),
        ],
      ),
    ).animate(delay: 350.ms).fadeIn();
  }

  Widget _buildSaveButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: PesaButton(
        label: 'Save Transaction',
        icon: Icons.check_rounded,
        onPressed: _save,
        isLoading: _saving,
      ),
    ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.1, end: 0);
  }
}
