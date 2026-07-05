import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/refunds_notifier.dart';
import '../../../models/refund.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/utils/currency.dart';

class RefundDetailScreen extends ConsumerWidget {
  final int     refundId;
  final Refund? initial;
  const RefundDetailScreen({super.key, required this.refundId, this.initial});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(refundDetailProvider(refundId));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('Refund Detail'),
      ),
      body: async.when(
        loading: () => initial != null
            ? _RefundBody(refund: initial!)
            : const Center(
                child: CircularProgressIndicator(color: Color(0xFF006B5E))),
        error: (e, _) => Center(
            child: Text('Could not load refund',
                style: TextStyle(color: Colors.grey.shade500))),
        data: (r) => _RefundBody(refund: r),
      ),
    );
  }
}

class _RefundBody extends StatelessWidget {
  final Refund refund;
  const _RefundBody({required this.refund});

  @override
  Widget build(BuildContext context) {
    final statusColor = refund.isPaid
        ? kGreen
        : refund.isRejected
            ? kRed
            : const Color(0xFFE65100);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ── Amount card ──────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: refund.isPaid
                    ? [const Color(0xFF1B5E20), const Color(0xFF1A7A4A)]
                    : refund.isRejected
                        ? [const Color(0xFFB71C1C), const Color(0xFFC62828)]
                        : [const Color(0xFFBF360C), const Color(0xFFE65100)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: statusColor.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 5))
              ],
            ),
            child: Column(
              children: [
                Icon(
                  refund.isPaid
                      ? Icons.check_circle
                      : refund.isRejected
                          ? Icons.cancel
                          : Icons.hourglass_empty,
                  color: Colors.white,
                  size: 44,
                ),
                const SizedBox(height: 10),
                Text(
                  fmtCurrency(refund.amount),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                StatusBadge(status: refund.status ?? 'PENDING'),
                const SizedBox(height: 6),
                Text(
                  refund.refundTypeLabel,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Request details ───────────────────────────────────────────────
          SectionCard(
            title: 'Request Details',
            icon: Icons.receipt_outlined,
            rows: [
              InfoRow(label: 'Refund Type',      value: refund.refundTypeLabel,         icon: Icons.category_outlined),
              InfoRow(label: 'Assessment Year',   value: refund.assessmentYear,          icon: Icons.calendar_today_outlined),
              InfoRow(label: 'Request Date',      value: refund.formattedRequestDate,    icon: Icons.event_outlined),
              if (refund.isPaid || refund.isApproved)
                InfoRow(label: 'Processed Date',  value: refund.formattedProcessedDate,  icon: Icons.event_available_outlined),
            ],
          ),

          // ── Bank details ──────────────────────────────────────────────────
          if (refund.bankName != null ||
              refund.bankAccount != null ||
              refund.bankRoutingNumber != null)
            SectionCard(
              title: 'Bank Details',
              icon: Icons.account_balance_outlined,
              rows: [
                InfoRow(label: 'Bank Name',       value: refund.bankName,           icon: Icons.account_balance),
                InfoRow(label: 'Account Number',  value: refund.bankAccount,        icon: Icons.credit_card),
                InfoRow(label: 'Routing Number',  value: refund.bankRoutingNumber),
              ],
            ),

          // ── Remarks ───────────────────────────────────────────────────────
          if (refund.remarks != null && refund.remarks!.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: refund.isRejected
                    ? kRed.withValues(alpha: 0.05)
                    : const Color(0xFF1565C0).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: refund.isRejected
                      ? kRed.withValues(alpha: 0.25)
                      : const Color(0xFF1565C0).withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.comment_outlined,
                        size: 14,
                        color: refund.isRejected
                            ? kRed
                            : const Color(0xFF1565C0)),
                    const SizedBox(width: 6),
                    Text(
                      'Remarks',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: refund.isRejected ? kRed : const Color(0xFF1565C0),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text(refund.remarks!,
                      style: TextStyle(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                          height: 1.5)),
                ],
              ),
            ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
