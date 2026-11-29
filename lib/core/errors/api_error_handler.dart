import 'package:dio/dio.dart';
import 'failure.dart';

class ApiErrorHandler {
  ApiErrorHandler._();

  static Failure handleDioException(DioException error) {
    final statusCode = error.response?.statusCode;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Failure(
          message: 'انتهت مهلة الاتصال بالخادم، حاول مرة أخرى.',
          statusCode: statusCode,
        );

      case DioExceptionType.connectionError:
        return Failure(
          message: 'تعذر الاتصال بالإنترنت، تحقق من الشبكة وحاول مجدداً.',
          statusCode: statusCode,
        );

      case DioExceptionType.cancel:
        return Failure(
          message: 'تم إلغاء الطلب.',
          statusCode: statusCode,
        );

      case DioExceptionType.badResponse:
        final message = _extractMessageFromResponse(
          error.response?.data,
          statusCode,
        );
        return Failure(
          message: message,
          statusCode: statusCode,
        );

      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      default:
        if (error.error != null) {
          return Failure(
            message: 'حدث خطأ غير متوقع أثناء الاتصال بالخادم.',
            statusCode: statusCode,
          );
        }
        return Failure(
          message: 'حدث خطأ غير متوقع.',
          statusCode: statusCode,
        );
    }
  }

  static String _extractMessageFromResponse(dynamic data, int? statusCode) {
    if (data is Map<String, dynamic>) {
      // 1. استخراج أخطاء Validation من ProblemDetails (حقل errors)
      final errors = data['errors'];
      if (errors is Map<String, dynamic> && errors.isNotEmpty) {
        final messages = <String>[];
        for (final entry in errors.values) {
          if (entry is List) {
            for (final item in entry) {
              if (item != null && item.toString().trim().isNotEmpty) {
                messages.add(item.toString().trim());
              }
            }
          } else if (entry != null && entry.toString().trim().isNotEmpty) {
            messages.add(entry.toString().trim());
          }
        }
        if (messages.isNotEmpty) {
          return messages.join('\n');
        }
      }

      // 2. قراءة detail أو title من ProblemDetails
      final detail = data['detail']?.toString().trim();
      if (detail != null && detail.isNotEmpty) {
        return detail;
      }

      final title = data['title']?.toString().trim();
      if (title != null && title.isNotEmpty && title != 'One or more validation errors occurred.') {
        return title;
      }

      // 3. حقول شائعة في استجابات API الأخرى
      for (final key in ['message', 'error']) {
        final val = data[key]?.toString().trim();
        if (val != null && val.isNotEmpty) {
          return val;
        }
      }
    } else if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }

    switch (statusCode) {
      case 400:
        return 'بيانات الطلب غير صحيحة.';
      case 401:
        return 'انتهت الجلسة أو غير مصرح لك، يرجى تسجيل الدخول.';
      case 403:
        return 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';
      case 404:
        return 'العنصر المطلوب غير موجود.';
      case 500:
        return 'خطأ داخلي في الخادم.';
      default:
        return 'حدث خطأ أثناء تنفيذ الطلب (${statusCode ?? 'غير معروف'}).';
    }
  }
}