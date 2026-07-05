import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/appeals_notifier.dart';
import '../../../models/appeal.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/app_snackbar.dart';

class AppealDetailScreen extends ConsumerWidget {
  final int     appealId;
  final Appeal? initial;
  const AppealDetailScreen({super.key, required this.appealId, this.initial});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(appealDetailProvider(appealId));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: Text(initial?.appealNumber ?? 'Appeal Detail'),
      ),
      body: async.when(
        loading: () => initial != null
            ? _AppealBody(appeal: initial!, ref: ref)
            : const Center(
                child: CircularProgressIndicator(color: Color(0xFF006B5E))),
        error: (e, _) => Center(
            child: Text('Could not load appeal',
                style: TextStyle(color: Colors.grey.shade500))),
        data: (a) => _AppealBody(appeal: a, ref: ref),
      ),
    );
  }
}

class _AppealBody extends StatelessWidget {
  final Appeal    appeal;
  final WidgetRef ref;
  const _AppealBody({required this.appeal, required this.ref});

  Future<void> _withdraw(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Withdraw Appeal'),
        content: const Text(
            'Are you sure you want to withdraw this appeal? This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC62828)),
            child: const Text('Withdraw'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;

    final ok =
        await ref.read(appealsNotifierProvider.notifier).withdraw(appeal.id);
    if (!context.mounted) return;
    if (ok) {
      AppSnackbar.success(context, 'Appeal withdrawn successfully');
      ref.invalidate(appealDetailProvider(appeal.id));
    } else {
      AppSnackbar.error(context, 'Could not withdraw appeal. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isApprovedOrRejected =
        ['APPROVED', 'REJECTED'].contains(appeal.status?.toUpperCase());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // ── Header card ──────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF311B92), Color(0xFF4527A0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFF4527A0).withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.gavel, color: Colors.white, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(appeal.appealNumber ?? 'Appeal',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700)),
                          Text(appeal.appealTypeLabel,
                              style: const TextStyle(
                                  color: Colors.white60, fontSize: 12)),
                        ]),
                  ),
                  StatusBadge(status: appeal.status ?? 'PENDING'),
                ]),
                const SizedBox(height: 12),
                Text('Filed: ${appeal.formattedDate}',
                    style: const TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ── Details ──────────────────────────────────────────────────────
          SectionCard(
            title: 'Appeal Details',
            icon: Icons.info_outline,
            rows: [
              InfoRow(label: 'Appeal Number', value: appeal.appealNumber),
              InfoRow(label: 'Appeal Type', value: appeal.appealTypeLabel),
              InfoRow(label: 'Filed Date', value: appeal.formattedDate),
              InfoRow(label: 'Status', value: appeal.status),
            ],
          ),

          // ── Description ───────────────────────────────────────────────────
          if (appeal.description != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [
                      Icon(Icons.description_outlined,
                          size: 14, color: Color(0xFF006B5E)),
                      SizedBox(width: 6),
                      Text('Description',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF006B5E))),
                    ]),
                    const SizedBox(height: 10),
                    Text(appeal.description!,
                        style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 13,
                            height: 1.55)),
                  ]),
            ),

          // ── Outcome (resolved appeals) ────────────────────────────────────
          if (isApprovedOrRejected && appeal.outcome != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (appeal.status?.toUpperCase() == 'APPROVED'
                        ? const Color(0xFF1A7A4A)
                        : const Color(0xFFC62828))
                    .withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (appeal.status?.toUpperCase() == 'APPROVED'
                          ? const Color(0xFF1A7A4A)
                          : const Color(0xFFC62828))
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(
                        appeal.status?.toUpperCase() == 'APPROVED'
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        size: 14,
                        color: appeal.status?.toUpperCase() == 'APPROVED'
                            ? const Color(0xFF1A7A4A)
                            : const Color(0xFFC62828),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        appeal.status?.toUpperCase() == 'APPROVED'
                            ? 'Appeal Approved'
                            : 'Appeal Rejected',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: appeal.status?.toUpperCase() == 'APPROVED'
                              ? const Color(0xFF1A7A4A)
                              : const Color(0xFFC62828),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    Text(appeal.outcome!,
                        style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 13,
                            height: 1.5)),
                  ]),
            ),

          // ── Withdraw button ───────────────────────────────────────────────
          if (appeal.canWithdraw)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.cancel_outlined, color: Color(0xFFC62828)),
                label: const Text('Withdraw Appeal',
                    style: TextStyle(color: Color(0xFFC62828))),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFC62828)),
                  minimumSize: const Size(double.infinity, 48),
                ),
                onPressed: () => _withdraw(context),
              ),
            ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
