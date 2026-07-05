import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/appeals_notifier.dart';
import '../../../models/appeal.dart';
import '../../../shared/widgets/status_badge.dart';

class AppealsScreen extends ConsumerStatefulWidget {
  const AppealsScreen({super.key});

  @override
  ConsumerState<AppealsScreen> createState() => _AppealsScreenState();
}

class _AppealsScreenState extends ConsumerState<AppealsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(appealsNotifierProvider.notifier).loadList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appealsNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('My Appeals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'File New Appeal',
            onPressed: () async {
              await context.push('/appeals/new');
              ref.read(appealsNotifierProvider.notifier).loadList();
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4527A0),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.gavel),
        label: const Text('File Appeal'),
        onPressed: () async {
          await context.push('/appeals/new');
          ref.read(appealsNotifierProvider.notifier).loadList();
        },
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () => ref.read(appealsNotifierProvider.notifier).loadList(),
              child: state.appeals.isEmpty
                  ? _EmptyState(error: state.error)
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: state.appeals.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _AppealCard(
                        appeal: state.appeals[i],
                        onTap: () => context.push(
                          '/appeals/${state.appeals[i].id}',
                          extra: state.appeals[i],
                        ),
                      ),
                    ),
            ),
    );
  }
}

class _AppealCard extends StatelessWidget {
  final Appeal       appeal;
  final VoidCallback onTap;
  const _AppealCard({required this.appeal, required this.onTap});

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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF4527A0).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.gavel, color: Color(0xFF4527A0), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appeal.appealNumber ?? 'Appeal',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: Color(0xFF1A2E3B)),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      appeal.appealTypeLabel,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Filed: ${appeal.formattedDate}',
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusBadge(status: appeal.status ?? 'PENDING', small: true),
                  if (appeal.canWithdraw) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Active',
                          style: TextStyle(
                              color: Colors.orange,
                              fontSize: 10,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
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
          Icon(Icons.gavel, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text(
            error ?? 'No appeals filed yet',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            'File an appeal to dispute a tax decision.',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
