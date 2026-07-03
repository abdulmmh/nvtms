import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/tin.dart';

class TinState {
  final Tin?    tin;
  final bool    isLoading;
  final bool    isDownloading;
  final String? error;

  const TinState({
    this.tin,
    this.isLoading     = false,
    this.isDownloading = false,
    this.error,
  });
}

class TinNotifier extends StateNotifier<TinState> {
  final Ref _ref;

  TinNotifier(this._ref) : super(const TinState());

  Future<void> loadTin(int taxpayerId) async {
    state = const TinState(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(ApiEndpoints.tinByTaxpayer(taxpayerId));
      final data     = response.data;

      Tin? tin;
      // Backend may return single object or array
      if (data is Map<String, dynamic>) {
        tin = Tin.fromJson(data);
      } else if (data is List && data.isNotEmpty) {
        tin = Tin.fromJson(data[0] as Map<String, dynamic>);
      }
      state = TinState(tin: tin);
    } catch (_) {
      state = const TinState(
        error: 'Could not load TIN information. Please try again.',
      );
    }
  }

  // Returns the download URL for the certificate — caller opens via url_launcher
  String? certificateUrl(int tinId) => ApiEndpoints.tinCertificate(tinId);
}

final tinNotifierProvider =
    StateNotifierProvider<TinNotifier, TinState>((ref) => TinNotifier(ref));
