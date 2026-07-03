import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/payment.dart';

// ── State ─────────────────────────────────────────────────────────────────────
class PaymentsState {
  final List<Payment> all;
  final String        filter;    // 'ALL' | 'COMPLETED' | 'PENDING' | 'FAILED'
  final bool          isLoading;
  final String?       error;

  const PaymentsState({
    this.all       = const [],
    this.filter    = 'ALL',
    this.isLoading = false,
    this.error,
  });

  PaymentsState copyWith({
    List<Payment>? all,
    String?        filter,
    bool?          isLoading,
    String?        error,
  }) => PaymentsState(
    all:       all       ?? this.all,
    filter:    filter    ?? this.filter,
    isLoading: isLoading ?? this.isLoading,
    error:     error,
  );

  // Client-side filter — Angular equivalent: pipe + filter in template
  List<Payment> get filtered {
    if (filter == 'ALL') return all;
    return all.where((p) => p.status?.toUpperCase() == filter).toList();
  }

  // Summary stats for the header cards
  double get totalPaid => all
      .where((p) => p.isCompleted)
      .fold(0.0, (s, p) => s + (p.amount ?? 0));

  double get totalPending => all
      .where((p) => p.isPending)
      .fold(0.0, (s, p) => s + (p.amount ?? 0));
}

// ── Notifier ──────────────────────────────────────────────────────────────────
class PaymentsNotifier extends StateNotifier<PaymentsState> {
  final Ref _ref;
  PaymentsNotifier(this._ref) : super(const PaymentsState());

  Future<void> loadPayments(int taxpayerId) async {
    state = state.copyWith(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(
        ApiEndpoints.paymentList,
        queryParameters: {'taxpayerId': taxpayerId},
      );
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map && data['content'] is List ? data['content'] as List : []);
      state = state.copyWith(
        all:       list.map((e) => Payment.fromJson(e as Map<String, dynamic>)).toList(),
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Could not load payments. Please try again.',
      );
    }
  }

  void setFilter(String filter) => state = state.copyWith(filter: filter);
}

// ── List provider ─────────────────────────────────────────────────────────────
final paymentsNotifierProvider =
    StateNotifierProvider<PaymentsNotifier, PaymentsState>(
        (ref) => PaymentsNotifier(ref));

// ── Detail provider (FutureProvider.family — auto-cleans on pop) ──────────────
// Angular equivalent: PaymentService.getById(id) + resolve guard
final paymentDetailProvider =
    FutureProvider.autoDispose.family<Payment, int>((ref, id) async {
  final dio      = ref.watch(dioClientProvider);
  final response = await dio.get('${ApiEndpoints.paymentList}/$id');
  return Payment.fromJson(response.data as Map<String, dynamic>);
});
