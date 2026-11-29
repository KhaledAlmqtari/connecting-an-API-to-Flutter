import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/app_routes.dart';
import '../storage/token_storage_service.dart';

class AuthGuardMiddleware extends GetMiddleware {
  AuthGuardMiddleware({required TokenStorageService tokenStorage})
      : _tokenStorage = tokenStorage;

  final TokenStorageService _tokenStorage;

  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final isLoggedIn = _tokenStorage.hasValidToken();

    // حماية مسار الأقسام: إذا لم يوجد توكن نوجّه إلى /login
    if (route == AppRoutes.categories && !isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }

    // Auto-Login: إذا كان المستخدم مسجلاً بالفعل وحاول فتح /login أو /register نوجّهه مباشرة للأقسام
    if ((route == AppRoutes.login || route == AppRoutes.register) && isLoggedIn) {
      return const RouteSettings(name: AppRoutes.categories);
    }

    return null;
  }
}