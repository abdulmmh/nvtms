import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/ait_notifier.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../models/ait.dart';
import '../../../shared/utils/currency.dart';

class AitScreen extends ConsumerStatefulWidget {
  const AitScreen({super.key});

  @override
  ConsumerState<AitScreen> createState() => _AitScreenState();
}

class _AitScreenState extends ConsumerState<AitScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = ref.read(authNotifierProvider).user?.taxpayerId;
      if (id != null) ref.read(aitNotifierProvider.notifier).loadList(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aitNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('Advance Income Tax (AIT)'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () async {
                final id = ref.read(authNotifierProvider).user?.taxpayerId;
                if (id != null) await ref.read(aitNotifierProvider.notifier).loadList(id);
              },
              child: CustomScrollView(
                slivers: [
                  // ── Total AIT card ─────────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF004D40), Color(0xFF006B5E)],
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: const Color(0xFF006B5E).withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 4))],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.analytics_outlined, color: Colors.white, size: 36),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Total AIT Deducted', style: TextStyle(color: Colors.white70, fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(fmtCurrency(state.totalAit),
                                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text('${state.aitList.length} records',
                                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── AIT cards ──────────────────────────────────────────────
                  state.aitList.isEmpty
                      ? SliverFillRemaining(child: _EmptyState(error: state.error))
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (_, i) => _AitCard(ait: state.aitList[i]),
                              childCount: state.aitList.length,
                            ),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}

class _AitCard extends StatefulWidget {
  final Ait ait;
  const _AitCard({required this.ait});

  @override
  State<_AitCard> createState() => _AitCardState();
}

class _AitCardState extends State<_AitCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final ait = widget.ait;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
      ),
      child: Column(
        children: [
          // Header row (always visible)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF00695C).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.analytics_outlined, color: Color(0xFF00695C), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ait.deductorName ?? 'Unknown Deductor',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1A2E3B)),
                        ),
                        const SizedBox(height: 3),
                        Text(ait.sourceLabel, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(fmtCurrency(ait.amount),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Color(0xFF1A2E3B))),
                      const SizedBox(height: 4),
                      if (ait.assessmentYear != null)
                        Text(ait.assessmentYear!, style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: Colors.grey.shade400),
                ],
              ),
            ),
          ),

          // Expanded detail
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                children: [
                  _DetailRow('Assessment Year',   ait.assessmentYear),
                  _DetailRow('Deduction Date',    ait.formattedDate),
                  _DetailRow('Certificate No.',   ait.certificateNumber),
                  _DetailRow('Status',            ait.status),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String  label;
  final String? value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
          Text(value ?? '—', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: Color(0xFF1A2E3B))),
        ],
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
          Icon(Icons.analytics_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text(error ?? 'No AIT records found', style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
        ],
      ),
    );
  }
}
