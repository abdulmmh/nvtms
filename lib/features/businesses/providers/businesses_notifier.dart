import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/business.dart';

class BusinessesState {
  final List<Business> businesses;
  final bool           isLoading;
  final String?        error;

  const BusinessesState({
    this.businesses = const [],
    this.isLoading  = false,
    this.error,
  });
}

class BusinessesNotifier extends StateNotifier<BusinessesState> {
  final Ref _ref;

  BusinessesNotifier(this._ref) : super(const BusinessesState());

  Future<void> loadBusinesses(int taxpayerId) async {
    state = const BusinessesState(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(ApiEndpoints.businessByTaxpayer(taxpayerId));
      final data     = response.data;

      // Handle raw array or Spring Page response
      final list = data is List
          ? data
          : (data is Map && data['content'] is List ? data['content'] as List : []);

      state = BusinessesState(
        businesses: list
            .map((e) => Business.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      state = const BusinessesState(
        error: 'Could not load businesses. Please try again.',
      );
    }
  }
}

final businessesNotifierProvider =
    StateNotifierProvider<BusinessesNotifier, BusinessesState>(
        (ref) => BusinessesNotifier(ref));
