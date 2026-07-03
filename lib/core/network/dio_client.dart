import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';

// Angular equivalent:
//   @Injectable HttpClient + auth.interceptor.ts + error.interceptor.ts
//
// dioClientProvider = providedIn: 'root' singleton
final dioClientProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // ── Auth Interceptor ───────────────────────────────────────────────────────
  // Mirrors Angular's auth.interceptor.ts — attaches "Authorization: Bearer <token>"
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await StorageService.getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },

      // ── Error Interceptor ────────────────────────────────────────────────
      // Mirrors Angular's error.interceptor.ts
      // 401 → token expired; individual providers handle logout + redirect
      onError: (error, handler) {
        // Log error in debug builds; pass it through so providers can show mock data
        assert(() {
          // ignore: avoid_print
          print('[DioError] ${error.requestOptions.path} → ${error.response?.statusCode}');
          return true;
        }());
        return handler.next(error);
      },
    ),
  );

  return dio;
});
