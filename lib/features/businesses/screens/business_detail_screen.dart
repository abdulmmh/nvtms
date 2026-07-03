import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../models/business.dart';
import '../../../shared/widgets/info_row.dart';
import '../../../shared/widgets/status_badge.dart';

class BusinessDetailScreen extends StatelessWidget {
  final Business business;
  const BusinessDetailScreen({super.key, required this.business});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: Text(
          business.businessName,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: CustomScrollView(
        slivers: [
          // ── Business header card ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2E7D32).withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.store_outlined,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          business.businessName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (business.businessType != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            business.businessType!,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.75),
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _WhiteBadge(
                              text: business.isActive ? 'Active' : 'Inactive',
                              color: business.isActive
                                  ? const Color(0xFF4CAF50)
                                  : Colors.red.shade300,
                            ),
                            const SizedBox(width: 8),
                            _WhiteBadge(
                              text: business.hasVatRegistration
                                  ? 'VAT Registered'
                                  : 'No VAT Registration',
                              color: business.hasVatRegistration
                                  ? Colors.lightBlue.shade200
                                  : Colors.white38,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // ── Registration details ─────────────────────────────────────────
          SliverToBoxAdapter(
            child: SectionCard(
              title: 'Registration Details',
              icon:  Icons.assignment_outlined,
              rows: [
                InfoRow(
                  label: 'Registration Number',
                  value: business.registrationNumber,
                  icon:  Icons.numbers,
                ),
                InfoRow(
                  label: 'Trade License Number',
                  value: business.tradeLicenseNumber,
                  icon:  Icons.description_outlined,
                ),
                if (business.tradeLicenseExpiry != null)
                  InfoRow(
                    label: 'License Expiry',
                    value: business.tradeLicenseExpiry,
                    icon:  Icons.event_outlined,
                  ),
              ],
            ),
          ),

          // ── Contact ──────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: SectionCard(
              title: 'Contact Information',
              icon:  Icons.contacts_outlined,
              rows: [
                InfoRow(
                  label: 'Phone',
                  value: business.phone,
                  icon:  Icons.phone_outlined,
                ),
                InfoRow(
                  label: 'Email',
                  value: business.email,
                  icon:  Icons.email_outlined,
                ),
                InfoRow(
                  label: 'Address',
                  value: business.address,
                  icon:  Icons.location_on_outlined,
                ),
              ],
            ),
          ),

          // ── VAT Registration link ─────────────────────────────────────────
          if (business.hasVatRegistration && business.vatRegistrationId != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: OutlinedButton.icon(
                  icon:  const Icon(Icons.receipt_long_outlined),
                  label: const Text('View VAT Registration'),
                  onPressed: () => context.push('/vat-registration'),
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _WhiteBadge extends StatelessWidget {
  final String text;
  final Color  color;
  const _WhiteBadge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border:       Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color:      color,
          fontSize:   10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
