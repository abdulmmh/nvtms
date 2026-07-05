import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/profile_notifier.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/info_row.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final taxpayerId = ref.read(authNotifierProvider).user?.taxpayerId;
    if (taxpayerId != null) {
      ref.read(profileNotifierProvider.notifier).loadProfile(taxpayerId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state    = ref.watch(profileNotifierProvider);
    final authUser = ref.watch(authNotifierProvider).user;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('My Profile'),
        actions: [
          TextButton.icon(
            icon:  const Icon(Icons.edit_outlined, color: Colors.white, size: 16),
            label: const Text('Edit', style: TextStyle(color: Colors.white)),
            onPressed: () async {
              await context.push('/profile/edit');
              // Reload profile after edit
              _load();
            },
          ),
        ],
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : state.taxpayer == null
              ? _ErrorState(onRetry: _load)
              : _ProfileBody(
                  taxpayer: state.taxpayer!,
                  authUser: authUser,
                ),
    );
  }
}

// ── Profile Body ──────────────────────────────────────────────────────────────
class _ProfileBody extends StatelessWidget {
  final dynamic taxpayer; // Taxpayer
  final dynamic authUser; // AuthUser?

  const _ProfileBody({required this.taxpayer, required this.authUser});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        // ── Avatar header ────────────────────────────────────────────────────
        SliverToBoxAdapter(child: _ProfileHeader(taxpayer: taxpayer)),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),

        // ── Personal / Company info ──────────────────────────────────────────
        SliverToBoxAdapter(child: _buildPersonalSection()),

        // ── Contact ──────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: SectionCard(
            title: 'Contact Information',
            icon:  Icons.contacts_outlined,
            rows: [
              InfoRow(label: 'Email', value: taxpayer.email, icon: Icons.email_outlined),
              InfoRow(label: 'Phone', value: taxpayer.phone, icon: Icons.phone_outlined),
            ],
          ),
        ),

        // ── Address ──────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: SectionCard(
            title: 'Address',
            icon:  Icons.location_on_outlined,
            rows: [
              InfoRow(label: 'Division', value: taxpayer.division),
              InfoRow(label: 'District', value: taxpayer.district),
              InfoRow(label: 'Thana / Upazila', value: taxpayer.thana),
              InfoRow(label: 'Street Address', value: taxpayer.address),
            ],
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  Widget _buildPersonalSection() {
    if (taxpayer.isIndividual) {
      return SectionCard(
        title: 'Personal Information',
        icon:  Icons.person_outlined,
        rows: [
          InfoRow(label: 'Full Name',     value: taxpayer.fullName,    icon: Icons.badge_outlined),
          InfoRow(label: 'NID Number',    value: taxpayer.nid,         icon: Icons.credit_card),
          InfoRow(label: 'Date of Birth', value: taxpayer.dateOfBirth),
          InfoRow(label: 'Gender',        value: taxpayer.gender),
          InfoRow(label: 'Nationality',   value: taxpayer.nationality),
        ],
      );
    }
    return SectionCard(
      title: taxpayer.isBusiness ? 'Business Information' : 'Organization Information',
      icon:  Icons.business_outlined,
      rows: [
        InfoRow(label: 'Company Name',        value: taxpayer.companyName,        icon: Icons.business),
        InfoRow(label: 'Registration Number', value: taxpayer.registrationNumber, icon: Icons.numbers),
        InfoRow(label: 'Incorporation Date',  value: taxpayer.incorporationDate),
      ],
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  final dynamic taxpayer;
  const _ProfileHeader({required this.taxpayer});

  @override
  Widget build(BuildContext context) {
    final name    = taxpayer.displayName as String;
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'T';
    final hasPhoto = taxpayer.photoPath != null && (taxpayer.photoPath as String).isNotEmpty;
    final photoUrl = hasPhoto
        ? '${ApiEndpoints.baseUrl}/files/${taxpayer.photoPath}'
        : null;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(0, 28, 0, 24),
      child: Column(
        children: [
          // Avatar
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: const Color(0xFF006B5E).withValues(alpha: 0.12),
                backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                child: photoUrl == null
                    ? Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF006B5E),
                        ),
                      )
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Name
          Text(
            name,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A2E3B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            taxpayer.taxpayerType?.typeName as String? ?? taxpayer.categoryLabel as String,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
          const SizedBox(height: 10),

          // Status badge
          StatusBadge(
            status: taxpayer.approvalStatus as String? ?? 'PENDING_REVIEW',
          ),

          // TIN if available
          if ((taxpayer.tinNumber as String?) != null) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.credit_card, size: 14, color: Colors.grey.shade400),
                const SizedBox(width: 4),
                Text(
                  'TIN: ${taxpayer.tinNumber}',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 52, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'Could not load profile',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon:     const Icon(Icons.refresh),
            label:    const Text('Retry'),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
