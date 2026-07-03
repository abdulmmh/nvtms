import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/providers/auth_notifier.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/dashboard/screens/home_screen.dart';
import '../features/application_status/screens/application_status_screen.dart';
import '../features/notices/screens/notices_screen.dart';

// Phase 2
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/tin/screens/tin_screen.dart';
import '../features/businesses/screens/businesses_screen.dart';
import '../features/businesses/screens/business_detail_screen.dart';
import '../models/business.dart';

// Phase 3
import '../features/payments/screens/payments_screen.dart';
import '../features/payments/screens/payment_detail_screen.dart';
import '../features/itr/screens/itr_list_screen.dart';
import '../features/itr/screens/itr_detail_screen.dart';
import '../features/vat_returns/screens/vat_returns_screen.dart';
import '../features/vat_returns/screens/vat_return_detail_screen.dart';
import '../models/payment.dart';
import '../models/income_tax_return.dart';
import '../models/vat_return.dart';

// ── RouterNotifier ────────────────────────────────────────────────────────────
// Port of Angular's AuthGuard + approvalStatus route logic
class _RouterNotifier extends ChangeNotifier {
  final Ref _ref;
  _RouterNotifier(this._ref) {
    _ref.listen<AuthState>(authNotifierProvider, (_, __) => notifyListeners());
  }

  String? redirect(BuildContext context, GoRouterState state) {
    final auth      = _ref.read(authNotifierProvider);
    final isLoggedIn = auth.isLoggedIn;
    final approval  = auth.user?.approvalStatus;
    final path      = state.matchedLocation;

    if (!isLoggedIn) {
      const pub = ['/login', '/auth/otp', '/auth/register', '/auth/forgot-password'];
      return pub.any((p) => path.startsWith(p)) ? null : '/login';
    }
    if (path == '/login') return '/home';

    // PENDING_REVIEW / REJECTED → locked screens only
    if (approval == 'PENDING_REVIEW' || approval == 'REJECTED') {
      final allowed = ['/application-status', '/notices', '/profile']
          .any((p) => path.startsWith(p));
      return allowed ? null : '/application-status';
    }
    return null;
  }
}

final _routerNotifierProvider =
    ChangeNotifierProvider<_RouterNotifier>((ref) => _RouterNotifier(ref));

// ── Router ────────────────────────────────────────────────────────────────────
final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(_routerNotifierProvider);

  return GoRouter(
    initialLocation:   '/login',
    refreshListenable: notifier,
    redirect:          notifier.redirect,
    routes: [

      // ── Public ─────────────────────────────────────────────────────────────
      GoRoute(path: '/login',                builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/auth/otp',             builder: (_, s)  => OtpScreen(email: s.extra as String? ?? '')),
      GoRoute(path: '/auth/register',        builder: (_, __) => const _Soon(title: 'Register')),
      GoRoute(path: '/auth/forgot-password', builder: (_, __) => const _Soon(title: 'Forgot Password')),

      // ── Locked (PENDING / REJECTED) ─────────────────────────────────────────
      GoRoute(path: '/application-status',   builder: (_, __) => const ApplicationStatusScreen()),
      GoRoute(path: '/notices',              builder: (_, __) => const NoticesScreen()),

      // ── Phase 1 — Home ──────────────────────────────────────────────────────
      GoRoute(path: '/home',                 builder: (_, __) => const HomeScreen()),

      // ── Phase 2 — Profile ───────────────────────────────────────────────────
      GoRoute(path: '/profile',              builder: (_, __) => const ProfileScreen()),
      GoRoute(path: '/profile/edit',         builder: (_, __) => const EditProfileScreen()),

      // ── Phase 2 — TIN ───────────────────────────────────────────────────────
      GoRoute(path: '/tin',                  builder: (_, __) => const TinScreen()),

      // ── Phase 2 — Businesses ────────────────────────────────────────────────
      GoRoute(path: '/businesses',           builder: (_, __) => const BusinessesScreen()),
      GoRoute(
        path: '/businesses/:id',
        builder: (_, s) => BusinessDetailScreen(business: s.extra as Business),
      ),

      // ── Phase 3 — Payments ──────────────────────────────────────────────────
      GoRoute(path: '/payments',             builder: (_, __) => const PaymentsScreen()),
      GoRoute(
        path: '/payments/:id',
        builder: (_, s) => PaymentDetailScreen(
          paymentId:      int.parse(s.pathParameters['id']!),
          initialPayment: s.extra as Payment?,
        ),
      ),

      // ── Phase 3 — Income Tax Returns ────────────────────────────────────────
      GoRoute(path: '/itr',                  builder: (_, __) => const ItrListScreen()),
      GoRoute(
        path: '/itr/:id',
        builder: (_, s) => ItrDetailScreen(
          itrId:   int.parse(s.pathParameters['id']!),
          initial: s.extra as IncomeTaxReturn?,
        ),
      ),

      // ── Phase 3 — VAT Returns ───────────────────────────────────────────────
      GoRoute(path: '/vat-returns',          builder: (_, __) => const VatReturnsScreen()),
      GoRoute(
        path: '/vat-returns/:id',
        builder: (_, s) => VatReturnDetailScreen(
          vatReturnId: int.parse(s.pathParameters['id']!),
          initial:     s.extra as VatReturn?,
        ),
      ),

      // ── Phase 4+ Placeholders ────────────────────────────────────────────────
      GoRoute(path: '/vat-registration', builder: (_, __) => const _Soon(title: 'VAT Registration')),
      GoRoute(path: '/ait',              builder: (_, __) => const _Soon(title: 'AIT Records')),
      GoRoute(path: '/audits',           builder: (_, __) => const _Soon(title: 'My Audits')),
      GoRoute(path: '/appeals',          builder: (_, __) => const _Soon(title: 'My Appeals')),
      GoRoute(path: '/documents',        builder: (_, __) => const _Soon(title: 'Documents')),
      GoRoute(path: '/refunds',          builder: (_, __) => const _Soon(title: 'Refunds')),
    ],
  );
});

// ── Placeholder ───────────────────────────────────────────────────────────────
class _Soon extends StatelessWidget {
  final String title;
  const _Soon({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: const Color(0xFF006B5E),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Color(0xFF1A2E3B))),
            const SizedBox(height: 6),
            Text('Coming in Phase 4', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
