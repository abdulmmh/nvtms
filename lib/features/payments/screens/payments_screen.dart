import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/payments_notifier.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../models/payment.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/utils/currency.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taxpayerId = ref.read(authNotifierProvider).user?.taxpayerId;
      if (taxpayerId != null) {
        ref.read(paymentsNotifierProvider.notifier).loadPayments(taxpayerId);
      }
    });
  }

  static const _filters = [
    ('ALL', 'All'),
    ('COMPLETED', 'Completed'),
    ('PENDING', 'Pending'),
    ('FAILED', 'Failed'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paymentsNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('Payments'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () async {
                final id = ref.read(authNotifierProvider).user?.taxpayerId;
                if (id != null) await ref.read(paymentsNotifierProvider.notifier).loadPayments(id);
              },
              child: CustomScrollView(
                slivers: [
                  // ── Summary cards ──────────────────────────────────────────
                  SliverToBoxAdapter(child: _SummaryRow(state: state)),

                  // ── Filter chips ───────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Row(
                        children: _filters.map((f) {
                          final isSelected = state.filter == f.$1;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(f.$2),
                              selected:        isSelected,
                              onSelected:      (_) => ref.read(paymentsNotifierProvider.notifier).setFilter(f.$1),
                              selectedColor:   const Color(0xFF006B5E),
                              checkmarkColor:  Colors.white,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : const Color(0xFF1A2E3B),
                                fontWeight: FontWeight.w500,
                                fontSize: 13,
                              ),
                              backgroundColor: Colors.white,
                              side: BorderSide(
                                color: isSelected ? const Color(0xFF006B5E) : const Color(0xFFE8ECEF),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  // ── List ──────────────────────────────────────────────────
                  state.filtered.isEmpty
                      ? SliverFillRemaining(child: _EmptyState(filter: state.filter))
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (_, i) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _PaymentCard(
                                  payment: state.filtered[i],
                                  onTap: () => context.push(
                                    '/payments/${state.filtered[i].id}',
                                    extra: state.filtered[i],
                                  ),
                                ),
                              ),
                              childCount: state.filtered.length,
                            ),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}

// ── Summary Row ───────────────────────────────────────────────────────────────
class _SummaryRow extends StatelessWidget {
  final PaymentsState state;
  const _SummaryRow({required this.state});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Expanded(
            child: _SummaryCard(
              label: 'Total Paid',
              value: fmtCurrency(state.totalPaid),
              color: kGreen,
              icon:  Icons.check_circle_outline,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryCard(
              label: 'Pending',
              value: fmtCurrency(state.totalPending),
              color: state.totalPending > 0 ? kRed : kGreen,
              icon:  Icons.pending_outlined,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String   label;
  final String   value;
  final Color    color;
  final IconData icon;
  const _SummaryCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
        ],
      ),
    );
  }
}

// ── Payment Card ──────────────────────────────────────────────────────────────
class _PaymentCard extends StatelessWidget {
  final Payment      payment;
  final VoidCallback onTap;
  const _PaymentCard({required this.payment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE65100).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.payment, color: Color(0xFFE65100), size: 22),
              ),
              const SizedBox(width: 12),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment.returnTypeLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Color(0xFF1A2E3B),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      payment.paymentMethodLabel,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      payment.formattedDate,
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                    ),
                  ],
                ),
              ),
              // Amount + status
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fmtCurrency(payment.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: Color(0xFF1A2E3B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  StatusBadge(status: payment.status ?? 'PENDING', small: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String filter;
  const _EmptyState({required this.filter});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text(
            filter == 'ALL' ? 'No payments found' : 'No ${filter.toLowerCase()} payments',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
