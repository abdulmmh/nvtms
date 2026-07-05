import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/vat_returns_notifier.dart';
import '../../../models/vat_return.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/utils/currency.dart';

class VatReturnDetailScreen extends ConsumerWidget {
  final int        vatReturnId;
  final VatReturn? initial;

  const VatReturnDetailScreen({super.key, required this.vatReturnId, this.initial});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(vatReturnDetailProvider(vatReturnId));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: Text(initial?.displayPeriod ?? 'VAT Return'),
      ),
      body: async.when(
        loading: () => initial != null
            ? _VatBody(vat: initial!)
            : const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E))),
        error:   (e, _) => Center(child: Text('Could not load return', style: TextStyle(color: Colors.grey.shade500))),
        data:    (vat)  => _VatBody(vat: vat),
      ),
    );
  }
}

class _VatBody extends StatelessWidget {
  final VatReturn vat;
  const _VatBody({required this.vat});

  @override
  Widget build(BuildContext context) {
    final netVat = vat.computedNetVat;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ── Header card ────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
                begin: Alignment.topLeft, end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: const Color(0xFF1565C0).withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.receipt_long, color: Colors.white, size: 28),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vat.displayPeriod,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const Text('VAT Return', style: TextStyle(color: Colors.white60, fontSize: 12)),
                      ],
                    ),
                    const Spacer(),
                    StatusBadge(status: vat.status ?? 'DRAFT'),
                  ],
                ),
                if (vat.submissionDate != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Submitted: ${vat.submissionDate!.split('T')[0]}',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),

          // ── Sales & Output VAT ─────────────────────────────────────────────
          _Section(
            title: 'Sales & Output VAT',
            icon:  Icons.trending_up,
            color: const Color(0xFF1565C0),
            rows: [
              _Row('Total Sales',                     fmtCurrency(vat.totalSales)),
              _Row('Output VAT (on Sales)',            fmtCurrency(vat.outputVat), color: const Color(0xFF1565C0)),
            ],
          ),
          const SizedBox(height: 14),

          // ── Purchases & Input VAT ─────────────────────────────────────────
          _Section(
            title: 'Purchases & Input VAT',
            icon:  Icons.trending_down,
            color: kGreen,
            rows: [
              _Row('Total Purchases',                 fmtCurrency(vat.totalPurchases)),
              _Row('Input VAT (Deductible)',           fmtCurrency(vat.inputVat), color: kGreen),
            ],
          ),
          const SizedBox(height: 14),

          // ── Net VAT Summary ───────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: (netVat > 0 ? kRed : kGreen).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (netVat > 0 ? kRed : kGreen).withValues(alpha: 0.25),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Output VAT', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    Text(fmtCurrency(vat.outputVat), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('(−) Input VAT', style: TextStyle(color: kGreen, fontSize: 13)),
                    Text('(${fmtCurrency(vat.inputVat)})', style: const TextStyle(color: kGreen, fontWeight: FontWeight.w600, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(thickness: 1.5),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      netVat > 0 ? 'Net VAT Payable' : 'VAT Credit',
                      style: TextStyle(
                        color: netVat > 0 ? kRed : kGreen,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      fmtCurrency(netVat.abs()),
                      style: TextStyle(
                        color: netVat > 0 ? kRed : kGreen,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ── Generic section card ──────────────────────────────────────────────────────
class _Row {
  final String label;
  final String value;
  final Color? color;
  const _Row(this.label, this.value, {this.color});
}

class _Section extends StatelessWidget {
  final String  title;
  final IconData icon;
  final Color   color;
  final List<_Row> rows;

  const _Section({required this.title, required this.icon, required this.color, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Icon(icon, size: 15, color: color),
                const SizedBox(width: 7),
                Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: rows.expand((row) => [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(row.label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                      Text(row.value, style: TextStyle(
                        color: row.color ?? const Color(0xFF1A2E3B),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      )),
                    ],
                  ),
                ),
                if (row != rows.last) const Divider(height: 1),
              ]).toList(),
            ),
          ),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
