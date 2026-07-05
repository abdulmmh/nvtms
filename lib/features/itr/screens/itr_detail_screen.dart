import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/itr_notifier.dart';
import '../../../models/income_tax_return.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/utils/currency.dart';

class ItrDetailScreen extends ConsumerWidget {
  final int              itrId;
  final IncomeTaxReturn? initial; // passed as extra — avoids blank flash

  const ItrDetailScreen({super.key, required this.itrId, this.initial});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(itrDetailProvider(itrId));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: Text(initial?.assessmentYear ?? 'Tax Return'),
      ),
      body: async.when(
        loading: () => initial != null
            ? _ItrBody(itr: initial!)
            : const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E))),
        error:   (e, _) => _Err(message: e.toString()),
        data:    (itr)  => _ItrBody(itr: itr),
      ),
    );
  }
}

// ── Body ──────────────────────────────────────────────────────────────────────
class _ItrBody extends StatelessWidget {
  final IncomeTaxReturn itr;
  const _ItrBody({required this.itr});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ── Status header card ─────────────────────────────────────────────
        SliverToBoxAdapter(child: _HeaderCard(itr: itr)),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),

        // ── Income breakdown ───────────────────────────────────────────────
        SliverToBoxAdapter(child: _IncomeSection(itr: itr)),

        // ── Tax calculation ────────────────────────────────────────────────
        SliverToBoxAdapter(child: _TaxCalcSection(itr: itr)),

        // ── Payment status ─────────────────────────────────────────────────
        SliverToBoxAdapter(child: _PaymentSection(itr: itr)),

        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}

// ── Header card ───────────────────────────────────────────────────────────────
class _HeaderCard extends StatelessWidget {
  final IncomeTaxReturn itr;
  const _HeaderCard({required this.itr});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A148C), Color(0xFF6A1B9A)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6A1B9A).withValues(alpha: 0.25),
            blurRadius: 14, offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.description, color: Colors.white, size: 36),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Assessment Year ${itr.assessmentYear ?? '—'}',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                if (itr.submissionDate != null)
                  Text(
                    'Submitted: ${itr.submissionDate!.split('T')[0]}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                const SizedBox(height: 8),
                StatusBadge(status: itr.status ?? 'DRAFT'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Income section ────────────────────────────────────────────────────────────
class _IncomeSection extends StatelessWidget {
  final IncomeTaxReturn itr;
  const _IncomeSection({required this.itr});

  @override
  Widget build(BuildContext context) {
    // Only show income fields that have a non-zero value
    final rows = <_CalcRow>[
      if ((itr.salaryIncome ?? 0) > 0)
        _CalcRow('Employment / Salary Income', itr.salaryIncome),
      if ((itr.businessIncome ?? 0) > 0)
        _CalcRow('Business Income',            itr.businessIncome),
      if ((itr.housePropertyIncome ?? 0) > 0)
        _CalcRow('House Property Income',      itr.housePropertyIncome),
      if ((itr.agriculturalIncome ?? 0) > 0)
        _CalcRow('Agricultural Income',        itr.agriculturalIncome),
      if ((itr.capitalGainIncome ?? 0) > 0)
        _CalcRow('Capital Gain Income',        itr.capitalGainIncome),
      if ((itr.otherIncome ?? 0) > 0)
        _CalcRow('Other Income',               itr.otherIncome),
    ];

    return _CalcCard(
      title:     'Income Breakdown',
      icon:      Icons.account_balance_wallet_outlined,
      accentColor: kBlue,
      rows:      rows,
      total:     _CalcRow('Total Income', itr.computedTotalIncome, isTotal: true, color: kBlue),
    );
  }
}

// ── Tax calculation section ───────────────────────────────────────────────────
class _TaxCalcSection extends StatelessWidget {
  final IncomeTaxReturn itr;
  const _TaxCalcSection({required this.itr});

  @override
  Widget build(BuildContext context) {
    return _CalcCard(
      title:      'Tax Calculation',
      icon:       Icons.calculate_outlined,
      accentColor: const Color(0xFF6A1B9A),
      rows: [
        _CalcRow('Gross Tax',  itr.grossTax),
        _CalcRow('Tax Rebate', itr.taxRebate, isDeduction: true),
      ],
      total: _CalcRow('Net Tax Payable', itr.netTaxPayable, isTotal: true, color: const Color(0xFF6A1B9A)),
    );
  }
}

// ── Payment section ───────────────────────────────────────────────────────────
class _PaymentSection extends StatelessWidget {
  final IncomeTaxReturn itr;
  const _PaymentSection({required this.itr});

  @override
  Widget build(BuildContext context) {
    final balanceColor = itr.isFullyPaid ? kGreen : kRed;

    return _CalcCard(
      title:      'Payment Status',
      icon:       Icons.payment,
      accentColor: kGreen,
      rows: [
        _CalcRow('Advance Tax Paid',      itr.advanceTaxPaid,  isDeduction: true),
        _CalcRow('TDS / Withholding Tax', itr.withholdingTax,  isDeduction: true),
        _CalcRow('Tax Paid',              itr.taxPaid,         isDeduction: true),
      ],
      total: _CalcRow(
        itr.isFullyPaid ? 'Fully Paid ✓' : 'Balance Tax Due',
        itr.balanceTax,
        isTotal: true,
        color: balanceColor,
      ),
    );
  }
}

// ── Generic calculation card ──────────────────────────────────────────────────
class _CalcRow {
  final String  label;
  final double? value;
  final bool    isDeduction;
  final bool    isTotal;
  final Color?  color;
  const _CalcRow(this.label, this.value, {this.isDeduction = false, this.isTotal = false, this.color});
}

class _CalcCard extends StatelessWidget {
  final String     title;
  final IconData   icon;
  final Color      accentColor;
  final List<_CalcRow> rows;
  final _CalcRow   total;

  const _CalcCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.rows,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(icon, size: 15, color: accentColor),
                const SizedBox(width: 7),
                Text(title,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: accentColor)),
              ],
            ),
          ),
          const Divider(height: 1),

          // Regular rows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: rows.map((row) => _buildRow(row)).toList(),
            ),
          ),

          // Divider before total
          const Divider(height: 1, thickness: 1.5),

          // Total row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: _buildRow(total),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(_CalcRow row) {
    final color = row.color ?? (row.isDeduction ? kGreen : const Color(0xFF1A2E3B));
    final prefix = row.isDeduction ? '(−) ' : '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            row.label,
            style: TextStyle(
              fontSize:   row.isTotal ? 14 : 13,
              fontWeight: row.isTotal ? FontWeight.w700 : FontWeight.w400,
              color: row.isTotal ? (row.color ?? const Color(0xFF1A2E3B)) : Colors.grey.shade700,
            ),
          ),
          Text(
            '$prefix${fmtCurrency(row.value)}',
            style: TextStyle(
              fontSize:   row.isTotal ? 15 : 13,
              fontWeight: row.isTotal ? FontWeight.w800 : FontWeight.w500,
              color:      color,
            ),
          ),
        ],
      ),
    );
  }
}

class _Err extends StatelessWidget {
  final String message;
  const _Err({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 52, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Could not load return', style: TextStyle(color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}
