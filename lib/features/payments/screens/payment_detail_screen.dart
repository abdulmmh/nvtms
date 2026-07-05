import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/payments_notifier.dart';
import '../../../models/payment.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/utils/currency.dart';

class PaymentDetailScreen extends ConsumerWidget {
  final int     paymentId;
  final Payment? initialPayment; // passed as `extra` from list — avoids loading flash

  const PaymentDetailScreen({
    super.key,
    required this.paymentId,
    this.initialPayment,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPayment = ref.watch(paymentDetailProvider(paymentId));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('Payment Detail'),
      ),
      body: asyncPayment.when(
        // Use initialPayment while loading to avoid blank flash
        loading: () => initialPayment != null
            ? _PaymentBody(payment: initialPayment!)
            : const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E))),
        error: (e, _) => _ErrorState(message: e.toString()),
        data: (payment) => _PaymentBody(payment: payment),
      ),
    );
  }
}

class _PaymentBody extends StatelessWidget {
  final Payment payment;
  const _PaymentBody({required this.payment});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // ── Amount card ────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: payment.isCompleted
                    ? [const Color(0xFF1B5E20), const Color(0xFF1A7A4A)]
                    : payment.isFailed
                        ? [const Color(0xFFB71C1C), const Color(0xFFC62828)]
                        : [const Color(0xFFBF360C), const Color(0xFFE65100)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (payment.isCompleted ? kGreen : kRed).withValues(alpha: 0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  payment.isCompleted
                      ? Icons.check_circle
                      : payment.isFailed
                          ? Icons.cancel
                          : Icons.pending,
                  color: Colors.white,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  fmtCurrency(payment.amount),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                StatusBadge(status: payment.status ?? 'PENDING'),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Payment details ────────────────────────────────────────────────
          SectionCard(
            title: 'Payment Information',
            icon: Icons.receipt_long_outlined,
            rows: [
              InfoRow(label: 'Payment Type',   value: payment.returnTypeLabel,    icon: Icons.category_outlined),
              InfoRow(label: 'Payment Method', value: payment.paymentMethodLabel, icon: Icons.payment),
              InfoRow(label: 'Payment Date',   value: payment.formattedDate,      icon: Icons.calendar_today_outlined),
            ],
          ),

          SectionCard(
            title: 'Reference',
            icon: Icons.numbers,
            rows: [
              InfoRow(label: 'Reference No.',  value: payment.referenceNumber),
              InfoRow(label: 'Transaction ID', value: payment.transactionId),
              if (payment.description != null)
                InfoRow(label: 'Description', value: payment.description),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  const _ErrorState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 52, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('Could not load payment', style: TextStyle(color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}
