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

  String _resolveTargetUrl() {
    final cleanBase = ApiConstants.baseUrl.endsWith('/')
        ? ApiConstants.baseUrl.substring(0, ApiConstants.baseUrl.length - 1)
        : ApiConstants.baseUrl;

    if (_healthCheckUrl.startsWith('http')) {
      return _healthCheckUrl;
    }

    final path =
        _healthCheckUrl.startsWith('/') ? _healthCheckUrl : '/$_healthCheckUrl';
    return '$cleanBase$path';
  }

  // فحص واجهة الشبكة أولاً ثم التحقق من وصول الطلب إلى الخادم فعلياً
  Future<bool> checkConnectivityAndServer() async {
    if (isChecking.value) return isOnline.value;
    isChecking.value = true;

    try {
      final results = await _connectivity.checkConnectivity();
      final hasInterface =
          results.any((r) => r != ConnectivityResult.none);

      if (!hasInterface) {
        debugPrint(
          'NetworkService: no network interface (ConnectivityResult.none)',
        );
        isOnline.value = false;
        return false;
      }

      final url = _resolveTargetUrl();
      final requestOptions = Options(
        validateStatus: (status) => status != null && status < 500,
      );

      Response<dynamic> response;
      try {
        response = await _dio.head(url, options: requestOptions);
      } on DioException {
        response = await _dio.get(url, options: requestOptions);
      }

      final code = response.statusCode ?? 0;
      debugPrint('NetworkService: checked $url -> status $code');

      final reachable = code >= 200 && code < 500;
      isOnline.value = reachable;
      return reachable;
    } catch (e) {
      debugPrint('NetworkService: check error -> $e');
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