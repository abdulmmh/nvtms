import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/appeal.dart';

class AppealsState {
  final List<Appeal> appeals;
  final bool         isLoading;
  final String?      error;

  const AppealsState({this.appeals = const [], this.isLoading = false, this.error});

  int get pendingCount =>
      appeals.where((a) => ['PENDING', 'UNDER_REVIEW'].contains(a.status?.toUpperCase())).length;
}

class AppealsNotifier extends StateNotifier<AppealsState> {
  final Ref _ref;
  AppealsNotifier(this._ref) : super(const AppealsState());

  Future<void> loadList() async {
    state = const AppealsState(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(ApiEndpoints.myAppealList);
      final data     = response.data;
      final list     = data is List
          ? data
          : (data is Map && data['content'] is List ? data['content'] as List : []);
      state = AppealsState(
        appeals: list.map((e) => Appeal.fromJson(e as Map<String, dynamic>)).toList()
          ..sort((a, b) => (b.filedDate ?? '').compareTo(a.filedDate ?? '')),
      );
    } catch (_) {
      state = const AppealsState(error: 'Could not load appeals.');
    }
  }

  // Angular equivalent: appealService.create(payload)
  Future<bool> createAppeal(String appealType, String description) async {
    try {
      final dio = _ref.read(dioClientProvider);
      await dio.post(
        ApiEndpoints.myAppealList, // POST /api/my-portal/appeals
        data: {'appealType': appealType, 'description': description},
      );
      await loadList(); // refresh
      return true;
    } catch (_) {
      return false;
    }
  }

  // Angular equivalent: appealService.withdraw(id)
  Future<bool> withdraw(int id) async {
    try {
      final dio = _ref.read(dioClientProvider);
      await dio.post(ApiEndpoints.myAppealWithdraw(id));
      await loadList();
      return true;
    } catch (_) {
      return false;
    }
  }
}

final appealsNotifierProvider =
    StateNotifierProvider<AppealsNotifier, AppealsState>((ref) => AppealsNotifier(ref));

final appealDetailProvider =
    FutureProvider.autoDispose.family<Appeal, int>((ref, id) async {
  final dio      = ref.watch(dioClientProvider);
  final response = await dio.get(ApiEndpoints.myAppealGet(id));
  return Appeal.fromJson(response.data as Map<String, dynamic>);
});
