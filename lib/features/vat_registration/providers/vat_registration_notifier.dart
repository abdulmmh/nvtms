import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/vat_registration.dart';

// ── State ─────────────────────────────────────────────────────────────────────
class VatRegistrationState {
  final List<VatRegistration> registrations;
  final bool                  isLoading;
  final bool                  isSubmitting;
  final String?               error;

  const VatRegistrationState({
    this.registrations = const [],
    this.isLoading     = false,
    this.isSubmitting  = false,
    this.error,
  });

  bool get hasRegistration => registrations.isNotEmpty;

  // First active registration — shown as the primary BIN card
  VatRegistration? get primary {
    final active = registrations.where((r) => r.isActive);
    if (active.isNotEmpty) return active.first;
    return registrations.isNotEmpty ? registrations.first : null;
  }
}

// ── Notifier ──────────────────────────────────────────────────────────────────
class VatRegistrationNotifier extends StateNotifier<VatRegistrationState> {
  final Ref _ref;
  VatRegistrationNotifier(this._ref) : super(const VatRegistrationState());

  // Load all VAT registrations for this taxpayer
  // Angular equivalent: VatRegistrationService.getAll() filtered on taxpayerId
  Future<void> loadList(int taxpayerId) async {
    state = const VatRegistrationState(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(
        ApiEndpoints.vatRegList,
        queryParameters: {'taxpayerId': taxpayerId},
      );
      final data = response.data;
      final list = data is List
          ? data
          : (data is Map && data['content'] is List
              ? data['content'] as List
              : []);
      state = VatRegistrationState(
        registrations: list
            .map((e) => VatRegistration.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (_) {
      state = const VatRegistrationState(
        error: 'Could not load VAT registrations. Please try again.',
      );
    }
  }

  // Create new VAT registration
  // Angular equivalent: VatRegistrationService.create(payload)
  Future<bool> apply({
    required int    taxpayerId,
    int?            businessId,
    required String vatCategory,
    required String returnPeriod,
    required String registrationDate,
    String?         effectiveDate,
    double?         annualTurnover,
    String?         remarks,
  }) async {
    state = VatRegistrationState(
      registrations: state.registrations,
      isSubmitting: true,
    );
    try {
      final dio  = _ref.read(dioClientProvider);
      final body = <String, dynamic>{
        'taxpayerId':       taxpayerId,
        'vatCategory':      vatCategory,
        'returnPeriod':     returnPeriod,
        'registrationDate': registrationDate,
        if (businessId    != null) 'businessId':    businessId,
        if (effectiveDate != null) 'effectiveDate': effectiveDate,
        if (annualTurnover != null) 'annualTurnover': annualTurnover,
        if (remarks       != null) 'remarks':       remarks,
      };
      await dio.post(ApiEndpoints.vatRegList, data: body);
      await loadList(taxpayerId);
      return true;
    } catch (e) {
      state = VatRegistrationState(
        registrations: state.registrations,
        error: _extractError(e),
      );
      return false;
    }
  }

  String _extractError(dynamic e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] is String) return data['message'] as String;
      if (e.response?.statusCode == 409) return 'A VAT registration already exists for this business.';
      if (e.response?.statusCode == 400) return 'Invalid data. Please check your inputs.';
    }
    return 'Application failed. Please try again.';
  }

  void clearError() => state = VatRegistrationState(registrations: state.registrations);
}

// ── Providers ─────────────────────────────────────────────────────────────────
final vatRegistrationNotifierProvider =
    StateNotifierProvider<VatRegistrationNotifier, VatRegistrationState>(
        (ref) => VatRegistrationNotifier(ref));

// Detail — FutureProvider.family (autoDispose clears on screen pop)
final vatRegistrationDetailProvider =
    FutureProvider.autoDispose.family<VatRegistration, int>((ref, id) async {
  final dio      = ref.watch(dioClientProvider);
  final response = await dio.get(ApiEndpoints.vatRegGet(id));
  return VatRegistration.fromJson(response.data as Map<String, dynamic>);
});
