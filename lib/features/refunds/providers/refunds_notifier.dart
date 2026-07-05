import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/refund.dart';

class RefundsState {
  final List<Refund> refunds;
  final bool         isLoading;
  final String?      error;

  const RefundsState({
    this.refunds   = const [],
    this.isLoading = false,
    this.error,
  });

  double get totalPaid    => refunds.where((r) => r.isPaid)
      .fold(0.0, (s, r) => s + (r.amount ?? 0));
  double get totalPending => refunds.where((r) => !r.isPaid && !r.isRejected)
      .fold(0.0, (s, r) => s + (r.amount ?? 0));
}

class RefundsNotifier extends StateNotifier<RefundsState> {
  final Ref _ref;
  RefundsNotifier(this._ref) : super(const RefundsState());

  Future<void> loadList() async {
    state = const RefundsState(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(ApiEndpoints.myRefundList);
      final data     = response.data;
      final list     = data is List
          ? data
          : (data is Map && data['content'] is List
              ? data['content'] as List
              : []);
      state = RefundsState(
        refunds: list
            .map((e) => Refund.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) =>
              (b.requestDate ?? '').compareTo(a.requestDate ?? '')),
      );
    } catch (_) {
      state = const RefundsState(error: 'Could not load refunds.');
    }
  }
}

final refundsNotifierProvider =
    StateNotifierProvider<RefundsNotifier, RefundsState>(
        (ref) => RefundsNotifier(ref));

final refundDetailProvider =
    FutureProvider.autoDispose.family<Refund, int>((ref, id) async {
  final dio      = ref.watch(dioClientProvider);
  final response = await dio.get(ApiEndpoints.refundGet(id));
  return Refund.fromJson(response.data as Map<String, dynamic>);
});
