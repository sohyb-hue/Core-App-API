import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../storage/token_storage_service.dart';

class AuthInterceptor extends QueuedInterceptor {
  final TokenStorageService _storage;

  AuthInterceptor(this._storage, Dio _);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _storage.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Accept'] = 'application/json';
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final path = err.requestOptions.path;
    final isAuthEndpoint =
        path.contains('/Auth/login') || path.contains('/Auth/register');

    if (err.response?.statusCode == 401 && !isAuthEndpoint) {
      await _storage.clearSession();
      if (Get.currentRoute != '/login') {
        Get.offAllNamed('/login');
      }
    }
    return handler.next(err);
  }
}
