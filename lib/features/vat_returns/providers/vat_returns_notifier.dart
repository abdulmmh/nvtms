import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/vat_return.dart';

// ── State ─────────────────────────────────────────────────────────────────────
class VatReturnsState {
  final List<VatReturn> vatReturns;
  final bool            isLoading;
  final String?         error;

  const VatReturnsState({
    this.vatReturns = const [],
    this.isLoading  = false,
    this.error,
  });

  // Summary stats for header
  double get totalOutputVat => vatReturns.fold(0.0, (s, r) => s + (r.outputVat ?? 0));
  double get totalInputVat  => vatReturns.fold(0.0, (s, r) => s + (r.inputVat ?? 0));
  double get totalNetVat    => vatReturns.fold(0.0, (s, r) => s + r.computedNetVat);
  int    get totalSubmitted => vatReturns.where((r) => r.status?.toLowerCase() != 'draft').length;
}

// ── List Notifier ─────────────────────────────────────────────────────────────
class VatReturnsNotifier extends StateNotifier<VatReturnsState> {
  final Ref _ref;
  VatReturnsNotifier(this._ref) : super(const VatReturnsState());

  Future<void> loadList(int taxpayerId) async {
    state = const VatReturnsState(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(
        ApiEndpoints.vatReturnList,
        queryParameters: {'taxpayerId': taxpayerId},
      );
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map && data['content'] is List ? data['content'] as List : []);

      state = VatReturnsState(
        vatReturns: list
            .map((e) => VatReturn.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => (b.period ?? '').compareTo(a.period ?? '')), // newest first
      );
    } catch (_) {
      state = const VatReturnsState(
        error: 'Could not load VAT returns. Please try again.',
      );
    }
  }
}

// ── List provider ─────────────────────────────────────────────────────────────
final vatReturnsNotifierProvider =
    StateNotifierProvider<VatReturnsNotifier, VatReturnsState>(
        (ref) => VatReturnsNotifier(ref));

// ── Detail provider ───────────────────────────────────────────────────────────
final vatReturnDetailProvider =
    FutureProvider.autoDispose.family<VatReturn, int>((ref, id) async {
  final dio      = ref.watch(dioClientProvider);
  final response = await dio.get(ApiEndpoints.vatReturnGet(id));
  return VatReturn.fromJson(response.data as Map<String, dynamic>);
});
