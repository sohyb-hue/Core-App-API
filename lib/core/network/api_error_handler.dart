import 'package:dio/dio.dart';

class ApiErrorHandler {
  static String parse(Object error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'انتهت مهلة الاتصال بالخادم، تحقق من الإنترنت.';
        case DioExceptionType.connectionError:
          return 'تعذر الاتصال بالخادم، تأكد من اتصالك بالشبكة.';
        case DioExceptionType.badResponse:
          return _extractServerMessage(error.response);
        default:
          return 'حدث خطأ شبكي غير متوقع.';
      }
    }
    return error.toString();
  }

  static String _extractServerMessage(Response? response) {
    final status = response?.statusCode ?? 0;
    final data = response?.data;

    if (data is Map) {
      if (data['message'] != null) return data['message'].toString();
      if (data['errors'] is Map) {
        final errMap = data['errors'] as Map;
        final list = errMap.values.expand((e) => e is List ? e : [e]).toList();
        if (list.isNotEmpty) return list.join('\n');
      }
      if (data['detail'] != null) return data['detail'].toString();
      if (data['title'] != null && status == 400) {
        return data['title'].toString();
      }
    }

    if (status == 401) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة (401).';
    }
    if (status == 403) {
      return 'ليس لديك صلاحية لتنفيذ هذه العملية (Admin فقط).';
    }
    if (status == 404) return 'السجل المطلوب غير موجود (404).';
    if (status == 409) return 'البيانات مسجلة مسبقاً (409).';
    return 'فشلت العملية على الخادم (كود الحالة: $status).';
  }
}
