import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/vat_registration_notifier.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../models/vat_registration.dart';

class VatRegistrationScreen extends ConsumerStatefulWidget {
  const VatRegistrationScreen({super.key});

  @override
  ConsumerState<VatRegistrationScreen> createState() =>
      _VatRegistrationScreenState();
}

class _VatRegistrationScreenState extends ConsumerState<VatRegistrationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final id = ref.read(authNotifierProvider).user?.taxpayerId;
      if (id != null) {
        ref.read(vatRegistrationNotifierProvider.notifier).loadList(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(vatRegistrationNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('VAT Registration'),
        actions: [
          if (state.hasRegistration)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'New Registration',
              onPressed: () async {
                await context.push('/vat-registration/apply');
                final id = ref.read(authNotifierProvider).user?.taxpayerId;
                if (id != null) {
                  ref.read(vatRegistrationNotifierProvider.notifier).loadList(id);
                }
              },
            ),
        ],
      ),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () async {
                final id = ref.read(authNotifierProvider).user?.taxpayerId;
                if (id != null) {
                  await ref
                      .read(vatRegistrationNotifierProvider.notifier)
                      .loadList(id);
                }
              },
              child: state.registrations.isEmpty
                  ? _NoRegistrationState(
                      error: state.error,
                      onApply: () async {
                        await context.push('/vat-registration/apply');
                        final id = ref.read(authNotifierProvider).user?.taxpayerId;
                        if (id != null) {
                          ref.read(vatRegistrationNotifierProvider.notifier).loadList(id);
                        }
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.registrations.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _RegistrationCard(
                        reg: state.registrations[i],
                        onTap: () => context.push(
                          '/vat-registration/${state.registrations[i].id}',
                          extra: state.registrations[i],
                        ),
                      ),
                    ),
            ),
    );
  }
}

// ── Registration Card (list item) ─────────────────────────────────────────────
class _RegistrationCard extends StatelessWidget {
  final VatRegistration reg;
  final VoidCallback    onTap;
  const _RegistrationCard({required this.reg, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1565C0).withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  const Icon(Icons.account_balance, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('NVTMS',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              letterSpacing: 1.5)),
                      Text('VAT Registration',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.65),
                              fontSize: 10)),
                    ],
                  ),
                  const Spacer(),
                  // Status pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: reg.isActive
                          ? const Color(0xFF4CAF50).withValues(alpha: 0.25)
                          : reg.isPending
                              ? Colors.orange.withValues(alpha: 0.25)
                              : Colors.red.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: reg.isActive
                            ? const Color(0xFF4CAF50)
                            : reg.isPending
                                ? Colors.orange
                                : Colors.red,
                        width: 0.5,
                      ),
                    ),
                    child: Text(
                      reg.status?.toUpperCase() ?? 'PENDING',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // BIN label
              Text(
                'BUSINESS IDENTIFICATION NUMBER',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 9,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 4),
              Text(
                reg.binNo.isNotEmpty ? reg.binNo : '—',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5),
              ),

              const SizedBox(height: 16),
              const Divider(color: Colors.white24),
              const SizedBox(height: 12),

              // Footer row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('BUSINESS',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 9,
                              letterSpacing: 1)),
                      const SizedBox(height: 2),
                      Text(
                        reg.businessName ?? '—',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('CATEGORY',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 9,
                              letterSpacing: 1)),
                      const SizedBox(height: 2),
                      Text(
                        reg.vatCategory ?? '—',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                      ),
                    ],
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

// ── No Registration State ─────────────────────────────────────────────────────
class _NoRegistrationState extends StatelessWidget {
  final String?      error;
  final VoidCallback onApply;
  const _NoRegistrationState({this.error, required this.onApply});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 40),
            // Illustration
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.fact_check_outlined,
                  size: 52, color: Color(0xFF1565C0)),
            ),
            const SizedBox(height: 24),
            const Text(
              'No VAT Registration Yet',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A2E3B)),
            ),
            const SizedBox(height: 10),
            Text(
              error ??
                  'Your business needs to register for VAT to collect and file VAT returns. '
                      'Apply now to receive your Business Identification Number (BIN).',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.grey.shade500, fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 32),

            // Apply CTA
            ElevatedButton.icon(
              icon: const Icon(Icons.add_business_outlined),
              label: const Text('Apply for VAT Registration'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1565C0),
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: onApply,
            ),
            const SizedBox(height: 16),

            // Info box
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline,
                      color: Color(0xFF1565C0), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'VAT registration is mandatory for businesses with annual turnover exceeding '
                      'the VAT threshold. Have your Trade License, TIN Certificate, and NID ready.',
                      style: TextStyle(
                          color: const Color(0xFF1565C0).withValues(alpha: 0.85),
                          fontSize: 11,
                          height: 1.5),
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
