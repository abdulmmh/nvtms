import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/taxpayer.dart';
import '../../../models/income_tax_return.dart';

// ── State ─────────────────────────────────────────────────────────────────────
class HomeState {
  final Taxpayer?            taxpayer;
  final List<IncomeTaxReturn> itrList;
  final bool                  isLoading;
  final String?               error;

  const HomeState({
    this.taxpayer,
    this.itrList  = const [],
    this.isLoading = false,
    this.error,
  });

  // ── Computed stats (port of portal-home.component.ts computed properties) ──

  int get totalReturnsFiled => itrList.length;

  // Sum of unpaid tax across all non-accepted returns
  double get outstandingDues {
    return itrList
        .where((r) => !r.isAccepted)
        .fold(0.0, (sum, r) {
          final payable = r.netTaxPayable ?? 0.0;
          final paid    = (r.advanceTaxPaid   ?? 0.0)
                        + (r.withholdingTax   ?? 0.0)
                        + (r.taxPaid          ?? 0.0);
          return sum + (payable - paid).clamp(0.0, double.infinity);
        });
  }

  // % of returns that are accepted — same formula as Angular portal
  int get complianceScore {
    if (itrList.isEmpty) return 100;
    final accepted = itrList.where((r) => r.isAccepted).length;
    return ((accepted / itrList.length) * 100).round();
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────
class HomeNotifier extends StateNotifier<HomeState> {
  final Ref _ref;

  HomeNotifier(this._ref) : super(const HomeState());

  Future<void> loadData(int taxpayerId) async {
    state = const HomeState(isLoading: true);
    try {
      // Parallel API calls — like Angular forkJoin([taxpayer$, itr$])
      final results = await Future.wait([
        _loadTaxpayer(taxpayerId),
        _loadItrList(taxpayerId),
      ]);
      state = HomeState(
        taxpayer: results[0] as Taxpayer?,
        itrList:  results[1] as List<IncomeTaxReturn>,
      );
    } catch (_) {
      state = const HomeState(error: 'Failed to load dashboard data.');
    }
  }

  Future<Taxpayer?> _loadTaxpayer(int id) async {
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(ApiEndpoints.taxpayerGet(id));
      return Taxpayer.fromJson(response.data as Map<String, dynamic>);
    } catch (_) {
      return null; // silent fail — auth user data is still shown in profile card
    }
  }

  Future<List<IncomeTaxReturn>> _loadItrList(int taxpayerId) async {
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(
        ApiEndpoints.itrList,
        queryParameters: {'taxpayerId': taxpayerId},
      );
      final data = response.data;
      // Handle both raw array and Spring Page response { content: [...] }
      final list = data is List
          ? data
          : (data is Map && data['content'] is List ? data['content'] as List : []);
      return list
          .map((e) => IncomeTaxReturn.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return []; // mock fallback — same as Angular catchError returning []
    }
  }
}

final homeNotifierProvider =
    StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(ref);
});
