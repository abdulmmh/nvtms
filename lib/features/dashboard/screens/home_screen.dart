import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../providers/home_notifier.dart';
import '../../auth/providers/auth_notifier.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    final taxpayerId = ref.read(authNotifierProvider).user?.taxpayerId;
    if (taxpayerId != null) {
      ref.read(homeNotifierProvider.notifier).loadData(taxpayerId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeNotifierProvider);
    final authUser  = ref.watch(authNotifierProvider).user;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        elevation: 0,
        titleSpacing: 16,
        title: const Text(
          'My Portal',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          // Notification bell
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () => context.push('/notices'),
            tooltip: 'Notices',
          ),
          // User avatar → account menu
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => _showAccountSheet(context),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: Text(
                  (authUser?.fullName.isNotEmpty == true
                          ? authUser!.fullName
                          : 'T')
                      .substring(0, 1)
                      .toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: homeState.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF006B5E)),
            )
          : RefreshIndicator(
              color: const Color(0xFF006B5E),
              onRefresh: () async => _loadData(),
              child: CustomScrollView(
                slivers: [
                  // Profile card
                  SliverToBoxAdapter(
                    child: _ProfileCard(
                      homeState: homeState,
                      authUser: authUser,
                    ),
                  ),

                  // Stats row
                  SliverToBoxAdapter(child: _StatsRow(homeState: homeState)),

                  // Section title
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                      child: Text(
                        'Quick Access',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ),
                  ),

                  // Menu grid
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    sliver: _MenuGrid(
                      category: homeState.taxpayer?.categoryLabel
                              ?? authUser?.taxpayerType
                              ?? 'Individual',
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _showAccountSheet(BuildContext context) {
    final user = ref.read(authNotifierProvider).user;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFF006B5E).withValues(alpha: 0.15),
                      child: Text(
                        (user?.fullName.isNotEmpty == true
                                ? user!.fullName
                                : 'T')
                            .substring(0, 1)
                            .toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFF006B5E),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Taxpayer',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          user?.email ?? '',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.person_outline,
                  color: Color(0xFF006B5E),
                ),
                title: const Text('My Profile'),
                trailing: const Icon(Icons.chevron_right, size: 18),
                onTap: () {
                  Navigator.pop(ctx);
                  context.push('/profile');
                },
              ),
              ListTile(
                leading: Icon(Icons.logout, color: Colors.red.shade600),
                title: Text(
                  'Logout',
                  style: TextStyle(color: Colors.red.shade600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  ref.read(authNotifierProvider.notifier).logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Profile Card ──────────────────────────────────────────────────────────────
class _ProfileCard extends StatelessWidget {
  final HomeState homeState;
  final dynamic   authUser; // AuthUser?

  const _ProfileCard({required this.homeState, required this.authUser});

  @override
  Widget build(BuildContext context) {
    final name      = homeState.taxpayer?.displayName ?? authUser?.fullName ?? 'Taxpayer';
    final category  = homeState.taxpayer?.categoryLabel ?? authUser?.taxpayerType ?? 'Individual';
    final tinNumber = authUser?.tinNumber ?? homeState.taxpayer?.tinNumber;
    final initial   = name.isNotEmpty ? name.substring(0, 1).toUpperCase() : 'T';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF006B5E), Color(0xFF004D40)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF006B5E).withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (tinNumber != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.credit_card,
                        color: Colors.white54,
                        size: 13,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'TIN: $tinNumber',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats Row ─────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final HomeState homeState;
  const _StatsRow({required this.homeState});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,##0', 'en_US');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              label: 'Returns Filed',
              value: '${homeState.totalReturnsFiled}',
              icon: Icons.description_outlined,
              color: const Color(0xFF1565C0),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              label: 'Outstanding',
              value: '৳${fmt.format(homeState.outstandingDues)}',
              icon: Icons.account_balance_wallet_outlined,
              color: homeState.outstandingDues > 0
                  ? const Color(0xFFC62828)
                  : const Color(0xFF2E7D32),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              label: 'Compliance',
              value: '${homeState.complianceScore}%',
              icon: Icons.verified_outlined,
              color: homeState.complianceScore >= 80
                  ? const Color(0xFF2E7D32)
                  : homeState.complianceScore >= 50
                      ? const Color(0xFFE65100)
                      : const Color(0xFFC62828),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String  label;
  final String  value;
  final IconData icon;
  final Color   color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 7),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Menu Grid ─────────────────────────────────────────────────────────────────
class _MenuGrid extends StatelessWidget {
  final String category;
  const _MenuGrid({required this.category});

  // Port of portal-home.component.ts buildMenu() method
  List<_MenuItem> get _items {
    switch (category) {
      case 'Business':
        return [
          const _MenuItem('My TIN',          Icons.credit_card,       '/tin',              Color(0xFF1565C0)),
          const _MenuItem('VAT Registration', Icons.business,          '/vat-registration', Color(0xFF2E7D32)),
          const _MenuItem('VAT Returns',      Icons.receipt_long,      '/vat-returns',      Color(0xFF6A1B9A)),
          const _MenuItem('Payments',         Icons.payment,           '/payments',         Color(0xFFE65100)),
          const _MenuItem('Notices',          Icons.notifications,     '/notices',          Color(0xFFC62828)),
          const _MenuItem('My Audits',        Icons.manage_search,     '/audits',           Color(0xFF37474F)),
        ];
      case 'Organization':
        return [
          const _MenuItem('My TIN',           Icons.credit_card,       '/tin',              Color(0xFF1565C0)),
          const _MenuItem('Income Tax Return', Icons.description,       '/itr',             Color(0xFF6A1B9A)),
          const _MenuItem('Documents',        Icons.folder_outlined,   '/documents',        Color(0xFFE65100)),
          const _MenuItem('Payments',         Icons.payment,           '/payments',         Color(0xFF00695C)),
          const _MenuItem('Notices',          Icons.notifications,     '/notices',          Color(0xFFC62828)),
          const _MenuItem('My Audits',        Icons.manage_search,     '/audits',           Color(0xFF37474F)),
          const _MenuItem('My Appeals',       Icons.gavel,             '/appeals',          Color(0xFF4527A0)),
        ];
      default: // Individual
        return [
          const _MenuItem('My TIN',           Icons.credit_card,       '/tin',              Color(0xFF1565C0)),
          const _MenuItem('My Businesses',    Icons.store_outlined,    '/businesses',       Color(0xFF2E7D32)),
          const _MenuItem('Income Tax Return', Icons.description,      '/itr',             Color(0xFF6A1B9A)),
          const _MenuItem('AIT',              Icons.analytics_outlined, '/ait',            Color(0xFF00695C)),
          const _MenuItem('Payments',         Icons.payment,           '/payments',         Color(0xFFE65100)),
          const _MenuItem('Notices',          Icons.notifications,     '/notices',          Color(0xFFC62828)),
          const _MenuItem('My Audits',        Icons.manage_search,     '/audits',           Color(0xFF37474F)),
          const _MenuItem('My Appeals',       Icons.gavel,             '/appeals',          Color(0xFF4527A0)),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount:    2,
        childAspectRatio:  1.45,
        crossAxisSpacing:  12,
        mainAxisSpacing:   12,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, i) => _MenuCard(item: _items[i]),
        childCount: _items.length,
      ),
    );
  }
}

class _MenuItem {
  final String  label;
  final IconData icon;
  final String  route;
  final Color   color;
  const _MenuItem(this.label, this.icon, this.route, this.color);
}

class _MenuCard extends StatelessWidget {
  final _MenuItem item;
  const _MenuCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push(item.route),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8ECEF), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Icon bubble
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, color: item.color, size: 22),
              ),
              // Label + arrow
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A2E3B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Icon(
                    Icons.arrow_forward,
                    size: 13,
                    color: Colors.grey.shade400,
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
