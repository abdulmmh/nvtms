import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/vat_returns_notifier.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../models/vat_return.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/utils/currency.dart';

class VatReturnsScreen extends ConsumerStatefulWidget {
  const VatReturnsScreen({super.key});

  @override
  ConsumerState<VatReturnsScreen> createState() => _VatReturnsScreenState();
}

class _VatReturnsScreenState extends ConsumerState<VatReturnsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = ref.read(authNotifierProvider).user?.taxpayerId;
      if (id != null) ref.read(vatReturnsNotifierProvider.notifier).loadList(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vatReturnsNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('VAT Returns'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () async {
                final id = ref.read(authNotifierProvider).user?.taxpayerId;
                if (id != null) await ref.read(vatReturnsNotifierProvider.notifier).loadList(id);
              },
              child: CustomScrollView(
                slivers: [
                  // ── Summary header ─────────────────────────────────────────
                  SliverToBoxAdapter(child: _SummaryHeader(state: state)),

                  // ── List label ─────────────────────────────────────────────
                  if (state.vatReturns.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        child: Text(
                          'All Returns (${state.vatReturns.length})',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ),

                  // ── VAT cards ──────────────────────────────────────────────
                  state.vatReturns.isEmpty
                      ? const SliverFillRemaining(child: _EmptyState())
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                          sliver: SliverList(
                            delegate: SliverChildBuilderDelegate(
                              (_, i) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _VatCard(
                                  vat: state.vatReturns[i],
                                  onTap: () => context.push(
                                    '/vat-returns/${state.vatReturns[i].id}',
                                    extra: state.vatReturns[i],
                                  ),
                                ),
                              ),
                              childCount: state.vatReturns.length,
                            ),
                          ),
                        ),
                ],
              ),
            ),
    );
  }
}

// ── Summary Header ────────────────────────────────────────────────────────────
class _SummaryHeader extends StatelessWidget {
  final VatReturnsState state;
  const _SummaryHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withValues(alpha: 0.25),
            blurRadius: 12, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.receipt_long, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              const Text(
                'VAT Summary',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${state.totalSubmitted} Submitted',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _SumCell(label: 'Output VAT', value: fmtCurrency(state.totalOutputVat))),
              _vDivider(),
              Expanded(child: _SumCell(label: 'Input VAT',  value: fmtCurrency(state.totalInputVat))),
              _vDivider(),
              Expanded(child: _SumCell(
                label: 'Net VAT',
                value: fmtCurrency(state.totalNetVat),
                highlight: state.totalNetVat > 0,
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _vDivider() => Container(
    width: 1, height: 36,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    color: Colors.white24,
  );
}

class _SumCell extends StatelessWidget {
  final String label;
  final String value;
  final bool   highlight;
  const _SumCell({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,  style: const TextStyle(color: Colors.white54, fontSize: 10)),
        const SizedBox(height: 4),
        Text(value,  style: TextStyle(
          color: highlight ? Colors.orangeAccent : Colors.white,
          fontWeight: FontWeight.w700, fontSize: 13,
        )),
      ],
    );
  }
}

// ── VAT Return Card ───────────────────────────────────────────────────────────
class _VatCard extends StatelessWidget {
  final VatReturn    vat;
  final VoidCallback onTap;
  const _VatCard({required this.vat, required this.onTap});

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
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1565C0).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.receipt_long, color: Color(0xFF1565C0), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vat.displayPeriod,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Color(0xFF1A2E3B),
                          ),
                        ),
                        if (vat.submissionDate != null) ...[
                          const SizedBox(height: 3),
                          Text(
                            'Submitted: ${vat.submissionDate!.split('T')[0]}',
                            style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                  ),
                  StatusBadge(status: vat.status ?? 'DRAFT', small: true),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  _AmountCell(label: 'Output VAT', value: fmtCurrency(vat.outputVat), color: const Color(0xFF1565C0)),
                  _AmountCell(label: 'Input VAT',  value: fmtCurrency(vat.inputVat),  color: kGreen),
                  _AmountCell(
                    label: 'Net VAT',
                    value: fmtCurrency(vat.computedNetVat),
                    color: vat.computedNetVat > 0 ? kRed : kGreen,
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
          Icon(Icons.receipt_long_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text('No VAT returns filed yet', style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
        ],
      ),
    );
  }
}
