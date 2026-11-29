import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';

class AuthController extends GetxController {
  AuthController({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required TokenStorageService tokenStorage,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _logoutUseCase = logoutUseCase,
        _tokenStorage = tokenStorage;

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final TokenStorageService _tokenStorage;

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final savedEmail = ''.obs;

  @override
  void onInit() {
    super.onInit();
    savedEmail.value = _tokenStorage.getUserEmail() ?? '';
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    final result = await _loginUseCase(email: email, password: password);
    isLoading.value = false;

    if (result.failure != null) {
      Get.snackbar(
        'فشل تسجيل الدخول',
        result.failure!.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }

    if (!_tokenStorage.hasValidToken()) {
      Get.snackbar(
        'تنبيه',
        'تم تسجيل الدخول ولكن لم يتم استلام رمز الوصول (Token) من الخادم.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade800,
        colorText: Colors.white,
      );
      return;
    }

    savedEmail.value = result.user?.email ?? email.trim();
    Get.offAllNamed(AppRoutes.categories);
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (isLoading.value) return;

    isLoading.value = true;
    final result = await _registerUseCase(
      fullName: fullName,
      email: email,
      password: password,
    );
    isLoading.value = false;

    if (result.failure != null) {
      Get.snackbar(
        'فشل إنشاء الحساب',
        result.failure!.message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return;
    }

    if (_tokenStorage.hasValidToken()) {
      savedEmail.value = result.user?.email ?? email.trim();
      Get.offAllNamed(AppRoutes.categories);
      return;
    }

    Get.snackbar(
      'تم إنشاء الحساب',
      'تم تسجيل حسابك بنجاح، يرجى تسجيل الدخول الآن.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
    );
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> logout() async {
    await _logoutUseCase();
    savedEmail.value = '';
    Get.offAllNamed(AppRoutes.login);
  }
}