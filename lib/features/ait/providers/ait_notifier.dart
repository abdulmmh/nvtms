import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/ait.dart';

class AitState {
  final List<Ait> aitList;
  final bool      isLoading;
  final String?   error;

  const AitState({this.aitList = const [], this.isLoading = false, this.error});

  double get totalAit => aitList.fold(0.0, (s, a) => s + (a.amount ?? 0));
}

class AitNotifier extends StateNotifier<AitState> {
  final Ref _ref;
  AitNotifier(this._ref) : super(const AitState());

  Future<void> loadList(int taxpayerId) async {
    state = const AitState(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(
        ApiEndpoints.aitList,
        queryParameters: {'taxpayerId': taxpayerId},
      );
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map && data['content'] is List ? data['content'] as List : []);
      state = AitState(
        aitList: list.map((e) => Ait.fromJson(e as Map<String, dynamic>)).toList()
          ..sort((a, b) => (b.assessmentYear ?? '').compareTo(a.assessmentYear ?? '')),
      );
    } catch (_) {
      state = const AitState(error: 'Could not load AIT records.');
    }
  }
}

final aitNotifierProvider =
    StateNotifierProvider<AitNotifier, AitState>((ref) => AitNotifier(ref));

final aitDetailProvider =
    FutureProvider.autoDispose.family<Ait, int>((ref, id) async {
  final dio      = ref.watch(dioClientProvider);
  final response = await dio.get(ApiEndpoints.aitGet(id));
  return Ait.fromJson(response.data as Map<String, dynamic>);
});
