import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/audits_notifier.dart';
import '../../../models/audit.dart';
import '../../../shared/widgets/status_badge.dart';

class AuditListScreen extends ConsumerStatefulWidget {
  const AuditListScreen({super.key});

  @override
  ConsumerState<AuditListScreen> createState() => _AuditListScreenState();
}

class _AuditListScreenState extends ConsumerState<AuditListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) =>
        ref.read(auditsNotifierProvider.notifier).loadList());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(auditsNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('My Audits'),
        actions: [
          if (state.pendingCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Chip(
                label: Text('${state.pendingCount} Pending',
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                backgroundColor: const Color(0xFFE65100),
                padding: EdgeInsets.zero,
              ),
            ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () => ref.read(auditsNotifierProvider.notifier).loadList(),
              child: state.audits.isEmpty
                  ? _EmptyState(error: state.error)
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.audits.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _AuditCard(
                        audit: state.audits[i],
                        onTap: () => context.push('/audits/${state.audits[i].id}', extra: state.audits[i]),
                      ),
                    ),
            ),
    );
  }
}

class _AuditCard extends StatelessWidget {
  final Audit        audit;
  final VoidCallback onTap;
  const _AuditCard({required this.audit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isOverdue  = audit.isOverdue && audit.canRespond;
    final needsAction = audit.canRespond;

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
            border: Border.all(
              color: isOverdue
                  ? const Color(0xFFC62828).withValues(alpha: 0.4)
                  : needsAction
                      ? const Color(0xFFE65100).withValues(alpha: 0.4)
                      : const Color(0xFFE8ECEF),
              width: (isOverdue || needsAction) ? 1 : 0.5,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: (isOverdue ? const Color(0xFFC62828) : const Color(0xFF37474F)).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.manage_search,
                        color: isOverdue ? const Color(0xFFC62828) : const Color(0xFF37474F), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(audit.auditNumber ?? 'Audit',
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF1A2E3B))),
                        const SizedBox(height: 3),
                        Text(audit.auditTypeLabel, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  ),
                  StatusBadge(status: audit.status ?? 'INITIATED', small: true),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.event_outlined, size: 13, color: isOverdue ? const Color(0xFFC62828) : Colors.grey.shade400),
                  const SizedBox(width: 4),
                  Text(
                    'Due: ${audit.formattedDueDate}${isOverdue ? ' (Overdue)' : ''}',
                    style: TextStyle(
                      color: isOverdue ? const Color(0xFFC62828) : Colors.grey.shade500,
                      fontSize: 12,
                      fontWeight: isOverdue ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  const Spacer(),
                  if (needsAction)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE65100).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text('Response Required',
                          style: TextStyle(color: Color(0xFFE65100), fontSize: 10, fontWeight: FontWeight.w600)),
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

class _EmptyState extends StatelessWidget {
  final String? error;
  const _EmptyState({this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.manage_search, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 14),
          Text(error ?? 'No audits found', style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
        ],
      ),
    );
  }
}
