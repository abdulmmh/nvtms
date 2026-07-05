import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/itr_notifier.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../models/income_tax_return.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/utils/currency.dart';

class ItrListScreen extends ConsumerStatefulWidget {
  const ItrListScreen({super.key});

  @override
  ConsumerState<ItrListScreen> createState() => _ItrListScreenState();
}

class _ItrListScreenState extends ConsumerState<ItrListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = ref.read(authNotifierProvider).user?.taxpayerId;
      if (id != null) ref.read(itrNotifierProvider.notifier).loadList(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(itrNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('Income Tax Returns'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () async {
                final id = ref.read(authNotifierProvider).user?.taxpayerId;
                if (id != null) await ref.read(itrNotifierProvider.notifier).loadList(id);
              },
              child: CustomScrollView(
                slivers: [
                  // ── Compliance stats ───────────────────────────────────────
                  SliverToBoxAdapter(child: _StatsSection(state: state)),

                  // ── List header ────────────────────────────────────────────
                  if (state.itrList.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          'All Returns (${state.itrList.length})',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),

                  // ── ITR cards ──────────────────────────────────────────────
                  state.itrList.isEmpty
                      ? const SliverFillRemaining(child: _EmptyState())
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (_, i) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _ItrCard(
                                  itr: state.itrList[i],
                                  onTap: () => context.push(
                                    '/itr/${state.itrList[i].id}',
                                    extra: state.itrList[i],
                                  ),
                                ),
                              ),
                              childCount: state.itrList.length,
                            ),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}

// ── Stats Section ─────────────────────────────────────────────────────────────
class _StatsSection extends StatelessWidget {
  final ItrState state;
  const _StatsSection({required this.state});

  @override
  Widget build(BuildContext context) {
    final score = state.complianceScore;
    final scoreColor = score >= 80 ? kGreen : score >= 50 ? const Color(0xFFE65100) : kRed;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF006B5E), Color(0xFF004D40)],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF006B5E).withValues(alpha: 0.25),
            blurRadius: 12, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Compliance ring
          SizedBox(
            width: 68, height: 68,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 6,
                  backgroundColor: Colors.white24,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    score >= 80 ? Colors.greenAccent : Colors.orangeAccent,
                  ),
                ),
                Text(
                  '$score%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Compliance Score',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _StatChip(label: 'Filed',    value: '${state.totalFiled}'),
                    const SizedBox(width: 12),
                    _StatChip(label: 'Accepted', value: '${state.totalAccepted}'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _StatChip(label: 'Total Paid',    value: fmtCurrency(state.totalTaxPaid)),
                    const SizedBox(width: 12),
                    _StatChip(
                      label: 'Outstanding',
                      value: fmtCurrency(state.totalOutstanding),
                      highlight: state.totalOutstanding > 0,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final bool   highlight;
  const _StatChip({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
        Text(
          value,
          style: TextStyle(
            color: highlight ? Colors.orangeAccent : Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

// ── ITR Card ──────────────────────────────────────────────────────────────────
class _ItrCard extends StatelessWidget {
  final IncomeTaxReturn itr;
  final VoidCallback    onTap;
  const _ItrCard({required this.itr, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  // Year icon
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6A1B9A).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.description, color: Color(0xFF6A1B9A), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          itr.assessmentYear ?? '—',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(0xFF1A2E3B),
                          ),
                        ),
                        const SizedBox(height: 3),
                        if (itr.submissionDate != null)
                          Text(
                            'Submitted: ${itr.submissionDate!.split('T')[0]}',
                            style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                          ),
                      ],
                    ),
                  ),
                  StatusBadge(status: itr.status ?? 'DRAFT', small: true),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  _AmountCell(
                    label: 'Total Income',
                    value: fmtCurrency(itr.computedTotalIncome),
                    color: kBlue,
                  ),
                  const SizedBox(width: 12),
                  _AmountCell(
                    label: 'Net Tax',
                    value: fmtCurrency(itr.netTaxPayable),
                    color: const Color(0xFF6A1B9A),
                  ),
                  const SizedBox(width: 12),
                  _AmountCell(
                    label: 'Balance',
                    value: fmtCurrency(itr.balanceTax),
                    color: itr.isFullyPaid ? kGreen : kRed,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmountCell extends StatelessWidget {
  final String label;
  final String value;
  final Color  color;
  const _AmountCell({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade400, fontSize: 10)),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text('No tax returns filed yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 6),
          Text('Your income tax returns will appear here.', style: TextStyle(color: Colors.grey.shade400, fontSize: 13)),
        ],
      ),
    );
  }
}
