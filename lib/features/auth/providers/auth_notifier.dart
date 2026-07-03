import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/services/storage_service.dart';
import '../../../models/auth_user.dart';

// ── State ────────────────────────────────────────────────────────────────────
// Angular equivalent: the fields inside AuthService that BehaviorSubjects hold
class AuthState {
  final AuthUser? user;
  final bool      isLoading;
  final String?   error;
  final String?   otpEmail; // set when backend returns requiresVerification: true

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.otpEmail,
  });

  bool get isLoggedIn  => user != null;
  bool get requiresOtp => otpEmail != null;
}

// ── Notifier ─────────────────────────────────────────────────────────────────
// Angular equivalent:
//   @Injectable() AuthService
//   private currentUserSubject = new BehaviorSubject<AuthUser | null>(null)
//   currentUser$ = this.currentUserSubject.asObservable()
class AuthNotifier extends StateNotifier<AuthState> {
  final Dio _dio;

  AuthNotifier(this._dio, {bool restoreSession = true}) : super(const AuthState()) {
    if (restoreSession) {
      _restoreSession(); // equivalent of Angular APP_INITIALIZER reading localStorage
    }
  }

  // Restore persisted session on app start
  Future<void> _restoreSession() async {
    final user = await StorageService.getUser();
    if (user != null) state = AuthState(user: user);
  }

  // ── login ─────────────────────────────────────────────────────────────────
  // Angular equivalent: authService.login(credentials).subscribe(...)
  Future<void> login(String email, String password) async {
    state = const AuthState(isLoading: true);
    try {
      final response = await _dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      );
      final user = AuthUser.fromJson(response.data as Map<String, dynamic>);
      await StorageService.saveUser(user);
      state = AuthState(user: user); // triggers router redirect automatically
    } on DioException catch (e) {
      // OTP required — backend returns 403 + { requiresVerification: true, email: "..." }
      if (e.response?.statusCode == 403) {
        final data = e.response?.data;
        if (data is Map && data['requiresVerification'] == true) {
          state = AuthState(otpEmail: data['email'] as String? ?? email);
          return;
        }
      }
      state = AuthState(error: _extractError(e));
    } catch (_) {
      state = const AuthState(error: 'Something went wrong. Please try again.');
    }
  }

  // Called from OTP screen after successful verification
  Future<void> setUser(AuthUser user) async {
    await StorageService.saveUser(user);
    state = AuthState(user: user);
  }

  // ── logout ────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await StorageService.clear();
    state = const AuthState(); // clears user → router redirects to /login
  }

  // ── helpers ───────────────────────────────────────────────────────────────
  void clearError()    => state = AuthState(user: state.user, otpEmail: state.otpEmail);
  void clearOtpEmail() => state = AuthState(user: state.user, error: state.error);

  void refreshApprovalStatus(String status) {
    if (state.user == null) return;
    final updated = state.user!.copyWith(approvalStatus: status);
    StorageService.saveUser(updated);
    state = AuthState(user: updated);
  }

  String _extractError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    switch (e.response?.statusCode) {
      case 401: return 'Invalid email or password.';
      case 403: return (data is Map ? data['message'] as String? : null) ?? 'Access denied.';
      case 423: return 'Your account is locked. Please try again later.';
      case 429: return 'Too many attempts. Please wait and try again.';
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Cannot connect to server. Check your network.';
    }
    return 'Login failed. Please try again.';
  }
}

// ── Provider ─────────────────────────────────────────────────────────────────
// Angular equivalent: providedIn: 'root' → single instance for the whole app
final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(dioClientProvider));
});
