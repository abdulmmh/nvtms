import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/businesses_notifier.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../models/business.dart';
import '../../../shared/widgets/status_badge.dart';

class BusinessesScreen extends ConsumerStatefulWidget {
  const BusinessesScreen({super.key});

  @override
  ConsumerState<BusinessesScreen> createState() => _BusinessesScreenState();
}

class _BusinessesScreenState extends ConsumerState<BusinessesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taxpayerId = ref.read(authNotifierProvider).user?.taxpayerId;
      if (taxpayerId != null) {
        ref.read(businessesNotifierProvider.notifier).loadBusinesses(taxpayerId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(businessesNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('My Businesses'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () async {
                final taxpayerId = ref.read(authNotifierProvider).user?.taxpayerId;
                if (taxpayerId != null) {
                  await ref.read(businessesNotifierProvider.notifier)
                      .loadBusinesses(taxpayerId);
                }
              },
              child: state.businesses.isEmpty
                  ? _EmptyState(error: state.error)
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.businesses.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _BusinessCard(
                        business: state.businesses[i],
                        onTap: () => context.push(
                          '/businesses/${state.businesses[i].id}',
                          extra: state.businesses[i],
                        ),
                      ),
                    ),
            ),
    );
  }
}

// ── Business Card ─────────────────────────────────────────────────────────────
class _BusinessCard extends StatelessWidget {
  final Business    business;
  final VoidCallback onTap;

  const _BusinessCard({required this.business, required this.onTap});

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
          child: Row(
            children: [
              // Business icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.store_outlined,
                  color: Color(0xFF2E7D32),
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),

              // Business info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.businessName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A2E3B),
                      ),
                    ),
                    if (business.businessType != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        business.businessType!,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        // Active status
                        StatusBadge(
                          status: business.status ?? 'INACTIVE',
                          small: true,
                        ),
                        const SizedBox(width: 8),

                        // VAT status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: business.hasVatRegistration
                                ? const Color(0xFF1565C0).withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: business.hasVatRegistration
                                  ? const Color(0xFF1565C0).withValues(alpha: 0.3)
                                  : Colors.grey.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            business.hasVatRegistration ? 'VAT ✓' : 'No VAT',
                            style: TextStyle(
                              color: business.hasVatRegistration
                                  ? const Color(0xFF1565C0)
                                  : Colors.grey.shade600,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Chevron
              Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final String? error;
  const _EmptyState({this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront_outlined,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              error ?? 'No businesses registered yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (error == null) ...[
              const SizedBox(height: 8),
              Text(
                'Your registered businesses will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
