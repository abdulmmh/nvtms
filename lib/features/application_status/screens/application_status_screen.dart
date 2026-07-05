import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_notifier.dart';

// Equivalent of Angular's portal-application-status component
// Shown when approvalStatus == PENDING_REVIEW or REJECTED
class ApplicationStatusScreen extends ConsumerWidget {
  const ApplicationStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authUser = ref.watch(authNotifierProvider).user;
    final status   = authUser?.approvalStatus ?? 'PENDING_REVIEW';
    final isPending = status == 'PENDING_REVIEW';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('Application Status'),
        automaticallyImplyLeading: false, // no back button — user is locked here
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notices'),
            tooltip: 'Notices',
          ),
          TextButton(
            onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status card
            Container(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isPending
                      ? const Color(0xFFE65100).withValues(alpha: 0.4)
                      : const Color(0xFFC62828).withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  // Status icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: (isPending
                              ? const Color(0xFFE65100)
                              : const Color(0xFFC62828))
                          .withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPending ? Icons.hourglass_empty : Icons.cancel_outlined,
                      size: 42,
                      color: isPending
                          ? const Color(0xFFE65100)
                          : const Color(0xFFC62828),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: (isPending
                              ? const Color(0xFFE65100)
                              : const Color(0xFFC62828))
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isPending ? 'PENDING REVIEW' : 'REJECTED',
                      style: TextStyle(
                        color: isPending
                            ? const Color(0xFFE65100)
                            : const Color(0xFFC62828),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    isPending
                        ? 'Your Application is Under Review'
                        : 'Application Rejected',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A2E3B),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isPending
                        ? 'A tax officer is reviewing your registration. You will receive an email and notice once your account is approved or if any changes are needed.'
                        : 'Your registration application was not approved. Please review the reason below, update your profile information, and resubmit for review.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Action buttons
            if (!isPending) ...[
              ElevatedButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit & Resubmit Profile'),
                onPressed: () => context.push('/profile/edit'),
              ),
              const SizedBox(height: 12),
            ],

            OutlinedButton.icon(
              icon: const Icon(Icons.notifications_outlined),
              label: const Text('View My Notices'),
              onPressed: () => context.push('/notices'),
            ),
            const SizedBox(height: 24),

            // Info box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF1565C0).withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Color(0xFF1565C0),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      isPending
                          ? 'Review typically takes 1–3 business days. You can access your notices while waiting.'
                          : 'After editing your profile, your application will be resubmitted for review.',
                      style: const TextStyle(
                        color: Color(0xFF1565C0),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
