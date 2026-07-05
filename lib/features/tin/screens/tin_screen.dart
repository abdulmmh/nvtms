import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/tin_notifier.dart';
import '../../auth/providers/auth_notifier.dart';
import '../../../shared/widgets/app_snackbar.dart';

class TinScreen extends ConsumerStatefulWidget {
  const TinScreen({super.key});

  @override
  ConsumerState<TinScreen> createState() => _TinScreenState();
}

class _TinScreenState extends ConsumerState<TinScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final taxpayerId = ref.read(authNotifierProvider).user?.taxpayerId;
      if (taxpayerId != null) {
        ref.read(tinNotifierProvider.notifier).loadTin(taxpayerId);
      }
    });
  }

  Future<void> _downloadCertificate(int tinId) async {
    final url = ref.read(tinNotifierProvider.notifier).certificateUrl(tinId);
    if (url == null) return;
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) AppSnackbar.error(context, 'Could not open certificate.');
      }
    } catch (_) {
      if (mounted) AppSnackbar.error(context, 'Download failed. Please try again.');
    }
  }

  Future<void> _copyTin(String tin) async {
    await Clipboard.setData(ClipboardData(text: tin));
    if (mounted) AppSnackbar.success(context, 'TIN copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final state    = ref.watch(tinNotifierProvider);
    final authUser = ref.watch(authNotifierProvider).user;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
        title: const Text('My TIN'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006B5E)))
          : state.tin == null
              ? _NoTinState(error: state.error)
              : _TinBody(
                  tin:      state.tin!,
                  authUser: authUser,
                  onDownload: () => _downloadCertificate(state.tin!.id),
                  onCopy:     () => _copyTin(state.tin!.tinNumber),
                ),
    );
  }
}

// ── TIN Body ──────────────────────────────────────────────────────────────────
class _TinBody extends StatelessWidget {
  final dynamic      tin;       // Tin
  final dynamic      authUser;  // AuthUser?
  final VoidCallback onDownload;
  final VoidCallback onCopy;

  const _TinBody({
    required this.tin,
    required this.authUser,
    required this.onDownload,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final name = authUser?.fullName as String? ?? 'Taxpayer';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // ── TIN card (looks like an ID card) ──────────────────────────────
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A3A5C), Color(0xFF006B5E)],
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF006B5E).withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Card header
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance,
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'NVTMS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                          ),
                        ),
                        Text(
                          'National VAT & Tax Portal',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Active / Inactive badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: (tin.isActive as bool)
                            ? const Color(0xFF1A7A4A).withValues(alpha: 0.3)
                            : Colors.red.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (tin.isActive as bool)
                              ? const Color(0xFF4CAF50)
                              : Colors.red,
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        (tin.isActive as bool) ? 'ACTIVE' : 'INACTIVE',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // TIN label
                Text(
                  'TAX IDENTIFICATION NUMBER',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),

                // TIN number (big, prominent)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        tin.tinNumber as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                    // Copy button
                    IconButton(
                      icon: const Icon(
                        Icons.copy_outlined,
                        color: Colors.white54,
                        size: 18,
                      ),
                      onPressed: onCopy,
                      tooltip: 'Copy TIN',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Divider(color: Colors.white24),
                const SizedBox(height: 14),

                // Card footer — name + issue date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TAXPAYER',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 9,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'ISSUED DATE',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 9,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tin.formattedIssuedDate as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Download Certificate ─────────────────────────────────────────
          ElevatedButton.icon(
            icon:     const Icon(Icons.download_outlined),
            label:    const Text('Download Certificate'),
            onPressed: onDownload,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),

          const SizedBox(height: 24),

          // ── Info box ──────────────────────────────────────────────────────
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'About your TIN',
                        style: TextStyle(
                          color: Color(0xFF1565C0),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your Tax Identification Number (TIN) is required for all tax filings, VAT registrations, and financial transactions with government authorities. Keep your certificate in a safe place.',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── No TIN state ──────────────────────────────────────────────────────────────
class _NoTinState extends StatelessWidget {
  final String? error;
  const _NoTinState({this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.credit_card_off_outlined,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              error ?? 'No TIN registered yet',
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
                'Contact your tax office to register for a TIN number.',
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
