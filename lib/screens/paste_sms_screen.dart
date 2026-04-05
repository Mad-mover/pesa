import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../services/sms_parser_service.dart';
import '../utils/formatters.dart';
import '../widgets/pesa_button.dart';

class PasteSmsScreen extends StatefulWidget {
  const PasteSmsScreen({super.key});

  @override
  State<PasteSmsScreen> createState() => _PasteSmsScreenState();
}

class _PasteSmsScreenState extends State<PasteSmsScreen> {
  final _smsCtrl = TextEditingController();
  final _parser = SmsParserService();
  ParsedSms? _parsed;
  bool _parsing = false;
  bool _saving = false;

  @override
  void dispose() {
    _smsCtrl.dispose();
    super.dispose();
  }

  void _parse() {
    if (_smsCtrl.text.trim().isEmpty) return;
    setState(() {
      _parsing = true;
      _parsed = null;
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _parsed = _parser.parse(_smsCtrl.text.trim());
          _parsing = false;
        });
      }
    });
  }

  Future<void> _save() async {
    if (_parsed == null) return;
    setState(() => _saving = true);

    final tx = Transaction(
      id: const Uuid().v4(),
      amount: _parsed!.amount,
      description: _parsed!.description,
      type: _parsed!.type,
      category: _parsed!.category,
      date: _parsed!.date,
      mpesaRef: _parsed!.ref.isNotEmpty ? _parsed!.ref : null,
      recipient: _parsed!.recipient,
      balanceAfter: _parsed!.balanceAfter,
    );

    await context.read<TransactionProvider>().addTransaction(tx);

    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('M-Pesa transaction saved ✓', style: AppTypography.bodyMd),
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
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context)),
            SliverToBoxAdapter(child: _buildSmsInput()),
            if (_parsing)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Column(
                      children: [
                        const CircularProgressIndicator(color: AppColors.primary),
                        const SizedBox(height: 12),
                        Text('Parsing SMS...', style: AppTypography.bodyMd),
                      ],
                    ),
                  ).animate(onPlay: (c) => c.repeat()).shimmer(
                    duration: 1000.ms,
                    color: AppColors.primary.withValues(alpha: 0.3),
                  ),
                ),
              ),
            if (_parsed != null)
              SliverToBoxAdapter(child: _buildParsedPreview()),
            if (_parsed == null && !_parsing && _smsCtrl.text.isNotEmpty)
              SliverToBoxAdapter(child: _buildParseError()),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Paste M-Pesa SMS', style: AppTypography.headlineSm),
              Text('Auto-extract transaction details',
                  style: AppTypography.labelMd),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildSmsInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sample SMS hint
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.catMpesa.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.catMpesa.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                Text('📱', style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Paste a Safaricom M-Pesa SMS message below to auto-extract transaction details.',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.catMpesa,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // SMS Text Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _smsCtrl,
              maxLines: 6,
              style: AppTypography.bodySm.copyWith(
                fontFamily: 'monospace',
                height: 1.6,
              ),
              decoration: InputDecoration(
                hintText: 'QAB7X2K confirmed. Ksh1,200 sent to...',
                hintStyle: AppTypography.bodySm.copyWith(
                  color: AppColors.outlineVariant,
                  fontStyle: FontStyle.italic,
                ),
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
              onSubmitted: (_) => _parse(),
            ),
          ),
          const SizedBox(height: 16),
          PesaButton(
            label: 'Parse SMS',
            icon: Icons.auto_fix_high_rounded,
            onPressed: _parse,
            isLoading: _parsing,
          ),
        ],
      ),
    ).animate(delay: 100.ms).fadeIn(duration: 400.ms);
  }

  Widget _buildParsedPreview() {
    if (_parsed == null) return const SizedBox();
    final isIncome = _parsed!.type == TransactionType.income;
    final color = isIncome ? AppColors.primary : AppColors.catLoans;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 18),
              const SizedBox(width: 8),
              Text('Parsed Successfully', style: AppTypography.labelLg.copyWith(
                color: AppColors.primary,
              )),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                _PreviewRow(
                  label: 'Amount',
                  value: Formatters.currency(_parsed!.amount),
                  valueColor: color,
                ),
                const SizedBox(height: 12),
                _PreviewRow(
                  label: 'Type',
                  value: isIncome ? 'Income' : 'Expense',
                ),
                const SizedBox(height: 12),
                _PreviewRow(label: 'Description', value: _parsed!.description),
                if (_parsed!.ref.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _PreviewRow(label: 'Ref', value: _parsed!.ref),
                ],
                if (_parsed!.balanceAfter != null) ...[
                  const SizedBox(height: 12),
                  _PreviewRow(
                    label: 'Balance After',
                    value: Formatters.currency(_parsed!.balanceAfter!),
                  ),
                ],
                const SizedBox(height: 12),
                _PreviewRow(
                  label: 'Date',
                  value: Formatters.date(_parsed!.date),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PesaButton(
            label: 'Save Transaction',
            icon: Icons.save_rounded,
            onPressed: _save,
            isLoading: _saving,
          ),
          const SizedBox(height: 8),
          PesaButton.outlined(
            label: 'Clear & Try Again',
            onPressed: () {
              setState(() {
                _parsed = null;
                _smsCtrl.clear();
              });
            },
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildParseError() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.errorContainer.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_rounded, color: AppColors.error, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Could not parse this SMS. Make sure it\'s a valid M-Pesa message.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn();
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _PreviewRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.labelMd),
        Flexible(
          child: Text(
            value,
            style: AppTypography.titleSm.copyWith(
              color: valueColor ?? AppColors.onSurface,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
