import 'package:dio/dio.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../storage/token_storage_service.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required TokenStorageService tokenStorage})
      : _tokenStorage = tokenStorage;

  final TokenStorageService _tokenStorage;
  bool _isHandlingUnauthorized = false;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenStorage.getAccessToken();
    if (token != null && token.trim().isNotEmpty) {
      options.headers['Authorization'] = 'Bearer ${token.trim()}';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await _tokenStorage.clearAuthData();

      if (!_isHandlingUnauthorized && Get.currentRoute != AppRoutes.login) {
        _isHandlingUnauthorized = true;
        try {
          await Get.offAllNamed(AppRoutes.login);
        } finally {
          _isHandlingUnauthorized = false;
        }
      }
    }

    handler.next(err);
  }
}