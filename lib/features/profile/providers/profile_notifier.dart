import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../models/taxpayer.dart';

// ── State ─────────────────────────────────────────────────────────────────────
class ProfileState {
  final Taxpayer? taxpayer;
  final bool      isLoading;
  final bool      isSaving;     // true during PUT request
  final bool      isUploadingPhoto;
  final String?   error;

  const ProfileState({
    this.taxpayer,
    this.isLoading        = false,
    this.isSaving         = false,
    this.isUploadingPhoto = false,
    this.error,
  });

  ProfileState copyWith({
    Taxpayer? taxpayer,
    bool?     isLoading,
    bool?     isSaving,
    bool?     isUploadingPhoto,
    String?   error,
  }) => ProfileState(
    taxpayer:         taxpayer         ?? this.taxpayer,
    isLoading:        isLoading        ?? this.isLoading,
    isSaving:         isSaving         ?? this.isSaving,
    isUploadingPhoto: isUploadingPhoto  ?? this.isUploadingPhoto,
    error:            error, // null resets error
  );
}

// ── Notifier ──────────────────────────────────────────────────────────────────
class ProfileNotifier extends StateNotifier<ProfileState> {
  final Dio _dio;

  ProfileNotifier(this._dio) : super(const ProfileState());

  // ── Load profile ──────────────────────────────────────────────────────────
  Future<void> loadProfile(int taxpayerId) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _dio.get(ApiEndpoints.taxpayerGet(taxpayerId));
      final taxpayer = Taxpayer.fromJson(response.data as Map<String, dynamic>);
      state = state.copyWith(isLoading: false, taxpayer: taxpayer);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Could not load profile. Please try again.',
      );
    }
  }

  // ── Update profile (PUT) ──────────────────────────────────────────────────
  // Returns true on success, false on failure
  // Angular equivalent: taxpayerService.update(id, data)
  Future<bool> updateProfile(int id, Map<String, dynamic> data) async {
    state = state.copyWith(isSaving: true);
    try {
      final response = await _dio.put(
        ApiEndpoints.taxpayerUpdate(id),
        data: data,
      );
      final updated = Taxpayer.fromJson(response.data as Map<String, dynamic>);
      state = state.copyWith(isSaving: false, taxpayer: updated);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSaving: false,
        error: _extractError(e),
      );
      return false;
    }
  }

  // ── Upload photo (multipart PUT) ──────────────────────────────────────────
  // Angular equivalent: taxpayerService.uploadPhoto(id, formData)
  Future<bool> uploadPhoto(int id, File photo) async {
    state = state.copyWith(isUploadingPhoto: true);
    try {
      final formData = FormData.fromMap({
        'photo': await MultipartFile.fromFile(
          photo.path,
          filename: 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ),
      });
      final response = await _dio.put(
        ApiEndpoints.taxpayerUploadPhoto(id),
        data: formData,
      );
      // Backend returns updated taxpayer with new photoPath
      final updated = Taxpayer.fromJson(response.data as Map<String, dynamic>);
      state = state.copyWith(isUploadingPhoto: false, taxpayer: updated);
      return true;
    } catch (_) {
      state = state.copyWith(
        isUploadingPhoto: false,
        error: 'Photo upload failed. Please try again.',
      );
      return false;
    }
  }

  void clearError() => state = state.copyWith();

  String _extractError(dynamic e) {
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['message'] is String) return data['message'] as String;
      if (e.response?.statusCode == 400) return 'Invalid data. Please check your inputs.';
    }
    return 'Save failed. Please try again.';
  }
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
  return ProfileNotifier(ref.watch(dioClientProvider));
});
