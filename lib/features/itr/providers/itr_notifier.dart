import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/income_tax_return.dart';

// ── State ─────────────────────────────────────────────────────────────────────
class ItrState {
  final List<IncomeTaxReturn> itrList;
  final bool                  isLoading;
  final String?               error;

  const ItrState({
    this.itrList   = const [],
    this.isLoading = false,
    this.error,
  });

  // Summary stats (same logic as Angular portal-home.component.ts)
  int    get totalFiled     => itrList.length;
  int    get totalAccepted  => itrList.where((r) => r.isAccepted).length;
  double get totalTaxPaid   => itrList.fold(0.0, (s, r) => s + r.totalPaid);
  double get totalOutstanding => itrList.fold(0.0, (s, r) => s + r.balanceTax);
  int get complianceScore {
    if (itrList.isEmpty) return 100;
    return ((totalAccepted / itrList.length) * 100).round();
  }
}

// ── List Notifier ─────────────────────────────────────────────────────────────
class ItrNotifier extends StateNotifier<ItrState> {
  final Ref _ref;
  ItrNotifier(this._ref) : super(const ItrState());

  Future<void> loadList(int taxpayerId) async {
    state = const ItrState(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(
        ApiEndpoints.itrList,
        queryParameters: {'taxpayerId': taxpayerId},
      );
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map && data['content'] is List ? data['content'] as List : []);
      state = ItrState(
        itrList: list
            .map((e) => IncomeTaxReturn.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) =>
              (b.assessmentYear ?? '').compareTo(a.assessmentYear ?? '')), // newest first
      );
    } catch (_) {
      state = const ItrState(error: 'Could not load returns. Please try again.');
    }
  }
}

// ── List provider ─────────────────────────────────────────────────────────────
final itrNotifierProvider =
    StateNotifierProvider<ItrNotifier, ItrState>((ref) => ItrNotifier(ref));

// ── Detail provider — FutureProvider.family ───────────────────────────────────
// Angular equivalent: ItrDetailResolver + ItrService.getById(id)
// autoDispose = clears cache when detail screen is closed (like ngOnDestroy)
final itrDetailProvider =
    FutureProvider.autoDispose.family<IncomeTaxReturn, int>((ref, id) async {
  final dio      = ref.watch(dioClientProvider);
  final response = await dio.get(ApiEndpoints.itrGet(id));
  return IncomeTaxReturn.fromJson(response.data as Map<String, dynamic>);
});
