import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;
import '../constants/api_constants.dart';

// خدمة مراقبة الشبكة عبر connectivity_plus وفحص الوصول الفعلي للخادم
class NetworkService extends GetxService {
  NetworkService({
    String? healthCheckUrl,
    Dio? dio,
    Connectivity? connectivity,
  })  : _healthCheckUrl =
            healthCheckUrl ?? '${ApiConstants.baseUrl}/api/Categories',
        _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: ApiConstants.connectTimeout,
                receiveTimeout: ApiConstants.receiveTimeout,
                headers: const {'Accept': 'application/json'},
              ),
            ),
        _connectivity = connectivity ?? Connectivity();

  final String _healthCheckUrl;
  final Dio _dio;
  final Connectivity _connectivity;

  // حالة الاتصال الفعلية بالخادم مراقَبة تفاعلياً بـ GetX
  final isOnline = false.obs;
  final isChecking = false.obs;

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  Timer? _periodicTimer;

  @override
  void onInit() {
    super.onInit();
    checkConnectivityAndServer();

    // الاستماع لأي تغيّر في واجهة الشبكة (Wi-Fi، بيانات الهاتف، انقطاع)
    _subscription = _connectivity.onConnectivityChanged.listen((_) {
      checkConnectivityAndServer();
    });

    // فحص دوري للتحقق من استقرار الاتصال بالخادم
    _periodicTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      checkConnectivityAndServer();
    });
  }

  // فحص واجهة الشبكة أولاً ثم التحقق من وصول الطلب إلى الخادم فعلياً
  Future<bool> checkConnectivityAndServer() async {
    if (isChecking.value) return isOnline.value;
    isChecking.value = true;

    try {
      final results = await _connectivity.checkConnectivity();
      final hasInterface = results.any((r) => r != ConnectivityResult.none);

      if (!hasInterface) {
        isOnline.value = false;
        return false;
      }

      // محاولة HEAD أولاً؛ وفي حال رفضه (مثل 405) نجرب GET
      Response<dynamic> response;
      try {
        response = await _dio.head(_healthCheckUrl);
      } on DioException catch (e) {
        if (e.response?.statusCode == 405 || e.type == DioExceptionType.badResponse) {
          response = await _dio.get(_healthCheckUrl);
        } else {
          rethrow;
        }
      }

      final code = response.statusCode ?? 500;
      final reachable = code >= 200 && code < 500;
      isOnline.value = reachable;
      return reachable;
    } catch (e) {
      debugPrint('NetworkService check failed: $e');
      isOnline.value = false;
      return false;
    } finally {
      isChecking.value = false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _periodicTimer?.cancel();
    super.onClose();
  }
}