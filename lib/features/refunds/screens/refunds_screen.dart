import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/refunds_notifier.dart';
import '../../../models/refund.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/utils/currency.dart';

class RefundsScreen extends ConsumerStatefulWidget {
  const RefundsScreen({super.key});

  @override
  ConsumerState<RefundsScreen> createState() => _RefundsScreenState();
}

class _RefundsScreenState extends ConsumerState<RefundsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(refundsNotifierProvider.notifier).loadList());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(refundsNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('My Refunds'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () => ref.read(refundsNotifierProvider.notifier).loadList(),
              child: CustomScrollView(
                slivers: [
                  // ── Summary ────────────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: _SummaryCard(
                              label: 'Total Paid',
                              value: fmtCurrency(state.totalPaid),
                              color: kGreen,
                              icon: Icons.check_circle_outline,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SummaryCard(
                              label: 'Pending',
                              value: fmtCurrency(state.totalPending),
                              color: state.totalPending > 0
                                  ? const Color(0xFFE65100)
                                  : kGreen,
                              icon: Icons.pending_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── List ──────────────────────────────────────────────────
                  state.refunds.isEmpty
                      ? SliverFillRemaining(
                          child: _EmptyState(error: state.error))
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (_, i) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _RefundCard(
                                  refund: state.refunds[i],
                                  onTap: () => context.push(
                                    '/refunds/${state.refunds[i].id}',
                                    extra: state.refunds[i],
                                  ),
                                ),
                              ),
                              childCount: state.refunds.length,
                            ),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String   label;
  final String   value;
  final Color    color;
  final IconData icon;
  const _SummaryCard(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});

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
          Text(value,
              style: TextStyle(
                  color: color, fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
        ],
      ),
    );
  }
}

class _RefundCard extends StatelessWidget {
  final Refund       refund;
  final VoidCallback onTap;
  const _RefundCard({required this.refund, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final amtColor = refund.isPaid
        ? kGreen
        : refund.isRejected
            ? kRed
            : const Color(0xFFE65100);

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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: amtColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.account_balance_outlined,
                    color: amtColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      refund.refundTypeLabel,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xFF1A2E3B)),
                    ),
                    const SizedBox(height: 3),
                    if (refund.assessmentYear != null)
                      Text(refund.assessmentYear!,
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 12)),
                    const SizedBox(height: 3),
                    Text(
                      'Requested: ${refund.formattedRequestDate}',
                      style: TextStyle(
                          color: Colors.grey.shade400, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fmtCurrency(refund.amount),
                    style: TextStyle(
                        color: amtColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  StatusBadge(
                      status: refund.status ?? 'PENDING', small: true),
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
  final String? error;
  const _EmptyState({this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_outlined,
              size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text(error ?? 'No refund requests yet',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
        ],
      ),
    );
  }
}
