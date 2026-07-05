import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/audit.dart';

class AuditsState {
  final List<Audit> audits;
  final bool        isLoading;
  final String?     error;

  const AuditsState({this.audits = const [], this.isLoading = false, this.error});

  int get pendingCount => audits.where((a) =>
      ['INITIATED', 'PENDING_RESPONSE'].contains(a.status?.toUpperCase())).length;
}

class AuditsNotifier extends StateNotifier<AuditsState> {
  final Ref _ref;
  AuditsNotifier(this._ref) : super(const AuditsState());

  Future<void> loadList() async {
    state = const AuditsState(isLoading: true);
    try {
      final dio      = _ref.read(dioClientProvider);
      final response = await dio.get(ApiEndpoints.myAuditList);
      final data     = response.data;
      final list     = data is List
          ? data
          : (data is Map && data['content'] is List ? data['content'] as List : []);
      state = AuditsState(
        audits: list.map((e) => Audit.fromJson(e as Map<String, dynamic>)).toList(),
      );
    } catch (_) {
      state = const AuditsState(error: 'Could not load audits.');
    }
  }

  // Submit a textual response to an audit
  // Angular equivalent: auditService.respond(id, { response: text })
  Future<bool> respond(int auditId, String responseText) async {
    try {
      final dio = _ref.read(dioClientProvider);
      await dio.post(
        ApiEndpoints.myAuditRespond(auditId),
        data: {'response': responseText},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  // Upload document(s) for an audit
  Future<bool> uploadDocument(int auditId, File file) async {
    try {
      final dio      = _ref.read(dioClientProvider);
      final formData = FormData.fromMap({
        'document': await MultipartFile.fromFile(file.path),
      });
      await dio.post(ApiEndpoints.myAuditUpload(auditId), data: formData);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final auditsNotifierProvider =
    StateNotifierProvider<AuditsNotifier, AuditsState>((ref) => AuditsNotifier(ref));

// Detail — FutureProvider.family with autoDispose
final auditDetailProvider =
    FutureProvider.autoDispose.family<Audit, int>((ref, id) async {
  final dio      = ref.watch(dioClientProvider);
  final response = await dio.get(ApiEndpoints.myAuditGet(id));
  return Audit.fromJson(response.data as Map<String, dynamic>);
});
