import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/vat_registration_notifier.dart';
import '../../../models/vat_registration.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/utils/currency.dart';

class VatRegistrationDetailScreen extends ConsumerWidget {
  final int             regId;
  final VatRegistration? initial;
  const VatRegistrationDetailScreen(
      {super.key, required this.regId, this.initial});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(vatRegistrationDetailProvider(regId));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('VAT Registration'),
      ),
      body: async.when(
        loading: () => initial != null
            ? _Body(reg: initial!)
            : const Center(
                child: CircularProgressIndicator(color: Color(0xFF006B5E))),
        error: (e, _) => Center(
            child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 52, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text('Could not load registration',
                style: TextStyle(color: Colors.grey.shade500)),
          ],
        )),
        data: (r) => _Body(reg: r),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final VatRegistration reg;
  const _Body({required this.reg});

  Future<void> _copyBin(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: reg.binNo));
    if (context.mounted) AppSnackbar.success(context, 'BIN copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ── BIN Certificate Card ───────────────────────────────────────────
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A2D6E), Color(0xFF1565C0)],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1565C0).withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Card header
                Row(
                  children: [
                    const Icon(Icons.account_balance,
                        color: Colors.white, size: 26),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('NVTMS',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2)),
                        Text('National VAT & Tax Portal',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 10)),
                      ],
                    ),
                    const Spacer(),
                    // Status badge (white border style)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: reg.isActive
                            ? const Color(0xFF4CAF50).withValues(alpha: 0.2)
                            : reg.isPending
                                ? Colors.orange.withValues(alpha: 0.2)
                                : Colors.red.withValues(alpha: 0.2),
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
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // BIN label + number
                Text(
                  'BUSINESS IDENTIFICATION NUMBER',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 9,
                      letterSpacing: 1.8,
                      fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        reg.binNo.isNotEmpty ? reg.binNo : 'Pending Issuance',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2),
                      ),
                    ),
                    if (reg.binNo.isNotEmpty)
                      IconButton(
                        icon: const Icon(Icons.copy_outlined,
                            color: Colors.white54, size: 18),
                        onPressed: () => _copyBin(context),
                        tooltip: 'Copy BIN',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),

                const SizedBox(height: 18),
                const Divider(color: Colors.white24),
                const SizedBox(height: 14),

                // Footer — business + VAT type
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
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
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('RETURN PERIOD',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontSize: 9,
                                letterSpacing: 1)),
                        const SizedBox(height: 2),
                        Text(
                          reg.returnPeriod ?? '—',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),

                // Validity dates row
                if (reg.effectiveDate != null || reg.expiryDate != null) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (reg.effectiveDate != null)
                        _DateChip(
                            label: 'Effective',
                            value: reg.formattedEffectiveDate),
                      if (reg.effectiveDate != null && reg.expiryDate != null)
                        const SizedBox(width: 12),
                      if (reg.expiryDate != null)
                        _DateChip(
                            label: 'Expires',
                            value: reg.formattedExpiryDate),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 16)),

        // ── Registration Details ───────────────────────────────────────────
        SliverToBoxAdapter(
          child: SectionCard(
            title: 'Registration Details',
            icon: Icons.assignment_outlined,
            rows: [
              InfoRow(
                  label: 'VAT Category',
                  value: reg.vatCategoryLabel,
                  icon: Icons.category_outlined),
              InfoRow(
                  label: 'Return Period',
                  value: reg.returnPeriod,
                  icon: Icons.calendar_view_month_outlined),
              InfoRow(
                  label: 'Registration Date',
                  value: reg.formattedRegistrationDate,
                  icon: Icons.event_outlined),
              InfoRow(
                  label: 'Trade License No.',
                  value: reg.tradeLicenseNo,
                  icon: Icons.description_outlined),
              if (reg.annualTurnover != null)
                InfoRow(
                    label: 'Annual Turnover',
                    value: fmtCurrency(reg.annualTurnover),
                    icon: Icons.trending_up_outlined),
            ],
          ),
        ),

        // ── VAT Office ────────────────────────────────────────────────────
        if (reg.vatZone != null || reg.vatCircle != null)
          SliverToBoxAdapter(
            child: SectionCard(
              title: 'VAT Office',
              icon: Icons.location_city_outlined,
              rows: [
                InfoRow(label: 'VAT Zone',   value: reg.vatZone,   icon: Icons.map_outlined),
                InfoRow(label: 'VAT Circle', value: reg.vatCircle, icon: Icons.circle_outlined),
              ],
            ),
          ),

        // ── Business Info ─────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: SectionCard(
            title: 'Business Information',
            icon: Icons.business_outlined,
            rows: [
              InfoRow(label: 'Business Name',     value: reg.businessName,    icon: Icons.store_outlined),
              InfoRow(label: 'Business Type',     value: reg.businessType,    icon: Icons.category_outlined),
              InfoRow(label: 'Business Category', value: reg.businessCategory),
              InfoRow(label: 'Owner / Auth. Rep', value: reg.ownerName,       icon: Icons.person_outline),
            ],
          ),
        ),

        // ── Contact & Address ─────────────────────────────────────────────
        SliverToBoxAdapter(
          child: SectionCard(
            title: 'Contact & Address',
            icon: Icons.contacts_outlined,
            rows: [
              InfoRow(label: 'Email',   value: reg.email,    icon: Icons.email_outlined),
              InfoRow(label: 'Phone',   value: reg.phone,    icon: Icons.phone_outlined),
              InfoRow(label: 'Address', value: reg.address,  icon: Icons.location_on_outlined),
              InfoRow(label: 'District', value: reg.district),
              InfoRow(label: 'Division', value: reg.division),
            ],
          ),
        ),

        // ── Documents ─────────────────────────────────────────────────────
        if (reg.tradeLicensePath != null ||
            reg.tinCertificatePath != null ||
            reg.nidAuthorizedPath != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFFE8ECEF), width: 0.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [
                      Icon(Icons.attach_file,
                          size: 14, color: Color(0xFF006B5E)),
                      SizedBox(width: 6),
                      Text('Uploaded Documents',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF006B5E))),
                    ]),
                    const SizedBox(height: 10),
                    if (reg.tradeLicensePath != null)
                      const _DocChip(label: 'Trade License'),
                    if (reg.tinCertificatePath != null)
                      const _DocChip(label: 'TIN Certificate'),
                    if (reg.nidAuthorizedPath != null)
                      const _DocChip(label: 'NID (Auth. Person)'),
                  ],
                ),
              ),
            ),
          ),

        // ── Remarks ───────────────────────────────────────────────────────
        if (reg.remarks != null && reg.remarks!.isNotEmpty)
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1565C0).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.comment_outlined,
                      size: 14, color: Color(0xFF1565C0)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      reg.remarks!,
                      style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                          height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}

// ── Helper widgets ────────────────────────────────────────────────────────────
class _DateChip extends StatelessWidget {
  final String label;
  final String value;
  const _DateChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: RichText(
        text: TextSpan(children: [
          TextSpan(
              text: '$label: ',
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6), fontSize: 10)),
          TextSpan(
              text: value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}

class _DocChip extends StatelessWidget {
  final String label;
  const _DocChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(children: [
        const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF1A7A4A)),
        const SizedBox(width: 7),
        Text(label,
            style: const TextStyle(fontSize: 13, color: Color(0xFF1A2E3B))),
      ]),
    );
  }
}
